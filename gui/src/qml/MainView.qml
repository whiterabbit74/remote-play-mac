import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.streetpea.chiaking

Pane {
    id: consolePane
    padding: 0
    background: Item {}

    readonly property bool hasPlayStationController: {
        for (let i = 0; i < Chiaki.controllers.length; ++i) {
            if (Chiaki.controllers[i].playStation)
                return true;
        }
        return false;
    }

    function ps5ResolutionLabel() {
        switch (Chiaki.settings.resolutionLocalPS5) {
        case 1: return "360p";
        case 2: return "540p";
        case 3: return "720p";
        default: return "1080p";
        }
    }

    function cyclePs5Resolution() {
        Chiaki.settings.resolutionLocalPS5 = (Chiaki.settings.resolutionLocalPS5 === 4) ? 3 : 4;
        Chiaki.settings.bitrateLocalPS5 = 0;
    }

    function ps5CodecLabel() {
        switch (Chiaki.settings.codecLocalPS5) {
        case 0: return "H264";
        case 2: return "HDR (H265)";
        default: return "H265";
        }
    }

    function cyclePs5Codec() {
        const maxCodec = (Chiaki.settings.rendererBackend === 1) ? 1 : 2;
        Chiaki.settings.codecLocalPS5 = (Chiaki.settings.codecLocalPS5 + 1) % (maxCodec + 1);
    }

    StackView.onActivated: {
        forceActiveFocus(Qt.TabFocusReason);
        if (!Chiaki.autoConnect && !root.initialAsk && !Chiaki.window.directStream) {
            root.initialAsk = true;
            if (Chiaki.settings.addSteamShortcutAsk && (typeof Chiaki.createSteamShortcut === "function"))
                root.showRemindDialog(qsTr("Official Steam artwork + controller layout"), qsTr("Would you like to either create a new non-Steam game for chiaki-ng\nor update an existing non-Steam game with the official artwork and controller layout?") + "\n\n" + qsTr("(Note: If you select no now and want to do this later, click the button or press R3 from the main menu.)"), false, () => root.showSteamShortcutDialog(true));
            else if (Chiaki.settings.remotePlayAsk) {
                if (!Chiaki.settings.psnRefreshToken || !Chiaki.settings.psnAuthToken || !Chiaki.settings.psnAuthTokenExpiry || !Chiaki.settings.psnAccountId)
                    root.showRemindDialog(qsTr("Remote Play via PSN"), qsTr("Would you like to connect to PSN?\nThis enables:\n- Automatic registration\n- Playing outside of your home network without port forwarding?") + "\n\n" + qsTr("(Note: If you select no now and want to do this later, go to the Config section of the settings.)"), true, () => root.showPSNTokenDialog(false));
                else
                    Chiaki.settings.remotePlayAsk = false;
            }
        }
    }

    Keys.onUpPressed: {
        if (hostsView.currentItem && hostsView.currentItem.visible) {
            hostsView.decrementCurrentIndex();
            while (!hostsView.currentItem.visible)
                hostsView.decrementCurrentIndex();
        }
    }
    Keys.onDownPressed: {
        if (hostsView.currentItem && hostsView.currentItem.visible) {
            hostsView.incrementCurrentIndex();
            while (!hostsView.currentItem.visible)
                hostsView.incrementCurrentIndex();
        }
    }
    Keys.onMenuPressed: settingsRailBtn.clicked()
    Keys.onReturnPressed: if (hostsView.currentItem) hostsView.currentItem.connectToHost()
    Keys.onYesPressed: if (hostsView.currentItem) hostsView.currentItem.wakeUpHost()
    Keys.onNoPressed: if (hostsView.currentItem) hostsView.currentItem.deleteHost()
    Keys.onEscapePressed: root.showConfirmDialog(qsTr("Quit"), qsTr("Are you sure you want to quit?"), () => Qt.quit())
    Keys.onPressed: (event) => {
        if (event.modifiers)
            return;
        switch (event.key) {
        case Qt.Key_PageUp:
            if (hostsView.currentItem) hostsView.currentItem.setConsolePin();
            event.accepted = true;
            break;
        case Qt.Key_PageDown:
            if (Chiaki.settings.psnAuthToken) Chiaki.refreshPsnToken();
            event.accepted = true;
            break;
        case Qt.Key_F1:
            if (typeof Chiaki.createSteamShortcut === "function") root.showSteamShortcutDialog(false);
            event.accepted = true;
            break;
        case Qt.Key_F2:
            root.showManualHostDialog();
            event.accepted = true;
            break;
        }
    }

    // Main Vertical Split: [Unified Header] -> [Left Rail + Content] -> [Footer]
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // =====================================================
        // UNIFIED PLAYSTATION HEADER BAR (WITH MACOS TRAFFIC LIGHTS)
        // =====================================================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            color: "#c8071329"

            // Native window drag on empty titlebar area
            MouseArea {
                anchors.fill: parent
                onPressed: Chiaki.window.startSystemMove()
            }

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }
                height: 1
                color: "#1affffff"
            }

            RowLayout {
                anchors {
                    fill: parent
                    leftMargin: Qt.platform.os === "osx" ? 80 : 16
                    rightMargin: 14
                }
                spacing: 10

                // Subtle vertical divider after traffic lights on macOS
                Rectangle {
                    visible: Qt.platform.os === "osx"
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 16
                    color: "#22ffffff"
                }

                Label {
                    text: "△ ○ ✕ □"
                    font.pixelSize: 12
                    font.letterSpacing: 3
                    font.bold: true
                    color: "#66c7ff"
                }

                Label {
                    text: "Remote Play"
                    font.pixelSize: 13
                    font.bold: true
                    color: "#f1f5f9"
                }

                Item { Layout.fillWidth: true }

                // Pill button: Refresh PSN
                Button {
                    visible: Chiaki.settings.psnAuthToken
                    focusPolicy: Qt.NoFocus
                    onClicked: Chiaki.refreshPsnToken()
                    implicitHeight: 26
                    leftPadding: 11
                    rightPadding: 11
                    background: Rectangle {
                        radius: 13
                        color: parent.hovered ? "#26ffffff" : "#12ffffff"
                        border.color: "#22ffffff"
                        border.width: 1
                    }
                    contentItem: Label {
                        text: qsTr("Обновить PSN")
                        font.pixelSize: 11
                        color: "#dbeafe"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                // Pill button: Add Manual Host
                Button {
                    focusPolicy: Qt.NoFocus
                    onClicked: root.showManualHostDialog()
                    implicitHeight: 26
                    leftPadding: 11
                    rightPadding: 11
                    background: Rectangle {
                        radius: 13
                        color: parent.hovered ? "#26ffffff" : "#12ffffff"
                        border.color: "#22ffffff"
                        border.width: 1
                    }
                    contentItem: Label {
                        text: qsTr("+ Хост")
                        font.pixelSize: 11
                        color: "#dbeafe"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                // Pill button: Settings
                Button {
                    id: settingsButton
                    focusPolicy: Qt.NoFocus
                    onClicked: root.showSettingsDialog()
                    implicitHeight: 26
                    leftPadding: 11
                    rightPadding: 11
                    background: Rectangle {
                        radius: 13
                        color: parent.hovered ? "#26ffffff" : "#12ffffff"
                        border.color: "#22ffffff"
                        border.width: 1
                    }
                    contentItem: Label {
                        text: qsTr("Настройки")
                        font.pixelSize: 11
                        color: "#dbeafe"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // =====================================================
            // LEFT SLIM CONTROL DECK RAIL
            // =====================================================
            Rectangle {
                id: leftRail
                Layout.fillHeight: true
                Layout.preferredWidth: 54
                color: "#55040a18"

                // Right hairline divider
                Rectangle {
                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        right: parent.right
                    }
                    width: 1
                    color: "#1affffff"
                }

                ColumnLayout {
                    anchors {
                        fill: parent
                        topMargin: 12
                        bottomMargin: 12
                    }
                    spacing: 8

                    // PS Brand Badge
                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        width: 34
                        height: 34
                        radius: 10
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#0070d1" }
                            GradientStop { position: 1.0; color: "#009dff" }
                        }
                        border.color: "#5588d8ff"
                        border.width: 1

                        Label {
                            anchors.centerIn: parent
                            text: "PS"
                            font.pixelSize: 13
                            font.bold: true
                            color: "#ffffff"
                        }
                    }

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        width: 24
                        height: 1
                        color: "#1affffff"
                    }

                    // Add Manual Host
                    ToolButton {
                        Layout.alignment: Qt.AlignHCenter
                        width: 36
                        height: 36
                        focusPolicy: Qt.NoFocus
                        onClicked: root.showManualHostDialog()
                        ToolTip.visible: hovered
                        ToolTip.text: qsTr("Add Manual Host")
                        background: Rectangle {
                            radius: 9
                            color: parent.hovered ? "#22ffffff" : "#0cffffff"
                            border.color: parent.hovered ? "#4466c7ff" : "#12ffffff"
                            border.width: 1
                        }
                        contentItem: Label {
                            text: "+"
                            font.pixelSize: 18
                            font.weight: Font.Medium
                            color: "#dceaff"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    // Refresh PSN Hosts
                    ToolButton {
                        Layout.alignment: Qt.AlignHCenter
                        width: 36
                        height: 36
                        visible: Chiaki.settings.psnAuthToken
                        focusPolicy: Qt.NoFocus
                        onClicked: Chiaki.refreshPsnToken()
                        ToolTip.visible: hovered
                        ToolTip.text: qsTr("Refresh PSN Hosts")
                        background: Rectangle {
                            radius: 9
                            color: parent.hovered ? "#22ffffff" : "#0cffffff"
                            border.color: parent.hovered ? "#4466c7ff" : "#12ffffff"
                            border.width: 1
                        }
                        contentItem: Label {
                            text: "↻"
                            font.pixelSize: 16
                            color: "#7dd3fc"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // LAN Discovery Toggle
                    ToolButton {
                        Layout.alignment: Qt.AlignHCenter
                        width: 36
                        height: 36
                        checkable: true
                        checked: Chiaki.discoveryEnabled
                        focusPolicy: Qt.NoFocus
                        onToggled: Chiaki.discoveryEnabled = !Chiaki.discoveryEnabled
                        ToolTip.visible: hovered
                        ToolTip.text: Chiaki.discoveryEnabled ? qsTr("LAN Discovery: On") : qsTr("LAN Discovery: Off")
                        background: Rectangle {
                            radius: 9
                            color: Chiaki.discoveryEnabled ? "#2600a7ff" : "#0cffffff"
                            border.color: Chiaki.discoveryEnabled ? "#6600a7ff" : "#14ffffff"
                            border.width: 1
                        }
                        contentItem: Image {
                            anchors.centerIn: parent
                            source: "qrc:/icons/discover-" + (Chiaki.discoveryEnabled ? "" : "off-") + "24px.svg"
                            width: 18
                            height: 18
                            sourceSize: Qt.size(18, 18)
                            fillMode: Image.PreserveAspectFit
                        }
                    }

                    // Settings Button
                    ToolButton {
                        id: settingsRailBtn
                        Layout.alignment: Qt.AlignHCenter
                        width: 36
                        height: 36
                        focusPolicy: Qt.NoFocus
                        onClicked: root.showSettingsDialog()
                        ToolTip.visible: hovered
                        ToolTip.text: qsTr("Settings")
                        background: Rectangle {
                            radius: 9
                            color: parent.hovered ? "#22ffffff" : "#0cffffff"
                            border.color: parent.hovered ? "#4466c7ff" : "#12ffffff"
                            border.width: 1
                        }
                        contentItem: Image {
                            anchors.centerIn: parent
                            source: "qrc:/icons/settings-20px.svg"
                            width: 18
                            height: 18
                            sourceSize: Qt.size(18, 18)
                            fillMode: Image.PreserveAspectFit
                        }
                    }
                }
            }

            // =====================================================
            // RIGHT MAIN WORKSPACE (BLUE GLASS + CONTROL DECK)
            // =====================================================
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                // Console Cards List
                ListView {
                    id: hostsView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.leftMargin: 18
                    Layout.rightMargin: 18
                    Layout.topMargin: 14
                    Layout.bottomMargin: 8
                    spacing: 10
                    clip: true
                    keyNavigationWraps: true
                    model: Chiaki.hosts

                    onCountChanged: {
                        if (!hostsView.currentItem)
                            hostsView.incrementCurrentIndex();
                        if (!hostsView.currentItem)
                            return;
                        if (!hostsView.currentItem.visible) {
                            for (var i = 0; i < hostsView.count; i++) {
                                hostsView.incrementCurrentIndex();
                                if (hostsView.currentItem.visible)
                                    break;
                            }
                        }
                    }

                    delegate: ItemDelegate {
                        id: delegate
                        visible: modelData.display
                        width: ListView.view ? ListView.view.width : 0
                        height: modelData.display ? 92 : 0
                        highlighted: ListView.isCurrentItem
                        padding: 0
                        hoverEnabled: true
                        onClicked: {
                            hostsView.currentIndex = index;
                        }
                        onDoubleClicked: {
                            hostsView.currentIndex = index;
                            connectToHost();
                        }

                        readonly property bool isStandby: modelData.state === "standby"
                        readonly property bool isReady: modelData.state === "ready"

                        function connectToHost() {
                            if (modelData.discovered)
                                Chiaki.connectToHost(index, modelData.name);
                            else
                                Chiaki.connectToHost(index);
                        }

                        function wakeUpHost() {
                            if (!modelData.discovered && !modelData.duid)
                                Chiaki.wakeUpHost(index);
                        }

                        function deleteHost() {
                            if (modelData.manual)
                                root.showConfirmDialog(qsTr("Delete Console"), qsTr("Are you sure you want to delete this console?"), () => { Chiaki.deleteHost(index); });
                            else if (modelData.discovered && !modelData.registered)
                                root.showConfirmDialog(qsTr("Hide Console"), qsTr("Are you sure you want to hide this console?") + "\n\n" + qsTr("Note: You can unhide from the Consoles section of the Settings under Hidden Consoles"), () => Chiaki.hideHost(modelData.mac, modelData.name));
                        }

                        function setConsolePin() {
                            root.showConsolePinDialog(index);
                        }

                        // Blue Glass Card Surface
                        background: Rectangle {
                            radius: 12
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop {
                                    position: 0.0
                                    color: delegate.highlighted ? "#280091ff" : (delegate.hovered ? "#1affffff" : "#12ffffff")
                                }
                                GradientStop {
                                    position: 1.0
                                    color: delegate.highlighted ? "#14ffffff" : "#08ffffff"
                                }
                            }
                            border.width: 1
                            border.color: delegate.highlighted ? "#8800a7ff" : (delegate.hovered ? "#38ffffff" : "#1effffff")

                            // Top glass specular highlight
                            Rectangle {
                                anchors {
                                    top: parent.top
                                    left: parent.left
                                    right: parent.right
                                    leftMargin: 12
                                    rightMargin: 12
                                }
                                height: 1
                                color: delegate.highlighted ? "#5578d2ff" : "#22ffffff"
                            }

                            // Vertical PS5 LED Lightbar on left edge
                            Rectangle {
                                anchors {
                                    left: parent.left
                                    top: parent.top
                                    bottom: parent.bottom
                                    topMargin: 12
                                    bottomMargin: 12
                                }
                                width: 4
                                radius: 2
                                color: delegate.isStandby ? "#f59e0b" : (delegate.isReady ? "#00a7ff" : "#64748b")
                            }
                        }

                        contentItem: RowLayout {
                            anchors {
                                fill: parent
                                leftMargin: 18
                                rightMargin: 14
                                topMargin: 10
                                bottomMargin: 10
                            }
                            spacing: 14

                            // Realistic Console Artwork in Framed Glass Tile
                            Rectangle {
                                Layout.preferredWidth: 64
                                Layout.preferredHeight: 64
                                radius: 12
                                color: "#0b1a34"
                                border.color: delegate.isStandby ? "#88f59e0b" : (delegate.highlighted ? "#884cc2ff" : "#33ffffff")
                                border.width: 1

                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    fillMode: Image.PreserveAspectCrop
                                    smooth: true
                                    mipmap: true
                                    source: modelData.ps5 ? "qrc:/icons/console-ps5-real.png" : "qrc:/icons/console-ps4-real.png"
                                    opacity: delegate.isStandby ? 0.78 : 1.0
                                }
                            }

                            // Console Info
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                RowLayout {
                                    spacing: 8

                                    Label {
                                        text: modelData.name ? modelData.name : (modelData.ps5 ? "PlayStation 5" : "PlayStation 4")
                                        font.pixelSize: 15
                                        font.bold: true
                                        color: "#ffffff"
                                        elide: Text.ElideRight
                                    }

                                    // Status Pill Badge
                                    Rectangle {
                                        height: 20
                                        implicitWidth: statusRow.implicitWidth + 14
                                        radius: 10
                                        color: delegate.isStandby ? "#26f59e0b" : (delegate.isReady ? "#2a00a7ff" : "#2294a3b8")
                                        border.width: 1
                                        border.color: delegate.isStandby ? "#66f59e0b" : (delegate.isReady ? "#6600a7ff" : "#4494a3b8")

                                        RowLayout {
                                            id: statusRow
                                            anchors.centerIn: parent
                                            spacing: 5

                                            Rectangle {
                                                width: 6
                                                height: 6
                                                radius: 3
                                                color: delegate.isStandby ? "#fbbf24" : (delegate.isReady ? "#00d0ff" : "#94a3b8")
                                            }

                                            Label {
                                                text: {
                                                    if (modelData.duid && !modelData.discovered)
                                                        return "PSN";
                                                    if (delegate.isReady)
                                                        return qsTr("В сети");
                                                    if (delegate.isStandby)
                                                        return qsTr("Покой");
                                                    return modelData.state ? modelData.state : qsTr("Офлайн");
                                                }
                                                font.pixelSize: 11
                                                font.weight: Font.Medium
                                                color: delegate.isStandby ? "#fde68a" : (delegate.isReady ? "#7dd3fc" : "#cbd5e1")
                                            }
                                        }
                                    }
                                }

                                // Compact 1-line subtitle
                                Label {
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    font.pixelSize: 12
                                    color: "#b8d4f4"
                                    opacity: 0.78
                                    text: {
                                        let parts = [];
                                        if (modelData.app)
                                            parts.push(modelData.app);
                                        if (modelData.address)
                                            parts.push(Chiaki.settings.streamerMode ? "hidden" : modelData.address);
                                        if (modelData.duid) {
                                            parts.push(modelData.discovered ? qsTr("Auto Registration") : qsTr("Remote via PSN"));
                                        } else if (modelData.discovered) {
                                            parts.push("LAN");
                                        } else if (modelData.manual) {
                                            parts.push("Manual");
                                        }
                                        if (!modelData.registered)
                                            parts.push(qsTr("не зарегистрирована"));
                                        return parts.join("  ·  ");
                                    }
                                }
                            }

                            // Compact Action Buttons
                            RowLayout {
                                spacing: 6

                                Button {
                                    visible: modelData.manual || (modelData.discovered && !modelData.registered)
                                    focusPolicy: Qt.NoFocus
                                    onClicked: delegate.deleteHost()
                                    implicitHeight: 30
                                    leftPadding: 10
                                    rightPadding: 10
                                    background: Rectangle {
                                        radius: 15
                                        color: parent.hovered ? "#33ef4444" : "#14ffffff"
                                        border.color: parent.hovered ? "#66ef4444" : "#1effffff"
                                        border.width: 1
                                    }
                                    contentItem: Label {
                                        text: modelData.manual ? qsTr("Удалить") : qsTr("Скрыть")
                                        font.pixelSize: 12
                                        color: "#fca5a5"
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }

                                Button {
                                    visible: modelData.registered && !modelData.duid && !modelData.discovered
                                    focusPolicy: Qt.NoFocus
                                    onClicked: delegate.wakeUpHost()
                                    implicitHeight: 30
                                    leftPadding: 12
                                    rightPadding: 12
                                    background: Rectangle {
                                        radius: 15
                                        color: parent.hovered ? "#33ffffff" : "#18ffffff"
                                        border.color: "#28ffffff"
                                        border.width: 1
                                    }
                                    contentItem: Label {
                                        text: qsTr("Разбудить")
                                        font.pixelSize: 12
                                        color: "#e2e8f0"
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }

                                Button {
                                    visible: modelData.registered
                                    focusPolicy: Qt.NoFocus
                                    onClicked: delegate.setConsolePin()
                                    implicitHeight: 30
                                    leftPadding: 10
                                    rightPadding: 10
                                    background: Rectangle {
                                        radius: 15
                                        color: parent.hovered ? "#28ffffff" : "#12ffffff"
                                        border.color: "#22ffffff"
                                        border.width: 1
                                    }
                                    contentItem: Label {
                                        text: "PIN"
                                        font.pixelSize: 12
                                        color: "#bfdbfe"
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }

                                // Primary PlayStation Blue CTA Button
                                Button {
                                    focusPolicy: Qt.NoFocus
                                    onClicked: delegate.connectToHost()
                                    implicitHeight: 32
                                    leftPadding: 16
                                    rightPadding: 16
                                    background: Rectangle {
                                        radius: 16
                                        gradient: Gradient {
                                            orientation: Gradient.Horizontal
                                            GradientStop { position: 0.0; color: parent.hovered ? "#0080eb" : "#0070d1" }
                                            GradientStop { position: 1.0; color: parent.hovered ? "#19b0ff" : "#009dff" }
                                        }
                                        border.color: "#667dd3fc"
                                        border.width: 1
                                    }
                                    contentItem: Label {
                                        text: delegate.isStandby ? qsTr("Разбудить и играть") : qsTr("▶ Играть")
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: "#ffffff"
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }
                            }
                        }
                    }
                }

                // =====================================================
                // QUICK STREAM PARAMETERS BAR (CONTROL DECK)
                // =====================================================
                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: 18
                    Layout.rightMargin: 18
                    Layout.bottomMargin: 12
                    implicitHeight: quickCol.implicitHeight + 20
                    radius: 12
                    color: "#0effffff"
                    border.color: "#1affffff"
                    border.width: 1

                    ColumnLayout {
                        id: quickCol
                        anchors {
                            fill: parent
                            leftMargin: 14
                            rightMargin: 14
                            topMargin: 10
                            bottomMargin: 10
                        }
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                text: qsTr("Быстрые параметры стрима (PS5)")
                                font.pixelSize: 11
                                font.weight: Font.Medium
                                color: "#93c5fd"
                                opacity: 0.85
                            }
                            Item { Layout.fillWidth: true }
                            Label {
                                text: qsTr("Клик — переключить")
                                font.pixelSize: 11
                                color: "#64748b"
                            }
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 8

                            // Chip 1: VSync
                            Button {
                                focusPolicy: Qt.NoFocus
                                implicitHeight: 28
                                leftPadding: 12
                                rightPadding: 12
                                onClicked: {
                                    Chiaki.settings.vSyncEnabled = !Chiaki.settings.vSyncEnabled;
                                    if (Chiaki.window.runtimeRendererBackend === 1 && Chiaki.settings.restartApplication())
                                        Qt.quit();
                                }
                                background: Rectangle {
                                    radius: 9
                                    color: Chiaki.settings.vSyncEnabled ? "#330070d1" : "#10ffffff"
                                    border.color: Chiaki.settings.vSyncEnabled ? "#8800a7ff" : "#1effffff"
                                    border.width: 1
                                }
                                contentItem: Label {
                                    text: Chiaki.settings.vSyncEnabled ? "VSync: Вкл" : "VSync: Выкл"
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: Chiaki.settings.vSyncEnabled ? "#7dd3fc" : "#94a3b8"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            // Chip 2: Resolution (720p / 1080p)
                            Button {
                                focusPolicy: Qt.NoFocus
                                implicitHeight: 28
                                leftPadding: 12
                                rightPadding: 12
                                onClicked: consolePane.cyclePs5Resolution()
                                background: Rectangle {
                                    radius: 9
                                    color: "#14ffffff"
                                    border.color: parent.hovered ? "#5566c7ff" : "#22ffffff"
                                    border.width: 1
                                }
                                contentItem: Label {
                                    text: consolePane.ps5ResolutionLabel()
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: "#e2e8f0"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            // Chip 3: FPS (60 / 30)
                            Button {
                                focusPolicy: Qt.NoFocus
                                implicitHeight: 28
                                leftPadding: 12
                                rightPadding: 12
                                onClicked: Chiaki.settings.fpsLocalPS5 = (Chiaki.settings.fpsLocalPS5 === 60) ? 30 : 60
                                background: Rectangle {
                                    radius: 9
                                    color: Chiaki.settings.fpsLocalPS5 === 60 ? "#240070d1" : "#10ffffff"
                                    border.color: Chiaki.settings.fpsLocalPS5 === 60 ? "#6600a7ff" : "#1effffff"
                                    border.width: 1
                                }
                                contentItem: Label {
                                    text: Chiaki.settings.fpsLocalPS5 + " FPS"
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: Chiaki.settings.fpsLocalPS5 === 60 ? "#bae6fd" : "#94a3b8"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            // Chip 4: Codec / HDR
                            Button {
                                focusPolicy: Qt.NoFocus
                                implicitHeight: 28
                                leftPadding: 12
                                rightPadding: 12
                                onClicked: consolePane.cyclePs5Codec()
                                background: Rectangle {
                                    radius: 9
                                    color: Chiaki.settings.codecLocalPS5 === 2 ? "#330070d1" : "#12ffffff"
                                    border.color: Chiaki.settings.codecLocalPS5 === 2 ? "#8800a7ff" : "#20ffffff"
                                    border.width: 1
                                }
                                contentItem: Label {
                                    text: consolePane.ps5CodecLabel()
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: Chiaki.settings.codecLocalPS5 === 2 ? "#7dd3fc" : "#cbd5e1"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            // Chip 5: Stream Stats HUD
                            Button {
                                focusPolicy: Qt.NoFocus
                                implicitHeight: 28
                                leftPadding: 12
                                rightPadding: 12
                                onClicked: Chiaki.settings.showStreamStats = !Chiaki.settings.showStreamStats
                                background: Rectangle {
                                    radius: 9
                                    color: Chiaki.settings.showStreamStats ? "#330070d1" : "#10ffffff"
                                    border.color: Chiaki.settings.showStreamStats ? "#8800a7ff" : "#1effffff"
                                    border.width: 1
                                }
                                contentItem: Label {
                                    text: Chiaki.settings.showStreamStats ? "HUD: Вкл" : "HUD: Выкл"
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: Chiaki.settings.showStreamStats ? "#7dd3fc" : "#94a3b8"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }
                }
            }
        }

        // =====================================================
        // BOTTOM STATUS FOOTER BAR (PLAYSTATION BLUE GLASS)
        // =====================================================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            color: "#66030814"

            Rectangle {
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }
                height: 1
                color: "#1affffff"
            }

            RowLayout {
                anchors {
                    fill: parent
                    leftMargin: 14
                    rightMargin: 16
                }
                spacing: 12

                // Clickable LAN Discovery status pill
                MouseArea {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: lanStatusRow.implicitWidth + 8
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Chiaki.discoveryEnabled = !Chiaki.discoveryEnabled

                    RowLayout {
                        id: lanStatusRow
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 7

                        Rectangle {
                            width: 7
                            height: 7
                            radius: 3.5
                            color: Chiaki.discoveryEnabled ? "#00d0ff" : "#64748b"
                        }

                        Label {
                            text: Chiaki.discoveryEnabled ? qsTr("Автопоиск LAN активен") : qsTr("Автопоиск LAN выкл")
                            font.pixelSize: 12
                            color: Chiaki.discoveryEnabled ? "#bfdbfe" : "#64748b"
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                // Controller indicator
                RowLayout {
                    spacing: 6
                    Rectangle {
                        width: 6
                        height: 6
                        radius: 3
                        color: Chiaki.controllers.length > 0 ? "#22c55e" : "#475569"
                    }
                    Label {
                        text: {
                            if (Chiaki.controllers.length === 0)
                                return qsTr("Контроллер не подключён");
                            return consolePane.hasPlayStationController ? "DualSense" : qsTr("Геймпад (%1)").arg(Chiaki.controllers.length);
                        }
                        font.pixelSize: 12
                        color: Chiaki.controllers.length > 0 ? "#cbd5e1" : "#64748b"
                    }
                }

                Label {
                    text: "·"
                    font.pixelSize: 12
                    color: "#475569"
                }

                Label {
                    text: "v" + Qt.application.version
                    font.pixelSize: 12
                    color: "#64748b"
                }
            }
        }
    }
}
