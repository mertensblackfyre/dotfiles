import QtQuick
import "../config" as Config

Item {
    id: root

    property var    model:        []
    property string currentPage:  ""
    property string orientation:  "horizontal"   // "horizontal" | "vertical"
    property real   localScale:   1.0
    property bool   divider:      false

    property var    switchStates: ({})
    signal switchToggled(string key, bool state)

    signal pageChanged(string key)

    // ── Default page & reset ──────────────────────────────────────────────────
    property string defaultPage: model.length > 0 ? model[0].key : ""

    function reset() {
        if (defaultPage !== "")
            pageChanged(defaultPage);
    }

    implicitWidth:  orientation === "vertical"   ? Math.round(40 * localScale) : 0
    implicitHeight: orientation === "horizontal" ? Math.round(40 * localScale) : 0

    // ── Scroll cooldown ───────────────────────────────────────────────────────
    property bool scrollBusy: false

    Timer {
        id: scrollCooldown
        interval: 300
        repeat:   false
        onTriggered: root.scrollBusy = false
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: function(event) {
            if (root.scrollBusy || !root.model || root.model.length === 0) return;
            root.scrollBusy = true;
            scrollCooldown.restart();
            var keys = root.model.map(function(m) { return m.key; });
            var idx  = keys.indexOf(root.currentPage);
            if (idx === -1) idx = 0;
            if (event.angleDelta.y < 0)
                idx = (idx + 1) % keys.length;
            else
                idx = (idx - 1 + keys.length) % keys.length;
            root.pageChanged(keys[idx]);
        }
    }

    // ── HORIZONTAL layout — Row ───────────────────────────────────────────────
    Item {
        id: hContainer
        anchors.fill: parent
        visible: root.orientation === "horizontal"

        Rectangle {
            id: hMorph
            property int activeIdx: {
                if (!root.model) return 0;
                for (var i = 0; i < root.model.length; ++i) {
                    if (root.model[i].key === root.currentPage) return i;
                }
                return 0;
            }

            property Item activeTab: hRepeater.count > 0 ? hRepeater.itemAt(activeIdx) : null
            property real targetWidth: activeTab ? activeTab.bgWidth : 0

            property bool isReady: targetWidth > 0 && hMorph.width > 0

            property real animIdx: activeIdx
            Behavior on animIdx {
                enabled: hMorph.isReady
                NumberAnimation {
                    duration: Config.Anim.mediumFast
                    easing.type: Config.Anim.globalCurve
                }
            }

            property real animWidth: targetWidth
            Behavior on animWidth {
                enabled: hMorph.isReady
                NumberAnimation {
                    duration: Config.Anim.mediumFast
                    easing.type: Config.Anim.globalCurve
                }
            }

            height: parent.height - Math.round(8 * localScale)
            y: Math.round(4 * localScale)
            radius: height / 2
            color: Config.Theme.primary

            width: animWidth

            property real slotWidth: (root.model && root.model.length > 0) ? (hRow.width / root.model.length) : 0
            x: slotWidth > 0 ? ((animIdx * slotWidth) + (slotWidth - animWidth) / 2) : 0
        }

        Row {
            id: hRow
            anchors.fill: parent

            Repeater {
                id: hRepeater
                model: root.orientation === "horizontal" ? root.model : []

                delegate: Item {
                    id: hTab
                    required property var modelData
                    required property int index

                    readonly property bool isActive: root.currentPage === modelData.key
                    readonly property real bgWidth: (hIcon.text !== "" ? hIcon.implicitWidth : 0)
                                                  + ((modelData.label !== undefined && modelData.label !== "")
                                                      ? (hLabel.implicitWidth + (hIcon.text !== "" ? Math.round(6 * localScale) : 0))
                                                      : 0)
                                                  + Math.round(24 * localScale)

                    width: (root.model && root.model.length > 0) ? (hRow.width / root.model.length) : 0
                    height: hRow.height

                    // Hover background
                    Rectangle {
                        id: hHoverBg
                        anchors.centerIn: parent
                        width: hTab.bgWidth
                        height: parent.height - Math.round(8 * localScale)
                        radius: height / 2
                        color: !hTab.isActive && hHov.hovered
                            ? Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.08)
                            : "transparent"
                        Behavior on color {
                            ColorAnimation { duration: Config.Anim.fast; easing.type: Config.Anim.globalCurve }
                        }
                    }

                    // Icon + label
                    Row {
                        anchors.centerIn: parent
                        spacing: Math.round(6 * localScale)

                        Text {
                            id: hIcon
                            visible: modelData.icon !== undefined && modelData.icon !== ""
                            text: modelData.icon ?? ""
                            font.family: Config.Appearance.font.family.material
                            font.pixelSize: Math.round(16 * localScale)
                            anchors.verticalCenter: parent.verticalCenter
                            color: hTab.isActive
                                ? Config.Theme.primaryOn
                                : (hHov.hovered
                                    ? Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.85)
                                    : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.45))
                            Behavior on color {
                                ColorAnimation { duration: Config.Anim.color; easing.type: Config.Anim.globalCurve }
                            }
                        }

                        Text {
                            id: hLabel
                            visible: modelData.label !== undefined && modelData.label !== ""
                            text: modelData.label ?? ""
                            font.family: Config.Appearance.font.family.sans
                            font.pixelSize: Math.round(12 * localScale)
                            font.weight: hTab.isActive ? Font.Medium : Font.Normal
                            anchors.verticalCenter: parent.verticalCenter
                            color: hTab.isActive
                                ? Config.Theme.primaryOn
                                : (hHov.hovered
                                    ? Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.85)
                                    : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.45))
                            Behavior on color {
                                ColorAnimation { duration: Config.Anim.color; easing.type: Config.Anim.globalCurve }
                            }
                        }
                    }

                    HoverHandler {
                        id: hHov
                        cursorShape: Qt.PointingHandCursor
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.pageChanged(hTab.modelData.key)
                    }
                }
            }
        }
    }

    // Bottom divider
    Rectangle {
        visible: root.orientation === "horizontal" && root.divider
        anchors.bottom: parent.bottom
        anchors.left:   parent.left
        anchors.right:  parent.right
        height:         1
        color:          Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.08)
    }

    // ── VERTICAL layout — Column ──────────────────────────────────────────────
    Item {
        id: vContainer
        anchors.centerIn: parent
        visible: root.orientation === "vertical"
        width:   root.width
        height:  root.height

        readonly property int tabH: Math.round(52 * localScale)
        readonly property real vSpacing: (root.model && root.model.length > 1)
            ? Math.max(0, (root.height - root.model.length * tabH) / (root.model.length - 1))
            : 0

        readonly property bool hasLabels:
            root.model &&
            root.model.length > 0 &&
            root.model[0].label !== undefined &&
            root.model[0].label !== ""

        Rectangle {
            id: vMorph
            width: parent.width
            height: vContainer.tabH
            radius: Math.round(Config.Appearance.rounding.normal * localScale)
            color: Config.Theme.primary

            property int activeIdx: {
                if (!root.model) return 0;
                for (var i = 0; i < root.model.length; ++i) {
                    if (root.model[i].key === root.currentPage) return i;
                }
                return 0;
            }

            property bool isReady: vContainer.height > 0
            property real animIdx: activeIdx

            Behavior on animIdx {
                enabled: vMorph.isReady
                NumberAnimation {
                    duration: Config.Anim.mediumFast
                    easing.type: Config.Anim.globalCurve
                }
            }

            y: animIdx * (vContainer.tabH + vContainer.vSpacing)
        }

        Column {
            id: vCol
            anchors.fill: parent
            spacing: vContainer.vSpacing

            Repeater {
                id: vRepeater
                model: root.orientation === "vertical" ? root.model : []

                delegate: Item {
                    id: vTab
                    required property var modelData
                    required property int index

                    readonly property bool isActive: root.currentPage === modelData.key

                    width:  vCol.width
                    height: vContainer.tabH

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.pageChanged(vTab.modelData.key)
                    }

                    // Hover background
                    Rectangle {
                        anchors.fill: parent
                        radius: Math.round(Config.Appearance.rounding.normal * localScale)
                        color: !vTab.isActive && vHov.hovered
                            ? Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.08)
                            : "transparent"
                        Behavior on color {
                            ColorAnimation { duration: Config.Anim.fast; easing.type: Config.Anim.globalCurve }
                        }
                    }

                    // Icon-only (no label)
                    Text {
                        visible: !vContainer.hasLabels
                        anchors.centerIn: parent
                        text: modelData.icon ?? ""
                        font.family: Config.Appearance.font.family.material
                        font.pixelSize: Math.round(18 * localScale)
                        color: vTab.isActive
                            ? Config.Theme.primaryOn
                            : (vHov.hovered
                                ? Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.85)
                                : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.50))
                        Behavior on color {
                            ColorAnimation { duration: Config.Anim.color; easing.type: Config.Anim.globalCurve }
                        }
                    }

                    // Optional Switch
                    Rectangle {
                        id: switchTrack
                        visible: modelData.hasSwitch === true
                        anchors {
                            right: parent.right
                            rightMargin: Math.round(16 * localScale)
                            verticalCenter: parent.verticalCenter
                        }
                        width: Math.round(28 * localScale)
                        height: Math.round(16 * localScale)
                        radius: height / 2

                        readonly property bool isChecked: Boolean(root.switchStates && root.switchStates[vTab.modelData.key])

                        color: isChecked
                            ? Config.Theme.primary
                            : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.20)
                        Behavior on color {
                            ColorAnimation { duration: Config.Anim.fast; easing.type: Config.Anim.globalCurve }
                        }

                        border.color: isChecked
                            ? Qt.darker(Config.Theme.primary, 1.2)
                            : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.30)
                        border.width: Math.max(1, Math.round(1 * localScale))

                        Rectangle {
                            width: Math.round(12 * localScale)
                            height: Math.round(12 * localScale)
                            radius: width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            x: switchTrack.isChecked
                                ? (parent.width - width - Math.round(2 * localScale))
                                : Math.round(2 * localScale)

                            Behavior on x {
                                NumberAnimation {
                                    duration: Config.Anim.fast
                                    easing.type: Config.Anim.globalCurve
                                }
                            }
                            color: "white"
                        }

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -10
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.pageChanged(vTab.modelData.key);
                                var newState = !(root.switchStates && root.switchStates[vTab.modelData.key]);
                                root.switchToggled(vTab.modelData.key, newState);
                            }
                        }
                    }

                    // Icon + label row
                    Row {
                        visible: vContainer.hasLabels
                        anchors {
                            left:           parent.left
                            leftMargin:     Math.round(16 * localScale)
                            verticalCenter: parent.verticalCenter
                        }
                        spacing: Math.round(12 * localScale)

                        Text {
                            text: modelData.icon ?? ""
                            font.family: Config.Appearance.font.family.material
                            font.pixelSize: Math.round(16 * localScale)
                            anchors.verticalCenter: parent.verticalCenter
                            color: vTab.isActive
                                ? Config.Theme.primaryOn
                                : (vHov.hovered
                                    ? Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.85)
                                    : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.50))
                            Behavior on color {
                                ColorAnimation { duration: Config.Anim.color; easing.type: Config.Anim.globalCurve }
                            }
                        }

                        Text {
                            text: modelData.label ?? ""
                            font.family: Config.Appearance.font.family.sans
                            font.pixelSize: Math.round(12 * localScale)
                            font.weight: vTab.isActive ? Font.Medium : Font.Normal
                            anchors.verticalCenter: parent.verticalCenter
                            color: vTab.isActive
                                ? Config.Theme.primaryOn
                                : (vHov.hovered
                                    ? Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.85)
                                    : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.50))
                            Behavior on color {
                                ColorAnimation { duration: Config.Anim.color; easing.type: Config.Anim.globalCurve }
                            }
                        }
                    }

                    HoverHandler {
                        id: vHov
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }
        }
    }
}
