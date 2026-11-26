import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../../widgets" as Widgets
import "../../services" as Services
import "../../config" as Config

Item {
    id: root

    property bool isConnected: false

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight
    width: implicitWidth
    height: implicitHeight

    Layout.alignment: Qt.AlignHCenter

    Process {
        id: vpnCheck
        command: ["nmcli", "-t", "-f", "TYPE,STATE", "connection", "show", "--active"]
        running: false
        stdout: SplitParser {
            onRead: function(line) {
                var l = line.trim().toLowerCase();
                if (l.includes("vpn:activated") || l.includes("wireguard:activated") || l.includes("tun:activated")) {
                    root.isConnected = true;
                }
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.isConnected = false;
            vpnCheck.running = true;
        }
    }

    Widgets.MaterialIcon {
        id: icon
        anchors.centerIn: parent

        text: root.isConnected ? "vpn_key" : "vpn_key_off"
        font.pixelSize: Config.Appearance.font.size.extraLarge - 8
        color: root.isConnected ? Config.Theme.primary : Config.Theme.primaryOn

        Behavior on color {
            Widgets.ColorAnim {}
        }
    }
}
