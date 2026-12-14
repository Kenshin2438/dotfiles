pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Singleton {
    id: root

    readonly property string device: status.route?.dev ?? ""
    readonly property string address: status.route?.prefsrc ?? status.route?.src ?? ""
    readonly property bool hasRoute: device !== "" && address !== ""
    readonly property WifiDevice wifiDevice: Networking.devices.values.find(
        adapter => adapter.name === root.device && adapter.type === DeviceType.Wifi
    ) ?? null
    readonly property string ssid: wifiDevice?.networks.values.find(network => network.connected)?.name ?? ""

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: status.running = true
    }

    Process {
        id: status
        property var route: null

        // Ask the kernel which interface and local address it would use. This sends no packets.
        command: ["sh", "-c", "ip -j -4 route get 1.1.1.1 2>/dev/null"
            + " || ip -j -6 route get 2606:4700:4700::1111 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    status.route = JSON.parse(text || "[]")[0] ?? null;
                } catch (error) {
                    status.route = null;
                }
            }
        }
    }
}
