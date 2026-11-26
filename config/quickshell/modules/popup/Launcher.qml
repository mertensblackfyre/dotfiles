pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Io
import QtQuick
import "../../widgets" as Widgets
import "../../config" as Config
import "components" as Components
import Quickshell.Wayland

PanelWindow {
    id: win

    property bool _visible: false
    property bool _expand: false
    property int _width: 0
    property int _height: 0

    anchors {
        bottom: true
    }
    exclusiveZone: -1
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    aboveWindows: true
    color: "transparent"
    implicitWidth: _width + 50
    implicitHeight: _height
    visible: _visible
    margins.bottom: 8

    Timer {
        id: hideTimer
        interval: 200

        repeat: false
        onTriggered: win.closePanel()
    }

    Timer {
        id: closeTimer
        interval: Config.Appearance.anim.durations.expressiveDefaultSpatial
        repeat: false
        onTriggered: {
            win._visible = false;
            win._width = 0;
            win._height = 0;
        }
    }

    PopupLayer {
        id: root
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        baseWidth: 200
        baseHeight: 0
        expandHeight: win._height
        expandWidth: win._width

        topRightRadius: Config.Appearance.rounding.normal
        topLeftRadius: Config.Appearance.rounding.normal

        expand: win._expand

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
            flipH: true
            flip: true
            anchors.bottom: parent.bottom
            anchors.left: parent.right
        }
        Widgets.Corners {
            flipH: true
            anchors.bottom: parent.bottom
            anchors.right: parent.left
        }

        Loader {
            id: appLoader
            anchors.fill: parent
            clip: true
            opacity: win._expand ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Config.Appearance.anim.durations.expressiveEffects
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Config.Appearance.anim.curves.expressiveEffects
                }
            }

            sourceComponent: Component {
                Components.AppLauncher {
                    onCloseRequested: win.closePanel()
                }
            }
        }
    }
    function closePanel() {
        win._expand = false;
        closeTimer.restart();
    }
    function openPanel(w: string, h: string) {
        hideTimer.stop();
        closeTimer.stop();
        win._width = parseInt(w) || 450;
        win._height = parseInt(h) || 520;
        if (!win._visible) {
            win._expand = false;
            win._visible = true;
            Qt.callLater(function() {
                win._expand = true;
            });
        } else {
            win._expand = true;
        }
        if (appLoader.item && typeof appLoader.item._reset === "function") {
            appLoader.item._reset();
        }
    }

    IpcHandler {
        target: "win"
        function toggle(w: string, h: string) {
            if (win._visible && win._expand) {
                win.closePanel();
            } else {
                win.openPanel(w, h);
            }
        }
    }
}
