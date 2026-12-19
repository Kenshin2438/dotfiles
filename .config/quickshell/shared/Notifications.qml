pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    readonly property var tracked: server.trackedNotifications.values
    signal openPanelRequested()

    function receivedTime(notification: Notification): string {
        return notification ? timesById[notification.id] ?? "" : "";
    }

    function setReceivedTime(id: string, timestamp: string): void {
        if (timestamp)
            timesById[id] = timestamp;
        else
            delete timesById[id];
        times.serialized = JSON.stringify(timesById);
    }

    // A JavaScript object cannot be transferred to the new QML engine on reload.
    readonly property var timesById: JSON.parse(times.serialized)

    PersistentProperties {
        id: times
        reloadableId: "notification-times"
        property string serialized: "{}"
    }

    NotificationServer {
        id: server

        actionsSupported: true
        persistenceSupported: true
        keepOnReload: true
        onNotification: notification => {
            const id = notification.id;
            if (!notification.lastGeneration)
                root.setReceivedTime(id, Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm"));
            notification.closed.connect(() => root.setReceivedTime(id, ""));
            notification.tracked = true;
        }
    }
}
