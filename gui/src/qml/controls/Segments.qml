import QtQuick
import QtQuick.Templates as T

// Segmented control: the chosen option is a white pill
Rectangle {
    id: segments
    property var options: [] // [{ text, value }]
    property var value
    property string name: ""
    signal picked(var value)

    implicitWidth: row.width + 6
    implicitHeight: 34
    radius: 10
    color: "#33ffffff"
    opacity: enabled ? 1.0 : 0.4

    function focusCurrent() {
        for (let i = 0; i < repeater.count; i++)
            if (repeater.itemAt(i).checked)
                repeater.itemAt(i).forceActiveFocus(Qt.TabFocusReason);
    }

    Row {
        id: row
        anchors.centerIn: parent

        Repeater {
            id: repeater
            model: segments.options

            T.AbstractButton {
                id: option
                required property var modelData
                text: modelData.text
                checked: segments.value === modelData.value
                implicitWidth: Math.max(40, label.implicitWidth + 22)
                implicitHeight: 28
                focusPolicy: Qt.StrongFocus
                Accessible.role: Accessible.RadioButton
                Accessible.name: segments.name + ": " + text
                onClicked: segments.picked(modelData.value)
                Keys.onReturnPressed: click()

                background: Rectangle {
                    radius: 8
                    color: option.checked ? "white" : option.hovered ? "#26ffffff" : "transparent"
                    border.width: option.activeFocus ? 2 : 0
                    border.color: option.checked ? "#5a9bff" : "#b3ffffff"
                }
                contentItem: Text {
                    id: label
                    text: option.text
                    color: option.checked ? "black" : "white"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
