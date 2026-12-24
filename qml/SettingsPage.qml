import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: page

    property var theme: window.theme
    property var store: settingsStore

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: theme.panel
        border.color: theme.border
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 18

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Label {
                    text: "Settings"
                    color: theme.text
                    font.pixelSize: 26
                    font.bold: true
                }
                Label {
                    text: "Changes are saved automatically as soon as you update a setting."
                    color: theme.muted
                    font.pixelSize: 14
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: theme.border
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Label {
                    text: "Theme"
                    color: theme.text
                    font.pixelSize: 16
                    font.bold: true
                    Layout.preferredWidth: 160
                }

                Repeater {
                    model: window.themes
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        radius: 8
                        color: store.theme_index === index ? theme.todayBg : theme.calendarCell
                        border.color: store.theme_index === index ? theme.accent : theme.border
                        border.width: 1
                        implicitWidth: optionLabel.implicitWidth + 24
                        implicitHeight: 34

                        Label {
                            id: optionLabel
                            anchors.centerIn: parent
                            text: modelData.name
                            color: store.theme_index === index ? theme.todayFg : theme.text
                            font.pixelSize: 13
                            font.bold: store.theme_index === index
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: store.set_theme_index(index)
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Label {
                    text: "Time format"
                    color: theme.text
                    font.pixelSize: 16
                    font.bold: true
                    Layout.preferredWidth: 160
                }

                Repeater {
                    model: [
                        { index: 0, label: "24-hour" },
                        { index: 1, label: "12-hour (AM/PM)" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        radius: 8
                        color: store.hour_format === modelData.index ? theme.todayBg : theme.calendarCell
                        border.color: store.hour_format === modelData.index ? theme.accent : theme.border
                        border.width: 1
                        implicitWidth: formatLabel.implicitWidth + 24
                        implicitHeight: 34

                        Label {
                            id: formatLabel
                            anchors.centerIn: parent
                            text: modelData.label
                            color: store.hour_format === modelData.index ? theme.todayFg : theme.text
                            font.pixelSize: 13
                            font.bold: store.hour_format === modelData.index
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: store.set_hour_format(modelData.index)
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: theme.border
            }

            SettingToggle {
                labelText: "Show seconds"
                checked: store.show_seconds
                palette: theme
                onToggled: store.set_show_seconds(!store.show_seconds)
            }

            SettingToggle {
                labelText: "Show digital time"
                checked: store.show_digital_time
                palette: theme
                onToggled: store.set_show_digital_time(!store.show_digital_time)
            }

            SettingToggle {
                labelText: "Start week on Monday"
                checked: store.week_starts_monday
                palette: theme
                onToggled: store.set_week_starts_monday(!store.week_starts_monday)
            }

            SettingToggle {
                labelText: "Highlight today in calendar"
                checked: store.highlight_today
                palette: theme
                onToggled: store.set_highlight_today(!store.highlight_today)
            }

            Item { Layout.fillHeight: true }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: theme.border
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    radius: 8
                    color: theme.calendarCell
                    border.color: theme.border
                    border.width: 1
                    implicitWidth: resetLabel.implicitWidth + 28
                    implicitHeight: 36

                    Label {
                        id: resetLabel
                        anchors.centerIn: parent
                        text: "Reset to defaults"
                        color: theme.text
                        font.pixelSize: 13
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: store.reset_defaults()
                    }
                }

                Item { Layout.fillWidth: true }

                ColumnLayout {
                    spacing: 2
                    Label {
                        text: store.save_status
                        color: theme.muted
                        font.pixelSize: 12
                        Layout.alignment: Qt.AlignRight
                    }
                    Label {
                        text: store.config_path
                        color: theme.empty
                        font.pixelSize: 11
                        Layout.alignment: Qt.AlignRight
                    }
                }
            }
        }
    }
}
