// modules/bar/Battery.qml
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../../widgets" as Widgets
import "../../services" as Services
import "../../config" as Config

Item {
    id: root

    property var battery: UPower.displayDevice
    property bool charging: battery && battery.state === UPowerDeviceState.Charging ? true : false
    property int percent: battery ? Math.round(battery.percentage * 100) : 0

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight
    width: implicitWidth
    height: implicitHeight

    Layout.alignment: Qt.AlignHCenter

    Widgets.MaterialIcon {
        id: icon
        anchors.centerIn: parent

        text: {
            if (!root.battery || !root.battery.isLaptopBattery) {
                return "bolt";
            }
            if (root.charging)
                return "battery_charging_full";
            if (root.percent >= 90)
                return "battery_full";
            if (root.percent >= 60)
                return "battery_5_bar";
            if (root.percent >= 40)
                return "battery_3_bar";
            if (root.percent >= 20)
                return "battery_2_bar";
            return "battery_1_bar";
        }

        font.pixelSize: Config.Appearance.font.size.extraLarge - 10
        fill: 1
        lineHeight: font.pixelSize
        lineHeightMode: Text.FixedHeight

        color: {
            if (Services.ShellState.visible && Services.ShellState.active === "battery")
                return Config.Theme.primary;
            if (root.charging)
                return Config.Theme.secondary;
            if (root.battery && root.battery.isLaptopBattery && root.percent <= 20)
                return Config.Theme.error;
            return Config.Theme.secondary;
        }

        Behavior on color { Widgets.ColorAnim {} }
    }
}
