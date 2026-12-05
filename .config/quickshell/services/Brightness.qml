pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int percentage: 0
    signal changed()

    Process {
        running: true
        command: ["stdbuf", "-oL", "udevadm", "monitor", "--kernel", "--subsystem-match=backlight"]
        stdout: SplitParser {
            onRead: line => {
                const device = line.match(/^KERNEL\[[^\]]+\]\s+change\s+\S*\/([^/\s]+)\s+\(backlight\)$/)?.[1];
                if (device) {
                    refresh.device = device;
                    refresh.start();
                }
            }
        }
    }

    Timer {
        id: refresh
        property string device
        interval: 40
        onTriggered: {
            if (reader.running) {
                restart();
                return;
            }
            reader.command = ["brightnessctl", "-c", "backlight", "-d", device, "-e4", "-m", "info"];
            reader.running = true;
        }
    }

    Process {
        id: reader
        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim().split(",")[3]?.match(/^(\d{1,3})%$/)?.[1];
                if (value === undefined || Number(value) > 100)
                    return;
                root.percentage = Number(value);
                root.changed();
            }
        }
    }
}
