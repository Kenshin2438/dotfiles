pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

Scope {
    id: lock

    required property string key
    property bool active: false
    signal toggled()

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name !== "custom") return;
            const [topic, key, state] = event.parse(3);
            if (topic !== "keyboard-lock" || key !== lock.key) return;
            if (state !== "on" && state !== "off") return;

            lock.active = state === "on";
            lock.toggled();
        }
    }
}
