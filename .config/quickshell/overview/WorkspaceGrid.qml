pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.shared
import qs.shared.components

Rectangle {
    id: overview

    required property int activeWorkspace
    required property string activeSpecialWorkspace
    signal dismissed()
    signal workspaceChosen(string workspace)
    signal windowChosen(string address)
    signal windowMoved(string address, string workspace)

    readonly property int workspaceCount: 10
    readonly property int firstWorkspace: Math.floor((Math.max(1, activeWorkspace) - 1) / workspaceCount) * workspaceCount + 1
    readonly property var numberedWorkspaces: Array.from({ length: workspaceCount }, (_, index) => {
        const id = firstWorkspace + index;
        return { name: `${id}`, label: `${id}`, current: id === activeWorkspace, selectionIndex: index };
    })
    readonly property var specialWorkspaces: Hyprland.workspaces.values
        .filter(workspace => workspace.name?.startsWith("special:"))
        .sort((left, right) => left.name.localeCompare(right.name))
        .map((workspace, index) => ({
            name: workspace.name,
            label: workspace.name.slice("special:".length),
            current: workspace.name === activeSpecialWorkspace,
            selectionIndex: workspaceCount + index
        }))
    readonly property var workspaces: numberedWorkspaces.concat(specialWorkspaces)
    property int selection: Math.max(0, activeWorkspace - firstWorkspace)
    property WindowPreview dragging: null
    property WindowPreview hovered: null

    color: Appearance.transparentize(Appearance.colBackground, 0.32)
    focus: true
    Keys.onPressed: event => handleKey(event)

    function moveSelection(offset: int): void {
        selection = (selection + offset + workspaces.length) % workspaces.length;
    }

    function handleKey(event): void {
        switch (event.key) {
        case Qt.Key_Left: case Qt.Key_Backtab: moveSelection(-1); break;
        case Qt.Key_Right: moveSelection(1); break;
        case Qt.Key_Tab: moveSelection(event.modifiers & Qt.ShiftModifier ? -1 : 1); break;
        case Qt.Key_Up: moveSelection(-grid.columns); break;
        case Qt.Key_Down: moveSelection(grid.columns); break;
        case Qt.Key_Return: case Qt.Key_Enter: workspaceChosen(workspaces[selection].name); break;
        default: return;
        }
        event.accepted = true;
    }

    component WorkspaceTile: Rectangle {
        id: tile

        required property var modelData
        readonly property string workspace: modelData.name
        readonly property string label: modelData.label
        readonly property bool current: modelData.current
        readonly property bool highlighted: drop.containsDrag || pointer.containsMouse || overview.selection === modelData.selectionIndex
        readonly property var windows: HyprlandData.windowsByWorkspace[workspace] ?? []

        width: grid.cellWidth
        height: Math.round(width / 1.6)
        z: overview.dragging?.workspaceName === workspace ? 2 : 0
        radius: 16
        color: drop.containsDrag ? Appearance.colPrimaryContainer : Appearance.colSurfaceContainer
        border.width: highlighted || current ? 2 : 1
        border.color: highlighted ? Appearance.colPrimary : current ? Appearance.colSecondary : Appearance.colOutlineVariant

        StyledText {
            anchors.centerIn: parent
            text: tile.label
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
                if (source?.client && source.workspaceName !== tile.workspace)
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
            width: Math.max(28, labelText.implicitWidth + 12)
            height: 22
            color: tile.current ? Appearance.colPrimary : Appearance.colSurfaceContainerHighest
            StyledText {
                id: labelText
                anchors.centerIn: parent
                text: tile.label
                font.pixelSize: Appearance.textMedium
                color: tile.current ? Appearance.colOnPrimary : Appearance.colOnSurface
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: overview.dismissed()
    }

    Column {
        anchors.centerIn: parent
        width: grid.width
        spacing: 20

        Grid {
            id: grid

            readonly property real cellWidth: Math.floor(Math.min(380, (overview.width * 0.92 + spacing) / columns - spacing,
                ((overview.height - 120 + spacing) / (rows + specialGrid.rows) - spacing) * 1.6))

            columns: overview.width < overview.height ? 2 : 5
            rows: overview.workspaceCount / columns
            spacing: 12

            Repeater {
                model: overview.numberedWorkspaces

                delegate: WorkspaceTile {}
            }
        }
        StyledText {
            width: grid.width
            horizontalAlignment: Text.AlignHCenter
            color: Appearance.colOnSurfaceVariant
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: overview.dragging ? "Drop on a workspace to move" : overview.hovered?.client?.title || overview.hovered?.client?.class
                || "Arrows / Tab  Select     Enter  Switch     Drag  Move window     Esc  Close"
        }
        Grid {
            id: specialGrid

            anchors.horizontalCenter: parent.horizontalCenter
            visible: overview.specialWorkspaces.length > 0
            columns: Math.max(1, Math.min(grid.columns, overview.specialWorkspaces.length))
            rows: Math.ceil(overview.specialWorkspaces.length / columns)
            spacing: 12

            Repeater {
                model: overview.specialWorkspaces

                delegate: WorkspaceTile {}
            }
        }
    }
}
