pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.modules.common
import qs.modules.common.widgets
import qs.services

PopupWindow {
    id: root
    objectName: "mediaPopup"

    required property Item target
    readonly property MprisPlayer player: Media.player
    readonly property int playerIndex: Media.players.indexOf(player)
    readonly property int inset: 12

    visible: false
    grabFocus: true
    color: "transparent"
    implicitWidth: Math.min(280, (screen?.width ?? 360) - 16)
    implicitHeight: contents.implicitHeight + 2 * inset
    anchor.item: target
    anchor.edges: Edges.Bottom | Edges.Center
    anchor.gravity: Edges.Bottom | Edges.Center
    anchor.adjustment: PopupAdjustment.Flip | PopupAdjustment.Slide
    onPlayerChanged: if (!player) visible = false
    onVisibleChanged: if (visible) surface.forceActiveFocus()

    component MediaButton: AbstractButton {
        id: button
        required property string symbol
        property bool primary: false
        implicitWidth: primary ? 54 : 32
        implicitHeight: primary ? 34 : 32
        hoverEnabled: true
        Accessible.name: text
        background: Rectangle {
            radius: height / 2
            color: button.primary ? Appearance.colPrimary
                : button.hovered || button.down ? Appearance.colSecondaryContainer : Appearance.colSurfaceContainerHigh
            border.width: button.visualFocus ? 2 : 0
            border.color: button.primary ? Appearance.colOnPrimary : Appearance.colPrimary
        }
        contentItem: Text {
            text: button.symbol
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: Appearance.iconFont
            font.pixelSize: button.primary ? 24 : 20
            color: button.primary ? Appearance.colOnPrimary : Appearance.colOnSurface
        }
        opacity: enabled ? (down ? 0.78 : 1) : 0.38
    }

    Rectangle {
        id: surface
        anchors.fill: parent
        radius: 16
        color: Appearance.colSurfaceContainer
        border.color: Appearance.colOutlineVariant
        focus: true
        Keys.onEscapePressed: root.visible = false

        ColumnLayout {
            id: contents
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: root.inset
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                ClippingRectangle {
                    Layout.preferredWidth: root.width < 230 ? 48 : 70
                    Layout.preferredHeight: Layout.preferredWidth
                    radius: 10
                    color: Appearance.colSecondaryContainer
                    Text {
                        anchors.centerIn: parent
                        visible: cover.status !== Image.Ready
                        text: "album"
                        font.family: Appearance.iconFont
                        font.pixelSize: parent.width / 2
                        color: Appearance.colOnSecondaryContainer
                    }
                    Image {
                        id: cover
                        anchors.fill: parent
                        // Keep the current cover loaded when the popup closes.
                        source: root.player?.trackArtUrl || ""
                        sourceSize: Qt.size(200, 200)
                        asynchronous: true
                        fillMode: Image.PreserveAspectCrop
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: Appearance.spaceSmall
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Appearance.spaceMedium
                        StyledText {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: root.player?.identity || "Media player"
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: Appearance.colSecondary
                            font.pixelSize: Appearance.textSmall
                        }
                        StyledText {
                            visible: Media.players.length > 1
                            text: (root.playerIndex + 1) + "/" + Media.players.length
                            color: Appearance.colOnSurfaceVariant
                            font.pixelSize: Appearance.textSmall
                        }
                        MediaButton {
                            objectName: "mediaNextPlayer"
                            implicitWidth: 28
                            implicitHeight: 24
                            visible: Media.players.length > 1
                            text: "Next player"
                            symbol: "chevron_right"
                            onClicked: if (Media.players.length > 1) Media.select(Media.players[(root.playerIndex + 1) % Media.players.length])
                        }
                    }
                    StyledText {
                        objectName: "mediaTitle"
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: root.player?.trackTitle || "Unknown title"
                        textFormat: Text.PlainText
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                        maximumLineCount: 2
                        wrapMode: Text.Wrap
                        elide: Text.ElideRight
                    }
                    StyledText {
                        objectName: "mediaArtist"
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: root.player?.trackArtist || root.player?.trackAlbumArtist || "Unknown artist"
                        textFormat: Text.PlainText
                        font.pixelSize: Appearance.textMedium
                        color: Appearance.colOnSurfaceVariant
                        elide: Text.ElideRight
                    }
                }
            }

            MediaTimeline {
                Layout.fillWidth: true
                player: root.player
                monitoring: root.visible
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Appearance.spaceLarge
                MediaButton {
                    objectName: "mediaPrevious"
                    text: "Previous track"
                    symbol: "skip_previous"
                    enabled: !!root.player?.canGoPrevious
                    onClicked: if (enabled) root.player.previous()
                }
                MediaButton {
                    objectName: "mediaPlayPause"
                    primary: true
                    text: root.player?.isPlaying ? "Pause" : "Play"
                    symbol: root.player?.isPlaying ? "pause" : "play_arrow"
                    enabled: !!root.player?.canTogglePlaying
                    onClicked: if (enabled) root.player.togglePlaying()
                }
                MediaButton {
                    objectName: "mediaNext"
                    text: "Next track"
                    symbol: "skip_next"
                    enabled: !!root.player?.canGoNext
                    onClicked: if (enabled) root.player.next()
                }
            }
        }
    }
}
