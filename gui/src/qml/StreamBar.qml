import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

import org.streetpea.chiaking

import "controls" as C

// The bar at the bottom of the stream, with an options panel above it. Used inside the stream view and,
// with the OpenGL renderer, in a window of its own.
FocusScope {
    id: bar

    signal closeRequested()
    signal displaySettingsRequested()
    signal placeboSettingsRequested()
    signal mainViewRequested()

    property bool optionsOpen: false
    property int volumeBeforeMute: 128

    function focusInitialItem() {
        optionsOpen = false;
        if (smoothMotion.available && smoothMotion.usable)
            smoothMotion.focusCurrent();
        else
            volumeButton.forceActiveFocus(Qt.TabFocusReason);
    }

    function moveFocus(forward) {
        const item = Window.activeFocusItem;
        const next = item ? item.nextItemInFocusChain(forward) : null;
        if (next)
            next.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
    }

    Keys.onLeftPressed: moveFocus(false)
    Keys.onRightPressed: moveFocus(true)
    Keys.onUpPressed: moveFocus(false)
    Keys.onDownPressed: moveFocus(true)
    Keys.onMenuPressed: closeRequested()
    Keys.onEscapePressed: {
        if (optionsOpen) {
            optionsOpen = false;
            optionsButton.forceActiveFocus(Qt.TabFocusReason);
        } else {
            closeRequested();
        }
    }

    component Caption: Text {
        color: "#b3b4ba"
        font.pixelSize: 13
    }

    Rectangle {
        id: options
        visible: bar.optionsOpen
        anchors {
            right: panel.right
            bottom: panel.top
            bottomMargin: 8
        }
        width: Math.min(optionsLayout.implicitWidth + 32, panel.width)
        height: optionsLayout.implicitHeight + 28
        radius: 14
        color: "#f217181d"

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: optionsLayout
            anchors.centerIn: parent
            spacing: 10

            RowLayout {
                spacing: 12
                Caption { text: qsTr("Picture"); Layout.fillWidth: true }
                C.Segments {
                    name: qsTr("Picture")
                    options: [
                        { text: qsTr("Normal"), value: ChiakiWindow.VideoMode.Normal },
                        { text: qsTr("Zoom"), value: ChiakiWindow.VideoMode.Zoom },
                        { text: qsTr("Stretch"), value: ChiakiWindow.VideoMode.Stretch }
                    ]
                    value: Chiaki.window.videoMode
                    onPicked: (value) => Chiaki.window.videoMode = value
                }
            }

            RowLayout {
                visible: Chiaki.window.videoMode === ChiakiWindow.VideoMode.Zoom
                spacing: 12
                Caption {
                    Layout.fillWidth: true
                    text: Chiaki.window.ZoomFactor === -1 ? qsTr("No Black Bars")
                        : (Chiaki.window.ZoomFactor + (Chiaki.window.ZoomFactor >= 0 ? 1 : 0)).toFixed(2) + qsTr(" x")
                }
                BarSlider {
                    Accessible.name: qsTr("Zoom")
                    from: -1
                    to: 4
                    stepSize: 0.01
                    keyStep: 0.05
                    value: Chiaki.window.ZoomFactor
                    onMoved: {
                        Chiaki.window.ZoomFactor = value;
                        Chiaki.settings.sZoomFactor = value;
                    }
                }
            }

            RowLayout {
                spacing: 12
                Caption { text: qsTr("Quality"); Layout.fillWidth: true }
                C.Segments {
                    name: qsTr("Quality")
                    options: [
                        { text: qsTr("Default"), value: ChiakiWindow.VideoPreset.Default },
                        { text: qsTr("High Quality"), value: ChiakiWindow.VideoPreset.HighQuality },
                        { text: qsTr("HQ + Spatial"), value: ChiakiWindow.VideoPreset.HighQualitySpatial },
                        { text: qsTr("HQ + Adv Spatial"), value: ChiakiWindow.VideoPreset.HighQualityAdvancedSpatial },
                        { text: qsTr("Custom"), value: ChiakiWindow.VideoPreset.Custom }
                    ]
                    value: Chiaki.window.videoPreset
                    onPicked: (value) => {
                        Chiaki.window.videoPreset = value;
                        Chiaki.settings.videoPreset = value;
                    }
                }
            }

            RowLayout {
                spacing: 8
                Caption {
                    Layout.fillWidth: true
                    text: {
                        if (!Chiaki.session)
                            return "";
                        const loss = isFinite(Chiaki.session.averagePacketLoss) ? Chiaki.session.averagePacketLoss * 100 : 0;
                        return Chiaki.session.measuredBitrate.toFixed(1) + " " + qsTr("Mbps") + "   "
                            + loss.toFixed(1) + "% " + qsTr("packet loss") + "   "
                            + Chiaki.window.droppedFrames + " " + qsTr("dropped frames");
                    }
                }
                C.BarButton {
                    text: qsTr("Placebo")
                    visible: Chiaki.window.videoPreset === ChiakiWindow.VideoPreset.Custom
                    onClicked: bar.placeboSettingsRequested()
                }
                C.BarButton {
                    text: qsTr("Display")
                    onClicked: bar.displaySettingsRequested()
                }
                C.BarButton {
                    text: qsTr("Disconnect")
                    textColor: "#ff8a80"
                    onClicked: {
                        if (Chiaki.session)
                            Chiaki.window.close();
                        else
                            bar.mainViewRequested();
                    }
                }
            }
        }
    }

    Rectangle {
        id: panel
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: 20
        }
        width: Math.min(parent.width - 36, 760)
        height: 58
        radius: 14
        color: "#f217181d"

        MouseArea { anchors.fill: parent }

        RowLayout {
            anchors {
                fill: parent
                leftMargin: 18
                rightMargin: 12
            }
            spacing: 10

            Column {
                spacing: 1
                Text {
                    text: !Chiaki.session || Chiaki.session.ps5 ? "PlayStation 5" : "PlayStation 4"
                    color: "white"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }
                Caption {
                    text: !Chiaki.session ? ""
                        : Chiaki.session.connected ? Chiaki.session.videoHeight + "p  " + qsTr("%1 fps").arg(Chiaki.session.videoFps)
                        : qsTr("Connecting…")
                }
            }

            Item { Layout.fillWidth: true }

            Caption {
                visible: smoothMotion.available && panel.width > 600
                text: qsTr("Smooth motion")
            }
            C.Segments {
                id: smoothMotion
                name: qsTr("Smooth motion")
                readonly property bool available: Qt.platform.os === "osx"
                // Frames are drawn between the repeats of a 60 fps stream, and only in SDR
                readonly property bool usable: !Chiaki.session || (Chiaki.session.videoFps === 60 && !Chiaki.session.videoHdr)
                visible: available
                enabled: usable
                options: [{ text: qsTr("Off"), value: false }, { text: "60", value: true }]
                value: usable && Chiaki.settings.smoothMotion
                onPicked: (value) => Chiaki.settings.smoothMotion = value
            }

            Item { Layout.fillWidth: true }

            C.BarButton {
                id: volumeButton
                iconName: volume.value > 0 ? "volume" : "volume-off"
                text: volume.value > 0 ? qsTr("Mute") : qsTr("Unmute")
                onClicked: {
                    if (Chiaki.settings.audioVolume > 0) {
                        bar.volumeBeforeMute = Chiaki.settings.audioVolume;
                        Chiaki.settings.audioVolume = 0;
                    } else {
                        Chiaki.settings.audioVolume = bar.volumeBeforeMute;
                    }
                }
            }
            BarSlider {
                id: volume
                Accessible.name: qsTr("Volume")
                Layout.preferredWidth: panel.width > 600 ? 110 : 70
                to: 128
                stepSize: 1
                keyStep: 8
                value: Chiaki.settings.audioVolume
                onMoved: Chiaki.settings.audioVolume = value
            }

            Rectangle {
                Layout.leftMargin: 4
                implicitWidth: 1
                implicitHeight: 24
                color: "#33ffffff"
            }

            C.BarButton {
                iconName: Chiaki.session && !Chiaki.session.muted ? "mic" : "mic-off"
                text: qsTr("Mic")
                enabled: Chiaki.session && Chiaki.session.connected
                onClicked: Chiaki.session.muted = !Chiaki.session.muted
            }
            C.BarButton {
                id: optionsButton
                iconName: "sliders"
                text: qsTr("Options")
                onClicked: bar.optionsOpen = !bar.optionsOpen
            }
            C.BarButton {
                iconName: "fullscreen"
                text: qsTr("Full screen")
                onClicked: Chiaki.window.toggleFullscreen()
            }
        }
    }

    // Left and right move between controls, so up and down change the value
    component BarSlider: T.Slider {
        id: slider
        property real keyStep: stepSize
        implicitWidth: 160
        implicitHeight: 24
        focusPolicy: Qt.StrongFocus
        Keys.onLeftPressed: bar.moveFocus(false)
        Keys.onRightPressed: bar.moveFocus(true)
        Keys.onUpPressed: { value = Math.min(to, value + keyStep); moved(); }
        Keys.onDownPressed: { value = Math.max(from, value - keyStep); moved(); }

        background: Rectangle {
            y: (slider.height - height) / 2
            width: slider.width
            height: 4
            radius: 2
            color: "#4dffffff"
            Rectangle {
                width: slider.handle.x + slider.handle.width / 2
                height: parent.height
                radius: 2
                color: "#c8c9ce"
            }
        }
        handle: Rectangle {
            x: slider.visualPosition * (slider.width - width)
            y: (slider.height - height) / 2
            width: 16
            height: 16
            radius: 8
            color: "white"
            border.width: slider.activeFocus ? 3 : 0
            border.color: "#5a9bff"
        }
    }
}
