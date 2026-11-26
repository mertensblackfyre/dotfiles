import Quickshell
import QtQuick
import "../wifi"
import "../bluetooth"
import "../battery"
import "../session"
import "../../services" as Services
import "../../widgets" as Widgets
import "../../config" as Config
import Quickshell.Wayland

PanelWindow {
    id: win
    anchors {
        left: true
        bottom: true
        right: true
        top: true
    }
    exclusiveZone: -1
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    aboveWindows: true
    color: "transparent"
    implicitWidth: Services.ShellState.panelWidth + 50

    visible: Services.ShellState.visible
    margins.left: 35

    Timer {
        id: hideTimer
        interval: 200

        repeat: false
        onTriggered: Services.ShellState._hide()
    }

    PopupLayer {
        id: root
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.bottomMargin: 8
        baseWidth: 0
        baseHeight: 20
        expandHeight: Services.ShellState.panelHeight
        expandWidth: Services.ShellState.panelWidth
        expand: Services.ShellState.isOpen

        topRightRadius: Config.Appearance.rounding.normal

        HoverHandler {
            id: winHover
            onHoveredChanged: {
                if (!hovered)
                    hideTimer.start();
                else
                    hideTimer.stop();
            }
        }

        Widgets.Corners {
            flip: true
            flipH: true
            anchors.bottom: parent.top
            anchors.left: parent.left
        }

        Widgets.Corners {
            anchors.left: parent.right
            anchors.bottom: parent.bottom
            flip: true
            flipH: true
        }

        Column {
            anchors.fill: parent
            spacing: 0
            clip: true
            opacity: Services.ShellState.isOpen ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Config.Appearance.anim.durations.expressiveEffects
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Config.Appearance.anim.curves.expressiveEffects
                }
            }

            Widgets.TabSwitcher {
                id: tabSwitcher
                width: parent.width
                orientation: "horizontal"
                divider: true
                visible: Services.ShellState.active !== "battery" && Services.ShellState.active !== "session"
                currentPage: Services.ShellState.active
                model: [
                    { key: "wifi", icon: "wifi", label: "Wi-Fi" },
                    { key: "bt", icon: "bluetooth", label: "Bluetooth" }
                ]
                onPageChanged: function(key) {
                    Services.ShellState.panelWidth = 450;
                    Services.ShellState.panelHeight = 560;
                    Services.ShellState.active = key;
                }
            }

            Item {
                width: parent.width
                height: parent.height - (tabSwitcher.visible ? tabSwitcher.height : 0)

                Loader {
                    anchors.fill: parent
                    sourceComponent: {
                        switch (Services.ShellState.active) {
                        case "wifi":
                            return wifiComponent;
                        case "bt":
                            return bluetoothComponent;
                        case "battery":
                            return battComponent;
                        case "session":
                            return sessionComponent;
                        default:
                            return null;
                        }
                    }
                }
            }
        }

        Component {
            id: wifiComponent
            NetworkPanel {}
        }
        Component {
            id: bluetoothComponent
            BluetoothPanel {}
        }
        Component {
            id: battComponent
            BatteryPanel {}
        }
        Component {
            id: sessionComponent
            SessionPanel {}
        }
    }
}
