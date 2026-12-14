pragma Singleton

import Quickshell
import Quickshell.Services.Notifications

Singleton {
    readonly property var tracked: server.trackedNotifications.values
    signal openPanelRequested()

    NotificationServer {
        id: server

        actionsSupported: true
        persistenceSupported: true
        keepOnReload: true
        onNotification: notification => notification.tracked = true
    }
}
