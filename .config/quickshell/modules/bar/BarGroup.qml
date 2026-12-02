import QtQuick
import QtQuick.Layouts
import qs.modules.common

Item {
    id: root

    property real padding: Appearance.spaceExtraSmall
    default property alias items: layout.children
    implicitWidth: layout.implicitWidth + padding * 2
    implicitHeight: Appearance.barHeight

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Appearance.spaceTight
        anchors.bottomMargin: Appearance.spaceTight
        color: Appearance.colSurfaceContainerLow
        radius: Appearance.cornerMedium
    }

    RowLayout {
        id: layout
        anchors.fill: parent
        anchors.leftMargin: root.padding
        anchors.rightMargin: root.padding
        spacing: Appearance.spaceTight
    }
}
