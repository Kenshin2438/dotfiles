pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.modules.common

PopupWindow {
    id: root

    required property Item target
    required property var menu
    property QtObject parentMenu: null
    readonly property bool isSubmenu: parentMenu !== null

    function open() {
        list.currentIndex = -1;
        visible = true;
    }

    function close() {
        visible = false;
    }

    function closeHierarchy() {
        close();
        parentMenu?.closeHierarchy();
    }

    visible: false
    grabFocus: true
    implicitWidth: 240
    implicitHeight: Math.min(400, list.contentHeight + 2 * list.anchors.margins)
    color: "transparent"

    anchor {
        item: root.target
        edges: root.isSubmenu ? Edges.Right : Edges.Bottom
        gravity: root.isSubmenu ? Edges.Right : Edges.Bottom
        adjustment: PopupAdjustment.Slide | PopupAdjustment.Flip
        margins.right: root.isSubmenu ? Appearance.spaceExtraSmall : Appearance.spaceNone
        margins.bottom: root.isSubmenu ? Appearance.spaceNone : Appearance.spaceExtraSmall
    }

    QsMenuOpener {
        id: opener
        menu: root.menu
    }

    Rectangle {
        anchors.fill: parent
        radius: Appearance.cornerSmall
        color: Appearance.colSurfaceContainerLow
        border.width: 1
        border.color: Appearance.colSecondaryContainer
        opacity: root.visible ? 1 : 0
        scale: root.visible ? 1 : 0.98
        transformOrigin: root.isSubmenu ? Item.Left : Item.Top

        Behavior on opacity {
            NumberAnimation {
                duration: 120
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: 120
            }
        }
    }

    ListView {
        id: list
        anchors.fill: parent
        anchors.margins: Appearance.spaceExtraSmall
        clip: true
        model: opener.children
        spacing: Appearance.spaceMicro
        currentIndex: -1
        keyNavigationWraps: true
        focus: root.visible
        boundsBehavior: Flickable.StopAtBounds

        delegate: MouseArea {
            id: row

            required property int index
            required property var modelData
            readonly property bool separator: modelData?.isSeparator ?? false
            readonly property bool entryEnabled: modelData?.enabled ?? false
            readonly property bool hasSubmenu: modelData?.hasChildren ?? false

            function activate() {
                if (!entryEnabled || separator)
                    return;
                if (hasSubmenu)
                    list.currentIndex = index;
                else {
                    modelData.triggered();
                    root.closeHierarchy();
                }
            }

            width: list.width
            implicitHeight: separator ? Appearance.spaceCompact : 28
            height: implicitHeight
            opacity: entryEnabled ? 1 : 0.45
            enabled: !!modelData && !separator
            hoverEnabled: true
            cursorShape: entryEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onEntered: list.currentIndex = index
            onClicked: activate()

            Rectangle {
                anchors.fill: parent
                visible: !row.separator
                radius: Appearance.cornerExtraSmall
                color: row.containsMouse && row.entryEnabled ? Appearance.colSurfaceContainerLowHover : "transparent"

                Behavior on color {
                    ColorAnimation {
                        duration: Appearance.animationDuration
                    }
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: Appearance.spaceCompact
                height: 1
                visible: row.separator
                color: Appearance.colSecondaryContainer
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Appearance.spaceCompact
                anchors.rightMargin: Appearance.spaceCompact
                spacing: Appearance.spaceCompact
                visible: !row.separator

                MaterialSymbol {
                    readonly property int buttonType: row.modelData?.buttonType ?? QsMenuButtonType.None
                    visible: buttonType !== QsMenuButtonType.None
                    text: {
                        const state = row.modelData?.checkState;
                        if (buttonType === QsMenuButtonType.RadioButton)
                            return state === Qt.Checked ? "radio_button_checked" : "radio_button_unchecked";
                        if (state === Qt.PartiallyChecked)
                            return "indeterminate_check_box";
                        return state === Qt.Checked ? "check_box" : "check_box_outline_blank";
                    }
                }

                IconImage {
                    source: row.modelData?.icon ?? ""
                    visible: source.toString() !== ""
                    implicitSize: Appearance.iconMedium
                    asynchronous: true
                    mipmap: true
                }

                Item {
                    id: labelViewport
                    readonly property int overflow: Math.max(0, Math.ceil(label.implicitWidth - width))
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    StyledText {
                        id: label
                        anchors.verticalCenter: parent.verticalCenter
                        width: labelViewport.width
                        text: row.modelData?.text ?? ""
                        font.pixelSize: Appearance.textMedium
                        elide: Text.ElideRight

                        states: State {
                            name: "reading"
                            when: root.visible && row.containsMouse && labelViewport.overflow > 0
                            PropertyChanges {
                                label.elide: Text.ElideNone
                                label.width: labelViewport.width + labelViewport.overflow
                                label.x: -labelViewport.overflow
                            }
                        }

                        transitions: Transition {
                            to: "reading"
                            SequentialAnimation {
                                PauseAnimation { duration: 400 }
                                NumberAnimation {
                                    property: "x"
                                    duration: Math.round(labelViewport.overflow / 40 * 1000)
                                }
                            }
                        }
                    }
                }

                MaterialSymbol {
                    visible: row.hasSubmenu
                    text: "chevron_right"
                    iconSize: Appearance.iconMedium
                    color: Appearance.colOutline
                }
            }

            Loader {
                active: root.visible && row.hasSubmenu && list.currentIndex === row.index

                function updateSource() {
                    if (!active)
                        source = "";
                    else if (source.toString() === "")
                        setSource("StyledMenu.qml", {
                            target: row,
                            menu: row.modelData,
                            parentMenu: root,
                            visible: true
                        });
                }

                onActiveChanged: updateSource()
                // A delegate may be created already current.
                Component.onCompleted: updateSource()
            }
        }

        Keys.onEscapePressed: root.close()
        Keys.onReturnPressed: currentItem?.activate()
        Keys.onRightPressed: {
            if (currentItem?.hasSubmenu)
                currentItem.activate();
        }
    }
}
