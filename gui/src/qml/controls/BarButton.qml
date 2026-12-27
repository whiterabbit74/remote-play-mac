import QtQuick
import QtQuick.Templates as T

// Icon or text button of the stream bar
T.AbstractButton {
    id: button
    property string iconName: ""
    property color textColor: "white"

    implicitWidth: iconName ? 34 : label.implicitWidth + 24
    implicitHeight: iconName ? 34 : 30
    opacity: enabled ? 1.0 : 0.4
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Button
    Accessible.name: text
    Keys.onReturnPressed: click()

    background: Rectangle {
        radius: 8
        color: button.down ? "#40ffffff" : button.hovered ? "#26ffffff" : button.iconName ? "transparent" : "#1affffff"
        border.width: button.activeFocus ? 2 : 0
        border.color: "#b3ffffff"
    }

    contentItem: Item {
        Image {
            anchors.centerIn: parent
            visible: button.iconName
            source: button.iconName ? "qrc:/icons/bar-" + button.iconName + ".svg" : ""
            sourceSize: Qt.size(20, 20)
        }
        Text {
            id: label
            anchors.centerIn: parent
            visible: !button.iconName
            text: button.text
            color: button.textColor
            font.pixelSize: 13
        }
    }
}
