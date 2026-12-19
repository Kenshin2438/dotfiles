pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.shared

Scope {
    id: root

    required property string wallpaperPath
    readonly property bool locked: state.locked
    property bool suspendPending: false
    property string failure: ""

    // Preserve the lock request across QML reloads, never the password.
    PersistentProperties {
        id: state
        reloadableId: "session-lock-state"
        property bool locked: false
    }

    function lock(suspendAfterLock: bool): void {
        if (session.locked)
            return;
        if (!pam.start()) {
            Quickshell.execDetached(["notify-send", "Lock failed", "Could not start system authentication."]);
            return;
        }
        failure = "";
        suspendPending = suspendAfterLock;
        state.locked = true;
        Qt.callLater(checkLock);
    }

    function checkLock(): void {
        if (session.locked)
            return;
        suspendPending = false;
        if (pam.active)
            pam.abort();
        pam.submitted = false;
        pam.pendingPassword = "";
        if (state.locked) {
            state.locked = false;
            Quickshell.execDetached(["notify-send", "Lock failed", "The compositor declined the lock request."]);
        }
    }

    IpcHandler {
        target: "lock"
        function activate(): void { root.lock(false); }
    }

    PamContext {
        id: pam
        config: "system-auth"
        property string pendingPassword: ""
        property bool submitted: false

        function submit(password: string): void {
            if (!session.secure || submitted || !password)
                return;
            root.failure = "";
            pendingPassword = password;
            if (active)
                answerPrompt();
            else if (!start()) {
                pendingPassword = "";
                root.failure = "Authentication unavailable";
            }
        }

        function answerPrompt(): void {
            if (!responseRequired || !pendingPassword)
                return;
            submitted = true;
            respond(pendingPassword);
            pendingPassword = "";
        }

        onPamMessage: {
            if (!responseRequired)
                return;
            if (responseVisible || submitted) {
                abort();
                pendingPassword = "";
                submitted = false;
                root.failure = "Unsupported authentication prompt";
                return;
            }
            answerPrompt();
        }
        onCompleted: result => {
            const verified = submitted && result === PamResult.Success;
            pendingPassword = "";
            submitted = false;
            if (verified) {
                state.locked = false;
                return;
            }
            root.failure = result === PamResult.Error ? "Authentication unavailable" : "Authentication failed";
        }
    }

    WlSessionLock {
        id: session
        reloadableId: "session-lock"
        locked: state.locked

        onSecureChanged: {
            if (!secure) {
                Qt.callLater(root.checkLock);
                return;
            }
            // Wait for the compositor to cover every output before going to sleep.
            if (root.suspendPending) {
                root.suspendPending = false;
                Quickshell.execDetached(["systemctl", "suspend"]);
            }
        }

        WlSessionLockSurface {
            color: Appearance.colBackground
            LockPage {
                anchors.fill: parent
                wallpaperPath: root.wallpaperPath
                busy: !session.secure || pam.submitted || pam.pendingPassword.length > 0
                failure: root.failure
                onSubmitted: password => pam.submit(password)
            }
        }
    }
}
