pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property string label: status.label

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: status.running = true
    }

    Process {
        id: status
        property string label: "Offline"

        // Ask the kernel which interface and local address it would use. This sends no packets.
        command: ["sh", "-c", "ip -j -4 route get 1.1.1.1 2>/dev/null"
            + " || ip -j -6 route get 2606:4700:4700::1111 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const route = JSON.parse(text || "[]")[0];
                    const address = route?.prefsrc ?? route?.src;
                    status.label = route?.dev && address ? `${route.dev} ${address}` : "Offline";
                } catch (error) {
                    status.label = "Offline";
                }
            }
        }
    }
}
