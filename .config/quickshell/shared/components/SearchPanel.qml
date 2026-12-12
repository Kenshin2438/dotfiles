pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.shared

OverlayPanel {
    id: panel

    required property string placeholder
    required property string emptyText
    required property var search
    required property Component resultDelegate
    signal accepted(var entry)

    implicitWidth: Math.min(480, (targetScreen?.width ?? 480) - 16)
    implicitHeight: Math.min(384, (targetScreen?.height ?? 384) - 16)

    content: Rectangle {
        id: card
        readonly property var matches: panel.search(field.text.trim().toLowerCase())

        radius: Appearance.spaceLarge * 2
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
                    placeholderText: panel.placeholder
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
                    Keys.onEscapePressed: panel.close()
                    onAccepted: {
                        if (list.currentIndex >= 0 && list.currentIndex < list.count)
                            panel.accepted(card.matches[list.currentIndex]);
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
                delegate: panel.resultDelegate

                StyledText {
                    anchors.centerIn: parent
                    visible: !list.count
                    horizontalAlignment: Text.AlignHCenter
                    text: field.text.trim() ? "No matching results\nTry another search." : panel.emptyText
                    color: Appearance.colOnSurfaceVariant
                }
            }
        }
    }
}
