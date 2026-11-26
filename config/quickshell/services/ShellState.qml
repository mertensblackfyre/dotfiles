pragma Singleton
import Quickshell
import QtQuick
import "../config" as Config

Singleton {
    id: root
    property bool visible: false
    property bool isOpen: false

    property real panelWidth: 0
    property real panelHeight: 0
    property string active: ""

    Timer {
        id: destroyTimer
        interval: Config.Appearance.anim.durations.expressiveDefaultSpatial
        repeat: false
        onTriggered: {
            root.visible = false;
            root.active = "";
            root.panelWidth = 0;
            root.panelHeight = 0;
        }
    }

    function _show(name, w, h) {
        destroyTimer.stop();
        active = name;
        panelWidth = w;
        panelHeight = h;
        if (!visible) {
            isOpen = false;
            visible = true;
            Qt.callLater(function() {
                root.isOpen = true;
            });
        } else {
            isOpen = true;
        }
    }

    function _hide() {
        isOpen = false;
        destroyTimer.restart();
    }
}
