import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root

    property bool showDate: true
    implicitWidth: layout.implicitWidth
    implicitHeight: Appearance.barHeight

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    RowLayout {
        id: layout
        anchors.centerIn: parent
        spacing: Appearance.spaceTight

        StyledText {
            text: Qt.locale().toString(clock.date, "yyyy/MM/dd HH:mm")
            color: Appearance.colOnSurfaceVariant
            font.pixelSize: Appearance.textLarge
        }
    }
}
