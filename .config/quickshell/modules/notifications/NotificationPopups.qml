pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs.modules.common
import qs.services

PanelWindow {
    id: popups

    readonly property ShellScreen targetScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
        ?? Quickshell.screens[0] ?? null

    screen: targetScreen
    visible: targetScreen !== null && NotificationQueue.visibleNotifications.length > 0
    anchors.top: true
    anchors.right: true
    margins.top: Appearance.barHeight + Appearance.spaceLarge
    margins.right: Appearance.spaceLarge
    implicitWidth: 344
    implicitHeight: Math.max(1, stack.implicitHeight)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell:notifications"

    Column {
        id: stack
        width: parent.width
        spacing: Appearance.spaceLarge

        Repeater {
            model: NotificationQueue.visibleNotifications

            NotificationCard {
                required property Notification modelData
                width: stack.width
                notification: modelData
                onDismissRequested: NotificationQueue.dismiss(modelData)
            }
        }
    }
}
