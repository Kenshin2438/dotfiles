pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.modules.common
import qs.modules.common.widgets

PanelWindow {
    id: launcher

    property ShellScreen targetScreen: null

    screen: targetScreen
    visible: targetScreen !== null
    implicitWidth: Math.min(480, (targetScreen?.width ?? 480) - 16)
    implicitHeight: Math.min(384, (targetScreen?.height ?? 384) - 16)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:launcher"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    IpcHandler {
        id: ipc

        target: "launcher"

        function open(): void {
            if (!launcher.visible)
                launcher.targetScreen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null;
        }

        function close(): void {
            launcher.targetScreen = null;
        }

        function toggle(): void {
            if (launcher.visible)
                close();
            else
                open();
        }
    }

    HyprlandFocusGrab {
        windows: [launcher]
        // Let layer-shell establish keyboard focus before grabbing outside clicks.
        active: launcher.visible && content.Window.active
        onCleared: ipc.close()
    }

    Loader {
        id: content

        anchors.fill: parent
        active: launcher.visible
        focus: true

        sourceComponent: Rectangle {
            id: card

            readonly property int inset: Appearance.spaceLarge * 2
            readonly property var matches: search(field.text)

            function search(text: string): var {
                const query = text.trim().toLowerCase();
                const matches = [];
                for (const entry of DesktopEntries.applications.values) {
                    const app = entry as DesktopEntry;
                    if (!app || app.noDisplay || !app.name)
                        continue;
                    const name = app.name.toLowerCase();
                    let rank = 0;
                    if (query && query !== name) {
                        if (name.startsWith(query))
                            rank = 1;
                        else if (name.includes(query))
                            rank = 2;
                        else if ([app.genericName, app.id, app.comment, ...app.keywords].some(value => value.toLowerCase().includes(query)))
                            rank = 3;
                        else
                            continue;
                    }
                    matches.push({
                        app,
                        rank
                    });
                }
                matches.sort((a, b) => a.rank - b.rank || a.app.name.localeCompare(b.app.name) || a.app.id.localeCompare(b.app.id));
                return matches.map(match => match.app);
            }

            function launch(app: DesktopEntry): void {
                if (!app || !app.id)
                    return;
                const desktopId = app.id.endsWith(".desktop") ? app.id : app.id + ".desktop";
                ipc.close();
                Quickshell.execDetached(["uwsm", "app", "--", desktopId]);
            }

            radius: card.inset
            color: Appearance.colSurfaceContainer
            border.color: Appearance.colOutlineVariant

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Appearance.spaceLarge
                spacing: Appearance.spaceMedium

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: Appearance.spaceLarge
                    Layout.rightMargin: Appearance.spaceLarge
                    Layout.preferredHeight: 40
                    spacing: Appearance.spaceLarge

                    StyledText {
                        text: "search"
                        font.family: Appearance.iconFont
                        font.pixelSize: 22
                        color: Appearance.colPrimary
                    }

                    TextField {
                        id: field

                        Layout.fillWidth: true
                        focus: true
                        padding: 0
                        background: null
                        placeholderText: "Search applications"
                        Accessible.name: placeholderText
                        font.family: Appearance.mainFont
                        font.pixelSize: Appearance.textLarge
                        color: Appearance.colOnSurface
                        placeholderTextColor: Appearance.colOnSurfaceVariant
                        selectionColor: Appearance.colPrimary
                        selectedTextColor: Appearance.colOnPrimary
                        selectByMouse: true
                        Keys.onUpPressed: list.moveSelection(-1)
                        Keys.onDownPressed: list.moveSelection(1)
                        Keys.onEscapePressed: ipc.close()
                        onAccepted: {
                            if (list.currentIndex >= 0 && list.currentIndex < list.count)
                                card.launch(card.matches[list.currentIndex]);
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: Appearance.colOutlineVariant
                }

                ListView {
                    id: list

                    function moveSelection(step: int): void {
                        if (!count)
                            return;
                        currentIndex = Math.max(0, Math.min(count - 1, currentIndex + step));
                        positionViewAtIndex(currentIndex, ListView.Contain);
                    }

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: Appearance.spaceSmall
                    boundsBehavior: Flickable.StopAtBounds
                    highlightFollowsCurrentItem: false
                    model: card.matches
                    onModelChanged: {
                        currentIndex = card.matches.length ? 0 : -1;
                        positionViewAtBeginning();
                    }

                    delegate: Rectangle {
                        id: row

                        required property DesktopEntry modelData
                        readonly property bool selected: ListView.isCurrentItem

                        width: list.width
                        height: 46
                        radius: Appearance.spaceLarge
                        color: selected ? Appearance.colPrimaryContainer : mouse.containsMouse ? Appearance.colSurfaceContainerHighest : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Appearance.spaceLarge
                            anchors.rightMargin: Appearance.spaceLarge
                            spacing: Appearance.spaceLarge + Appearance.spaceMedium

                            Item {
                                Layout.preferredWidth: 26
                                Layout.preferredHeight: 26

                                Image {
                                    id: icon

                                    anchors.fill: parent
                                    source: row.modelData.icon.startsWith("/") ? "file://" + row.modelData.icon : Quickshell.iconPath(row.modelData.icon, true)
                                    sourceSize: Qt.size(26, 26)
                                    fillMode: Image.PreserveAspectFit
                                    asynchronous: true
                                }
                                StyledText {
                                    anchors.centerIn: parent
                                    visible: icon.status !== Image.Ready
                                    text: "apps"
                                    font.family: Appearance.iconFont
                                    font.pixelSize: 22
                                    color: row.selected ? Appearance.colOnPrimaryContainer : Appearance.colOnSurfaceVariant
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                StyledText {
                                    Layout.fillWidth: true
                                    text: row.modelData.name
                                    textFormat: Text.PlainText
                                    maximumLineCount: 1
                                    elide: Text.ElideRight
                                    font.weight: Font.Medium
                                    color: row.selected ? Appearance.colOnPrimaryContainer : Appearance.colOnSurface
                                }
                                StyledText {
                                    Layout.fillWidth: true
                                    visible: text !== ""
                                    text: row.modelData.genericName && row.modelData.genericName !== row.modelData.name ? row.modelData.genericName : row.modelData.comment
                                    textFormat: Text.PlainText
                                    maximumLineCount: 1
                                    elide: Text.ElideRight
                                    font.pixelSize: Appearance.textSmall
                                    color: row.selected ? Appearance.colOnPrimaryContainer : Appearance.colOnSurfaceVariant
                                }
                            }
                        }

                        MouseArea {
                            id: mouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: card.launch(row.modelData)
                            Accessible.role: Accessible.Button
                            Accessible.name: row.modelData.name
                            Accessible.onPressAction: card.launch(row.modelData)
                        }
                    }

                    StyledText {
                        anchors.centerIn: parent
                        visible: !list.count
                        horizontalAlignment: Text.AlignHCenter
                        text: field.text.trim() ? "No matching applications\nTry another search." : "No applications found."
                        color: Appearance.colOnSurfaceVariant
                    }
                }
            }
        }
    }
}
