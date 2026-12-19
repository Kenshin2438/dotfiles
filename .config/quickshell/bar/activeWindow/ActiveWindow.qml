import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.shared
import qs.shared.components

Column {
    id: root
    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property int workspaceId: monitor?.activeWorkspace?.id ?? 1
    readonly property HyprlandToplevel focused: {
        const candidate = Hyprland.activeToplevel;
        const workspace = candidate?.workspace?.address;
        if (!monitor || !workspace || candidate.monitor !== monitor)
            return null;

        // The last active window can linger after switching to an empty workspace.
        const specialWorkspace = monitor.lastIpcObject.specialWorkspace;
        return workspace === monitor.activeWorkspace?.address || workspace === specialWorkspace?.address ? candidate : null;
    }
    readonly property var client: focused?.lastIpcObject ?? HyprlandData.biggestWindowForWorkspace(workspaceId)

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
