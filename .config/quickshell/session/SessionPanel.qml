pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.shared.components

OverlayPanel {
    id: panel

    signal lockRequested(bool suspendAfterLock)

    target: "session"
    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true

    content: SessionMenu {
        onDismissed: panel.close()
        onChosen: action => {
            switch (action) {
            case "lock": case "suspend": panel.lockRequested(action === "suspend"); break;
            case "logout": Quickshell.execDetached(["uwsm", "stop"]); break;
            case "reboot": Quickshell.execDetached(["systemctl", "reboot"]); break;
            case "poweroff": Quickshell.execDetached(["systemctl", "poweroff"]); break;
            }
            panel.close();
        }
    }
}
