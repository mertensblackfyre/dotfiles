// modules/dashboard/DashHome.qml
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import "../../config" as Config
import "../../widgets" as Widgets
import "../../services" as Services

Item {
    id: root

    property real localScale: 1.0
    signal closeRequested()

    readonly property int colW: Math.round(210 * localScale)
    readonly property int gap: Math.round(8 * localScale)
    readonly property int profileH: Math.round(160 * localScale)
    readonly property int clockH: Math.round(220 * localScale)

    property string _user: Quickshell.env("USER") || "user"
    property string _wm: Quickshell.env("XDG_CURRENT_DESKTOP") || "Hyprland"
    property string _uptime: "..."
    property date now: new Date()

    // Calendar state
    property int _calYear: 0
    property int _calMonth: 0
    property int _calToday: 0
    property var _calDays: []
    property string _calLabel: ""
    readonly property var _monthNames: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]

    // Quick settings state
    property int brightnessPct: 80
    property int volumePct: 50
    property bool volumeMuted: false
    property bool nightLightOn: false

    // MPRIS player
    readonly property var player: {
        var list = Mpris.players.values;
        if (!list || list.length === 0)
            return null;
        for (var i = 0; i < list.length; i++) {
            if (list[i] && list[i].playbackState === MprisPlaybackState.Playing)
                return list[i];
        }
        return list[0];
    }

    function _rebuildCalendar() {
        _calLabel = _monthNames[_calMonth].substring(0, 3).toUpperCase() + "  " + _calYear;
        var firstDow = new Date(_calYear, _calMonth, 1).getDay();
        var daysInMon = new Date(_calYear, _calMonth + 1, 0).getDate();
        var daysInPrev = new Date(_calYear, _calMonth, 0).getDate();
        var days = [];
        for (var p = firstDow - 1; p >= 0; p--)
            days.push({ n: daysInPrev - p, cur: false });
        for (var d = 1; d <= daysInMon; d++)
            days.push({ n: d, cur: true });
        var tail = 42 - days.length;
        for (var t = 1; t <= tail; t++)
            days.push({ n: t, cur: false });
        _calDays = days;
    }

    function _prevMonth() {
        if (_calMonth === 0) { _calMonth = 11; _calYear--; }
        else _calMonth--;
        _rebuildCalendar();
    }

    function _nextMonth() {
        if (_calMonth === 11) { _calMonth = 0; _calYear++; }
        else _calMonth++;
        _rebuildCalendar();
    }

    Component.onCompleted: {
        var d = new Date();
        _calYear = d.getFullYear();
        _calMonth = d.getMonth();
        _calToday = d.getDate();
        _rebuildCalendar();
    }

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    Process {
        id: uptimeProc
        command: ["bash", "-c", "uptime -p | sed 's/up //' | sed 's/ hours\\?/h/' | sed 's/ minutes\\?/m/' | sed 's/ days\\?/d/' | sed 's/, / /g'"]
        stdout: SplitParser {
            onRead: function(line) {
                if (line.trim() !== "")
                    root._uptime = line.trim();
            }
        }
    }

    Process {
        id: brightGetProc
        command: ["brightnessctl", "-m"]
        stdout: SplitParser {
            onRead: function(line) {
                var parts = line.split(",");
                if (parts.length >= 4) {
                    var pct = parseInt(parts[3].replace("%", ""));
                    if (!isNaN(pct))
                        root.brightnessPct = pct;
                }
            }
        }
    }

    Process {
        id: volGetProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: SplitParser {
            onRead: function(line) {
                var m = line.match(/Volume:\s*([0-9.]+)/);
                if (m && m[1])
                    root.volumePct = Math.round(parseFloat(m[1]) * 100);
                root.volumeMuted = line.indexOf("[MUTED]") !== -1;
            }
        }
    }

    Process {
        id: nlCheckProc
        command: ["bash", "-c", "pgrep -x hyprsunset >/dev/null && echo on || echo off"]
        stdout: SplitParser {
            onRead: function(line) {
                root.nightLightOn = line.trim() === "on";
            }
        }
    }

    Process { id: brightSetProc }
    Process { id: volSetProc }
    Process { id: nlToggleProc }

    Timer {
        interval: 4000
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            uptimeProc.running = true;
            brightGetProc.running = true;
            volGetProc.running = true;
            nlCheckProc.running = true;
        }
    }

    // ── Left Column: ProfileCard + CalendarCard ──────────────────────────────
    Item {
        id: leftCol
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; topMargin: root.gap }
        width: root.colW

        // ProfileCard
        StatCard {
            id: profileCard
            localScale: root.localScale
            padding: 0
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: root.profileH

            Row {
                anchors {
                    left: parent.left; leftMargin: Math.round(16 * root.localScale)
                    right: parent.right; rightMargin: Math.round(16 * root.localScale)
                    verticalCenter: parent.verticalCenter
                }
                spacing: Math.round(16 * root.localScale)

                Item {
                    width: Math.round(68 * root.localScale)
                    height: width
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.22) }
                            GradientStop { position: 1.0; color: Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.08) }
                        }
                        border.color: Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.25)
                        border.width: 1
                    }

                    Widgets.MaterialIcon {
                        anchors.centerIn: parent
                        text: "person"
                        font.pixelSize: Math.round(30 * root.localScale)
                        color: Config.Theme.primary
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Math.round(8 * root.localScale)

                    Widgets.StyledText {
                        text: root._user
                        font.pixelSize: Math.round(16 * root.localScale)
                        font.weight: Font.DemiBold
                        color: Config.Theme.primary
                    }

                    Row {
                        spacing: Math.round(6 * root.localScale)
                        Widgets.MaterialIcon {
                            text: "window"
                            font.pixelSize: Math.round(13 * root.localScale)
                            color: Config.Theme.primary
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Widgets.StyledText {
                            text: root._wm
                            font.pixelSize: Math.round(11 * root.localScale)
                            color: Config.Theme.surfaceVariantOn
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Row {
                        spacing: Math.round(6 * root.localScale)
                        Widgets.MaterialIcon {
                            text: "schedule"
                            font.pixelSize: Math.round(13 * root.localScale)
                            color: Config.Theme.primary
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Widgets.StyledText {
                            text: root._uptime
                            font.pixelSize: Math.round(11 * root.localScale)
                            font.family: Config.Appearance.font.family.mono
                            color: Config.Theme.surfaceVariantOn
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }

        // CalendarCard
        StatCard {
            localScale: root.localScale
            padding: 0
            anchors {
                left: parent.left; right: parent.right
                top: profileCard.bottom; topMargin: root.gap
                bottom: parent.bottom
            }

            Item {
                anchors { fill: parent; margins: Math.round(12 * root.localScale) }

                Item {
                    id: calHdr
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    height: Math.round(22 * root.localScale)

                    Widgets.StyledText {
                        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                        text: "‹"
                        font.pixelSize: Math.round(16 * root.localScale)
                        color: prevH.hovered ? Config.Theme.surfaceOn : Config.Theme.surfaceVariantOn
                        HoverHandler { id: prevH; cursorShape: Qt.PointingHandCursor }
                        MouseArea { anchors.fill: parent; onClicked: root._prevMonth() }
                    }

                    Widgets.StyledText {
                        anchors.centerIn: parent
                        text: root._calLabel
                        font.pixelSize: Math.round(10 * root.localScale)
                        font.bold: true
                        color: Config.Theme.surfaceOn
                    }

                    Widgets.StyledText {
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        text: "›"
                        font.pixelSize: Math.round(16 * root.localScale)
                        color: nextH.hovered ? Config.Theme.surfaceOn : Config.Theme.surfaceVariantOn
                        HoverHandler { id: nextH; cursorShape: Qt.PointingHandCursor }
                        MouseArea { anchors.fill: parent; onClicked: root._nextMonth() }
                    }
                }

                Row {
                    id: dowRow
                    anchors { left: parent.left; right: parent.right; top: calHdr.bottom; topMargin: Math.round(6 * root.localScale) }
                    Repeater {
                        model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                        Widgets.StyledText {
                            required property string modelData
                            width: dowRow.width / 7
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            font.pixelSize: Math.round(9 * root.localScale)
                            font.bold: true
                            color: Config.Theme.surfaceVariantOn
                        }
                    }
                }

                Grid {
                    anchors {
                        left: parent.left; right: parent.right
                        top: dowRow.bottom; topMargin: Math.round(4 * root.localScale)
                        bottom: parent.bottom
                    }
                    columns: 7
                    rows: 6

                    readonly property real cellW: width / 7
                    readonly property real cellH: height / 6

                    Repeater {
                        model: root._calDays
                        Item {
                            required property var modelData
                            readonly property bool isToday: modelData.cur && modelData.n === root._calToday && root._calMonth === root.now.getMonth() && root._calYear === root.now.getFullYear()
                            width: parent.cellW
                            height: parent.cellH

                            Rectangle {
                                anchors.centerIn: parent
                                width: Math.min(parent.width, parent.height) - 2
                                height: width
                                radius: width / 2
                                color: parent.isToday ? Config.Theme.primary : "transparent"

                                Widgets.StyledText {
                                    anchors.centerIn: parent
                                    text: modelData.n.toString()
                                    font.pixelSize: Math.round(10 * root.localScale)
                                    font.bold: parent.parent.isToday
                                    color: parent.parent.isToday
                                        ? Config.Theme.primaryOn
                                        : (modelData.cur ? Config.Theme.surfaceOn : Qt.rgba(Config.Theme.surfaceVariantOn.r, Config.Theme.surfaceVariantOn.g, Config.Theme.surfaceVariantOn.b, 0.35))
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ── Right Column: QuickSettings (full height) ────────────────────────────
    StatCard {
        id: rightCard
        localScale: root.localScale
        padding: 0
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom; topMargin: root.gap }
        width: root.colW

        Column {
            anchors { fill: parent; margins: Math.round(12 * root.localScale) }
            spacing: Math.round(8 * root.localScale)

            // Brightness & Volume Sliders
            QuickBarSlider {
                width: parent.width
                iconName: "brightness_6"
                value: root.brightnessPct
                accent: Config.Theme.tertiary
                onMoved: function(v) {
                    root.brightnessPct = v;
                    brightSetProc.command = ["brightnessctl", "set", v + "%"];
                    brightSetProc.running = true;
                }
            }

            QuickBarSlider {
                width: parent.width
                iconName: root.volumeMuted ? "volume_off" : "volume_up"
                value: root.volumePct
                accent: Config.Theme.primary
                onMoved: function(v) {
                    root.volumePct = v;
                    volSetProc.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", (v / 100.0).toFixed(2)];
                    volSetProc.running = true;
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.08)
            }

            Widgets.StyledText {
                id: qsLbl
                width: parent.width
                text: "QUICK SETTINGS"
                font.pixelSize: Math.round(9 * root.localScale)
                font.weight: Font.Bold
                color: Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.7)
            }

            // Tile Grid
            Flickable {
                id: flick
                width: parent.width
                height: parent.height - y
                contentWidth: width
                contentHeight: tileGrid.implicitHeight + 4
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Grid {
                    id: tileGrid
                    width: flick.width
                    columns: 2
                    spacing: Math.round(6 * root.localScale)

                    readonly property real btnW: (width - spacing) / 2
                    readonly property real btnH: btnW * 0.85

                    QuickToggleTile {
                        width: tileGrid.btnW; height: tileGrid.btnH
                        on: Services.Network.wifiEnabled
                        iconName: Services.Network.wifiEnabled ? "wifi" : "wifi_off"
                        label: "Wi-Fi"
                        onToggled: Services.Network.setWifiEnabled(!Services.Network.wifiEnabled)
                    }

                    QuickToggleTile {
                        width: tileGrid.btnW; height: tileGrid.btnH
                        on: Services.Bluetooth.btPowered
                        iconName: Services.Bluetooth.btPowered ? "bluetooth" : "bluetooth_disabled"
                        label: "Bluetooth"
                        onToggled: Services.Bluetooth.setPower(!Services.Bluetooth.btPowered)
                    }

                    QuickToggleTile {
                        width: tileGrid.btnW; height: tileGrid.btnH
                        on: root.nightLightOn
                        iconName: "nightlight"
                        label: "Night Light"
                        onToggled: {
                            if (root.nightLightOn) {
                                nlToggleProc.command = ["pkill", "-x", "hyprsunset"];
                                root.nightLightOn = false;
                            } else {
                                nlToggleProc.command = ["bash", "-c", "hyprsunset -t 4500 &"];
                                root.nightLightOn = true;
                            }
                            nlToggleProc.running = true;
                        }
                    }

                    QuickToggleTile {
                        width: tileGrid.btnW; height: tileGrid.btnH
                        on: false
                        iconName: "battery_charging_full"
                        label: "Battery"
                        onToggled: {
                            root.closeRequested();
                            Services.ShellState._show("battery", 340, 180);
                        }
                    }

                    QuickToggleTile {
                        width: tileGrid.btnW; height: tileGrid.btnH
                        on: false
                        iconName: "lock"
                        label: "Lock"
                        onToggled: {
                            root.closeRequested();
                            Quickshell.execDetached(["hyprlock"]);
                        }
                    }

                    QuickToggleTile {
                        width: tileGrid.btnW; height: tileGrid.btnH
                        on: false
                        iconName: "power_settings_new"
                        label: "Power"
                        onToggled: {
                            root.closeRequested();
                            Services.ShellState._show("session", 96, 270);
                        }
                    }
                }
            }
        }
    }

    // ── Center Column: ClockCard + PlayerCard ────────────────────────────────
    Item {
        id: centerCol
        anchors {
            left: leftCol.right; leftMargin: root.gap
            right: rightCard.left; rightMargin: root.gap
            top: parent.top; bottom: parent.bottom
            topMargin: root.gap
        }

        // ClockCard — Brain_Shell diagonal stacked HH / MM
        StatCard {
            id: clockCard
            localScale: root.localScale
            padding: 0
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: root.clockH

            Column {
                anchors.centerIn: parent
                spacing: Math.round(6 * root.localScale)

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Math.round(10 * root.localScale)

                    Item {
                        anchors.verticalCenter: parent.verticalCenter
                        readonly property int charOffset: Math.round(40 * root.localScale)
                        width: hhText.implicitWidth + charOffset
                        height: hhText.implicitHeight + mmText.implicitHeight - Math.round(8 * root.localScale)

                        Widgets.StyledText {
                            id: hhText
                            anchors.left: parent.left
                            anchors.top: parent.top
                            text: Qt.formatTime(root.now, "HH")
                            font.pixelSize: Math.round(70 * root.localScale)
                            font.weight: Font.Bold
                            font.family: Config.Appearance.font.family.mono
                            font.letterSpacing: Math.round(-4 * root.localScale)
                            color: Config.Theme.surfaceOn
                        }

                        Widgets.StyledText {
                            id: mmText
                            anchors.left: parent.left
                            anchors.leftMargin: parent.charOffset
                            anchors.top: hhText.bottom
                            anchors.topMargin: Math.round(-12 * root.localScale)
                            text: Qt.formatTime(root.now, "mm")
                            font.pixelSize: Math.round(70 * root.localScale)
                            font.weight: Font.Bold
                            font.family: Config.Appearance.font.family.mono
                            font.letterSpacing: Math.round(-4 * root.localScale)
                            color: Config.Theme.primary
                        }
                    }

                    Widgets.StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Qt.formatTime(root.now, "ss")
                        font.pixelSize: Math.round(22 * root.localScale)
                        font.weight: Font.Medium
                        font.family: Config.Appearance.font.family.mono
                        color: Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.45)
                    }
                }

                Widgets.StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDate(root.now, "dddd, MMMM d")
                    font.pixelSize: Math.round(12 * root.localScale)
                    color: Config.Theme.surfaceVariantOn
                }
            }
        }

        // PlayerCard — blurred album art + controls
        StatCard {
            localScale: root.localScale
            padding: 0
            anchors {
                left: parent.left; right: parent.right
                top: clockCard.bottom; topMargin: root.gap
                bottom: parent.bottom
            }

            Item {
                id: artBg
                anchors.fill: parent
                visible: false
                layer.enabled: true

                Image {
                    anchors.fill: parent
                    source: root.player && root.player.trackArtUrl ? root.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                }
            }

            Rectangle {
                id: artMask
                anchors.fill: parent
                radius: Math.round(Config.Appearance.rounding.normal * root.localScale)
                visible: false
                layer.enabled: true
            }

            MultiEffect {
                anchors.fill: parent
                source: artBg
                visible: root.player && root.player.trackArtUrl !== ""
                blurEnabled: true
                blur: 0.45
                blurMax: 24
                maskEnabled: true
                maskSource: artMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Rectangle {
                anchors.fill: parent
                radius: Math.round(Config.Appearance.rounding.normal * root.localScale)
                visible: root.player && root.player.trackArtUrl !== ""
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.35) }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.85) }
                }
            }

            Item {
                anchors { fill: parent; margins: Math.round(16 * root.localScale) }

                Column {
                    anchors { left: parent.left; right: ctrlRow.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    spacing: 4

                    Widgets.StyledText {
                        width: parent.width
                        text: root.player && root.player.trackTitle ? root.player.trackTitle : "Nothing Playing"
                        font.pixelSize: Math.round(15 * root.localScale)
                        font.bold: true
                        color: (root.player && root.player.trackArtUrl !== "") ? "#ffffff" : Config.Theme.surfaceOn
                        elide: Text.ElideRight
                    }

                    Widgets.StyledText {
                        width: parent.width
                        text: root.player && root.player.trackArtist ? root.player.trackArtist : "MPRIS idle"
                        font.pixelSize: Math.round(12 * root.localScale)
                        color: (root.player && root.player.trackArtUrl !== "") ? Qt.rgba(1, 1, 1, 0.72) : Config.Theme.surfaceVariantOn
                        elide: Text.ElideRight
                    }
                }

                Row {
                    id: ctrlRow
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 6

                    Widgets.IconButton {
                        iconText: "skip_previous"
                        pixelSize: 18
                        customRadius: Config.Appearance.rounding.full
                        rectColor: Config.Theme.surfaceContainerHigh
                        rectFallbackColor: Config.Theme.surfaceContainerHigh
                        iconColor: Config.Theme.surfaceOn
                        iconFallbackColor: Config.Theme.surfaceOn
                        onClicked: {
                            if (root.player && root.player.canGoPrevious)
                                root.player.previous();
                        }
                    }

                    Widgets.IconButton {
                        iconText: (root.player && root.player.playbackState === MprisPlaybackState.Playing) ? "pause" : "play_arrow"
                        pixelSize: 20
                        customRadius: Config.Appearance.rounding.full
                        rectColor: Config.Theme.primary
                        rectFallbackColor: Config.Theme.primary
                        iconColor: Config.Theme.primaryOn
                        iconFallbackColor: Config.Theme.primaryOn
                        onClicked: {
                            if (root.player && root.player.canTogglePlaying)
                                root.player.togglePlaying();
                        }
                    }

                    Widgets.IconButton {
                        iconText: "skip_next"
                        pixelSize: 18
                        customRadius: Config.Appearance.rounding.full
                        rectColor: Config.Theme.surfaceContainerHigh
                        rectFallbackColor: Config.Theme.surfaceContainerHigh
                        iconColor: Config.Theme.surfaceOn
                        iconFallbackColor: Config.Theme.surfaceOn
                        onClicked: {
                            if (root.player && root.player.canGoNext)
                                root.player.next();
                        }
                    }
                }
            }
        }
    }

    component QuickBarSlider: Row {
        id: qbs
        property string iconName: ""
        property int value: 50
        property color accent: Config.Theme.primary
        signal moved(int v)

        height: 22
        spacing: 8

        Widgets.MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: qbs.iconName
            font.pixelSize: 15
            color: qbs.accent
        }

        Rectangle {
            id: qbsTrack
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 15 - 8 - 32 - 8
            height: 8
            radius: 4
            color: Config.Theme.surfaceContainerHigh
            clip: true

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: Math.max(0, Math.min(parent.width, parent.width * (qbs.value / 100.0)))
                radius: 4
                color: qbs.accent
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                function upd(mx) {
                    qbs.moved(Math.round(Math.max(0, Math.min(1, mx / qbsTrack.width)) * 100));
                }
                onPressed: function(m) { upd(m.x); }
                onPositionChanged: function(m) { if (pressed) upd(m.x); }
            }
        }

        Widgets.StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            horizontalAlignment: Text.AlignRight
            text: qbs.value + "%"
            font.pixelSize: 10
            color: Config.Theme.surfaceVariantOn
        }
    }

    component QuickToggleTile: Rectangle {
        id: tile
        property bool on: false
        property string iconName: ""
        property string label: ""
        signal toggled()

        radius: 10
        color: on
            ? Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.16)
            : (th.hovered ? Config.Theme.surfaceContainerHigh : Config.Theme.surfaceContainerLow)
        border.color: on
            ? Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.35)
            : Qt.rgba(Config.Theme.outlineVariant.r, Config.Theme.outlineVariant.g, Config.Theme.outlineVariant.b, 0.4)
        border.width: 1

        Behavior on color { Widgets.ColorAnim {} }
        Behavior on border.color { Widgets.ColorAnim {} }

        Rectangle {
            anchors { top: parent.top; right: parent.right; margins: 8 }
            width: 6
            height: 6
            radius: 3
            color: tile.on ? Config.Theme.primary : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.18)
        }

        Column {
            anchors { left: parent.left; bottom: parent.bottom; margins: 9 }
            spacing: 2

            Widgets.MaterialIcon {
                text: tile.iconName
                font.pixelSize: 17
                color: tile.on ? Config.Theme.primary : Config.Theme.surfaceVariantOn
            }

            Widgets.StyledText {
                text: tile.label
                font.pixelSize: 10
                font.weight: Font.Medium
                color: tile.on ? Config.Theme.surfaceOn : Config.Theme.surfaceVariantOn
            }
        }

        HoverHandler { id: th; cursorShape: Qt.PointingHandCursor }
        MouseArea { anchors.fill: parent; onClicked: tile.toggled() }
    }
}
