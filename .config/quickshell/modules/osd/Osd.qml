pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.modules.common
import qs.modules.common.widgets
import qs.services

PanelWindow {
    id: osd

    readonly property ShellScreen targetScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
        ?? Quickshell.screens[0] ?? null
    property bool shown: false
    property string symbol: "light_mode"
    property int percentage: 0
    property bool muted: false

    function present(icon: string, level: int, isMuted: bool) {
        symbol = icon;
        muted = isMuted;
        percentage = level;
        shown = true;
        hideTimer.restart();
    }

    screen: targetScreen
    visible: targetScreen !== null && shown
    anchors.top: true
    margins.top: Appearance.barHeight + Appearance.spaceLarge
    implicitWidth: 216
    implicitHeight: Appearance.barHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:level-osd"
    mask: Region {}

    Connections {
        target: Brightness
        function onChanged() {
            osd.present("light_mode", Brightness.percentage, false);
        }
    }

    Connections {
        target: Volume
        function onChanged() {
            osd.present(Volume.muted ? "volume_off" : "volume_up", Volume.percentage, Volume.muted);
        }
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: osd.shown = false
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
                text: osd.symbol
                font.family: Appearance.iconFont
                font.pixelSize: Appearance.iconMedium
                color: Appearance.colPrimary
            }
            Pill {
                id: track
                Layout.fillWidth: true
                implicitHeight: Appearance.spaceLarge
                color: Appearance.colSurfaceContainerHighest

                Pill {
                    visible: !osd.muted
                    width: track.width * Math.max(0, Math.min(100, osd.percentage)) / 100
                    height: track.height
                    color: Appearance.colPrimary

                    Behavior on width {
                        enabled: osd.visible
                        SmoothNumberAnimation {}
                    }
                }
            }
            StyledText {
                Layout.preferredWidth: Math.max(4 * Appearance.textMedium, implicitWidth)
                horizontalAlignment: Text.AlignRight
                text: osd.muted ? "Muted" : `${osd.percentage}%`
            }
        }
    }
}
