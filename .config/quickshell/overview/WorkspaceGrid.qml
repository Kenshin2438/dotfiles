pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.shared
import qs.shared.components

Rectangle {
    id: overview

    required property int activeWorkspace
    signal dismissed()
    signal workspaceChosen(int workspace)
    signal windowChosen(string address)
    signal windowMoved(string address, int workspace)

    readonly property int workspaceCount: 10
    readonly property int firstWorkspace: Math.floor((Math.max(1, activeWorkspace) - 1) / workspaceCount) * workspaceCount + 1
    property int selection: Math.max(0, activeWorkspace - firstWorkspace)
    property WindowPreview dragging: null
    property WindowPreview hovered: null

    color: Appearance.transparentize(Appearance.colBackground, 0.32)
    focus: true
    Keys.onPressed: event => {
        if (event.key >= Qt.Key_0 && event.key <= Qt.Key_9) {
            workspaceChosen(firstWorkspace + (event.key === Qt.Key_0 ? workspaceCount - 1 : event.key - Qt.Key_1));
        } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
            if (event.key === Qt.Key_Backtab || (event.modifiers & Qt.ShiftModifier)) {
                selection = (selection + workspaceCount - 1) % workspaceCount;
            } else {
                selection = (selection + 1) % workspaceCount;
            }
        } else {
            switch (event.key) {
            case Qt.Key_Left: selection = (selection + workspaceCount - 1) % workspaceCount; break;
            case Qt.Key_Right: selection = (selection + 1) % workspaceCount; break;
            case Qt.Key_Up: selection = (selection + workspaceCount - grid.columns) % workspaceCount; break;
            case Qt.Key_Down: selection = (selection + grid.columns) % workspaceCount; break;
            case Qt.Key_Return: case Qt.Key_Enter: workspaceChosen(firstWorkspace + selection); break;
            default: return;
            }
        }
        event.accepted = true;
    }

    MouseArea {
        anchors.fill: parent
        onClicked: overview.dismissed()
    }

    Grid {
        id: grid

        readonly property real cellWidth: Math.floor(Math.min(380, (overview.width * 0.92 + spacing) / columns - spacing,
            ((overview.height - 120 + spacing) / rows - spacing) * 1.6))

        anchors.centerIn: parent
        columns: overview.width < overview.height ? 2 : 5
        rows: overview.workspaceCount / columns
        spacing: 12

        Repeater {
            model: overview.workspaceCount

            delegate: Rectangle {
                id: tile

                required property int index
                readonly property int workspace: overview.firstWorkspace + index
                readonly property bool current: workspace === overview.activeWorkspace
                readonly property bool highlighted: drop.containsDrag || pointer.containsMouse || overview.selection === index
                readonly property var windows: HyprlandData.windowsByWorkspace[workspace] ?? []

                width: grid.cellWidth
                height: Math.round(width / 1.6)
                z: overview.dragging?.workspaceId === workspace ? 2 : 0
                radius: 16
                color: drop.containsDrag ? Appearance.colPrimaryContainer : Appearance.colSurfaceContainer
                border.width: highlighted || current ? 2 : 1
                border.color: highlighted ? Appearance.colPrimary : current ? Appearance.colSecondary : Appearance.colOutlineVariant

                StyledText {
                    anchors.centerIn: parent
                    text: tile.workspace
                    font.pixelSize: tile.height * 0.4
                    color: Appearance.colOutlineVariant
                }
                MouseArea {
                    id: pointer
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: overview.workspaceChosen(tile.workspace)
                }
                DropArea {
                    id: drop
                    anchors.fill: parent
                    enabled: overview.dragging !== null
                    onDropped: event => {
                        const source = event.source as WindowPreview;
                        if (source?.client && source.workspaceId !== tile.workspace)
                            overview.windowMoved(source.client.address, tile.workspace);
                    }
                }

                Item {
                    anchors.fill: parent
                    anchors.margins: 6

                    Repeater {
                        model: ScriptModel { values: tile.windows }

                        delegate: WindowPreview {
                            id: preview
                            required property HyprlandToplevel modelData
                            toplevel: modelData
                            onActivated: overview.windowChosen(client.address)
                            onDraggingChanged: overview.dragging = dragging ? preview : null
                            onHoveredChanged: overview.hovered = hovered ? preview : null
                        }
                    }
                }

                Pill {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.margins: 10
                    visible: tile.current || tile.windows.length > 0
                    width: 28
                    height: 22
                    color: tile.current ? Appearance.colPrimary : Appearance.colSurfaceContainerHighest
                    StyledText {
                        anchors.centerIn: parent
                        text: tile.workspace
                        font.pixelSize: Appearance.textMedium
                        color: tile.current ? Appearance.colOnPrimary : Appearance.colOnSurface
                    }
                }
            }
        }
    }
    StyledText {
        anchors.top: grid.bottom
        anchors.topMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter
        width: grid.width
        horizontalAlignment: Text.AlignHCenter
        color: Appearance.colOnSurfaceVariant
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: overview.dragging ? "Drop on a workspace to move" : overview.hovered?.client?.title || overview.hovered?.client?.class
            || "1–0  Switch workspace     Drag  Move window     Esc  Close"
    }
}
