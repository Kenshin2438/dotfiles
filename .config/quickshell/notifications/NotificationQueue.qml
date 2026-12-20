pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.Notifications
import qs.shared

Scope {
    id: queue

    required property bool popupsEnabled
    readonly property var visiblePopups: {
        if (!popupsEnabled) return [];
        // Variants appends new instances in receipt order.
        return lifetimes.instances.filter(item => item.eligible)
            .slice(-3).reverse().map(item => item.notification);
    }

    Variants {
        id: lifetimes
        model: Notifications.tracked

        NotificationLifetime {
            required property Notification modelData
            notification: modelData
            presented: queue.visiblePopups.includes(modelData)
        }
    }
}
