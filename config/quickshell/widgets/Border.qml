pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell.Hyprland
import "../config" as Config

Item {
    id: root

    property real borderSize: 8
    property real barSize: 35

    readonly property bool hasFullscreen: {
        var ws = Hyprland.focusedWorkspace;
        if (!ws || !ws.toplevels || !ws.toplevels.values)
            return false;
        var list = ws.toplevels.values;
        for (var i = 0; i < list.length; i++) {
            var t = list[i];
            if (t && t.lastIpcObject && t.lastIpcObject.fullscreen > 1)
                return true;
        }
        return false;
    }

    property real fsTransitionProg: hasFullscreen ? 1 : 0
    readonly property real currentBorder: borderSize * (1 - fsTransitionProg)
    readonly property real currentBar: barSize * (1 - fsTransitionProg)
    readonly property real currentRounding: Config.Appearance.rounding.large * (1 - fsTransitionProg)
    readonly property real shadowOpacity: 0.7 * (1 - fsTransitionProg)

    anchors.fill: parent
    z: -1

    Behavior on fsTransitionProg {
        NumberAnimation {
            duration: Config.Anim.normal
            easing.type: Config.Anim.globalCurve
        }
    }

    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            blurMax: 15
            shadowColor: Qt.rgba(0, 0, 0, Math.max(0, root.shadowOpacity))
        }

        Rectangle {
            id: borderRect
            anchors.fill: parent
            color: Config.Theme.surfaceLayer(Config.Theme.background, 0)

            layer.enabled: true
            layer.effect: MultiEffect {
                maskSource: mask
                maskEnabled: true
                maskInverted: true
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
        }
    }

    Item {
        id: mask
        anchors.fill: parent
        layer.enabled: true
        visible: false

        Rectangle {
            id: maskInner
            anchors.fill: parent
            anchors.topMargin: root.currentBorder
            anchors.rightMargin: root.currentBorder
            anchors.bottomMargin: root.currentBorder
            anchors.leftMargin: root.currentBar
            radius: root.currentRounding
        }
    }
}
