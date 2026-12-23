import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import com.example.clock 1.0

Window {
    id: window
    width: 860
    height: 480
    visible: true
    color: "#101418"
    title: "Rust + CXX-Qt Clock & Calendar"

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

    RowLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 24

        // Left: Analog clock
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            radius: 20
            color: "#182028"
            border.color: "#2a3a46"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 12

                Label {
                    text: "Analog Clock"
                    color: "#d7e3ea"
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
                        color: "#0f151a"
                        border.color: "#7fb3d5"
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
                                color: index % 3 === 0 ? "#e8f1f5" : "#9fb3bf"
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
                        color: "#f2f6f8"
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
                        color: "#8fd3ff"
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.verticalCenter
                        transformOrigin: Item.Bottom
                        rotation: (clock.minute + clock.second / 60) * 6
                        antialiasing: true
                    }

                    // Second hand
                    Rectangle {
                        width: 2
                        height: clockFace.size * 0.36
                        radius: 1
                        color: "#ff7b72"
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.verticalCenter
                        anchors.bottomMargin: -18
                        transformOrigin: Item.Bottom
                        rotation: clock.second * 6
                        antialiasing: true
                    }

                    // Center cap
                    Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        color: "#ff7b72"
                        anchors.centerIn: parent
                        border.color: "#ffffff"
                        border.width: 2
                    }
                }

                Label {
                    text: clock.time_text
                    color: "#d7e3ea"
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
            color: "#182028"
            border.color: "#2a3a46"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 14

                Label {
                    text: "Calendar"
                    color: "#d7e3ea"
                    font.pixelSize: 24
                    font.bold: true
                }

                Label {
                    text: monthName(clock.month) + " " + clock.year
                    color: "#f2f6f8"
                    font.pixelSize: 30
                    font.bold: true
                }

                Label {
                    text: "Today: " + clock.date_text
                    color: "#9fb3bf"
                    font.pixelSize: 16
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#2a3a46"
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
                            color: "#8fd3ff"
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
                            color: isToday ? "#2d6a8f" : (isCurrentMonth ? "#11181d" : "transparent")
                            border.color: isToday ? "#8fd3ff" : "transparent"

                            Label {
                                anchors.centerIn: parent
                                text: isCurrentMonth ? dayNumber : ""
                                color: isToday ? "#ffffff" : (isCurrentMonth ? "#d7e3ea" : "#55646e")
                                font.pixelSize: 14
                                font.bold: isToday
                            }
                        }
                    }
                }
            }
        }
    }
}
