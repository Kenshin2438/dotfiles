import QtQuick
import QtQuick.Layouts
import qs.modules.common

Item {
    property int horizontalPadding: Appearance.spaceLarge
    readonly property real contentWidth: row.implicitWidth
    default property alias items: row.data
    implicitWidth: contentWidth + 2 * horizontalPadding
    implicitHeight: Appearance.barHeight

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Appearance.spaceMedium
        anchors.bottomMargin: Appearance.spaceMedium
        radius: 12
        color: Appearance.colSurfaceContainerLow
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Appearance.spaceLarge
    }
}
