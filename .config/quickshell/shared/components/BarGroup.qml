import QtQuick
import QtQuick.Layouts
import qs.shared

Item {
    property int horizontalPadding: Appearance.barSpacing
    default property alias items: row.data
    implicitWidth: row.implicitWidth + 2 * horizontalPadding
    implicitHeight: Appearance.barHeight

    Pill {
        anchors.centerIn: parent
        width: parent.width
        height: Appearance.barGroupHeight
        color: Appearance.colSurfaceContainerLow
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Appearance.barSpacing
    }
}
