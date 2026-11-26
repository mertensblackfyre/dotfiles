import QtQuick
import QtQuick.Layouts
import "../../widgets" as Widgets
import "../../services" as Services
import "../../config" as Config

Item {
    id: root

    property bool isBluetoothOn: Services.Bluetooth.btPowered
    property bool isConnected: Services.Bluetooth.allDevices.some(d => d.connected)

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight
    width: implicitWidth
    height: implicitHeight

    Layout.alignment: Qt.AlignHCenter

    Widgets.MaterialIcon {
        id: icon
        anchors.centerIn: parent

        text: {
            if (!root.isBluetoothOn)
                return "bluetooth_disabled";
            if (root.isConnected)
                return "bluetooth_connected";
            return "bluetooth";
        }

        font.pixelSize: Config.Appearance.font.size.extraLarge - 10
        fill: 1
        color: (Services.ShellState.visible && Services.ShellState.active === "bt")
            ? Config.Theme.primary
            : Config.Theme.secondary

        Behavior on color {
            Widgets.ColorAnim {}
        }
    }
}
