import QtQuick
import "../../widgets" as Widgets
import "../../config" as Config

Widgets.StyledText {
    id: root

    property var now: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    text: Qt.formatTime(root.now, "hh\nmm")
    color: Config.Theme.tertiary
    font.family: Config.Appearance.font.family.clock
    font.pixelSize: Config.Appearance.font.size.normal
    font.bold: true
    lineHeight: 0.9
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
    rotation: 0
}
