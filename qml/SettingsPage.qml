import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Flickable {
    id: page

    property var theme: window.theme
    property var store: settingsStore
    readonly property int pad: 12

    clip: true
    contentWidth: width
    contentHeight: content.implicitHeight + pad * 2
    boundsBehavior: Flickable.StopAtBounds

    ScrollBar.vertical: ScrollBar {
        id: settingsScrollBar
        policy: ScrollBar.AsNeeded
        width: 6
        contentItem: Rectangle {
            implicitWidth: 6
            radius: 3
            color: settingsScrollBar.pressed
                ? page.theme.accent
                : (settingsScrollBar.hovered ? page.theme.muted : page.theme.border)
        }
        background: Rectangle {
            color: "transparent"
        }
    }

    ColumnLayout {
        id: content
        x: page.pad
        y: page.pad
        width: Math.max(0, page.width - page.pad * 2)
        spacing: 8

        // Top row: Theme & Time format option cards
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.minimumWidth: 0
                implicitHeight: themeCol.implicitHeight + 20
                radius: 12
                color: page.theme.calendarCell
                border.color: page.theme.border
                border.width: 1

                ColumnLayout {
                    id: themeCol
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    Label {
                        text: "Theme"
                        color: page.theme.muted
                        font.pixelSize: 12
                        font.bold: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: window.themes
                            delegate: Rectangle {
                                required property var modelData
                                required property int index
                                readonly property bool selected: page.store.theme_index === index

                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.minimumWidth: 0
                                implicitHeight: 32
                                radius: 8
                                color: selected
                                    ? page.theme.todayBg
                                    : (themeOptMouse.containsMouse ? page.theme.border : page.theme.panel)
                                border.color: selected ? page.theme.accent : page.theme.border
                                border.width: 1

                                Label {
                                    anchors.centerIn: parent
                                    text: modelData.name
                                    color: selected ? page.theme.todayFg : page.theme.text
                                    font.pixelSize: 13
                                    font.bold: selected
                                }

                                MouseArea {
                                    id: themeOptMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.store.set_theme_index(index)
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.minimumWidth: 0
                implicitHeight: formatCol.implicitHeight + 20
                radius: 12
                color: page.theme.calendarCell
                border.color: page.theme.border
                border.width: 1

                ColumnLayout {
                    id: formatCol
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    Label {
                        text: "Time format"
                        color: page.theme.muted
                        font.pixelSize: 12
                        font.bold: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: [
                                { index: 0, label: "24-hour" },
                                { index: 1, label: "12-hour (AM/PM)" }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool selected: page.store.hour_format === modelData.index

                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.minimumWidth: 0
                                implicitHeight: 32
                                radius: 8
                                color: selected
                                    ? page.theme.todayBg
                                    : (formatOptMouse.containsMouse ? page.theme.border : page.theme.panel)
                                border.color: selected ? page.theme.accent : page.theme.border
                                border.width: 1

                                Label {
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: selected ? page.theme.todayFg : page.theme.text
                                    font.pixelSize: 13
                                    font.bold: selected
                                }

                                MouseArea {
                                    id: formatOptMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.store.set_hour_format(modelData.index)
                                }
                            }
                        }
                    }
                }
            }
        }

        // Second row: Clock style selector card (12 styles in a 6x2 grid)
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: clockStyleCol.implicitHeight + 18
            radius: 12
            color: page.theme.calendarCell
            border.color: page.theme.border
            border.width: 1

            ColumnLayout {
                id: clockStyleCol
                anchors.fill: parent
                anchors.margins: 9
                spacing: 6

                Label {
                    text: "Analog clock style (" + window.clockStyles.length + " options)"
                    color: page.theme.muted
                    font.pixelSize: 12
                    font.bold: true
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 6
                    columnSpacing: 8
                    rowSpacing: 6

                    Repeater {
                        model: window.clockStyles
                        delegate: Rectangle {
                            required property var modelData
                            required property int index
                            readonly property bool selected: page.store.clock_style_index === index

                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0
                            implicitHeight: 30
                            radius: 8
                            color: selected
                                ? page.theme.todayBg
                                : (styleOptMouse.containsMouse ? page.theme.border : page.theme.panel)
                            border.color: selected ? page.theme.accent : page.theme.border
                            border.width: 1

                            Label {
                                anchors.centerIn: parent
                                text: modelData
                                color: selected ? page.theme.todayFg : page.theme.text
                                font.pixelSize: 12
                                font.bold: selected
                            }

                            MouseArea {
                                id: styleOptMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.store.set_clock_style_index(index)
                            }
                        }
                    }
                }
            }
        }

        // Middle row: padded 2x2 toggle option tiles
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 12
            rowSpacing: 8

            SettingToggle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.minimumWidth: 0
                labelText: "Show seconds"
                checked: page.store.show_seconds
                palette: page.theme
                onToggled: page.store.set_show_seconds(!page.store.show_seconds)
            }

            SettingToggle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.minimumWidth: 0
                labelText: "Show digital time"
                checked: page.store.show_digital_time
                palette: page.theme
                onToggled: page.store.set_show_digital_time(!page.store.show_digital_time)
            }

            SettingToggle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.minimumWidth: 0
                labelText: "Start week on Monday"
                checked: page.store.week_starts_monday
                palette: page.theme
                onToggled: page.store.set_week_starts_monday(!page.store.week_starts_monday)
            }

            SettingToggle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.minimumWidth: 0
                labelText: "Highlight today in calendar"
                checked: page.store.highlight_today
                palette: page.theme
                onToggled: page.store.set_highlight_today(!page.store.highlight_today)
            }
        }

        // Footer row: reset action + save status & config path
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                radius: 8
                color: resetMouse.containsMouse ? page.theme.border : page.theme.calendarCell
                border.color: page.theme.border
                border.width: 1
                implicitWidth: resetLabel.implicitWidth + 24
                implicitHeight: 32

                Label {
                    id: resetLabel
                    anchors.centerIn: parent
                    text: "Reset to defaults"
                    color: page.theme.text
                    font.pixelSize: 12
                }

                MouseArea {
                    id: resetMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.store.reset_defaults()
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideMiddle
                    text: page.store.save_status ? page.store.save_status : "Changes save automatically"
                    color: page.theme.muted
                    font.pixelSize: 11
                }

                Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideMiddle
                    text: page.store.config_path
                    color: page.theme.empty
                    font.pixelSize: 10
                }
            }
        }
    }
}
