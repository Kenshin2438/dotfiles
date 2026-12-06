pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtQml.Models
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    readonly property var visibleNotifications: Array.from(server.trackedNotifications.values).slice(-3).reverse()

    function dismiss(notification: Notification): void {
        notification?.dismiss();
    }

    NotificationServer {
        id: server

        actionsSupported: true
        keepOnReload: false
        onNotification: notification => notification.tracked = true
    }

    Instantiator {
        model: server.trackedNotifications

        delegate: Timer {
            required property Notification modelData
            readonly property string summary: modelData.summary
            readonly property string body: modelData.body

            // Quickshell exposes the D-Bus timeout as milliseconds despite the docs saying seconds.
            interval: modelData.expireTimeout > 0 ? modelData.expireTimeout
                : modelData.urgency === NotificationUrgency.Low ? 3000 : 5000
            running: modelData.expireTimeout !== 0 && modelData.urgency !== NotificationUrgency.Critical
            onSummaryChanged: if (running) restart()
            onBodyChanged: if (running) restart()
            onTriggered: modelData.expire()
        }
    }
}
