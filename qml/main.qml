import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import com.example.clock 1.0

Window {
    id: window
    width: 1120
    height: 676
    minimumWidth: 860
    minimumHeight: 480
    visible: true
    color: theme.bg
    title: "Rust + CXX-Qt Clock & Calendar"

    property bool settingsExpanded: false
    property int themeIndex: settingsStore.theme_index
    property int displayYear: new Date().getFullYear()
    property bool calendarInitialScrollDone: false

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
    readonly property var clockStyles: [
        "Classic", "Minimal", "Roman", "Chrono", "Arc", "Retro",
        "Diver", "Skeleton", "Neon", "Sunburst", "Orbit", "Binary"
    ]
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
        Component.onCompleted: {
            tick();
            if (clock.year > 0) {
                window.displayYear = clock.year;
            }
        }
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

    function ordinalDay(day) {
        if (day <= 0) {
            return "";
        }
        var mod100 = day % 100;
        if (mod100 >= 11 && mod100 <= 13) {
            return day + "th";
        }
        switch (day % 10) {
            case 1: return day + "st";
            case 2: return day + "nd";
            case 3: return day + "rd";
            default: return day + "th";
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        // Collapsible top settings drawer (app title on left, controls right-aligned).
        Rectangle {
            id: settingsDrawer
            Layout.fillWidth: true
            Layout.preferredHeight: window.settingsExpanded ? 392 : 42
            radius: 14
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
                    Layout.preferredHeight: 42
                    radius: 14
                    color: headerMouse.containsMouse ? theme.calendarCell : "transparent"

                    MouseArea {
                        id: headerMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: window.settingsExpanded = !window.settingsExpanded
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 10
                        spacing: 10

                        Label {
                            text: "Rust Analog Clock + Calendar"
                            color: theme.text
                            font.pixelSize: 15
                            font.bold: true
                        }

                        Item { Layout.fillWidth: true }

                        Label {
                            visible: !window.settingsExpanded
                            text: "Theme, time format, display options"
                            color: theme.muted
                            font.pixelSize: 12
                        }

                        Label {
                            text: "Theme: " + window.theme.name
                            color: theme.muted
                            font.pixelSize: 12
                        }

                        Label {
                            text: window.settingsExpanded ? "▲" : "▼"
                            color: theme.accent
                            font.pixelSize: 12
                        }

                        Label {
                            text: "Settings"
                            color: theme.text
                            font.pixelSize: 14
                            font.bold: true
                        }

                        Rectangle {
                            radius: 7
                            color: headerMouse.containsMouse ? theme.border : theme.calendarCell
                            border.color: window.settingsExpanded ? theme.accent : theme.border
                            border.width: 1
                            implicitWidth: toggleDrawerLabel.implicitWidth + 18
                            implicitHeight: 26

                            Label {
                                id: toggleDrawerLabel
                                anchors.centerIn: parent
                                text: window.settingsExpanded ? "Close" : "Open"
                                color: window.settingsExpanded ? theme.accent : theme.text
                                font.pixelSize: 12
                                font.bold: true
                            }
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

        // Always visible: expands/shrinks as the top settings drawer opens/closes.
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 200
            spacing: 10

            // Left: Analog clock
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                radius: 16
                color: theme.panel
                border.color: theme.border
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 26
                        spacing: 8

                        Label {
                            text: "Analog Clock"
                            color: theme.text
                            font.pixelSize: 22
                            font.bold: true
                        }

                        Item { Layout.fillWidth: true }

                        // Quick inline style cycler
                        Rectangle {
                            radius: 8
                            color: theme.calendarCell
                            border.color: theme.border
                            border.width: 1
                            implicitHeight: 26
                            implicitWidth: styleRow.implicitWidth + 8

                            RowLayout {
                                id: styleRow
                                anchors.centerIn: parent
                                spacing: 4

                                Rectangle {
                                    Layout.preferredWidth: 20
                                    Layout.preferredHeight: 20
                                    radius: 5
                                    color: prevStyleMouse.containsMouse ? theme.border : "transparent"

                                    Label {
                                        anchors.centerIn: parent
                                        text: "‹"
                                        color: theme.text
                                        font.pixelSize: 15
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: prevStyleMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            var count = window.clockStyles.length;
                                            settingsStore.set_clock_style_index((settingsStore.clock_style_index + count - 1) % count);
                                        }
                                    }
                                }

                                Label {
                                    text: window.clockStyles[Math.max(0, Math.min(window.clockStyles.length - 1, settingsStore.clock_style_index))]
                                    color: theme.accent
                                    font.pixelSize: 12
                                    font.bold: true
                                    Layout.minimumWidth: 48
                                    horizontalAlignment: Text.AlignHCenter
                                }

                                Rectangle {
                                    Layout.preferredWidth: 20
                                    Layout.preferredHeight: 20
                                    radius: 5
                                    color: nextStyleMouse.containsMouse ? theme.border : "transparent"

                                    Label {
                                        anchors.centerIn: parent
                                        text: "›"
                                        color: theme.text
                                        font.pixelSize: 15
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: nextStyleMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            var count = window.clockStyles.length;
                                            settingsStore.set_clock_style_index((settingsStore.clock_style_index + 1) % count);
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Rich vector dial supporting 12 selectable styles.
                    AnalogClockFace {
                        id: clockFace
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 110
                        hour: clock.hour
                        minute: clock.minute
                        second: clock.second
                        day: clock.day
                        showSeconds: settingsStore.show_seconds
                        styleIndex: settingsStore.clock_style_index
                        palette: window.theme
                    }

                    Label {
                        visible: settingsStore.show_digital_time
                        text: clock.time_text
                        color: theme.text
                        font.pixelSize: 24
                        font.family: "Consolas"
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredHeight: 28
                    }
                }
            }

            // Middle: Vertically scrollable monthly calendar with year navigation
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                radius: 16
                color: theme.panel
                border.color: theme.border
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 26
                        spacing: 8

                        Label {
                            text: "Calendar"
                            color: theme.text
                            font.pixelSize: 22
                            font.bold: true
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            radius: 8
                            color: (window.displayYear === clock.year)
                                ? theme.calendarCell
                                : theme.todayBg
                            border.color: theme.border
                            border.width: 1
                            implicitWidth: todayBtnLabel.implicitWidth + 16
                            implicitHeight: 26

                            Label {
                                id: todayBtnLabel
                                anchors.centerIn: parent
                                text: "Today"
                                color: (window.displayYear === clock.year)
                                    ? theme.muted
                                    : theme.todayFg
                                font.pixelSize: 12
                                font.bold: window.displayYear !== clock.year
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    window.displayYear = clock.year;
                                    if (clock.month >= 1 && clock.month <= 12) {
                                        monthsList.positionViewAtIndex(clock.month - 1, ListView.Beginning);
                                    }
                                }
                            }
                        }
                    }

                    // Top year navigation panel
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        radius: 10
                        color: theme.calendarCell
                        border.color: theme.border
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 6
                            anchors.rightMargin: 6
                            spacing: 6

                            Rectangle {
                                Layout.preferredWidth: 32
                                Layout.preferredHeight: 28
                                radius: 7
                                color: prevYearMouse.containsMouse ? theme.border : "transparent"

                                Label {
                                    anchors.centerIn: parent
                                    text: "‹"
                                    color: theme.text
                                    font.pixelSize: 20
                                    font.bold: true
                                }

                                MouseArea {
                                    id: prevYearMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (window.displayYear > 1970) {
                                            window.displayYear -= 1;
                                            monthsList.positionViewAtIndex(0, ListView.Beginning);
                                        }
                                    }
                                }
                            }

                            Label {
                                Layout.fillWidth: true
                                text: window.displayYear
                                color: theme.text
                                font.pixelSize: 18
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            Rectangle {
                                Layout.preferredWidth: 32
                                Layout.preferredHeight: 28
                                radius: 7
                                color: nextYearMouse.containsMouse ? theme.border : "transparent"

                                Label {
                                    anchors.centerIn: parent
                                    text: "›"
                                    color: theme.text
                                    font.pixelSize: 20
                                    font.bold: true
                                }

                                MouseArea {
                                    id: nextYearMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (window.displayYear < 9999) {
                                            window.displayYear += 1;
                                            monthsList.positionViewAtIndex(0, ListView.Beginning);
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Label {
                        text: "Today: " + clock.date_text
                        color: theme.muted
                        font.pixelSize: 12
                        Layout.preferredHeight: 16
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: theme.border
                    }

                    // Sticky equal-width weekday headers aligned with monthsList columns
                    GridLayout {
                        Layout.fillWidth: true
                        Layout.rightMargin: 10
                        Layout.preferredHeight: 20
                        columns: 7
                        columnSpacing: 4
                        rowSpacing: 0

                        Repeater {
                            model: window.weekdays
                            Label {
                                text: modelData
                                color: theme.accent
                                font.pixelSize: 12
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: 20
                                Layout.fillHeight: false
                            }
                        }
                    }

                    // Vertically scrollable Jan–Dec list for window.displayYear
                    ListView {
                        id: monthsList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 110
                        clip: true
                        spacing: 14
                        boundsBehavior: Flickable.StopAtBounds
                        model: 12

                        onHeightChanged: {
                            if (!window.calendarInitialScrollDone && height > 0 && clock.month >= 1 && clock.month <= 12) {
                                window.calendarInitialScrollDone = true;
                                positionViewAtIndex(clock.month - 1, ListView.Beginning);
                            }
                        }

                        ScrollBar.vertical: ScrollBar {
                            id: monthsScrollBar
                            policy: ScrollBar.AsNeeded
                            width: 6
                            contentItem: Rectangle {
                                implicitWidth: 6
                                radius: 3
                                color: monthsScrollBar.pressed
                                    ? theme.accent
                                    : (monthsScrollBar.hovered ? theme.muted : theme.border)
                            }
                            background: Rectangle {
                                color: "transparent"
                            }
                        }

                        delegate: ColumnLayout {
                            id: monthSection
                            width: monthsList.width - 10
                            spacing: 6

                            property int monthNumber: index + 1
                            property int offset: window.firstDayOfMonth(window.displayYear, monthNumber)
                            property int totalDays: window.daysInMonth(window.displayYear, monthNumber)
                            property int weekRows: Math.ceil((offset + totalDays) / 7)
                            property bool isCurrentMonthYear: window.displayYear === clock.year
                                && monthNumber === clock.month

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Label {
                                    text: window.monthName(monthSection.monthNumber)
                                    color: monthSection.isCurrentMonthYear ? theme.accent : theme.text
                                    font.pixelSize: 15
                                    font.bold: true
                                }

                                Label {
                                    visible: monthSection.isCurrentMonthYear
                                    text: "Current"
                                    color: theme.accent
                                    font.pixelSize: 10
                                    font.bold: true
                                }

                                Item { Layout.fillWidth: true }
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 7
                                rowSpacing: 4
                                columnSpacing: 4

                                Repeater {
                                    model: monthSection.weekRows * 7
                                    Rectangle {
                                        property int dayNumber: index - monthSection.offset + 1
                                        property bool isCurrentDay: dayNumber >= 1
                                            && dayNumber <= monthSection.totalDays
                                        property bool isToday: settingsStore.highlight_today
                                            && monthSection.isCurrentMonthYear
                                            && isCurrentDay
                                            && dayNumber === clock.day
                                        property bool isTargetDay: settingsStore.target_day > 0
                                            && isCurrentDay
                                            && (dayNumber === settingsStore.target_day
                                                || (settingsStore.target_day > monthSection.totalDays
                                                    && dayNumber === monthSection.totalDays))

                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 1
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 30
                                        radius: 8
                                        color: isToday ? theme.todayBg
                                            : (dayMouse.containsMouse && isCurrentDay
                                                ? theme.border
                                                : (isCurrentDay ? theme.calendarCell : "transparent"))
                                        border.color: isTargetDay ? theme.accent
                                            : (isToday ? theme.accent : "transparent")
                                        border.width: isTargetDay ? 2 : (isToday ? 1 : 0)

                                        Label {
                                            anchors.centerIn: parent
                                            text: isCurrentDay ? dayNumber : ""
                                            color: isToday ? theme.todayFg
                                                : (isCurrentDay ? theme.text : theme.empty)
                                            font.pixelSize: 13
                                            font.bold: isToday || isTargetDay
                                        }

                                        Rectangle {
                                            visible: isTargetDay
                                            width: 5
                                            height: 5
                                            radius: 3
                                            color: isToday ? theme.todayFg : theme.accent
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            anchors.bottom: parent.bottom
                                            anchors.bottomMargin: 3
                                        }

                                        MouseArea {
                                            id: dayMouse
                                            anchors.fill: parent
                                            enabled: isCurrentDay
                                            hoverEnabled: isCurrentDay
                                            cursorShape: isCurrentDay ? Qt.PointingHandCursor : Qt.ArrowCursor
                                            onClicked: {
                                                var nextDay = settingsStore.target_day === dayNumber
                                                    ? 0
                                                    : dayNumber;
                                                settingsStore.set_target_day(nextDay);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Right: Monthly date counter (single recurring day of month)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                radius: 16
                color: theme.panel
                border.color: theme.border
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8

                    Label {
                        text: "Monthly Counter"
                        color: theme.text
                        font.pixelSize: 22
                        font.bold: true
                        Layout.preferredHeight: 26
                    }

                    Label {
                        text: settingsStore.target_day > 0
                            ? "Repeats every " + window.ordinalDay(settingsStore.target_day)
                            : "Pick a recurring day of month"
                        color: theme.muted
                        font.pixelSize: 14
                        Layout.preferredHeight: 18
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: theme.border
                    }

                    Item {
                        id: counterBody
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 110
                        clip: true

                        readonly property bool compact: height < 210
                        readonly property real badgeSize: Math.max(62, Math.min(132, height - (compact ? 68 : 96)))

                        // Selected state
                        ColumnLayout {
                            visible: settingsStore.target_day > 0
                            anchors.centerIn: parent
                            width: Math.min(parent.width, 280)
                            spacing: counterBody.compact ? 6 : 12

                            Rectangle {
                                Layout.alignment: Qt.AlignHCenter
                                Layout.preferredWidth: counterBody.badgeSize
                                Layout.preferredHeight: counterBody.badgeSize
                                radius: counterBody.badgeSize / 2
                                color: theme.face
                                border.color: clock.days_remaining === 0 ? theme.secondHand : theme.accent
                                border.width: 3

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 1

                                    Label {
                                        text: clock.days_remaining === 0
                                            ? "Today"
                                            : (clock.days_remaining > 0 ? clock.days_remaining : "-")
                                        color: clock.days_remaining === 0 ? theme.secondHand : theme.text
                                        font.pixelSize: clock.days_remaining === 0
                                            ? Math.round(counterBody.badgeSize * 0.22)
                                            : Math.round(counterBody.badgeSize * 0.34)
                                        font.bold: true
                                        Layout.alignment: Qt.AlignHCenter
                                    }

                                    Label {
                                        text: clock.days_remaining === 0
                                            ? "reached"
                                            : (clock.days_remaining === 1 ? "day left" : "days left")
                                        color: theme.muted
                                        font.pixelSize: Math.max(10, Math.round(counterBody.badgeSize * 0.1))
                                        Layout.alignment: Qt.AlignHCenter
                                    }
                                }
                            }

                            Label {
                                text: "Next: " + clock.target_date_text
                                color: theme.text
                                font.pixelSize: counterBody.compact ? 13 : 15
                                font.bold: true
                                Layout.alignment: Qt.AlignHCenter
                            }

                            Label {
                                visible: clock.target_clamped && !counterBody.compact
                                text: "Clamped for shorter month"
                                color: theme.muted
                                font.pixelSize: 11
                                Layout.alignment: Qt.AlignHCenter
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: counterBody.compact ? 2 : 4

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: counterBody.compact ? 6 : 8
                                    radius: 4
                                    color: theme.calendarCell
                                    border.color: theme.border
                                    border.width: 1

                                    Rectangle {
                                        height: parent.height
                                        width: parent.width * Math.max(0, Math.min(1, clock.target_cycle_progress))
                                        radius: 4
                                        color: clock.days_remaining === 0 ? theme.secondHand : theme.accent

                                        Behavior on width {
                                            NumberAnimation { duration: 160; easing.type: Easing.InOutQuad }
                                        }
                                    }
                                }

                                Label {
                                    property int elapsedDays: Math.max(0, clock.target_cycle_days - Math.max(0, clock.days_remaining))
                                    text: clock.target_cycle_days > 0
                                        ? "Day " + elapsedDays + " of " + clock.target_cycle_days + "-day cycle"
                                        : ""
                                    color: theme.muted
                                    font.pixelSize: 11
                                    Layout.alignment: Qt.AlignHCenter
                                }
                            }
                        }

                        // Empty state
                        ColumnLayout {
                            visible: settingsStore.target_day <= 0
                            anchors.centerIn: parent
                            width: Math.min(parent.width, 240)
                            spacing: 8

                            Label {
                                text: "No date picked"
                                color: theme.text
                                font.pixelSize: 18
                                font.bold: true
                                Layout.alignment: Qt.AlignHCenter
                            }

                            Label {
                                text: "Click any day in the calendar or use the controls below to track days remaining each month."
                                color: theme.muted
                                font.pixelSize: 13
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // Day-of-month stepper & clear control
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 32
                            radius: 8
                            color: theme.calendarCell
                            border.color: theme.border
                            border.width: 1

                            Label {
                                anchors.centerIn: parent
                                text: "−"
                                color: theme.text
                                font.pixelSize: 16
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var cur = settingsStore.target_day;
                                    var next = cur <= 0 ? clock.day : (cur === 1 ? 31 : cur - 1);
                                    settingsStore.set_target_day(next);
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 32
                            radius: 8
                            color: settingsStore.target_day > 0 ? theme.todayBg : theme.calendarCell
                            border.color: settingsStore.target_day > 0 ? theme.accent : theme.border
                            border.width: 1

                            Label {
                                anchors.centerIn: parent
                                text: settingsStore.target_day > 0
                                    ? "Day " + window.ordinalDay(settingsStore.target_day)
                                    : "Pick today (" + window.ordinalDay(clock.day) + ")"
                                color: settingsStore.target_day > 0 ? theme.todayFg : theme.text
                                font.pixelSize: 13
                                font.bold: settingsStore.target_day > 0
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (settingsStore.target_day <= 0) {
                                        settingsStore.set_target_day(clock.day);
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 32
                            radius: 8
                            color: theme.calendarCell
                            border.color: theme.border
                            border.width: 1

                            Label {
                                anchors.centerIn: parent
                                text: "+"
                                color: theme.text
                                font.pixelSize: 16
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var cur = settingsStore.target_day;
                                    var next = cur <= 0 ? clock.day : (cur === 31 ? 1 : cur + 1);
                                    settingsStore.set_target_day(next);
                                }
                            }
                        }

                        Rectangle {
                            visible: settingsStore.target_day > 0
                            Layout.preferredWidth: clearLabel.implicitWidth + 18
                            Layout.preferredHeight: 32
                            radius: 8
                            color: theme.calendarCell
                            border.color: theme.border
                            border.width: 1

                            Label {
                                id: clearLabel
                                anchors.centerIn: parent
                                text: "Clear"
                                color: theme.muted
                                font.pixelSize: 12
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: settingsStore.set_target_day(0)
                            }
                        }
                    }
                }
            }
        }
    }
}
