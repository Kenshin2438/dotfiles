pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    function refresh(): void {
        Hyprland.refreshToplevels();
        Hyprland.refreshMonitors();
    }

    // A move event can change the live workspace before the new geometry arrives.
    readonly property var windowsByWorkspace: {
        const groups = {};
        for (const toplevel of Hyprland.toplevels.values) {
            const client = toplevel.lastIpcObject;
            const workspaceName = client.workspace?.name;
            if (!workspaceName || !client.mapped || client.hidden)
                continue;
            if (!groups[workspaceName])
                groups[workspaceName] = [];
            groups[workspaceName].push(toplevel);
        }
        return groups;
    }

    function biggestWindowForWorkspace(workspaceId: int): var {
        let largest = null;
        let largestArea = 0;
        for (const toplevel of windowsByWorkspace[workspaceId] ?? []) {
            const client = toplevel.lastIpcObject;
            const [width, height] = client.size ?? [0, 0];
            const area = width * height;
            if (area > largestArea) {
                largest = client;
                largestArea = area;
            }
        }
        return largest;
    }

    Timer {
        id: refreshTimer
        interval: 50
        running: true
        onTriggered: root.refresh()
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "custom" && event.data.startsWith("keyboard-lock,"))
                return;
            if (!["openlayer", "closelayer", "screencast"].includes(event.name))
                refreshTimer.start();
        }
    }
}
