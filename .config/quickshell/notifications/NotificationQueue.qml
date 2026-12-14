pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.Notifications
import qs.shared

Singleton {
    readonly property var pending: Array.from(Notifications.tracked).reverse()
    readonly property var popups: {
        const showing = new Set(lifetimes.instances.filter(item => item.showing).map(item => item.notification));
        return pending.filter(notification => showing.has(notification));
    }

    function dismissAll(): void {
        for (const notification of pending)
            notification.dismiss();
    }

    Variants {
        id: lifetimes
        model: Notifications.tracked

        NotificationLifetime {
            required property Notification modelData
            notification: modelData
        }
    }
}
