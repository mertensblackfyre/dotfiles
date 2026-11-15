pragma ComponentBehavior: Bound

import QtQuick
import "../config" as Config

Text {
    id: root

    property bool animate: false
    property string animateProp: "scale"
    property real animateFrom: 0
    property real animateTo: 1
    property int animateDuration: Config.Anim.normal

    renderType: Text.NativeRendering
    textFormat: Text.PlainText
    font.family: Config.Appearance.font.family.sans

    color: Config.Theme.on(Config.Theme.primaryOn)

    Behavior on color {
        ColorAnim {}
    }

    Behavior on text {
        enabled: root.animate

        SequentialAnimation {
            Anim {
                to: root.animateFrom
                easing.type: Config.Anim.inCubic
            }
            PropertyAction {}
            Anim {
                to: root.animateTo
                easing.type: Config.Anim.globalCurve
            }
        }
    }

    component Anim: NumberAnimation {
        target: root
        property: root.animateProp
        duration: root.animateDuration / 2
        easing.type: Config.Anim.globalCurve
    }
}
