pragma Singleton
import Quickshell
import QtQuick
import "../config" as Config

Singleton {
    id: root
    property bool visible: false

    property real panelWidth: 0
    property real panelHeight: 0
    property string active: ""

    Timer {
        id: destroyTimer
        interval: Config.Anim.slow + 50
        repeat: false
        onTriggered: {
            root.visible = false;
            root.active = "";
        }
    }

    function _show(name, w, h) {
        destroyTimer.stop();
        active = name;
        panelWidth = w;
        panelHeight = h;
        visible = true;
    }

    function _hide() {
        panelWidth = 0;
        panelHeight = 0;
        destroyTimer.restart();
    }
}
