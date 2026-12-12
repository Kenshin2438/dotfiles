import QtQuick
import QtQuick.Layouts
import qs.shared
import qs.shared.components

MouseArea {
    id: indicator

    required property int count
    required property bool active
    signal activated()

    implicitWidth: indicatorContent.implicitWidth
    implicitHeight: Appearance.barHeight
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    Accessible.role: Accessible.Button
    Accessible.name: `${count} pending notifications`
    Accessible.onPressAction: activated()
    onClicked: activated()

    RowLayout {
        id: indicatorContent
        anchors.centerIn: parent
        spacing: Appearance.spaceSmall

        StyledText {
            text: indicator.count ? "notifications_active" : "notifications"
            font.family: Appearance.iconFont
            font.pixelSize: Appearance.iconMedium
            color: indicator.containsMouse || indicator.count || indicator.active
                ? Appearance.colPrimary : Appearance.colOnSurfaceVariant
        }
        StyledText {
            visible: indicator.count > 0
            text: indicator.count > 99 ? "99+" : indicator.count
            font.pixelSize: Appearance.textMedium
            color: Appearance.colPrimary
        }
    }
}
