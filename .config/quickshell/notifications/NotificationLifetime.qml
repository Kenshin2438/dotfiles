pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Scope {
    id: lifetime

    required property Notification notification
    required property bool presented
    readonly property bool eligible: state.eligible

    QtObject {
        id: state
        property bool eligible: !lifetime.notification.lastGeneration

        function refreshPopup(): void {
            eligible = true;
            timeout.reset();
        }
    }

    Connections {
        target: lifetime.notification
        function onSummaryChanged() { state.refreshPopup(); }
        function onBodyChanged() { state.refreshPopup(); }
    }

    Timer {
        id: timeout
        readonly property Notification message: lifetime.notification
        // Quickshell passes the D-Bus timeout through in milliseconds.
        readonly property int duration: message.expireTimeout === 0 || message.urgency === NotificationUrgency.Critical
            ? 0
            : message.expireTimeout > 0 ? message.expireTimeout
            : message.urgency === NotificationUrgency.Low ? 3000 : 5000
        readonly property bool counting: lifetime.presented && duration > 0
        property double deadline: 0

        function resume(): void {
            deadline = Date.now() + interval;
            start();
        }

        function reset(): void {
            stop();
            interval = duration;
            if (counting) resume();
        }

        Component.onCompleted: reset()
        onDurationChanged: reset()
        onCountingChanged: {
            if (counting) resume();
            else if (running) {
                stop();
                interval = Math.min(interval, Math.max(0, deadline - Date.now()));
            }
        }
        onTriggered: {
            state.eligible = false;
            if (message.transient) message.expire();
        }
    }
}
