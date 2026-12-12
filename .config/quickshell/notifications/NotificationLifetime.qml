pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Scope {
    id: lifetime

    required property Notification notification
    readonly property bool showing: state.showing

    QtObject {
        id: state
        property bool showing: !lifetime.notification.lastGeneration

        function present(): void {
            showing = true;
            if (timeout.running) timeout.restart();
        }
    }

    Connections {
        target: lifetime.notification
        function onSummaryChanged() { state.present(); }
        function onBodyChanged() { state.present(); }
    }

    Timer {
        id: timeout
        readonly property Notification message: lifetime.notification
        // Quickshell passes the D-Bus timeout through in milliseconds.
        interval: message.expireTimeout > 0 ? message.expireTimeout
            : message.urgency === NotificationUrgency.Low ? 3000 : 5000
        running: state.showing && message.expireTimeout !== 0 && message.urgency !== NotificationUrgency.Critical
        onTriggered: {
            state.showing = false;
            if (message.transient) message.expire();
        }
    }
}
