pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import qs.shared
import qs.shared.components

Rectangle {
    id: card

    required property Notification notification
    property bool expanded: false
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property color accent: critical ? Appearance.colError : Appearance.colPrimary
    signal dismissRequested()

    implicitHeight: content.implicitHeight + 3 * Appearance.spaceLarge
    radius: 2 * Appearance.spaceLarge
    color: Appearance.colSurfaceContainerHigh
    border.color: critical ? accent : Appearance.colOutlineVariant

    component Chip: MouseArea {
        id: chip

        required property string label
        property bool iconOnly: false
        readonly property real inset: Appearance.spaceLarge + Appearance.spaceMedium
        signal activated()

        implicitWidth: iconOnly ? implicitHeight : labelText.implicitWidth + 2 * inset
        implicitHeight: 3 * Appearance.spaceLarge + Appearance.spaceMedium
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: activated()
        Accessible.role: Accessible.Button
        Accessible.name: iconOnly ? "Dismiss notification" : label
        Accessible.onPressAction: activated()

        Pill {
            anchors.fill: parent
            color: chip.pressed ? Appearance.colSecondaryContainer
                : chip.containsMouse ? Appearance.colSurfaceBright
                : chip.iconOnly ? "transparent" : Appearance.colSurfaceContainerHighest
        }
        StyledText {
            id: labelText
            anchors.fill: parent
            anchors.leftMargin: chip.iconOnly ? 0 : chip.inset
            anchors.rightMargin: anchors.leftMargin
            horizontalAlignment: Text.AlignHCenter
            text: chip.label
            textFormat: Text.PlainText
            elide: Text.ElideRight
            maximumLineCount: 1
            font.family: chip.iconOnly ? Appearance.iconFont : Appearance.mainFont
            font.pixelSize: chip.iconOnly ? Appearance.iconMedium : Appearance.textMedium
            color: chip.pressed ? Appearance.colOnSecondaryContainer
                : chip.iconOnly ? Appearance.colOnSurfaceVariant : Appearance.colPrimary
        }
    }

    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Appearance.spaceLarge + Appearance.spaceMedium
        spacing: Appearance.spaceMedium

        RowLayout {
            Layout.fillWidth: true
            spacing: Appearance.spaceLarge

            Text {
                text: card.critical ? "error" : "notifications"
                font.family: Appearance.iconFont
                font.pixelSize: Appearance.iconMedium
                color: card.accent
            }
            StyledText {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: card.notification?.appName || "Notification"
                textFormat: Text.PlainText
                maximumLineCount: 1
                elide: Text.ElideRight
                font.pixelSize: Appearance.textMedium
                color: card.accent
            }
            StyledText {
                text: Notifications.receivedTime(card.notification)
                visible: text !== ""
                font.pixelSize: Appearance.textMedium
                color: Appearance.colOnSurfaceVariant
            }
            Chip {
                iconOnly: true
                label: "close"
                onActivated: card.dismissRequested()
            }
        }
        StyledText {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            visible: text !== ""
            text: card.notification?.summary ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: card.expanded ? undefined : 2
            elide: Text.ElideRight
            font.weight: Font.DemiBold
        }
        StyledText {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            visible: text !== ""
            text: card.notification?.body ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: card.expanded ? undefined : 3
            elide: Text.ElideRight
            font.pixelSize: Appearance.textMedium
            color: Appearance.colOnSurfaceVariant
        }
        Flow {
            id: actions
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.topMargin: Appearance.spaceMedium
            visible: actionItems.count > 0
            spacing: Appearance.spaceMedium

            Repeater {
                id: actionItems
                model: card.notification?.actions ?? []

                Chip {
                    required property NotificationAction modelData
                    width: Math.min(implicitWidth, actions.width)
                    label: modelData?.text || (modelData?.identifier === "default" ? "Open" : modelData?.identifier || "Action")
                    onActivated: modelData?.invoke()
                }
            }
        }
    }
}
