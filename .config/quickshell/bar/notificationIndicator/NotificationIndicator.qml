import QtQuick
import QtQuick.Layouts
import qs.shared
import qs.shared.components

MouseArea {
    id: indicator

    readonly property int historyCount: Notifications.history.length

    implicitWidth: indicatorContent.implicitWidth
    implicitHeight: Appearance.barHeight
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    Accessible.role: Accessible.Button
    Accessible.name: `Notification history (${historyCount})`
    Accessible.onPressAction: Notifications.openPanelRequested()
    onClicked: Notifications.openPanelRequested()

    RowLayout {
        id: indicatorContent
        anchors.centerIn: parent
        spacing: Appearance.spaceSmall

        StyledText {
            text: indicator.historyCount ? "notifications_active" : "notifications"
            font.family: Appearance.iconFont
            font.pixelSize: Appearance.iconMedium
            color: indicator.containsMouse || indicator.historyCount
                ? Appearance.colPrimary : Appearance.colOnSurfaceVariant
        }
        StyledText {
            visible: indicator.historyCount > 0
            text: indicator.historyCount > 99 ? "99+" : indicator.historyCount
            font.pixelSize: Appearance.textMedium
            color: Appearance.colPrimary
        }
    }
}
