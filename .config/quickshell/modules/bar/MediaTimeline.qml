pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.modules.common
import qs.modules.common.widgets

RowLayout {
    id: root

    required property MprisPlayer player
    required property bool monitoring
    readonly property real duration: player?.lengthSupported && player.length > 0 ? player.length : 0
    readonly property real elapsed: seek.dragPlayer ? seek.preview : monitoring && player?.positionSupported ? Math.max(0, player.position) : 0
    readonly property bool hasTimeline: duration > 0 && !!player?.positionSupported
    visible: !!player?.positionSupported || duration > 0
    spacing: Appearance.spaceLarge
    onMonitoringChanged: if (!monitoring) seek.dragPlayer = null
    onPlayerChanged: seek.dragPlayer = null

    function timestamp(seconds: real): string {
        const s = Math.floor(seconds);
        const minutes = Math.floor(s / 60);
        return (minutes >= 60 ? Math.floor(minutes / 60) + ":" + String(minutes % 60).padStart(2, "0") : minutes)
            + ":" + String(s % 60).padStart(2, "0");
    }

    Timer {
        interval: 500
        repeat: true
        running: root.monitoring && !!root.player?.isPlaying && root.player.positionSupported && !seek.dragPlayer
        onTriggered: root.player.positionChanged()
    }

    StyledText {
        objectName: "mediaElapsed"
        Layout.fillWidth: !root.hasTimeline
        text: root.player?.positionSupported ? root.timestamp(root.elapsed) : "–:––"
        font.pixelSize: Appearance.textSmall
        color: Appearance.colOnSurfaceVariant
    }
    MouseArea {
        id: seek
        objectName: "mediaSeek"

        property MprisPlayer dragPlayer: null
        property int dragTrack: -1
        property real preview: 0
        readonly property real fraction: root.duration ? Math.min(1, root.elapsed / root.duration) : 0

        function targetTime(x: real): real {
            return Math.max(0, Math.min(1, x / width)) * root.duration;
        }
        function step(seconds: real) {
            if (enabled && !dragPlayer) root.player.position = Math.max(0, Math.min(root.duration, root.player.position + seconds));
        }

        Layout.fillWidth: true
        implicitHeight: 28
        visible: root.hasTimeline
        enabled: root.monitoring && visible && !!root.player?.canSeek
        hoverEnabled: true
        activeFocusOnTab: enabled
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        Accessible.role: Accessible.Slider
        Accessible.name: "Track position"
        Accessible.onIncreaseAction: step(5)
        Accessible.onDecreaseAction: step(-5)
        Keys.onLeftPressed: step(-5)
        Keys.onRightPressed: step(5)

        onPressed: event => {
            dragPlayer = root.player;
            dragTrack = dragPlayer.uniqueId;
            preview = targetTime(event.x);
            forceActiveFocus(Qt.MouseFocusReason);
        }
        onPositionChanged: event => { if (dragPlayer) preview = targetTime(event.x); }
        onReleased: event => {
            if (enabled && dragPlayer && dragPlayer === root.player && dragTrack === dragPlayer.uniqueId)
                dragPlayer.position = targetTime(event.x);
            dragPlayer = null;
        }
        onCanceled: dragPlayer = null
        onEnabledChanged: if (!enabled) dragPlayer = null
        Connections {
            target: seek.dragPlayer
            function onTrackChanged() { seek.dragPlayer = null; }
        }

        Rectangle {
            width: parent.width
            height: 4
            anchors.verticalCenter: parent.verticalCenter
            radius: height / 2
            color: Appearance.colSurfaceContainerHighest
            Rectangle {
                width: parent.width * seek.fraction
                height: parent.height
                radius: parent.radius
                color: Appearance.colPrimary
            }
        }
        Rectangle {
            visible: seek.enabled
            width: 4
            height: seek.containsMouse || seek.activeFocus ? 18 : 12
            x: (parent.width - width) * seek.fraction
            anchors.verticalCenter: parent.verticalCenter
            radius: 2
            color: Appearance.colPrimary
        }
    }
    StyledText {
        objectName: "mediaTotal"
        text: root.duration ? root.timestamp(root.duration) : "–:––"
        font.pixelSize: Appearance.textSmall
        color: Appearance.colOnSurfaceVariant
    }
}
