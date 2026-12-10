pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets
import qs.services

MouseArea {
    id: root
    objectName: "mediaEntry"

    property real widthBudget: 280
    readonly property string title: Media.player?.trackTitle || Media.player?.identity || "Media"
    readonly property bool compact: widthBudget < 80 || width < Math.min(80, Math.floor(titleMetrics.advanceWidth + 32))

    function openPopup() {
        if (Media.player) popup.visible = true;
    }

    visible: Media.player !== null
    Layout.minimumWidth: 32
    implicitWidth: widthBudget < 80 ? 32 : Math.min(widthBudget, 280, Math.ceil(titleMetrics.advanceWidth) + 32)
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

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Appearance.spaceMedium
        anchors.bottomMargin: Appearance.spaceMedium
        radius: 12
        color: root.containsMouse || popup.visible ? Appearance.colSecondaryContainer : Appearance.colSurfaceContainerLow
        Behavior on color { ColorAnimation { duration: Appearance.animationDuration } }
    }
    TextMetrics {
        id: titleMetrics
        text: root.title
        font.family: Appearance.mainFont
        font.pixelSize: Appearance.textMedium
    }
    Text {
        id: glyph
        x: root.compact ? (root.width - width) / 2 : 6
        anchors.verticalCenter: parent.verticalCenter
        width: Appearance.iconMedium
        horizontalAlignment: Text.AlignHCenter
        text: Media.player?.isPlaying ? "graphic_eq" : "music_note"
        color: Appearance.colPrimary
        font.family: Appearance.iconFont
        font.pixelSize: Appearance.iconMedium
    }
    StyledText {
        x: 6 + glyph.width + Appearance.spaceMedium
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, root.width - x - 6)
        visible: !root.compact
        text: root.title
        textFormat: Text.PlainText
        font: titleMetrics.font
        elide: Text.ElideRight
    }
    MediaPopup { id: popup; target: root }
}
