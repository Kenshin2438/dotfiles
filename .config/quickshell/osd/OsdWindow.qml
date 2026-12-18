pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.shared
import qs.shared.components

PanelWindow {
    readonly property ShellScreen targetScreen: Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name)
        ?? Quickshell.screens[0] ?? null

    function present(symbol: string, content: Component): void {
        icon.text = symbol;
        loader.sourceComponent = content;
        hideTimer.restart();
    }

    screen: targetScreen
    visible: targetScreen !== null && loader.sourceComponent !== null
    anchors.top: true
    margins.top: Appearance.barHeight + Appearance.spaceLarge
    implicitWidth: 216
    implicitHeight: 36
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:osd"
    mask: Region {}

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: loader.sourceComponent = null
    }

    Pill {
        anchors.fill: parent
        color: Appearance.colSurfaceContainerHigh
        border.color: Appearance.colOutlineVariant

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Appearance.spaceLarge * 2
            anchors.rightMargin: Appearance.spaceLarge * 2
            spacing: Appearance.spaceLarge

            Text {
                id: icon
                font.family: Appearance.iconFont
                font.pixelSize: Appearance.iconMedium
                color: Appearance.colPrimary
            }
            Loader {
                id: loader
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}
