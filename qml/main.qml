import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import com.example.clock 1.0

Window {
    id: window
    width: 860
    height: 560
    visible: true
    color: theme.bg
    title: "Rust + CXX-Qt Clock & Calendar"

    property int themeIndex: 0
    readonly property var themes: [
        {
            name: "Nordic",
            bg: "#101418",
            panel: "#182028",
            border: "#2a3a46",
            text: "#d7e3ea",
            muted: "#9fb3bf",
            accent: "#8fd3ff",
            face: "#0f151a",
            faceBorder: "#7fb3d5",
            mark: "#9fb3bf",
            markStrong: "#e8f1f5",
            hourHand: "#f2f6f8",
            minuteHand: "#8fd3ff",
            secondHand: "#ff7b72",
            calendarCell: "#11181d",
            todayBg: "#2d6a8f",
            todayFg: "#ffffff",
            empty: "#55646e"
        },
        {
            name: "Solar",
            bg: "#f6f1e8",
            panel: "#fffaf0",
            border: "#e2d6be",
            text: "#3b2f1d",
            muted: "#7a6a55",
            accent: "#c07a1a",
            face: "#fff6df",
            faceBorder: "#c07a1a",
            mark: "#b8a88b",
            markStrong: "#5a4630",
            hourHand: "#3b2f1d",
            minuteHand: "#c07a1a",
            secondHand: "#d1493f",
            calendarCell: "#f7ecd6",
            todayBg: "#c07a1a",
            todayFg: "#fffaf0",
            empty: "#b8a88b"
        },
        {
            name: "Mint",
            bg: "#eef7f4",
            panel: "#fbfffe",
            border: "#cfe3db",
            text: "#1f3a34",
            muted: "#5f7a74",
            accent: "#2a9d8f",
            face: "#f2fbf8",
            faceBorder: "#2a9d8f",
            mark: "#9abbb2",
            markStrong: "#2f5d54",
            hourHand: "#1f3a34",
            minuteHand: "#2a9d8f",
            secondHand: "#e76f51",
            calendarCell: "#edf7f3",
            todayBg: "#2a9d8f",
            todayFg: "#ffffff",
            empty: "#9abbb2"
        },
        {
            name: "Noir",
            bg: "#0b0d10",
            panel: "#15181d",
            border: "#2a2f38",
            text: "#eceff4",
            muted: "#9aa3af",
            accent: "#88c0d0",
            face: "#0f1318",
            faceBorder: "#88c0d0",
            mark: "#6b7280",
            markStrong: "#e5e7eb",
            hourHand: "#eceff4",
            minuteHand: "#88c0d0",
            secondHand: "#bf616a",
            calendarCell: "#101318",
            todayBg: "#5e81ac",
            todayFg: "#eceff4",
            empty: "#5b6470"
        }
    ]
    readonly property var theme: themes[themeIndex]

    Clock {
        id: clock
        Component.onCompleted: tick()
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: clock.tick()
    }

    function monthName(month) {
        var names = [
            "January", "February", "March", "April", "May", "June",
            "July", "August", "September", "October", "November", "December"
        ];
        return names[Math.max(0, Math.min(11, month - 1))];
    }

    function daysInMonth(year, month) {
        // JS Date month is 0-based; day 0 gives last day of previous month.
        return new Date(year, month, 0).getDate();
    }

    function firstDayOfMonth(year, month) {
        // 0 = Sunday ... 6 = Saturday
        return new Date(year, month - 1, 1).getDay();
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 24

        // Left: Analog clock
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            radius: 20
            color: theme.panel
            border.color: theme.border
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 12

                Label {
                    text: "Analog Clock"
                    color: theme.text
                    font.pixelSize: 24
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                }

                Item {
                    id: clockFace
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 280

                    readonly property real size: Math.min(width, height)

                    // Face
                    Rectangle {
                        width: clockFace.size
                        height: clockFace.size
                        radius: width / 2
                        anchors.centerIn: parent
                        color: theme.face
                        border.color: theme.faceBorder
                        border.width: 3
                    }

                    // Hour marks
                    Repeater {
                        model: 12
                        Item {
                            width: clockFace.size
                            height: clockFace.size
                            anchors.centerIn: parent
                            rotation: index * 30

                            Rectangle {
                                width: index % 3 === 0 ? 4 : 2
                                height: index % 3 === 0 ? 18 : 10
                                radius: 2
                                color: index % 3 === 0 ? theme.markStrong : theme.mark
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: parent.top
                                anchors.topMargin: 10
                            }
                        }
                    }

                    // Hour hand
                    Rectangle {
                        width: 8
                        height: clockFace.size * 0.22
                        radius: 4
                        color: theme.hourHand
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.verticalCenter
                        transformOrigin: Item.Bottom
                        rotation: (clock.hour % 12 + clock.minute / 60) * 30
                        antialiasing: true
                    }

                    // Minute hand
                    Rectangle {
                        width: 5
                        height: clockFace.size * 0.32
                        radius: 3
                        color: theme.minuteHand
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.verticalCenter
                        transformOrigin: Item.Bottom
                        rotation: (clock.minute + clock.second / 60) * 6
                        antialiasing: true
                    }

                    // Second hand
                    Rectangle {
                        width: 2
                        height: clockFace.size * 0.38
                        radius: 1
                        color: theme.secondHand
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.verticalCenter
                        transformOrigin: Item.Bottom
                        rotation: clock.second * 6
                        antialiasing: true
                    }

                    // Center cap
                    Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        color: theme.secondHand
                        anchors.centerIn: parent
                        border.color: theme.panel
                        border.width: 2
                    }
                }

                Label {
                    text: clock.time_text
                    color: theme.text
                    font.pixelSize: 28
                    font.family: "Consolas"
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // Right: Calendar
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            radius: 20
            color: theme.panel
            border.color: theme.border
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 14

                Label {
                    text: "Calendar"
                    color: theme.text
                    font.pixelSize: 24
                    font.bold: true
                }

                Label {
                    text: monthName(clock.month) + " " + clock.year
                    color: theme.text
                    font.pixelSize: 30
                    font.bold: true
                }

                Label {
                    text: "Today: " + clock.date_text
                    color: theme.muted
                    font.pixelSize: 16
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: theme.border
                }

                GridLayout {
                    id: calendarGrid
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: 7
                    rowSpacing: 6
                    columnSpacing: 6

                    property int offset: firstDayOfMonth(clock.year, clock.month)
                    property int totalDays: daysInMonth(clock.year, clock.month)

                    Repeater {
                        model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                        Label {
                            text: modelData
                            color: theme.accent
                            font.pixelSize: 14
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                        }
                    }

                    Repeater {
                        model: 42
                        Rectangle {
                            property int dayNumber: index - calendarGrid.offset + 1
                            property bool isCurrentMonth: dayNumber >= 1 && dayNumber <= calendarGrid.totalDays
                            property bool isToday: isCurrentMonth && dayNumber === clock.day

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredHeight: 34
                            radius: 8
                            color: isToday ? theme.todayBg : (isCurrentMonth ? theme.calendarCell : "transparent")
                            border.color: isToday ? theme.accent : "transparent"

                            Label {
                                anchors.centerIn: parent
                                text: isCurrentMonth ? dayNumber : ""
                                color: isToday ? theme.todayFg : (isCurrentMonth ? theme.text : theme.empty)
                                font.pixelSize: 14
                                font.bold: isToday
                            }
                        }
                    }
                }
            }
        }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            radius: 12
            color: theme.panel
            border.color: theme.border
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 10

                Label {
                    text: "Theme"
                    color: theme.muted
                    font.pixelSize: 14
                    font.bold: true
                }

                Repeater {
                    model: window.themes
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        radius: 8
                        color: window.themeIndex === index ? theme.todayBg : theme.calendarCell
                        border.color: window.themeIndex === index ? theme.accent : theme.border
                        border.width: 1
                        implicitWidth: nameLabel.implicitWidth + 24
                        implicitHeight: 32

                        Label {
                            id: nameLabel
                            anchors.centerIn: parent
                            text: modelData.name
                            color: window.themeIndex === index ? theme.todayFg : theme.text
                            font.pixelSize: 13
                            font.bold: window.themeIndex === index
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: window.themeIndex = index
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Label {
                    text: window.theme.name
                    color: theme.muted
                    font.pixelSize: 13
                }
            }
        }
    }
}
