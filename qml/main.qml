import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import com.example.clock 1.0

Window {
    id: window
    width: 900
    height: 680
    minimumWidth: 680
    minimumHeight: 520
    visible: true
    color: theme.bg
    title: "Rust + CXX-Qt Clock & Calendar"

    property bool settingsExpanded: false
    property int themeIndex: settingsStore.theme_index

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
            bg: "#18130c",
            panel: "#221b12",
            border: "#463724",
            text: "#f2e4ce",
            muted: "#bfa98a",
            accent: "#e6a44c",
            face: "#14100a",
            faceBorder: "#c07a1a",
            mark: "#8c7758",
            markStrong: "#e8d3b0",
            hourHand: "#f5e8d0",
            minuteHand: "#e6a44c",
            secondHand: "#e06b5c",
            calendarCell: "#1c160e",
            todayBg: "#8c5716",
            todayFg: "#fff5e4",
            empty: "#6b5b46"
        },
        {
            name: "Mint",
            bg: "#0d1715",
            panel: "#14221f",
            border: "#25423b",
            text: "#d9eee8",
            muted: "#8fb5aa",
            accent: "#4fd1b5",
            face: "#0b1412",
            faceBorder: "#2a9d8f",
            mark: "#6d968b",
            markStrong: "#d2ebe4",
            hourHand: "#e6f5f0",
            minuteHand: "#4fd1b5",
            secondHand: "#e76f51",
            calendarCell: "#101b18",
            todayBg: "#1f6d60",
            todayFg: "#ffffff",
            empty: "#4c6b62"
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
    readonly property var theme: themes[Math.max(0, Math.min(themes.length - 1, themeIndex))]
    readonly property var weekdays: settingsStore.week_starts_monday
        ? ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    SettingsStore {
        id: settingsStore
    }

    Connections {
        target: settingsStore
        function onSettings_versionChanged() {
            clock.reload_settings()
        }
    }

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
        // 0 = Sunday ... 6 = Saturday in JS Date.
        var sun0 = new Date(year, month - 1, 1).getDay();
        return settingsStore.week_starts_monday ? (sun0 + 6) % 7 : sun0;
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            spacing: 10

            Label {
                text: "Rust Analog Clock + Calendar"
                color: theme.text
                font.pixelSize: 19
                font.bold: true
            }

            Item { Layout.fillWidth: true }

            Label {
                text: "Live preview • " + window.theme.name
                color: theme.muted
                font.pixelSize: 13
            }
        }

        // Always visible: expands/shrinks as the bottom settings drawer opens/closes.
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 220
            spacing: 20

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
                    anchors.margins: 16
                    spacing: 10

                    Label {
                        text: "Analog Clock"
                        color: theme.text
                        font.pixelSize: 22
                        font.bold: true
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredHeight: 26
                    }

                    // Shares the same available height as calendarGrid.
                    Item {
                        id: clockFace
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 110

                        readonly property real size: Math.min(width, height)

                        Rectangle {
                            width: clockFace.size
                            height: clockFace.size
                            radius: width / 2
                            anchors.centerIn: parent
                            color: theme.face
                            border.color: theme.faceBorder
                            border.width: 3
                        }

                        Repeater {
                            model: 12
                            Item {
                                width: clockFace.size
                                height: clockFace.size
                                anchors.centerIn: parent
                                rotation: index * 30

                                Rectangle {
                                    width: index % 3 === 0 ? 4 : 2
                                    height: index % 3 === 0 ? 16 : 9
                                    radius: 2
                                    color: index % 3 === 0 ? theme.markStrong : theme.mark
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: parent.top
                                    anchors.topMargin: 10
                                }
                            }
                        }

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

                        Rectangle {
                            width: 5
                            height: clockFace.size * 0.32
                            radius: 3
                            color: theme.minuteHand
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.verticalCenter
                            transformOrigin: Item.Bottom
                            rotation: (clock.minute
                                + (settingsStore.show_seconds ? clock.second / 60 : 0)) * 6
                            antialiasing: true
                        }

                        Rectangle {
                            visible: settingsStore.show_seconds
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

                        Rectangle {
                            width: 14
                            height: 14
                            radius: 7
                            color: settingsStore.show_seconds ? theme.secondHand : theme.minuteHand
                            anchors.centerIn: parent
                            border.color: theme.panel
                            border.width: 2
                        }
                    }

                    Label {
                        text: settingsStore.show_digital_time ? clock.time_text : ""
                        color: theme.text
                        font.pixelSize: 26
                        font.family: "Consolas"
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredHeight: 30
                    }

                    Item { Layout.preferredHeight: 8 }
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
                    anchors.margins: 16
                    spacing: 10

                    Label {
                        text: "Calendar"
                        color: theme.text
                        font.pixelSize: 22
                        font.bold: true
                        Layout.preferredHeight: 26
                    }

                    Label {
                        text: monthName(clock.month) + " " + clock.year
                        color: theme.text
                        font.pixelSize: 26
                        font.bold: true
                        Layout.preferredHeight: 30
                    }

                    Label {
                        text: "Today: " + clock.date_text
                        color: theme.muted
                        font.pixelSize: 14
                        Layout.preferredHeight: 18
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: theme.border
                    }

                    GridLayout {
                        id: calendarGrid
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 110
                        columns: 7
                        rowSpacing: 4
                        columnSpacing: 4

                        property int offset: firstDayOfMonth(clock.year, clock.month)
                        property int totalDays: daysInMonth(clock.year, clock.month)

                        Repeater {
                            model: window.weekdays
                            Label {
                                text: modelData
                                color: theme.accent
                                font.pixelSize: 13
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                Layout.fillWidth: true
                                Layout.preferredHeight: 22
                                Layout.fillHeight: false
                            }
                        }

                        Repeater {
                            model: 42
                            Rectangle {
                                property int dayNumber: index - calendarGrid.offset + 1
                                property bool isCurrentMonth: dayNumber >= 1
                                    && dayNumber <= calendarGrid.totalDays
                                property bool isToday: settingsStore.highlight_today
                                    && isCurrentMonth && dayNumber === clock.day

                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.preferredHeight: 28
                                Layout.minimumHeight: 16
                                radius: 8
                                color: isToday ? theme.todayBg
                                    : (isCurrentMonth ? theme.calendarCell : "transparent")
                                border.color: isToday ? theme.accent : "transparent"

                                Label {
                                    anchors.centerIn: parent
                                    text: isCurrentMonth ? dayNumber : ""
                                    color: isToday ? theme.todayFg
                                        : (isCurrentMonth ? theme.text : theme.empty)
                                    font.pixelSize: 13
                                    font.bold: isToday
                                }
                            }
                        }
                    }
                }
            }
        }

        // Collapsible bottom settings drawer.
        Rectangle {
            id: settingsDrawer
            Layout.fillWidth: true
            Layout.preferredHeight: window.settingsExpanded ? 280 : 46
            radius: 16
            color: theme.panel
            border.color: theme.border
            border.width: 1

            Behavior on Layout.preferredHeight {
                NumberAnimation { duration: 180; easing.type: Easing.InOutQuad }
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    color: "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 12

                        Label {
                            text: window.settingsExpanded ? "▼" : "▲"
                            color: theme.accent
                            font.pixelSize: 14
                            Layout.preferredWidth: 16
                        }

                        Label {
                            text: "Settings"
                            color: theme.text
                            font.pixelSize: 16
                            font.bold: true
                        }

                        Label {
                            text: window.settingsExpanded ? "" : "Theme, time format, display options"
                            color: theme.muted
                            font.pixelSize: 13
                        }

                        Item { Layout.fillWidth: true }

                        Label {
                            text: "Theme: " + window.theme.name
                            color: theme.muted
                            font.pixelSize: 13
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: window.settingsExpanded = !window.settingsExpanded
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    visible: window.settingsExpanded
                    color: theme.border
                }

                SettingsPage {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 0
                    visible: window.settingsExpanded
                }
            }
        }
    }
}
