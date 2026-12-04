pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.modules.common
import qs.modules.common.widgets

RowLayout {
    readonly property bool hasItems: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items
        delegate: MouseArea {
            id: trayItem

            required property SystemTrayItem modelData
            implicitWidth: icon.implicitWidth
            implicitHeight: icon.implicitHeight
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

            onClicked: event => {
                if (event.button === Qt.LeftButton)
                    modelData.activate();
                else if (event.button === Qt.MiddleButton)
                    modelData.secondaryActivate();
                else if (modelData.hasMenu)
                    trayMenu.visible = !trayMenu.visible;
            }

            IconImage {
                id: icon
                anchors.centerIn: parent
                source: trayItem.modelData.icon
                implicitSize: Appearance.iconMedium
            }

            StyledMenu {
                id: trayMenu
                menu: trayItem.modelData.menu
                target: trayItem
            }
        }
    }
}
