pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.shared
import qs.shared.components

Item {
    id: preview

    required property HyprlandToplevel toplevel
    readonly property var client: toplevel?.lastIpcObject
    readonly property var monitor: Hyprland.monitors.values.find(output => output.id === client?.monitor)?.lastIpcObject
    readonly property string workspaceName: client?.workspace?.name ?? ""
    readonly property bool dragging: pointer.drag.active
    readonly property bool hovered: pointer.containsMouse
    signal activated()

    // Hyprland reports monitor sizes in pixels and client coordinates in logical units.
    readonly property rect geometry: {
        if (!client?.size || !client.at || !monitor?.reserved)
            return Qt.rect(0, 0, 0, 0);
        const rotated = monitor.transform % 2 === 1;
        const [left, top, right, bottom] = monitor.reserved;
        const width = (rotated ? monitor.height : monitor.width) / monitor.scale - left - right;
        const height = (rotated ? monitor.width : monitor.height) / monitor.scale - top - bottom;
        const x = client.at[0] - monitor.x - left;
        const y = client.at[1] - monitor.y - top;
        return Qt.rect(Math.max(0, x) / width, Math.max(0, y) / height,
            Math.max(0, Math.min(width, x + client.size[0]) - Math.max(0, x)) / width,
            Math.max(0, Math.min(height, y + client.size[1]) - Math.max(0, y)) / height);
    }

    x: geometry.x * (parent?.width ?? 0)
    y: geometry.y * (parent?.height ?? 0)
    width: geometry.width * (parent?.width ?? 0)
    height: geometry.height * (parent?.height ?? 0)
    visible: width > 0 && height > 0
    z: dragging ? 10 : client?.fullscreen ? 3 : client?.floating ? 2 : 1

    ClippingRectangle {
        id: thumbnail
        width: preview.width
        height: preview.height
        radius: 10
        color: Appearance.colSurfaceContainerHighest
        border.width: preview.hovered ? 2 : 0
        border.color: Appearance.colPrimary
        opacity: preview.dragging ? 0.78 : 1
        Drag.active: preview.dragging
        Drag.source: preview

        ScreencopyView {
            id: stream
            anchors.fill: parent
            captureSource: preview.toplevel?.wayland ?? null
            live: true
        }
        Rectangle {
            anchors.fill: parent
            color: Appearance.colScrim
            opacity: preview.hovered ? 0.04 : 0.23
        }
        Image {
            id: icon
            readonly property string appId: preview.client?.class ?? ""
            readonly property string iconName: DesktopEntries.heuristicLookup(appId)?.icon || appId.toLowerCase()
            anchors.centerIn: parent
            width: Math.min(40, parent.width * 0.45, parent.height * 0.45)
            height: width
            source: iconName.startsWith("/") ? `file://${iconName}` : Quickshell.iconPath(iconName, true)
            sourceSize: Qt.size(48, 48)
            fillMode: Image.PreserveAspectFit
        }
        StyledText {
            anchors.centerIn: parent
            visible: icon.status !== Image.Ready && !stream.hasContent
            text: icon.appId
            textFormat: Text.PlainText
            width: parent.width
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
        }
        MouseArea {
            id: pointer
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.PointingHandCursor
            drag.target: thumbnail
            onPressed: mouse => thumbnail.Drag.hotSpot = Qt.point(mouse.x, mouse.y)
            onClicked: preview.activated()
            onReleased: {
                if (drag.active)
                    thumbnail.Drag.drop();
                thumbnail.x = thumbnail.y = 0;
            }
            onCanceled: thumbnail.x = thumbnail.y = 0
        }
    }
}
