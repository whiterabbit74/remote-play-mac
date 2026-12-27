#include "macframesmoother.h"

#import <VideoToolbox/VideoToolbox.h>

#include <QLoggingCategory>

#include <algorithm>
#include <cstdlib>
#include <vector>

extern "C" {
#include <libavutil/frame.h>
#include <libavutil/hwcontext.h>
}

Q_DECLARE_LOGGING_CATEGORY(chiakiGui);

// Luma samples compared between frames: a 240x135 grid at 1080p, judged in 16x9 blocks so that a small
// moving object isn't averaged away by a still background
static constexpr int SAMPLE_STEP = 8;
static constexpr int BLOCKS_X = 16;
static constexpr int BLOCKS_Y = 9;
static constexpr double REPEAT_DIFF = 1.5;       // re-encoding noise of a repeated frame
static constexpr double REPEAT_PEAK_RATIO = 0.2; // or this small next to recent real motion
static constexpr double SCENE_CUT_DIFF = 45.0;   // mean over the picture

struct MacFrameSmoother::Private
{
    VTFrameProcessor *processor = nil;
    CVPixelBufferPoolRef pool = nullptr;
    size_t width = 0;
    size_t height = 0;
    OSType format = 0;
    bool failed = false; // for the current size and format

    CVPixelBufferRef previous = nullptr;
    std::vector<uint8_t> previous_luma;
    double peak_diff = 0.0;
    bool previous_repeated = false;
    int64_t index = 0;

    ~Private() { closeSession(); }

    void forgetPrevious()
    {
        CVPixelBufferRelease(previous);
        previous = nullptr;
        previous_luma.clear();
        peak_diff = 0.0;
        previous_repeated = false;
    }

    void closeSession()
    {
        forgetPrevious();
        [processor endSession];
        processor = nil;
        CVPixelBufferPoolRelease(pool);
        pool = nullptr;
        failed = false;
        width = height = 0;
        format = 0;
    }

    bool openSession(CVPixelBufferRef buffer)
    {
        const size_t w = CVPixelBufferGetWidth(buffer);
        const size_t h = CVPixelBufferGetHeight(buffer);
        const OSType f = CVPixelBufferGetPixelFormatType(buffer);
        if (w == width && h == height && f == format)
            return !failed;

        closeSession();
        width = w;
        height = h;
        format = f;
        failed = true;
        if (@available(macOS 26.0, *)) {
            if (!VTLowLatencyFrameInterpolationConfiguration.isSupported) {
                qCWarning(chiakiGui) << "Smooth motion: frame interpolation is not supported on this Mac";
                return false;
            }
            VTLowLatencyFrameInterpolationConfiguration *config =
                [[VTLowLatencyFrameInterpolationConfiguration alloc] initWithFrameWidth:w frameHeight:h numberOfInterpolatedFrames:1];
            if (!config || ![config.frameSupportedPixelFormats containsObject:@(f)]) {
                qCWarning(chiakiGui) << "Smooth motion: unsupported frame" << w << "x" << h << "format" << Qt::hex << f;
                return false;
            }
            NSMutableDictionary *attributes = [config.destinationPixelBufferAttributes mutableCopy];
            attributes[(id)kCVPixelBufferPixelFormatTypeKey] = @(f);
            attributes[(id)kCVPixelBufferWidthKey] = @(w);
            attributes[(id)kCVPixelBufferHeightKey] = @(h);
            attributes[(id)kCVPixelBufferIOSurfacePropertiesKey] = @{};
            attributes[(id)kCVPixelBufferMetalCompatibilityKey] = @YES;
            if (CVPixelBufferPoolCreate(nullptr, nullptr, (__bridge CFDictionaryRef)attributes, &pool) != kCVReturnSuccess)
                return false;
            NSError *error = nil;
            processor = [[VTFrameProcessor alloc] init];
            if (![processor startSessionWithConfiguration:config error:&error]) {
                qCWarning(chiakiGui) << "Smooth motion: can't start frame interpolation:" << error.localizedDescription.UTF8String;
                return false;
            }
            failed = false;
        }
        return !failed;
    }

