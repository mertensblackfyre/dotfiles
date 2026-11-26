// Workspaces.qml
import Quickshell.Hyprland
import QtQuick
import "../../config" as Config
import "../../widgets" as Widgets

Column {
    id: root
    spacing: 5

    Repeater {
        model: {
            let ws = [...Hyprland.workspaces.values];
            return ws.sort((a, b) => a.id - b.id);
        }

        Text {
            property bool isActive: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === modelData.id
            property bool isHovered: hoverHandler.hovered
            readonly property bool isOccupied: (modelData.toplevels && modelData.toplevels.values && modelData.toplevels.values.length > 0)

            function toJapanese(num) {
                const kanji = ["一", "二", "三", "四", "五", "六", "七", "八", "九", "十"];
                return kanji[num - 1] || num.toString();
            }

            text: toJapanese(modelData.id)
            color: isActive
                ? Config.Theme.primaryOn
                : isHovered
                    ? Config.Theme.primaryOn
                    : isOccupied
                        ? Config.Theme.backgroundOn
                        : Qt.rgba(Config.Theme.backgroundOn.r, Config.Theme.backgroundOn.g, Config.Theme.backgroundOn.b, 0.4)

            font.pixelSize: Config.Appearance.font.size.normal
            font.bold: true

            scale: isActive ? 1.15 : (isHovered ? 1.05 : 1.0)
            Behavior on scale {
                NumberAnimation {
                    duration: Config.Anim.fast
                    easing.type: Config.Anim.globalCurve
                }
            }

            Behavior on color {
                Widgets.ColorAnim {}
            }

            HoverHandler {
                id: hoverHandler
                cursorShape: Qt.PointingHandCursor
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Hyprland.dispatch("workspace " + modelData.id)
            }
        }
    }
}
