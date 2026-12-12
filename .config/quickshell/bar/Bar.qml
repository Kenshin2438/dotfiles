pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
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

Variants {
    id: bar

    required property int notificationCount
    required property bool notificationPanelOpen
    signal notificationsRequested(ShellScreen screen)

    model: Quickshell.screens

    PanelWindow {
        id: panel

        required property ShellScreen modelData

        screen: modelData
        anchors.top: true
        anchors.left: true
        anchors.right: true
        implicitHeight: Appearance.barHeight
        exclusiveZone: Appearance.barHeight
        exclusionMode: ExclusionMode.Ignore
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
                NotificationIndicator {
                    count: bar.notificationCount
                    active: bar.notificationPanelOpen
                    onActivated: bar.notificationsRequested(panel.screen)
                }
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
