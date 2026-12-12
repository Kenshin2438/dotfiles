pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: panel

    required property string target
    required property Component content
    property ShellScreen targetScreen: null

    function open(screen: ShellScreen): void {
        targetScreen = screen ?? Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
            ?? Quickshell.screens[0] ?? null;
    }

    function close(): void {
        targetScreen = null;
    }

    function toggle(screen: ShellScreen): void {
        if (visible && (!screen || screen === targetScreen)) close();
        else open(screen);
    }

    screen: targetScreen
    visible: targetScreen !== null
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:" + target
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    IpcHandler {
        target: panel.target
        function open(): void { if (!panel.visible) panel.open(null); }
        function close(): void { panel.close(); }
        function toggle(): void { panel.toggle(null); }
    }

    HyprlandFocusGrab {
        windows: [panel]
        // Let layer-shell establish keyboard focus before grabbing outside clicks.
        active: panel.visible && loader.Window.active
        onCleared: panel.close()
    }

    Loader {
        id: loader
        anchors.fill: parent
        active: panel.visible
        focus: true
        sourceComponent: panel.content
        Keys.onEscapePressed: panel.close()
    }
}
