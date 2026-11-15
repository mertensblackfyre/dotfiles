import QtQuick
import "../config/" as Config

ColorAnimation {
    duration: Config.Anim.color
    easing.type: Config.Anim.globalCurve
}
