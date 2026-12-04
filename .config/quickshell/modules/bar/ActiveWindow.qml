import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.modules.common
import qs.modules.common.widgets
import qs.services

Column {
    id: root
    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property int workspaceId: monitor?.activeWorkspace?.id ?? 1
    readonly property HyprlandToplevel focused: Hyprland.activeToplevel?.monitor === monitor ? Hyprland.activeToplevel : null
    readonly property var client: focused
        ? (HyprlandData.windowList.find(window => window.address === `0x${focused.address}`) ?? focused.lastIpcObject)
        : HyprlandData.biggestWindowForWorkspace(workspaceId)

    StyledText {
        width: root.width
        text: root.client?.class || root.focused?.wayland?.appId || "Desktop"
        color: Appearance.colOnSurfaceVariant
        font.pixelSize: Appearance.textSmall
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    StyledText {
        width: root.width
        text: root.focused?.title || root.client?.title || `Workspace ${root.workspaceId}`
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
}
