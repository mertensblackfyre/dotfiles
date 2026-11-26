import QtQuick
import "../config" as Config

Rectangle {
    id: root

    property alias iconItem: iconElement

    property bool active: false

    property color rectColor: Qt.rgba(1, 1, 1, 0.10)
    property color rectFallbackColor: "transparent"

    property color iconColor: Qt.rgba(1, 1, 1, 0.65)
    property color iconFallbackColor: Qt.rgba(1, 1, 1, 0.35)

    property color borderColor: "transparent"

    property string iconText: ""
    property int pixelSize: 14
    property int customRadius: 6

    signal clicked

    readonly property int _size: Math.max(iconElement.implicitWidth, root.pixelSize) + Config.Appearance.padding.large

    implicitWidth: _size
    implicitHeight: _size

    radius: customRadius
    anchors.centerIn: parent
    border.color: borderColor
    color: (hover.hovered || root.active) ? rectColor : rectFallbackColor

    Behavior on color {
        ColorAnim {}
    }
    Behavior on border.color {
        ColorAnim {}
    }

    MaterialIcon {
        id: iconElement
        anchors.centerIn: parent
        text: root.iconText
        color: (hover.hovered || root.active) ? root.iconColor : root.iconFallbackColor
        font.pixelSize: root.pixelSize
        lineHeight: root.pixelSize
        lineHeightMode: Text.FixedHeight
        Behavior on color {
            ColorAnim {}
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }
    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
