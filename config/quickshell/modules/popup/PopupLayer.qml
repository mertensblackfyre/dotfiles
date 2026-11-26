import QtQuick
import "../../widgets" as Widgets
import "../../config" as Config

Item {
    id: root
    property bool expand: false
    required property real expandWidth
    required property real expandHeight
    property real baseWidth: expandWidth - 100
    property real baseHeight: 200
    property alias radius: bg.radius

    property alias bottomRightRadius: bg.bottomRightRadius
    property alias bottomLeftRadius: bg.bottomLeftRadius
    property alias topRightRadius: bg.topRightRadius
    property alias topLeftRadius: bg.topLeftRadius

    width: implicitWidth
    height: implicitHeight
    implicitHeight: expand ? expandHeight : baseHeight
    implicitWidth: expand ? expandWidth : baseWidth

    Rectangle {
        id: bg
        anchors.fill: parent
        color: Config.Theme.background
    }

    Behavior on implicitHeight {
        NumberAnimation {
            duration: Config.Appearance.anim.durations.expressiveDefaultSpatial
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Config.Appearance.anim.curves.expressiveDefaultSpatial
        }
    }
    Behavior on implicitWidth {
        NumberAnimation {
            duration: Config.Appearance.anim.durations.expressiveDefaultSpatial
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Config.Appearance.anim.curves.expressiveDefaultSpatial
        }
    }
}
