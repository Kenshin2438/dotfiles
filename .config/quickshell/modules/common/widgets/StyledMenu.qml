pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.modules.common

PopupWindow {
    id: menuWindow

    required property Item target
    required property var menu
    property var parentMenu: null

    function dismissAll() {
        if (parentMenu) parentMenu.dismissAll();
        else visible = false;
    }

    visible: false
    grabFocus: true
    color: "transparent"
    implicitWidth: 248
    implicitHeight: Math.min(400, list.contentHeight + 2 * Appearance.spaceMedium)
    anchor.item: target
    anchor.edges: parentMenu ? Edges.Top | Edges.Right : Edges.Bottom | Edges.Right
    anchor.gravity: parentMenu ? Edges.Bottom | Edges.Right : Edges.Bottom | Edges.Left
    anchor.adjustment: PopupAdjustment.Flip | PopupAdjustment.Slide
    onVisibleChanged: {
        if (visible) list.forceActiveFocus();
        else {
            list.currentIndex = -1;
            list.positionViewAtBeginning();
        }
    }

    QsMenuOpener {
        id: opener
        menu: menuWindow.visible ? menuWindow.menu : null
    }

    Rectangle {
        anchors.fill: parent
        radius: Appearance.spaceLarge
        color: Appearance.colSurfaceContainer
        border.color: Appearance.colOutlineVariant
    }

    ListView {
        id: list

        readonly property var selectedRow: currentItem

        function step(direction: int) {
            const entries = opener.children.values;
            let i = currentIndex < 0 && direction < 0 ? 0 : currentIndex;
            for (let n = 0; n < entries.length; ++n) {
                i = (i + direction + entries.length) % entries.length;
                if (entries[i].enabled && !entries[i].isSeparator) {
                    currentIndex = i;
                    return;
                }
            }
        }

        anchors.fill: parent
        anchors.margins: Appearance.spaceMedium
        clip: true
        focus: true
        model: opener.children
        currentIndex: -1
        boundsBehavior: Flickable.StopAtBounds
        Keys.onUpPressed: step(-1)
        Keys.onDownPressed: step(1)
        Keys.onReturnPressed: selectedRow?.activate()
        Keys.onEnterPressed: selectedRow?.activate()
        Keys.onSpacePressed: selectedRow?.activate()
        Keys.onRightPressed: selectedRow?.openBranch()
        Keys.onLeftPressed: if (menuWindow.parentMenu) menuWindow.visible = false
        Keys.onEscapePressed: menuWindow.visible = false

        delegate: MouseArea {
            id: row

            required property QsMenuEntry modelData
            required property int index
            readonly property bool selected: ListView.isCurrentItem && enabled

            function openBranch() {
                if (enabled && modelData.hasChildren && !branch.item)
                    branch.setSource("StyledMenu.qml", { target: row, menu: modelData, parentMenu: menuWindow, visible: true });
                else if (enabled && branch.item)
                    (branch.item as PopupWindow).visible = true;
            }
            function activate() {
                if (!enabled) return;
                if (modelData.hasChildren) openBranch();
                else {
                    modelData.triggered();
                    menuWindow.dismissAll();
                }
            }

            width: list.width
            height: modelData.isSeparator ? Appearance.spaceLarge : Math.max(28, label.implicitHeight + 2 * Appearance.spaceMedium)
            enabled: modelData.enabled && !modelData.isSeparator
            hoverEnabled: true
            onEntered: list.currentIndex = index
            onClicked: activate()
            onSelectedChanged: if (!selected) branch.source = ""

            Timer {
                interval: 180
                running: row.containsMouse && row.selected && row.modelData.hasChildren && menuWindow.visible
                onTriggered: row.openBranch()
            }
            Loader { id: branch }

            Rectangle {
                anchors.fill: parent
                radius: Appearance.spaceMedium
                color: row.selected ? Appearance.colSecondaryContainer : "transparent"
            }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 2 * Appearance.spaceLarge
                height: 1
                visible: row.modelData.isSeparator
                color: Appearance.colOutlineVariant
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Appearance.spaceLarge
                anchors.rightMargin: Appearance.spaceLarge
                spacing: Appearance.spaceLarge
                visible: !row.modelData.isSeparator
                opacity: row.enabled ? 1 : 0.38

                IconImage {
                    source: row.modelData.icon
                    visible: row.modelData.icon !== ""
                    implicitSize: Appearance.iconMedium
                }
                StyledText {
                    id: label
                    Layout.fillWidth: true
                    text: row.modelData.text
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    font.pixelSize: Appearance.textMedium
                    color: row.selected ? Appearance.colOnSecondaryContainer : Appearance.colOnSurface
                }
                Text {
                    readonly property bool radio: row.modelData.buttonType === QsMenuButtonType.RadioButton
                    readonly property bool checked: row.modelData.checkState === Qt.Checked
                    visible: row.modelData.buttonType !== QsMenuButtonType.None
                    text: radio ? (checked ? "radio_button_checked" : "radio_button_unchecked")
                        : row.modelData.checkState === Qt.PartiallyChecked ? "indeterminate_check_box"
                        : checked ? "check_box" : "check_box_outline_blank"
                    font.family: Appearance.iconFont
                    font.pixelSize: Appearance.iconMedium
                    color: Appearance.colPrimary
                }
                Text {
                    visible: row.modelData.hasChildren
                    text: "chevron_right"
                    font.family: Appearance.iconFont
                    font.pixelSize: Appearance.iconMedium
                    color: label.color
                }
            }
        }
    }
}
