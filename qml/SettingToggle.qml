import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root

    property string labelText: ""
    property bool checked: false
    property var palette: ({})
    signal toggled()

    implicitHeight: 40
    radius: 10
    color: rowMouse.containsMouse ? root.palette.border : root.palette.calendarCell
    border.color: root.checked ? root.palette.accent : root.palette.border
    border.width: 1

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 12
        spacing: 12

        Label {
            text: root.labelText
            color: root.palette.text
            font.pixelSize: 13
            Layout.fillWidth: true
            elide: Text.ElideRight
        }

        Rectangle {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 24
            radius: 12
            color: root.checked ? root.palette.todayBg : root.palette.panel
            border.color: root.checked ? root.palette.accent : root.palette.border
            border.width: 1

            Rectangle {
                width: 16
                height: 16
                radius: 8
                x: root.checked ? 24 : 4
                y: 3
                color: root.checked ? root.palette.todayFg : root.palette.muted

                Behavior on x { NumberAnimation { duration: 120 } }
            }
        }
    }
}
