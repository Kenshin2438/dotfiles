pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Notifications
import qs.shared
import qs.shared.components

OverlayPanel {
    id: panel

    required property var notifications
    signal clearRequested()

    target: "messages"
    anchors.top: true
    anchors.right: true
    margins.top: Appearance.barHeight + Appearance.spaceLarge
    margins.right: Appearance.spaceLarge
    implicitWidth: Math.min(400, (targetScreen?.width ?? 416) - 16)
    implicitHeight: Math.min(600, (targetScreen?.height ?? 660) - margins.top - Appearance.spaceLarge)

    content: Rectangle {
        radius: 2 * Appearance.spaceLarge
        color: Appearance.colSurfaceContainer
        border.color: Appearance.colOutlineVariant
        focus: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Appearance.spaceLarge
            spacing: Appearance.spaceLarge

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Appearance.spaceLarge
                StyledText {
                    Layout.fillWidth: true
                    text: `Notifications (${list.count})`
                    font.weight: Font.DemiBold
                }
                AbstractButton {
                    id: clear
                    visible: list.count > 0
                    text: "Clear all"
                    implicitWidth: clearLabel.implicitWidth + 24
                    implicitHeight: 30
                    onClicked: panel.clearRequested()
                    background: Pill {
                        color: clear.hovered ? Appearance.colSurfaceBright : Appearance.colSurfaceContainerHighest
                    }
                    contentItem: StyledText {
                        id: clearLabel
                        horizontalAlignment: Text.AlignHCenter
                        text: clear.text
                        color: Appearance.colPrimary
                        font.pixelSize: Appearance.textMedium
                    }
                }
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: Appearance.spaceLarge
                boundsBehavior: Flickable.StopAtBounds
                model: panel.notifications
                ScrollBar.vertical: ScrollBar {}
                delegate: NotificationCard {
                    required property Notification modelData
                    width: list.width
                    notification: modelData
                    expanded: true
                    onDismissRequested: modelData.dismiss()
                }
                StyledText {
                    anchors.centerIn: parent
                    visible: list.count === 0
                    text: "No pending notifications"
                    color: Appearance.colOnSurfaceVariant
                }
            }
        }
    }
}
