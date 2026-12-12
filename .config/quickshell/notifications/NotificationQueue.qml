pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.Notifications

Singleton {
    readonly property var pending: Array.from(server.trackedNotifications.values).reverse()
    readonly property var popups: {
        const showing = new Set(lifetimes.instances.filter(item => item.showing).map(item => item.notification));
        return pending.filter(notification => showing.has(notification));
    }

    function dismissAll(): void {
        for (const notification of pending)
            notification.dismiss();
    }

    NotificationServer {
        id: server

        actionsSupported: true
        persistenceSupported: true
        keepOnReload: true
        onNotification: notification => notification.tracked = true
    }

    Variants {
        id: lifetimes
        model: server.trackedNotifications.values

        NotificationLifetime {
            required property Notification modelData
            notification: modelData
        }
    }
}
