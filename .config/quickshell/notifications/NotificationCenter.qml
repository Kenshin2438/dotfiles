import QtQuick
import Quickshell
import qs.shared

Scope {
    Connections {
        target: Notifications
        function onOpenPanelRequested() { panel.open(null); }
    }

    NotificationPanel {
        id: panel
        notifications: Notifications.history
        onClearRequested: Notifications.dismissHistory()
    }

    NotificationQueue {
        id: queue
        popupsEnabled: !panel.visible && popups.targetScreen !== null
    }

    NotificationPopups {
        id: popups
        notifications: queue.visiblePopups
    }
}
