pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property string animStyle: "slide"
    property real animSpeed: 1.0
    property string animCurve: "smooth"

    signal loaded()

    Component.onCompleted: {
        loaded();
    }
}
