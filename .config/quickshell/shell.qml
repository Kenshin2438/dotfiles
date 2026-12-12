//@ pragma IconTheme Papirus
//@ pragma UseQApplication
//@ pragma Env FONTCONFIG_FILE = ~/.config/quickshell/fonts.conf

import Quickshell
import qs.bar
import qs.clipboard
import qs.launcher
import qs.notifications
import qs.osd
import qs.shared.components

ShellRoot {
    Wallpaper {}
    AppLauncher {}
    Osd {}
    Clipboard {}
    NotificationCenter { id: notificationCenter }

    Bar {
        notificationCount: notificationCenter.count
        notificationPanelOpen: notificationCenter.panelOpen
        onNotificationsRequested: screen => notificationCenter.toggle(screen)
    }
}
