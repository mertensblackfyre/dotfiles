// modules/dashboard/StatCard.qml
import QtQuick
import "../../config" as Config

Item {
    id: root

    default property alias content: inner.data
    property int padding: 12
    property real localScale: 1.0

    Rectangle {
        anchors.fill: parent
        radius: Math.round(Config.Appearance.rounding.normal * localScale)
        color: Config.Theme.surfaceContainer
        border.color: Config.Theme.outlineVariant
        border.width: 1
    }

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: root.padding
    }
}
