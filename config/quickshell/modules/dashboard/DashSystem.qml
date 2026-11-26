// modules/dashboard/DashSystem.qml
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../../config" as Config
import "../../widgets" as Widgets

Item {
    id: root

    property real localScale: 1.0
    readonly property int gap: Math.round(8 * localScale)

    // CPU
    property int cpuPercent: 0
    property string cpuFreqStr: "-- GHz"
    property real _prevTotal: 0
    property real _prevIdle: 0

    // RAM
    property int ramPercent: 0
    property string ramStr: "-- / --"

    // Temp
    property int tempC: 0

    // Disk
    property int diskPercent: 0
    property string diskStr: "-- / --"

    // Network
    property string netDownStr: "0 KB/s"
    property string netUpStr: "0 KB/s"
    property real _prevRx: 0
    property real _prevTx: 0

    // System info
    property string hostStr: "--"
    property string kernelStr: "--"
    property string loadStr: "--"

    function fmtBytes(b) {
        if (b >= 1073741824)
            return (b / 1073741824).toFixed(1) + " GB";
        if (b >= 1048576)
            return (b / 1048576).toFixed(1) + " MB";
        return Math.round(b / 1024) + " KB";
    }

    function fmtRate(bytesPerSec) {
        if (bytesPerSec >= 1048576)
            return (bytesPerSec / 1048576).toFixed(1) + " MB/s";
        return Math.round(bytesPerSec / 1024) + " KB/s";
    }

    Process {
        id: statsProc
        command: ["bash", "-c",
            "head -n1 /proc/stat; " +
            "grep -E 'MemTotal|MemAvailable' /proc/meminfo; " +
            "cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq 2>/dev/null || echo 0; " +
            "cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo 0; " +
            "df -B1 / | tail -n1; " +
            "awk 'NR>2 && $1!~/lo:/ {rx+=$2; tx+=$10} END {print \"NET\", rx+0, tx+0}' /proc/net/dev; " +
            "uname -n; uname -r; cut -d' ' -f1-3 /proc/loadavg"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.trim().split("\n");
                var memTotal = 0;
                var memAvail = 0;
                var extraIdx = 0;

                for (var i = 0; i < lines.length; i++) {
                    var l = lines[i].trim();
                    if (l.indexOf("cpu ") === 0) {
                        var parts = l.split(/\s+/);
                        var user = parseFloat(parts[1]) || 0;
                        var nice = parseFloat(parts[2]) || 0;
                        var sys = parseFloat(parts[3]) || 0;
                        var idle = parseFloat(parts[4]) || 0;
                        var iowait = parseFloat(parts[5]) || 0;
                        var irq = parseFloat(parts[6]) || 0;
                        var softirq = parseFloat(parts[7]) || 0;
                        var total = user + nice + sys + idle + iowait + irq + softirq;
                        var idleAll = idle + iowait;
                        if (root._prevTotal > 0 && total > root._prevTotal) {
                            var dt = total - root._prevTotal;
                            var di = idleAll - root._prevIdle;
                            root.cpuPercent = Math.max(0, Math.min(100, Math.round(((dt - di) / dt) * 100)));
                        }
                        root._prevTotal = total;
                        root._prevIdle = idleAll;
                    } else if (l.indexOf("MemTotal:") === 0) {
                        memTotal = (parseFloat(l.replace(/[^0-9]/g, "")) || 0) * 1024;
                    } else if (l.indexOf("MemAvailable:") === 0) {
                        memAvail = (parseFloat(l.replace(/[^0-9]/g, "")) || 0) * 1024;
                    } else if (l.indexOf("/dev/") === 0 || l.indexOf("/") !== -1 && l.split(/\s+/).length >= 6) {
                        var dp = l.split(/\s+/);
                        var dTotal = parseFloat(dp[1]) || 0;
                        var dUsed = parseFloat(dp[2]) || 0;
                        if (dTotal > 0) {
                            root.diskPercent = Math.round((dUsed / dTotal) * 100);
                            root.diskStr = root.fmtBytes(dUsed) + " / " + root.fmtBytes(dTotal);
                        }
                    } else if (l.indexOf("NET ") === 0) {
                        var np = l.split(/\s+/);
                        var rx = parseFloat(np[1]) || 0;
                        var tx = parseFloat(np[2]) || 0;
                        if (root._prevRx > 0) {
                            root.netDownStr = root.fmtRate(Math.max(0, (rx - root._prevRx) / 2.0));
                            root.netUpStr = root.fmtRate(Math.max(0, (tx - root._prevTx) / 2.0));
                        }
                        root._prevRx = rx;
                        root._prevTx = tx;
                    } else if (/^\d+$/.test(l)) {
                        var val = parseInt(l);
                        if (extraIdx === 0) {
                            root.cpuFreqStr = val > 0 ? (val / 1000000).toFixed(2) + " GHz" : "--";
                            extraIdx++;
                        } else {
                            root.tempC = val > 1000 ? Math.round(val / 1000) : val;
                        }
                    } else if (l !== "") {
                        if (root.hostStr === "--" || lines.length - i === 3)
                            root.hostStr = l;
                        else if (lines.length - i === 2)
                            root.kernelStr = l;
                        else if (lines.length - i === 1)
                            root.loadStr = l;
                    }
                }

                if (memTotal > 0) {
                    var memUsed = memTotal - memAvail;
                    root.ramPercent = Math.round((memUsed / memTotal) * 100);
                    root.ramStr = root.fmtBytes(memUsed) + " / " + root.fmtBytes(memTotal);
                }
            }
        }
    }

    Timer {
        interval: 2000
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: statsProc.running = true
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: root.gap
        anchors.bottomMargin: root.gap
        spacing: root.gap

        // Top Row: 4 Speedometers (CPU, RAM, Temp, Disk)
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(165 * root.localScale)
            spacing: root.gap

            StatCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                localScale: root.localScale

                Speedometer {
                    anchors.centerIn: parent
                    size: root.localScale
                    label: "CPU"
                    percent: root.cpuPercent
                    centerText: root.cpuPercent + "%"
                    bottomText: root.cpuFreqStr
                    accentColor: Config.Theme.primary
                }
            }

            StatCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                localScale: root.localScale

                Speedometer {
                    anchors.centerIn: parent
                    size: root.localScale
                    label: "RAM"
                    percent: root.ramPercent
                    centerText: root.ramPercent + "%"
                    bottomText: root.ramStr
                    accentColor: Config.Theme.secondary
                }
            }

            StatCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                localScale: root.localScale

                Speedometer {
                    anchors.centerIn: parent
                    size: root.localScale
                    label: "TEMP"
                    percent: Math.min(100, root.tempC)
                    centerText: root.tempC + "°C"
                    bottomText: root.tempC >= 80 ? "Warm" : "Normal"
                    accentColor: root.tempC >= 80 ? Config.Theme.error : Config.Theme.tertiary
                }
            }

            StatCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                localScale: root.localScale

                Speedometer {
                    anchors.centerIn: parent
                    size: root.localScale
                    label: "DISK (/)"
                    percent: root.diskPercent
                    centerText: root.diskPercent + "%"
                    bottomText: root.diskStr
                    accentColor: "#a6e3a1"
                }
            }
        }

        // Bottom Row: Network & System Details
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: root.gap

            // Network Card
            StatCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                localScale: root.localScale

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 10

                    Widgets.StyledText {
                        text: "Network Traffic"
                        font.pixelSize: Config.Appearance.font.size.normal
                        font.bold: true
                        color: Config.Theme.surfaceOn
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            RowLayout {
                                spacing: 6
                                Widgets.MaterialIcon {
                                    text: "arrow_downward"
                                    font.pixelSize: 16
                                    color: Config.Theme.primary
                                }
                                Widgets.StyledText {
                                    text: "Download"
                                    font.pixelSize: Config.Appearance.font.size.small
                                    color: Config.Theme.surfaceVariantOn
                                }
                            }

                            Widgets.StyledText {
                                text: root.netDownStr
                                font.pixelSize: Config.Appearance.font.size.large
                                font.bold: true
                                color: Config.Theme.surfaceOn
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            RowLayout {
                                spacing: 6
                                Widgets.MaterialIcon {
                                    text: "arrow_upward"
                                    font.pixelSize: 16
                                    color: Config.Theme.tertiary
                                }
                                Widgets.StyledText {
                                    text: "Upload"
                                    font.pixelSize: Config.Appearance.font.size.small
                                    color: Config.Theme.surfaceVariantOn
                                }
                            }

                            Widgets.StyledText {
                                text: root.netUpStr
                                font.pixelSize: Config.Appearance.font.size.large
                                font.bold: true
                                color: Config.Theme.surfaceOn
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // System Info Card
            StatCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                localScale: root.localScale

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8

                    Widgets.StyledText {
                        text: "System Info"
                        font.pixelSize: Config.Appearance.font.size.normal
                        font.bold: true
                        color: Config.Theme.surfaceOn
                    }

                    InfoLine { label: "Host"; value: root.hostStr }
                    InfoLine { label: "Kernel"; value: root.kernelStr }
                    InfoLine { label: "Load Avg"; value: root.loadStr }

                    Item { Layout.fillHeight: true }
                }
            }
        }
    }

    component InfoLine: RowLayout {
        property string label: ""
        property string value: ""
        Layout.fillWidth: true

        Widgets.StyledText {
            text: label
            font.pixelSize: Config.Appearance.font.size.small
            color: Config.Theme.surfaceVariantOn
        }
        Item { Layout.fillWidth: true }
        Widgets.StyledText {
            text: value
            font.pixelSize: Config.Appearance.font.size.small
            font.bold: true
            color: Config.Theme.surfaceOn
        }
    }
}
