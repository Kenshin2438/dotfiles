pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.audio
import qs.bar.media
import qs.bar.resources
import qs.bar.workspaces
import qs.notifications
import qs.shared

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
            id: leftSide
            anchors.left: parent.left
            anchors.right: workspaces.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Appearance.spaceLarge
            anchors.rightMargin: Appearance.spaceMedium
            spacing: Appearance.spaceMedium

            ActiveWindow {
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                screen: panel.screen
            }

            BarGroup {
                id: resourceGroup
                Resources {}
            }
        }

        BarGroup {
            id: workspaces
            anchors.centerIn: parent
            horizontalPadding: Appearance.spaceSmall
            Workspaces { screen: panel.screen }
        }

        RowLayout {
            anchors.left: workspaces.right
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Appearance.spaceMedium
            anchors.rightMargin: Appearance.spaceLarge
            spacing: Appearance.spaceMedium

            BarGroup {
                ClockWidget {}
                BatteryIndicator {}
                AudioIndicator {
                    available: Volume.available
                    muted: Volume.muted
                    percentage: Volume.percentage
                }
                NotificationIndicator {
                    count: bar.notificationCount
                    active: bar.notificationPanelOpen
                    onActivated: bar.notificationsRequested(panel.screen)
                }
            }
            MediaWidget {}

            Item { Layout.fillWidth: true }
            BarGroup {
                visible: tray.hasItems
                SysTray {
                    id: tray
                    spacing: Appearance.spaceMedium
                }
            }
        }
    }
}
