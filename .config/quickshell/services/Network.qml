pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property string materialSymbol: status.icon

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: status.running = true
    }

    Process {
        id: status
        property string icon: "signal_wifi_off"

        // Parse English status values from nmcli.
        environment: ({ LANG: "C", LC_ALL: "C" })
        command: ["nmcli", "-t", "-f", "TYPE,STATE", "device", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                const states = text.trim().split("\n");
                if (states.includes("ethernet:connected"))
                    status.icon = "lan";
                else if (states.includes("wifi:connected"))
                    status.icon = "signal_wifi_4_bar";
                else if (states.some(line => line.startsWith("wifi:connecting")))
                    status.icon = "signal_wifi_statusbar_not_connected";
                else
                    status.icon = "signal_wifi_off";
            }
        }
    }
}
