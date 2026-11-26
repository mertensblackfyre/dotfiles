// modules/dashboard/Dashboard.qml
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../config" as Config
import "../../widgets" as Widgets
import "../popup" as PopupMod

PanelWindow {
    id: win

    property bool _visible: false
    property bool _expand: false
    property string page: "home"
    readonly property int dashWidth: 900
    readonly property int dashHeight: 500

    anchors {
        top: true
    }
    exclusiveZone: -1
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    aboveWindows: true
    color: "transparent"
    implicitWidth: dashWidth + 50
    implicitHeight: dashHeight
    visible: _visible
    margins.top: 8

    HyprlandFocusGrab {
        active: win._expand
        windows: [win]
        onCleared: win.closePanel()
    }

    Timer {
        id: closeTimer
        interval: Config.Appearance.anim.durations.expressiveDefaultSpatial
        repeat: false
        onTriggered: {
            win._visible = false;
        }
    }

    function openPanel() {
        closeTimer.stop();
        if (!win._visible) {
            win._expand = false;
            win._visible = true;
            Qt.callLater(function() {
                win._expand = true;
            });
        } else {
            win._expand = true;
        }
    }

    function closePanel() {
        win._expand = false;
        closeTimer.restart();
    }

    function togglePanel() {
        if (win._visible && win._expand)
            closePanel();
        else
            openPanel();
    }

    IpcHandler {
        target: "dashboard"
        function toggle() {
            win.togglePanel();
        }
    }

    PopupMod.PopupLayer {
        id: layer
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        baseWidth: win.dashWidth
        baseHeight: 0
        expandWidth: win.dashWidth
        expandHeight: win.dashHeight
        expand: win._expand

        bottomLeftRadius: Config.Appearance.rounding.large
        bottomRightRadius: Config.Appearance.rounding.large

        Widgets.Corners {
            flip: false
            flipH: true
            anchors.top: parent.top
            anchors.left: parent.right
        }
        Widgets.Corners {
            flip: false
            flipH: false
            anchors.top: parent.top
            anchors.right: parent.left
        }

        Item {
            id: content
            anchors.fill: parent
            anchors.margins: 10
            clip: true
            opacity: win._expand ? 1 : 0
            focus: true

            Keys.onEscapePressed: win.closePanel()

            Behavior on opacity {
                NumberAnimation {
                    duration: Config.Appearance.anim.durations.expressiveEffects
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Config.Appearance.anim.curves.expressiveEffects
                }
            }

            Column {
                anchors.fill: parent
                spacing: 0

                Widgets.TabSwitcher {
                    id: tabBar
                    width: parent.width
                    orientation: "horizontal"
                    divider: true
                    currentPage: win.page
                    model: [
                        { key: "home", icon: "home", label: "Home" },
                        { key: "system", icon: "memory", label: "System" }
                    ]
                    onPageChanged: function(key) { win.page = key; }
                }

                Item {
                    id: pageArea
                    width: parent.width
                    height: parent.height - tabBar.height
                    clip: true

                    property int pageIdx: win.page === "system" ? 1 : 0
                    property int oldIdx: 0
                    property int newIdx: 0
                    property real progress: 1.0

                    NumberAnimation {
                        id: slideAnim
                        target: pageArea
                        property: "progress"
                        from: 0.0
                        to: 1.0
                        duration: Config.Appearance.anim.durations.expressiveDefaultSpatial
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Config.Appearance.anim.curves.expressiveDefaultSpatial
                    }

                    onPageIdxChanged: {
                        oldIdx = newIdx;
                        newIdx = pageIdx;
                        progress = 0.0;
                        slideAnim.restart();
                    }

                    component SlidePage: Item {
                        property int myIdx
                        readonly property bool isCurrent: myIdx === pageArea.pageIdx
                        readonly property bool isIncoming: myIdx === pageArea.newIdx
                        readonly property bool isOutgoing: myIdx === pageArea.oldIdx
                        readonly property int slideDir: pageArea.newIdx > pageArea.oldIdx ? 1 : -1

                        width: parent.width
                        height: parent.height

                        x: {
                            if (isIncoming)
                                return slideDir * pageArea.width * (1.0 - pageArea.progress);
                            if (isOutgoing)
                                return -slideDir * pageArea.width * pageArea.progress;
                            return myIdx < pageArea.newIdx ? -pageArea.width : pageArea.width;
                        }
                        opacity: isIncoming ? pageArea.progress : (isOutgoing ? 1.0 - pageArea.progress : 0.0)
                        visible: isCurrent || (isOutgoing && pageArea.progress < 1.0)
                    }

                    SlidePage {
                        myIdx: 0
                        DashHome {
                            anchors.fill: parent
                            onCloseRequested: win.closePanel()
                        }
                    }

                    SlidePage {
                        myIdx: 1
                        DashSystem {
                            anchors.fill: parent
                        }
                    }
                }
            }
        }
    }
}
