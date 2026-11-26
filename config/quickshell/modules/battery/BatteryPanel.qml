// modules/battery/BatteryPanel.qml
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.UPower
import "../../config" as Config
import "../../widgets" as Widgets

Item {
    id: root
    anchors.fill: parent
    anchors.margins: 16

    readonly property var dev: UPower.displayDevice
    readonly property bool hasBattery: dev ? dev.isLaptopBattery : false
    readonly property real rawPercent: dev ? dev.percentage : 0
    readonly property int percent: Math.round(rawPercent * 100)
    readonly property bool onBattery: UPower.onBattery
    readonly property real timeToEmpty: dev ? dev.timeToEmpty : 0
    readonly property real timeToFull: dev ? dev.timeToFull : 0

    property string currentProfile: "balanced"

    function formatSeconds(s) {
        if (!s || s <= 0) return "";
        var day = Math.floor(s / 86400);
        var hr = Math.floor(s / 3600) % 24;
        var min = Math.floor(s / 60) % 60;

        var comps = [];
        if (day > 0) comps.push(day + (day === 1 ? " day" : " days"));
        if (hr > 0) comps.push(hr + (hr === 1 ? " hour" : " hours"));
        if (min > 0) comps.push(min + (min === 1 ? " min" : " mins"));
        return comps.join(", ");
    }

    function setProfile(name) {
        currentProfile = name;
        setProfileProc.command = ["powerprofilesctl", "set", name];
        setProfileProc.running = true;
    }

    Process {
        id: getProfileProc
        command: ["powerprofilesctl", "get"]
        running: false
        stdout: SplitParser {
            onRead: function(line) {
                var p = line.trim();
                if (p === "power-saver" || p === "balanced" || p === "performance") {
                    root.currentProfile = p;
                }
            }
        }
    }

    Process {
        id: setProfileProc
        running: false
    }

    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            getProfileProc.running = true;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // Status Header Text (Remaining % or No battery detected)
        Widgets.StyledText {
            Layout.fillWidth: true
            text: root.hasBattery
                ? ("Remaining: " + root.percent + "%")
                : "No battery detected"
            font.pixelSize: Config.Appearance.font.size.large
            font.bold: true
            color: Config.Theme.backgroundOn
        }

        // Subtitle: Time estimation or Power profile status
        Widgets.StyledText {
            Layout.fillWidth: true
            font.pixelSize: Config.Appearance.font.size.normal
            color: Config.Theme.surfaceVariantOn
            text: {
                if (!root.hasBattery) {
                    var profLabel = "Balanced";
                    if (root.currentProfile === "power-saver") profLabel = "Power saver";
                    else if (root.currentProfile === "performance") profLabel = "Performance";
                    return "Power profile: " + profLabel;
                }

                if (root.onBattery) {
                    var tEmpty = root.formatSeconds(root.timeToEmpty);
                    if (tEmpty !== "") return "Time remaining: " + tEmpty;
                    return "Calculating remaining battery life...";
                }

                if (root.timeToFull > 0) {
                    var tFull = root.formatSeconds(root.timeToFull);
                    if (tFull !== "") return "Time until charged: " + tFull;
                }

                if (root.percent >= 100) return "Fully charged!";
                return "Calculating time until charged...";
            }
        }

        // Battery Progress Bar
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 12
            radius: Config.Appearance.rounding.full
            color: Config.Theme.surfaceContainerHigh
            clip: true

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: Math.max(0, Math.min(parent.width, parent.width * (root.percent / 100.0)))
                radius: Config.Appearance.rounding.full
                color: {
                    if (!root.onBattery) return Config.Theme.tertiary;
                    if (root.percent <= 20) return Config.Theme.error;
                    return Config.Theme.primary;
                }

                Behavior on width {
                    NumberAnimation {
                        duration: Config.Anim.slow
                        easing.type: Config.Anim.globalCurve
                    }
                }

                Behavior on color {
                    ColorAnimation {
                        duration: Config.Anim.color
                    }
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }

        // Power Profiles Switcher (Pill with sliding indicator)
        Rectangle {
            id: profilePill
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: profileRow.implicitWidth + 8
            implicitHeight: 38
            radius: Config.Appearance.rounding.full
            color: Config.Theme.surfaceContainer

            // Sliding active indicator
            Rectangle {
                id: indicator
                y: (parent.height - height) / 2
                width: 44
                height: 32
                radius: Config.Appearance.rounding.full
                color: Config.Theme.primary

                x: {
                    if (root.currentProfile === "power-saver") return profileRow.x + btnSaver.x;
                    if (root.currentProfile === "performance") return profileRow.x + btnPerf.x;
                    return profileRow.x + btnBalance.x;
                }

                Behavior on x {
                    NumberAnimation {
                        duration: Config.Anim.mediumSlow
                        easing.type: Config.Anim.globalCurve
                    }
                }
            }

            Row {
                id: profileRow
                anchors.centerIn: parent
                spacing: 6

                // Power Saver
                Item {
                    id: btnSaver
                    width: 44
                    height: 32

                    Widgets.MaterialIcon {
                        anchors.centerIn: parent
                        text: "energy_savings_leaf"
                        font.pixelSize: Config.Appearance.font.size.large
                        color: root.currentProfile === "power-saver"
                            ? Config.Theme.primaryOn
                            : Config.Theme.surfaceVariantOn

                        Behavior on color {
                            Widgets.ColorAnim {}
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.setProfile("power-saver")
                    }
                }

                // Balanced
                Item {
                    id: btnBalance
                    width: 44
                    height: 32

                    Widgets.MaterialIcon {
                        anchors.centerIn: parent
                        text: "balance"
                        font.pixelSize: Config.Appearance.font.size.large
                        color: root.currentProfile === "balanced"
                            ? Config.Theme.primaryOn
                            : Config.Theme.surfaceVariantOn

                        Behavior on color {
                            Widgets.ColorAnim {}
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.setProfile("balanced")
                    }
                }

                // Performance
                Item {
                    id: btnPerf
                    width: 44
                    height: 32

                    Widgets.MaterialIcon {
                        anchors.centerIn: parent
                        text: "rocket_launch"
                        font.pixelSize: Config.Appearance.font.size.large
                        color: root.currentProfile === "performance"
                            ? Config.Theme.primaryOn
                            : Config.Theme.surfaceVariantOn

                        Behavior on color {
                            Widgets.ColorAnim {}
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.setProfile("performance")
                    }
                }
            }
        }
    }
}
