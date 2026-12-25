pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.bar.activeWindow
import qs.bar.audioIndicator
import qs.bar.batteryIndicator
import qs.bar.clock
import qs.bar.media
import qs.bar.networkIndicator
import qs.bar.notificationIndicator
import qs.bar.resources
import qs.bar.sysTray
import qs.bar.workspaces
import qs.shared
import qs.shared.components

Scope {
    id: root

    property bool shown: true

    IpcHandler {
        target: "bar"
        function toggle(): void { root.shown = !root.shown; }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: panel

            required property ShellScreen modelData

            screen: modelData
            visible: root.shown
            anchors.top: true
            anchors.left: true
            anchors.right: true
            implicitHeight: Appearance.barHeight
            color: Appearance.colSurface
            WlrLayershell.namespace: "quickshell:bar"

            RowLayout {
                anchors.left: parent.left
                anchors.right: center.left
                anchors.margins: Appearance.barSpacing
                anchors.verticalCenter: parent.verticalCenter
                spacing: Appearance.barSpacing

                ActiveWindow {
                    screen: panel.screen
                    Layout.fillWidth: true
                    Layout.preferredWidth: 0
                }

                MediaWidget {}
            }

            BarGroup {
                id: center
                anchors.centerIn: parent
                horizontalPadding: Appearance.spaceMedium

                Workspaces {
                    screen: panel.screen
                    workspaceButtonWidth: 26
                }
            }

            RowLayout {
                anchors.left: center.right
                anchors.right: parent.right
                anchors.margins: Appearance.barSpacing
                anchors.verticalCenter: parent.verticalCenter
                spacing: Appearance.barSpacing

                BarGroup {
                    ClockWidget {}
                    BatteryIndicator {}
                    NotificationIndicator {}
                }

                Item { Layout.fillWidth: true }

                BarGroup {
                    visible: tray.hasItems

                    SysTray {
                        id: tray
                        spacing: Appearance.spaceMedium + Appearance.spaceSmall
                    }
                }

                BarGroup {
                    NetworkIndicator {}
                    AudioIndicator {
                        available: Volume.available
                        muted: Volume.muted
                        percentage: Volume.percentage
                    }
                }
                Resources {}
            }
        }
    }
}
