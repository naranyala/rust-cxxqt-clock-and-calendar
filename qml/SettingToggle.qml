import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

RowLayout {
    id: root

    property string labelText: ""
    property bool checked: false
    property var palette: ({})
    signal toggled()

    spacing: 16

    Label {
        text: root.labelText
        color: root.palette.text
        font.pixelSize: 15
        Layout.fillWidth: true
    }

    Rectangle {
        Layout.preferredWidth: 48
        Layout.preferredHeight: 26
        radius: 13
        color: root.checked ? root.palette.todayBg : root.palette.calendarCell
        border.color: root.checked ? root.palette.accent : root.palette.border
        border.width: 1

        Rectangle {
            width: 18
            height: 18
            radius: 9
            x: root.checked ? 26 : 4
            y: 3
            color: root.checked ? root.palette.todayFg : root.palette.muted

            Behavior on x { NumberAnimation { duration: 120 } }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggled()
        }
    }
}
