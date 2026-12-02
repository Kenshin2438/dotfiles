pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.modules.common
import qs.modules.common.widgets
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: panel

        required property ShellScreen modelData

        screen: modelData
        anchors.top: true
        anchors.left: true
        anchors.right: true
        implicitHeight: Appearance.barHeight
        exclusiveZone: Appearance.barHeight
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "quickshell:bar"
        WlrLayershell.layer: WlrLayer.Top

        Item {
            id: content

            readonly property int compact: panel.modelData.width <= 1000 ? 2 : panel.modelData.width <= 1300 ? 1 : 0
            readonly property int statusModuleWidth: compact === 2 ? 155 : compact === 1 ? 180 : 205

            anchors.fill: parent

            Rectangle {
                anchors.fill: parent
                color: Appearance.colSurface
            }

            Item {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: middle.left

                ActiveWindow {
                    anchors.fill: parent
                    anchors.margins: Appearance.spaceInset
                    screen: panel.modelData
                }
            }

            Row {
                id: middle
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Appearance.spaceMicro

                BarGroup {
                    anchors.verticalCenter: parent.verticalCenter
                    Resources {
                        Layout.fillWidth: true
                    }
                }

                BarGroup {
                    anchors.verticalCenter: parent.verticalCenter
                    padding: Appearance.spaceMicro
                    Workspaces {
                        screen: panel.modelData
                        Layout.fillHeight: true
                    }
                }

                BarGroup {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: content.statusModuleWidth
                    ClockWidget {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        showDate: content.compact < 2
                    }
                    BatteryIndicator {
                        Layout.alignment: Qt.AlignVCenter
                    }
                }
            }

            RowLayout {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                anchors.rightMargin: Appearance.spaceEdge
                spacing: Appearance.spaceCompact

                SysTray {
                    visible: content.compact === 0
                    Layout.fillHeight: true
                }

                MaterialSymbol {
                    text: Network.materialSymbol
                    iconSize: Appearance.iconLarge
                    Layout.alignment: Qt.AlignVCenter
                }
            }
        }
    }
}
