import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import "../../widgets" as Widgets
import "../../services" as Services
import "../../config" as Config

Item {
    id: root

    property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi)
    property var wifi: wifiDevice as WifiDevice
    property int strength: (wifi && wifi.activeAccessPoint) ? wifi.activeAccessPoint.strength : 0
    property bool secured: (wifi && wifi.activeAccessPoint) ? wifi.activeAccessPoint.secured : false
    property bool connected: wifiDevice && wifiDevice.connected ? true : false

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight
    width: implicitWidth
    height: implicitHeight

    Layout.alignment: Qt.AlignHCenter

    Widgets.MaterialIcon {
        id: icon
        anchors.centerIn: parent

        text: Services.Icons.getNetworkIcon(root.strength, root.secured)
        font.pixelSize: Config.Appearance.font.size.extraLarge - 10
        fill: 1
        color: (Services.ShellState.visible && Services.ShellState.active === "wifi")
            ? Config.Theme.primary
            : Config.Theme.secondary

        Behavior on color {
            Widgets.ColorAnim {}
        }
    }
}
