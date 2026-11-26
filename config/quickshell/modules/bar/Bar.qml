// Bar.qml
import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../widgets" as Widgets
import "../../config" as Config
import "../../services" as Services

PanelWindow {
    id: root
    anchors.top: true
    anchors.left: true
    anchors.bottom: true
    implicitWidth: 35
    color: "transparent"

    Rectangle {
        id: barBackground
        width: parent.width
        height: parent.height
        topLeftRadius: Config.Appearance.rounding.large
        bottomLeftRadius: Config.Appearance.rounding.large
        color: Config.Theme.surfaceLayer(Config.Theme.background, 0)

        ColumnLayout {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: activeWindowPill.top
            spacing: 10

            Widgets.Pill {
                Layout.alignment: Qt.AlignHCenter
                radius: Config.Appearance.rounding.normal
                Workspaces {}
            }

            Item {
                Layout.fillHeight: true
            }
        }

        Widgets.Pill {
            id: activeWindowPill
            anchors.centerIn: parent
            color: "transparent"
            topRightRadius: Config.Appearance.rounding.normal
            bottomRightRadius: Config.Appearance.rounding.normal

            ActiveWindow {}
        }

        ColumnLayout {
            anchors.top: activeWindowPill.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: Config.Appearance.spacing.smaller

            Item {
                Layout.fillHeight: true
            }

            Widgets.Pill {
                Layout.alignment: Qt.AlignHCenter
                color: "transparent"
                cornerRadius: Config.Appearance.rounding.full
                Clock {}
            }

            // StatusIcons pill – Caelestia style
            Rectangle {
                id: statusIconsPill
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: Math.max(0, barBackground.width - 8)
                implicitHeight: statusColumn.implicitHeight + Config.Appearance.padding.normal * 2
                radius: Config.Appearance.rounding.full
                color: Config.Theme.surfaceLayer(Config.Theme.surfaceContainer, 1)

                Behavior on color { Widgets.ColorAnim {} }

                ColumnLayout {
                    id: statusColumn
                    anchors.centerIn: parent
                    spacing: Config.Appearance.spacing.smaller

                    Wifi {
                        Layout.alignment: Qt.AlignHCenter
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (Services.ShellState.visible && Services.ShellState.active === "wifi") {
                                    Services.ShellState._hide();
                                } else {
                                    Services.ShellState._show("wifi", 450, 560);
                                }
                            }
                        }
                    }

                    Bluetooth {
                        Layout.alignment: Qt.AlignHCenter
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (Services.ShellState.visible && Services.ShellState.active === "bt") {
                                    Services.ShellState._hide();
                                } else {
                                    Services.ShellState._show("bt", 450, 560);
                                }
                            }
                        }
                    }

                    Battery {
                        Layout.alignment: Qt.AlignHCenter
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (Services.ShellState.visible && Services.ShellState.active === "battery") {
                                    Services.ShellState._hide();
                                } else {
                                    Services.ShellState._show("battery", 340, 180);
                                }
                            }
                        }
                    }
                }
            }

            // Power button – Caelestia style
            Rectangle {
                id: powerButton
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: Config.Appearance.padding.normal
                implicitWidth: Math.max(0, barBackground.width - 8)
                implicitHeight: implicitWidth
                radius: Config.Appearance.rounding.full
                color: powerHover.hovered
                    ? Qt.rgba(Config.Theme.error.r, Config.Theme.error.g, Config.Theme.error.b, 0.14)
                    : "transparent"

                Behavior on color { Widgets.ColorAnim {} }

                HoverHandler {
                    id: powerHover
                    cursorShape: Qt.PointingHandCursor
                }

                Widgets.MaterialIcon {
                    anchors.centerIn: parent
                    text: "power_settings_new"
                    color: Config.Theme.error
                    font.pixelSize: Config.Appearance.font.size.larger
                    font.bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (Services.ShellState.visible && Services.ShellState.active === "session") {
                            Services.ShellState._hide();
                        } else {
                            Services.ShellState._show("session", 96, 270);
                        }
                    }
                }
            }
        }
    }
}
