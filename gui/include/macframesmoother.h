// Smooth motion: draws the missing frames of 30 fps games.
//
// The console streams 60 fps, so a 30 fps game arrives as pairs of equal frames (A A B B). When B
// arrives after a pair, process() returns a frame halfway between A and B to show in B's slot; B
// itself is shown one slot later by its repeat. Output cadence is that of the stream, so nothing else
// has to be paced, and the cost is one stream frame of delay.
#pragma once

#include <memory>

struct AVFrame;

class MacFrameSmoother
{
public:
    // Every frame waits this long after decoding while smoothing is on, so that frames which need
    // interpolation (at 1080p on an M5 16 ms, 24 ms for the slowest 5 %) and frames which don't stay
    // evenly spaced
    static constexpr int DELAY_MS = 24;

    MacFrameSmoother();
    ~MacFrameSmoother();

    // Returns a new frame to show instead of this one, or nullptr to show it as it is
    AVFrame *process(const AVFrame *frame);
    // False when this stream can't be smoothed, so its frames need no delay
    bool active() const;
    void reset();

private:
    struct Private;
    std::unique_ptr<Private> d;
};
