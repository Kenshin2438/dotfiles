import QtQuick
import QtQuick.Layouts
import qs.shared
import qs.shared.components

MouseArea {
    id: indicator

    readonly property int unreadCount: Notifications.tracked.length

    implicitWidth: indicatorContent.implicitWidth
    implicitHeight: Appearance.barHeight
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    Accessible.role: Accessible.Button
    Accessible.name: `${unreadCount} unread notifications`
    Accessible.onPressAction: Notifications.openPanelRequested()
    onClicked: Notifications.openPanelRequested()

    RowLayout {
        id: indicatorContent
        anchors.centerIn: parent
        spacing: Appearance.spaceSmall

        StyledText {
            text: indicator.unreadCount ? "notifications_active" : "notifications"
            font.family: Appearance.iconFont
            font.pixelSize: Appearance.iconMedium
            color: indicator.containsMouse || indicator.unreadCount
                ? Appearance.colPrimary : Appearance.colOnSurfaceVariant
        }
        StyledText {
            visible: indicator.unreadCount > 0
            text: indicator.unreadCount > 99 ? "99+" : indicator.unreadCount
            font.pixelSize: Appearance.textMedium
            color: Appearance.colPrimary
        }
    }
}
