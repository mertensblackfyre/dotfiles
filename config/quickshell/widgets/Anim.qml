import QtQuick
import "../config/" as Config

NumberAnimation {
    duration: Config.Anim.normal
    easing.type: Config.Anim.globalCurve
}
