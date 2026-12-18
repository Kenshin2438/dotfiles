pragma ComponentBehavior: Bound

import QtQuick
import qs.shared

OsdWindow {
    id: osd

    property int percentage: 0
    property bool muted: false

    function presentLevel(symbol: string, value: int, isMuted: bool): void {
        percentage = value;
        muted = isMuted;
        present(symbol, level);
    }

    Connections {
        target: Brightness
        function onChanged() { osd.presentLevel("light_mode", Brightness.percentage, false); }
    }

    Connections {
        target: Volume
        function onChanged() {
            osd.presentLevel(Volume.muted ? "volume_off" : "volume_up", Volume.percentage, Volume.muted);
        }
    }

    Component {
        id: level
        LevelOsd {
            percentage: osd.percentage
            muted: osd.muted
        }
    }

    KeyboardLockOsd {
        window: osd
        key: "caps_lock"
        symbol: "keyboard_capslock"
        label: "Caps Lock"
    }

    KeyboardLockOsd {
        window: osd
        key: "num_lock"
        symbol: "dialpad"
        label: "Num Lock"
    }
}
