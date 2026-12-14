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
        notifications: NotificationQueue.pending
        onClearRequested: NotificationQueue.dismissAll()
    }

    NotificationPopups {
        notifications: panel.visible ? [] : NotificationQueue.popups
    }
}
