pragma ComponentBehavior: Bound

import QtQuick
import qs.shared

Rectangle {
    id: row

    required property string label
    readonly property bool selected: ListView.isCurrentItem
    signal activated()

    width: ListView.view.width
    height: 46
    radius: Appearance.spaceLarge
    color: selected ? Appearance.colPrimaryContainer : mouse.containsMouse ? Appearance.colSurfaceContainerHighest : "transparent"

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: row.activated()
        Accessible.role: Accessible.Button
        Accessible.name: row.label
        Accessible.onPressAction: row.activated()
    }
}
