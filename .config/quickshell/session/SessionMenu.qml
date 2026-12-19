pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.shared
import qs.shared.components

Rectangle {
    id: menu

    signal chosen(string action)
    signal dismissed()

    readonly property var actions: [
        { id: "lock", label: "Lock", icon: "lock" },
        { id: "suspend", label: "Suspend", icon: "bedtime" },
        { id: "logout", label: "Log out", icon: "logout", confirm: true },
        { id: "reboot", label: "Restart", icon: "restart_alt", confirm: true },
        { id: "poweroff", label: "Shut down", icon: "power_settings_new", confirm: true }
    ]
    property var pending: null
    readonly property var choices: pending ? [{ id: "cancel", label: "Cancel", icon: "close" }, pending] : actions
    property int selected: 0

    function choose(index: int): void {
        const action = choices[index];
        if (action.id === "cancel" || (action.confirm && !pending)) {
            pending = pending ? null : action;
            selected = 0;
            return;
        }
        chosen(action.id);
    }

    focus: true
    color: Appearance.transparentize(Appearance.colBackground, 0.38)
    Keys.onPressed: event => {
        switch (event.key) {
        case Qt.Key_Left: case Qt.Key_Up: case Qt.Key_Backtab:
            selected = (selected + buttons.count - 1) % buttons.count;
            break;
        case Qt.Key_Right: case Qt.Key_Down: case Qt.Key_Tab:
            selected = (selected + 1) % buttons.count;
            break;
        case Qt.Key_Return: case Qt.Key_Enter: case Qt.Key_Space:
            if (!event.isAutoRepeat) choose(selected);
            break;
        case Qt.Key_Escape:
            if (pending) choose(0);
            else dismissed();
            break;
        default: return;
        }
        event.accepted = true;
    }

    MouseArea {
        anchors.fill: parent
        onClicked: menu.dismissed()
    }

    StyledText {
        anchors.bottom: row.top
        anchors.bottomMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter
        text: menu.pending ? `${menu.pending.label}?` : "Session"
        font.pixelSize: 26
        font.weight: Font.Medium
    }

    Grid {
        id: row
        anchors.centerIn: parent
        columns: menu.pending ? 2 : menu.width < 620 ? 3 : 5
        spacing: 12

        Repeater {
            id: buttons
            model: menu.choices

            delegate: AbstractButton {
                id: button
                required property int index
                required property var modelData
                readonly property bool selected: menu.selected === index
                readonly property bool destructive: !!menu.pending && index === 1

                width: Math.min(132, (menu.width - 24) / row.columns - row.spacing)
                height: Math.min(142, width + 12, menu.height / 3)
                focusPolicy: Qt.NoFocus
                text: modelData.label
                onHoveredChanged: if (hovered && !menu.pending) menu.selected = index
                onClicked: menu.choose(index)
                scale: down ? 0.95 : selected ? 1.035 : 1
                Behavior on scale { SmoothNumberAnimation {} }

                background: Rectangle {
                    radius: 22
                    color: button.selected ? (button.destructive ? Appearance.colError : Appearance.colPrimary)
                        : Appearance.colSurfaceContainerHigh
                    border.color: button.hovered ? Appearance.colOnSurface : button.selected ? "transparent" : Appearance.colOutlineVariant
                }
                contentItem: Item {
                    Column {
                        anchors.centerIn: parent
                        spacing: 12
                        StyledText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: button.modelData.icon
                            font.family: Appearance.iconFont
                            font.pixelSize: Math.min(40, button.height / 3)
                            color: button.selected ? label.color : button.destructive ? Appearance.colError : Appearance.colPrimary
                        }
                        StyledText {
                            id: label
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: button.text
                            color: !button.selected ? Appearance.colOnSurface : button.destructive ? Appearance.colOnError : Appearance.colOnPrimary
                        }
                    }
                }
            }
        }
    }
}
