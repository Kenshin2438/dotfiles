//@ pragma IconTheme Papirus
//@ pragma UseQApplication
//@ pragma Env FONTCONFIG_FILE = ~/.config/quickshell/fonts.conf

import Quickshell
import qs.bar
import qs.clipboard
import qs.launcher
import qs.notifications
import qs.osd
import qs.session
import qs.shared.components

ShellRoot {
    Wallpaper { id: wallpaper }
    AppLauncher {}
    Osd {}
    Clipboard {}
    NotificationCenter {}
    Bar {}

    SessionLock {
        id: screenLock
        wallpaperPath: wallpaper.wallpaperPath
        onLockedChanged: {
            if (locked) {
                session.close();
            }
        }
    }
    SessionPanel {
        id: session
        onLockRequested: suspendAfterLock => screenLock.lock(suspendAfterLock)
    }
}
