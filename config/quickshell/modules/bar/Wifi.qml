import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import "../../widgets" as Widgets
import "../../services" as Services
import "../wifi" as Wifi
import "../../config" as Config

Item {
    id: root

    property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi)
    property var wifi: wifiDevice as WifiDevice
    property int strength: wifi?.activeAccessPoint?.strength ?? 0
    property bool secured: wifi?.activeAccessPoint?.secured ?? false
    property bool connected: wifiDevice?.connected ?? false

    width: icon.width - Config.Appearance.padding.large
    height: icon.height - Config.Appearance.padding.large
    implicitWidth: width
    implicitHeight: height

    Layout.alignment: Qt.AlignHCenter

    Widgets.IconButton {
        id: icon
        anchors.centerIn: parent

        active: Services.ShellState.visible
        iconText: Services.Icons.getNetworkIcon(root.strength, root.secured)
        pixelSize: Config.Appearance.font.size.extraLarge - 8
        customRadius: Config.Appearance.rounding.normal

        rectColor: Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.22)
        rectFallbackColor: "transparent"

        iconColor: Config.Theme.primary
        iconFallbackColor: Config.Theme.primaryOn

        onClicked: {
            if (Services.ShellState.visible) {
                Services.ShellState._hide();
            } else {
                Services.ShellState._show("wifi", 450, 560);
            }
        }
    }
}
