// modules/session/SessionPanel.qml
import QtQuick
import Quickshell
import "../../config" as Config
import "../../widgets" as Widgets
import "../../services" as Services

Item {
    id: root
    anchors.fill: parent

    Column {
        anchors.centerIn: parent
        spacing: Config.Appearance.spacing.large

        SessionButton {
            id: logoutBtn
            icon: "logout"
            command: ["hyprctl", "dispatch", "exit"]
            KeyNavigation.down: rebootBtn
            Component.onCompleted: forceActiveFocus()
        }

        SessionButton {
            id: rebootBtn
            icon: "restart_alt"
            command: ["systemctl", "reboot"]
            KeyNavigation.up: logoutBtn
            KeyNavigation.down: shutdownBtn
        }

        SessionButton {
            id: shutdownBtn
            icon: "power_settings_new"
            command: ["systemctl", "poweroff"]
            isDanger: true
            KeyNavigation.up: rebootBtn
        }
    }

    component SessionButton: Rectangle {
        id: btn

        property string icon: ""
        property var command: []
        property bool isDanger: false
        readonly property bool isHighlighted: hover.hovered || activeFocus

        function exec() {
            Services.ShellState._hide();
            Quickshell.execDetached(command);
        }

        width: 72
        height: 72
        radius: mouse.pressed
            ? Config.Appearance.rounding.small
            : (isHighlighted ? Config.Appearance.rounding.large : Config.Appearance.rounding.normal)

        color: isHighlighted
            ? (isDanger ? Config.Theme.errorContainer : Config.Theme.secondaryContainer)
            : Config.Theme.surfaceContainer

        Behavior on color { Widgets.ColorAnim {} }
        Behavior on radius {
            NumberAnimation {
                duration: Config.Anim.fast
                easing.type: Config.Anim.globalCurve
            }
        }

        Widgets.MaterialIcon {
            anchors.centerIn: parent
            text: btn.icon
            font.pixelSize: Config.Appearance.font.size.extraLarge
            color: btn.isHighlighted
                ? (btn.isDanger ? Config.Theme.errorContainerOn : Config.Theme.secondaryContainerOn)
                : Config.Theme.surfaceOn

            Behavior on color { Widgets.ColorAnim {} }
        }

        HoverHandler {
            id: hover
            cursorShape: Qt.PointingHandCursor
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.exec()
        }

        Keys.onReturnPressed: btn.exec()
        Keys.onEnterPressed: btn.exec()
        Keys.onEscapePressed: Services.ShellState._hide()
    }
}
