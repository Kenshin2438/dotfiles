pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root

    property var windowList: []
    property var activeWorkspace: null
    property var monitors: []

    function biggestWindowForWorkspace(workspaceId) {
        let largest = null;
        let largestArea = 0;
        for (const window of windowList) {
            if (window.workspace.id !== workspaceId)
                continue;
            const windowArea = (window.size?.[0] ?? 0) * (window.size?.[1] ?? 0);
            if (windowArea > largestArea) {
                largest = window;
                largestArea = windowArea;
            }
        }
        return largest;
    }

    Timer {
        id: refreshTimer
        interval: 50
        onTriggered: {
            clients.running = true;
            workspaceQuery.running = true;
            monitorQuery.running = true;
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (!["openlayer", "closelayer", "screencast"].includes(event.name))
                refreshTimer.restart();
        }
    }

    Component.onCompleted: refreshTimer.restart()

    Process {
        id: clients
        command: ["hyprctl", "-j", "clients"]
        stdout: StdioCollector {
            onStreamFinished: root.windowList = JSON.parse(text)
        }
    }

    Process {
        id: workspaceQuery
        command: ["hyprctl", "-j", "activeworkspace"]
        stdout: StdioCollector {
            onStreamFinished: root.activeWorkspace = JSON.parse(text)
        }
    }

    Process {
        id: monitorQuery
        command: ["hyprctl", "-j", "monitors"]
        stdout: StdioCollector {
            onStreamFinished: root.monitors = JSON.parse(text)
        }
    }
}
