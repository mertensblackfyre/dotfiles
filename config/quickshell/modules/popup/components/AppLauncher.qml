pragma ComponentBehavior: Bound
import Quickshell
import QtQuick
import QtQuick.Controls
import "../../../widgets" as Widgets
import "../../../config" as Config

Item {
    id: root

    signal closeRequested

    // ── State ─────────────────────────────────────────────────────────────────
    property bool   loading:  true
    property int    selIndex: -1
    property string query:    ""

    readonly property var apps: DesktopEntries.applications.values

    readonly property var filteredApps: {
        if (loading || !apps) return [];
        var q = query.toLowerCase().trim();
        if (q === "")
            return apps.slice().sort(function(a, b) { return (a.name || "").localeCompare(b.name || ""); });
        return apps.filter(function(a) {
            var an = (a.name || "").toLowerCase();
            var ad = (a.description || "").toLowerCase();
            return an.indexOf(q) !== -1 || ad.indexOf(q) !== -1;
        }).sort(function(a, b) {
            var an = (a.name || "").toLowerCase();
            var bn = (b.name || "").toLowerCase();
            var ai = an.indexOf(q);
            var bi = bn.indexOf(q);
            var rankA = ai >= 0 ? ai : 999;
            var rankB = bi >= 0 ? bi : 999;
            if (rankA !== rankB) return rankA - rankB;
            return an.localeCompare(bn);
        });
    }

    // ── Init / reset ─────────────────────────────────────────────────────────
    function _reset() {
        loading  = true;
        searchInput.text = "";
        query    = "";
        selIndex = -1;
        delayTimer.restart();
        focusTimer.restart();
    }

    Timer {
        id: delayTimer
        interval: 150
        onTriggered: {
            root.loading  = false;
            root.selIndex = root.filteredApps.length > 0 ? 0 : -1;
        }
    }

    Timer {
        id: focusTimer
        interval: 60
        onTriggered: searchInput.forceActiveFocus()
    }

    // ── Launch ────────────────────────────────────────────────────────────────
    function launch(entry) {
        entry.execute();
        root.closeRequested();
    }

    Component.onCompleted: _reset()

    // ── Layout — list on top, search bar at bottom ───────────────────────────
    Column {
        anchors.fill: parent
        anchors.margins: Config.Appearance.spacing.normal
        spacing: Config.Appearance.spacing.small

        // ── App list ──────────────────────────────────────────────────────────
        Item {
            width:  parent.width
            height: parent.height - searchBar.height - parent.spacing

            // Loading spinner
            Column {
                anchors.centerIn: parent
                spacing: 12
                visible: root.loading

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text:           "sync"
                    font.family:    Config.Appearance.font.family.material
                    font.pixelSize: 32
                    color:          Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.4)

                    RotationAnimation on rotation {
                        loops:    Animation.Infinite
                        from:     0
                        to:       360
                        duration: Config.Anim.megaSlow
                        running:  root.loading
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text:           "Initializing…"
                    color:          Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.45)
                    font.family:    Config.Appearance.font.family.sans
                    font.pixelSize: Config.Appearance.font.size.normal
                }
            }

            // Empty / no results
            Column {
                anchors.centerIn: parent
                spacing: 10
                visible: !root.loading && root.filteredApps.length === 0

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text:           root.query !== "" ? "search_off" : "apps"
                    font.family:    Config.Appearance.font.family.material
                    font.pixelSize: 32
                    color:          Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.30)
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text:           root.query !== "" ? "No results" : "No apps found"
                    color:          Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.45)
                    font.family:    Config.Appearance.font.family.sans
                    font.pixelSize: Config.Appearance.font.size.normal
                }
            }

            // App ListView
            ListView {
                id: appList
                anchors.fill:   parent
                visible:        !root.loading && root.filteredApps.length > 0
                model:          root.filteredApps
                clip:           true
                spacing:        3
                boundsBehavior: Flickable.StopAtBounds

                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                    contentItem: Rectangle {
                        implicitWidth:  3
                        implicitHeight: 40
                        radius:         width / 2
                        color:          Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.20)
                    }
                    background: Item {}
                }

                delegate: Rectangle {
                    id: appRow
                    required property var modelData
                    required property int index

                    width:  appList.width - 4
                    height: 46
                    radius: Config.Appearance.rounding.small

                    readonly property bool isSel: root.selIndex === appRow.index

                    color: isSel
                        ? Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.14)
                        : rowHov.hovered
                            ? Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.06)
                            : "transparent"
                    border.color: isSel
                        ? Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.30)
                        : "transparent"
                    border.width: 1

                    Behavior on color        { ColorAnimation { duration: Config.Anim.fast; easing.type: Config.Anim.globalCurve } }
                    Behavior on border.color { ColorAnimation { duration: Config.Anim.fast; easing.type: Config.Anim.globalCurve } }

                    Row {
                        anchors {
                            left:           parent.left;  leftMargin:  12
                            right:          parent.right; rightMargin: 12
                            verticalCenter: parent.verticalCenter
                        }
                        spacing: 12

                        // App icon with material-icon fallback
                        Item {
                            width:  28
                            height: 28
                            anchors.verticalCenter: parent.verticalCenter

                            Loader {
                                id: iconLoader
                                anchors.fill: parent
                                asynchronous: true
                                active:       true

                                sourceComponent: Image {
                                    source: {
                                        var s = appRow.modelData.icon ?? "";
                                        if (s === "") return "";
                                        if (s.startsWith("/")) return "file://" + s;
                                        return "image://icon/" + s;
                                    }
                                    fillMode:          Image.PreserveAspectFit
                                    smooth:            true
                                    sourceSize.width:  28
                                    sourceSize.height: 28
                                    onStatusChanged: {
                                        if (status === Image.Error || status === Image.Null)
                                            Qt.callLater(function() { iconLoader.active = false; });
                                    }
                                }
                            }

                            // Fallback
                            Rectangle {
                                anchors.fill: parent
                                radius:       7
                                color:        Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.18)
                                visible:      !iconLoader.active
                                            || (iconLoader.item && iconLoader.item.status !== Image.Ready)

                                Text {
                                    anchors.centerIn: parent
                                    text:           "apps"
                                    font.family:    Config.Appearance.font.family.material
                                    font.pixelSize: 16
                                    color:          Config.Theme.primary
                                }
                            }
                        }

                        // App name
                        Text {
                            width:              parent.width - 28 - parent.spacing
                            anchors.verticalCenter: parent.verticalCenter
                            text:               appRow.modelData.name
                            font.family:        Config.Appearance.font.family.sans
                            font.pixelSize:     Config.Appearance.font.size.normal
                            color:              appRow.isSel ? Config.Theme.primary : Config.Theme.surfaceOn
                            elide:              Text.ElideRight
                            Behavior on color { ColorAnimation { duration: Config.Anim.fast; easing.type: Config.Anim.globalCurve } }
                        }
                    }

                    HoverHandler {
                        id: rowHov
                        cursorShape: Qt.PointingHandCursor
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered:    root.selIndex = appRow.index
                        onClicked:    root.launch(appRow.modelData)
                    }
                }
            }
        }

        // ── Search bar (bottom) ───────────────────────────────────────────────
        Rectangle {
            id: searchBar
            width:  parent.width
            height: 44
            radius: Config.Appearance.rounding.normal
            color:  Qt.rgba(Config.Theme.surfaceContainerHigh.r,
                            Config.Theme.surfaceContainerHigh.g,
                            Config.Theme.surfaceContainerHigh.b, 0.90)
            border.color: searchInput.activeFocus
                ? Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.55)
                : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.10)
            border.width: 1
            Behavior on border.color { ColorAnimation { duration: Config.Anim.color; easing.type: Config.Anim.globalCurve } }

            MouseArea {
                anchors.fill: parent
                onClicked:    searchInput.forceActiveFocus()
            }

            Row {
                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                spacing: 10

                // Search icon
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text:           "search"
                    font.family:    Config.Appearance.font.family.material
                    font.pixelSize: 18
                    color: searchInput.activeFocus
                        ? Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.75)
                        : Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.40)
                    Behavior on color { ColorAnimation { duration: Config.Anim.color; easing.type: Config.Anim.globalCurve } }
                }

                // Input + placeholder
                Item {
                    width:  parent.width - 28 - parent.spacing
                    height: parent.height
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text:           "Search apps…"
                        font.family:    Config.Appearance.font.family.sans
                        font.pixelSize: Config.Appearance.font.size.normal
                        color:          Qt.rgba(Config.Theme.surfaceOn.r, Config.Theme.surfaceOn.g, Config.Theme.surfaceOn.b, 0.35)
                        visible:        searchInput.text === ""
                    }

                    TextInput {
                        id: searchInput
                        anchors { fill: parent; topMargin: 2; bottomMargin: 2 }
                        verticalAlignment: TextInput.AlignVCenter
                        font.family:    Config.Appearance.font.family.sans
                        font.pixelSize: Config.Appearance.font.size.normal
                        color:          Config.Theme.surfaceOn
                        selectionColor: Qt.rgba(Config.Theme.primary.r, Config.Theme.primary.g, Config.Theme.primary.b, 0.35)
                        clip:           true

                        onTextChanged: {
                            root.query    = text;
                            root.selIndex = root.filteredApps.length > 0 ? 0 : -1;
                            if (root.filteredApps.length > 0)
                                appList.positionViewAtIndex(0, ListView.Beginning);
                        }

                        Keys.onUpPressed: {
                            if (root.selIndex > 0) {
                                root.selIndex--;
                                appList.positionViewAtIndex(root.selIndex, ListView.Contain);
                            }
                        }

                        Keys.onDownPressed: {
                            if (root.selIndex < root.filteredApps.length - 1) {
                                root.selIndex++;
                                appList.positionViewAtIndex(root.selIndex, ListView.Contain);
                            }
                        }

                        Keys.onReturnPressed: {
                            if (root.selIndex >= 0 && root.selIndex < root.filteredApps.length)
                                root.launch(root.filteredApps[root.selIndex]);
                        }

                        Keys.onEscapePressed: function(event) {
                            event.accepted = true;
                            if (text !== "")
                                text = "";
                            else
                                root.closeRequested();
                        }
                    }
                }
            }
        }
    }
}
