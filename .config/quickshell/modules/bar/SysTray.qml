pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.modules.common
import qs.modules.common.widgets

Item {
    implicitWidth: layout.implicitWidth
    implicitHeight: Appearance.barHeight

    RowLayout {
        id: layout
        anchors.centerIn: parent
        spacing: Appearance.spaceInset

        Repeater {
            model: SystemTray.items.values
            delegate: MouseArea {
                id: trayItem

                required property SystemTrayItem modelData
                implicitWidth: 20
                implicitHeight: 20
                Layout.alignment: Qt.AlignVCenter
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor

                onClicked: event => {
                    if (event.button === Qt.LeftButton)
                        modelData.activate();
                    else if (event.button === Qt.MiddleButton)
                        modelData.secondaryActivate();
                    else if (event.button === Qt.RightButton && modelData.hasMenu) {
                        if (menu.visible)
                            menu.close();
                        else
                            menu.open();
                    }
                    event.accepted = true;
                }

                IconImage {
                    anchors.centerIn: parent
                    source: trayItem.modelData.icon
                    implicitSize: Appearance.iconMedium
                    asynchronous: true
                    mipmap: true
                }

                StyledMenu {
                    id: menu
                    target: trayItem
                    menu: trayItem.modelData.menu
                }
            }
        }
    }
}