    std::vector<uint8_t> sampleLuma(CVPixelBufferRef buffer) const
    {
        std::vector<uint8_t> samples;
        if (CVPixelBufferLockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly) != kCVReturnSuccess)
            return samples;
        const auto *base = static_cast<const uint8_t *>(CVPixelBufferGetBaseAddressOfPlane(buffer, 0));
        const size_t stride = CVPixelBufferGetBytesPerRowOfPlane(buffer, 0);
        const bool ten_bit = format == kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange
            || format == kCVPixelFormatType_420YpCbCr10BiPlanarFullRange;
        samples.reserve((width / SAMPLE_STEP + 1) * (height / SAMPLE_STEP + 1));
        for (size_t y = 0; base && y < height; y += SAMPLE_STEP)
            for (size_t x = 0; x < width; x += SAMPLE_STEP)
                samples.push_back(base[y * stride + (ten_bit ? x * 2 + 1 : x)]);
        CVPixelBufferUnlockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly);
        return samples;
    }

    // Largest block difference; mean receives the difference over the whole picture
    double difference(const std::vector<uint8_t> &luma, double &mean) const
    {
        const size_t columns = (width + SAMPLE_STEP - 1) / SAMPLE_STEP;
        const size_t rows = luma.size() / columns;
        uint32_t sum[BLOCKS_Y][BLOCKS_X] = {};
        uint32_t count[BLOCKS_Y][BLOCKS_X] = {};
        for (size_t y = 0; y < rows; y++)
            for (size_t x = 0; x < columns; x++) {
                const size_t i = y * columns + x;
                const size_t by = y * BLOCKS_Y / rows, bx = x * BLOCKS_X / columns;
                sum[by][bx] += std::abs(int(luma[i]) - int(previous_luma[i]));
                count[by][bx]++;
            }
        double largest = 0.0, total = 0.0;
        for (int y = 0; y < BLOCKS_Y; y++)
            for (int x = 0; x < BLOCKS_X; x++) {
                total += sum[y][x];
                if (count[y][x])
                    largest = std::max(largest, double(sum[y][x]) / count[y][x]);
            }
        mean = luma.empty() ? 0.0 : total / luma.size();
        return largest;
    }

    CVPixelBufferRef interpolate(CVPixelBufferRef current)
    {
        if (@available(macOS 26.0, *)) {
            CVPixelBufferRef output = nullptr;
            if (CVPixelBufferPoolCreatePixelBuffer(nullptr, pool, &output) != kCVReturnSuccess)
                return nullptr;
            index++;
            VTFrameProcessorFrame *from = [[VTFrameProcessorFrame alloc] initWithBuffer:previous presentationTimeStamp:CMTimeMake(index * 2, 60)];
            VTFrameProcessorFrame *to = [[VTFrameProcessorFrame alloc] initWithBuffer:current presentationTimeStamp:CMTimeMake(index * 2 + 2, 60)];
            VTFrameProcessorFrame *middle = [[VTFrameProcessorFrame alloc] initWithBuffer:output presentationTimeStamp:CMTimeMake(index * 2 + 1, 60)];
            VTLowLatencyFrameInterpolationParameters *parameters = from && to && middle
                ? [[VTLowLatencyFrameInterpolationParameters alloc] initWithSourceFrame:to previousFrame:from interpolationPhase:@[@0.5f] destinationFrames:@[middle]]
                : nil;
            NSError *error = nil;
            if (!parameters || ![processor processWithParameters:parameters error:&error]) {
                qCWarning(chiakiGui) << "Smooth motion: interpolation failed, showing the stream as it is:" << error.localizedDescription.UTF8String;
                failed = true;
                CVPixelBufferRelease(output);
                return nullptr;
            }
            CVBufferPropagateAttachments(current, output);
            return output;
        }
        return nullptr;
    }
};

MacFrameSmoother::MacFrameSmoother() : d(std::make_unique<Private>()) {}
MacFrameSmoother::~MacFrameSmoother() = default;

bool MacFrameSmoother::active() const
{
    return d->processor && !d->failed;
}

void MacFrameSmoother::reset()
{
    d->closeSession();
}

AVFrame *MacFrameSmoother::process(const AVFrame *frame)
{
    if (!frame || frame->format != AV_PIX_FMT_VIDEOTOOLBOX || !frame->hw_frames_ctx)
        return nullptr;
    @autoreleasepool {
        CVPixelBufferRef current = reinterpret_cast<CVPixelBufferRef>(frame->data[3]);
        if (!current || !d->openSession(current))
            return nullptr;

        std::vector<uint8_t> luma = d->sampleLuma(current);
        const bool comparable = d->previous && !luma.empty() && luma.size() == d->previous_luma.size();
        double mean = 0.0;
        const double diff = comparable ? d->difference(luma, mean) : 0.0;
        const bool repeated = comparable && diff < std::max(REPEAT_DIFF, d->peak_diff * REPEAT_PEAK_RATIO);
        d->peak_diff = std::max(diff, d->peak_diff * 0.95);

        AVFrame *result = nullptr;
        if (comparable && !repeated && d->previous_repeated && mean < SCENE_CUT_DIFF) {
            if (CVPixelBufferRef middle = d->interpolate(current)) {
                result = av_frame_alloc();
                AVBufferRef *owner = av_buffer_create(reinterpret_cast<uint8_t *>(middle), sizeof(middle),
                    [](void *, uint8_t *data) { CVPixelBufferRelease(reinterpret_cast<CVPixelBufferRef>(data)); }, nullptr, 0);
                if (!owner)
                    CVPixelBufferRelease(middle);
                AVBufferRef *frames = av_buffer_ref(frame->hw_frames_ctx);
                if (!result || !owner || !frames || av_frame_copy_props(result, frame) < 0) {
                    av_buffer_unref(&owner);
                    av_buffer_unref(&frames);
                    av_frame_free(&result);
                } else {
                    result->format = frame->format;
                    result->width = frame->width;
                    result->height = frame->height;
                    result->buf[0] = owner;
                    result->data[3] = owner->data;
                    result->hw_frames_ctx = frames;
                }
            }
        }

        d->previous_repeated = repeated;
        d->previous_luma = std::move(luma);
        CVPixelBufferRetain(current);
        CVPixelBufferRelease(d->previous);
        d->previous = current;
        return result;
    }
}
