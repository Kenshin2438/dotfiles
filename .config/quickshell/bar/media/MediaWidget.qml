pragma ComponentBehavior: Bound

import QtQuick
import qs.shared
import qs.shared.components

MouseArea {
    id: root
    objectName: "mediaEntry"

    readonly property string title: Media.player?.trackTitle || Media.player?.identity || "Media"

    function openPopup() {
        if (Media.player) popup.visible = true;
    }

    visible: Media.player !== null
    implicitWidth: Math.min(280, label.x + label.implicitWidth + Appearance.spaceLarge)
    implicitHeight: Appearance.barHeight
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    Accessible.role: Accessible.Button
    Accessible.name: "Media controls: " + title
    Accessible.onPressAction: openPopup()
    onClicked: event => {
        if (event.button === Qt.LeftButton) openPopup();
        else if (event.button === Qt.MiddleButton && Media.player?.canTogglePlaying) Media.player.togglePlaying();
        else if (event.button === Qt.RightButton && Media.player?.canGoNext) Media.player.next();
    }

    Pill {
        anchors.centerIn: parent
        width: parent.width
        height: Appearance.barGroupHeight
        color: root.containsMouse || popup.visible ? Appearance.colSecondaryContainer : Appearance.colSurfaceContainerLow
        Behavior on color { ColorAnimation { duration: Appearance.animationDuration } }
    }
    Text {
        id: glyph
        x: Appearance.spaceLarge
        anchors.verticalCenter: parent.verticalCenter
        width: Appearance.iconMedium
        horizontalAlignment: Text.AlignHCenter
        text: Media.player?.isPlaying ? "graphic_eq" : "music_note"
        color: Appearance.colPrimary
        font.family: Appearance.iconFont
        font.pixelSize: Appearance.iconMedium
    }
    StyledText {
        id: label
        x: glyph.x + glyph.width + Appearance.spaceMedium
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, root.width - x - Appearance.spaceLarge)
        text: root.title
        textFormat: Text.PlainText
        font.pixelSize: Appearance.textMedium
        elide: Text.ElideRight
    }
    MediaPopup { id: popup; target: root }
}
