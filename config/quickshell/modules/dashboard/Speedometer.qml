// modules/dashboard/Speedometer.qml
import QtQuick
import "../../config" as Config
import "../../widgets" as Widgets

Item {
    id: root

    property string label: ""
    property real percent: 0.0
    property real _animatedPercent: percent
    property string centerText: "0%"
    property string bottomText: ""
    property bool active: true
    property color accentColor: Config.Theme.primary
    property real size: 1.0

    implicitWidth: Math.round(120 * size)
    implicitHeight: Math.round(140 * size)

    Behavior on _animatedPercent {
        NumberAnimation {
            duration: 450
            easing.type: Easing.OutCubic
        }
    }

    Widgets.StyledText {
        id: nameLabel
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        text: root.label
        font.pixelSize: Math.max(7, Math.round(11 * root.size))
        font.weight: Font.Medium
        color: root.active
            ? Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.55)
            : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.25)

        Behavior on color { Widgets.ColorAnim {} }
    }

    Canvas {
        id: arc
        anchors {
            top: nameLabel.bottom
            topMargin: Math.round(6 * root.size)
            horizontalCenter: parent.horizontalCenter
        }
        width: parent.width
        height: parent.width

        readonly property real cx: width / 2
        readonly property real cy: height / 2
        readonly property real radius: width / 2 - Math.round(10 * root.size)
        readonly property real thickness: Math.max(3, Math.round(8 * root.size))
        readonly property real startAngle: 150 * Math.PI / 180
        readonly property real sweepAngle: 245 * Math.PI / 180

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            var sa = arc.startAngle;
            var sw = arc.sweepAngle;

            ctx.beginPath();
            ctx.arc(arc.cx, arc.cy, arc.radius, sa, sa + sw, false);
            ctx.strokeStyle = Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.08);
            ctx.lineWidth = arc.thickness;
            ctx.lineCap = "round";
            ctx.stroke();

            var fillPct = root.active ? Math.max(0, Math.min(1, root._animatedPercent / 100)) : 0;
            if (fillPct > 0) {
                ctx.beginPath();
                ctx.arc(arc.cx, arc.cy, arc.radius, sa, sa + sw * fillPct, false);
                ctx.strokeStyle = root.active
                    ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 1)
                    : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.15);
                ctx.lineWidth = arc.thickness;
                ctx.lineCap = "round";
                ctx.stroke();
            }
        }

        Connections {
            target: root
            function on_AnimatedPercentChanged() { arc.requestPaint(); }
            function onActiveChanged() { arc.requestPaint(); }
            function onAccentColorChanged() { arc.requestPaint(); }
            function onSizeChanged() { arc.requestPaint(); }
        }
    }

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: arc.top
        width: arc.width
        height: arc.height

        Widgets.StyledText {
            anchors.centerIn: parent
            text: root.active ? root.centerText : "Off"
            font.pixelSize: Math.round(20 * root.size)
            font.bold: true
            color: root.active ? Config.Theme.surfaceOn : Config.Theme.surfaceVariantOn
        }
    }

    Widgets.StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        text: root.bottomText
        font.pixelSize: Math.max(9, Math.round(10 * root.size))
        color: Config.Theme.surfaceVariantOn
        elide: Text.ElideRight
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
    }
}
