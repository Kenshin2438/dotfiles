import Quickshell

Scope {
    readonly property int count: NotificationQueue.pending.length
    readonly property bool panelOpen: panel.visible

    function toggle(screen: ShellScreen): void {
        panel.toggle(screen);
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
