import QtQuick
import Quickshell.Services.UPower
import qs.modules.common
import qs.modules.common.widgets

Pill {
    id: root

    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property real charge: Math.max(0, Math.min(battery?.percentage ?? 0, 1))
    readonly property bool charging: battery?.state === UPowerDeviceState.Charging
    readonly property bool lowBattery: charge <= 0.2 && !charging

    implicitWidth: 48
    implicitHeight: 18
    visible: battery?.ready === true && battery.type === UPowerDeviceType.Battery && battery.isPresent
    color: Appearance.colSurfaceContainerHighest

    StyledText {
        id: label
        anchors.centerIn: parent
        font.pixelSize: Appearance.textMedium
        text: `${Math.round(root.charge * 100)}%${root.charging ? " ⚡" : ""}`
    }

    Item {
        width: root.width * root.charge
        height: root.height
        clip: true

        Pill {
            width: root.width
            height: root.height
            color: root.lowBattery ? Appearance.colError : Appearance.colPrimary

            StyledText {
                anchors.centerIn: parent
                text: label.text
                font: label.font
                color: root.lowBattery ? Appearance.colOnError : Appearance.colOnPrimary
            }
        }
    }
}
