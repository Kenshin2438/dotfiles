pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland
import qs.shared
import qs.shared.components

OverlayPanel {
    id: panel

    target: "overview"
    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true

    content: WorkspaceGrid {
        readonly property HyprlandMonitor monitor: panel.targetScreen ? Hyprland.monitorFor(panel.targetScreen) : null

        // Moving or resizing a window does not always produce an IPC event.
        Component.onCompleted: HyprlandData.refresh()
        activeWorkspace: monitor?.activeWorkspace?.id ?? 1
        activeSpecialWorkspace: monitor?.lastIpcObject.specialWorkspace?.name ?? ""
        onDismissed: panel.close()
        onWorkspaceChosen: workspace => {
            Hyprland.dispatch(`hl.dsp.focus({ workspace = "${workspace}" })`);
            panel.close();
        }
        onWindowChosen: address => {
            Hyprland.dispatch(`hl.dsp.focus({ window = "address:${address}" })`);
            panel.close();
        }
        onWindowMoved: (address, workspace) => {
            Hyprland.dispatch(`hl.dsp.window.move({ window = "address:${address}", workspace = "${workspace}", follow = false })`);
        }
    }
}
