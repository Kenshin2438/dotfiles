pragma ComponentBehavior: Bound

import QtQuick
import qs.modules.common
import qs.modules.common.widgets
import qs.services

Row {
    id: root
    spacing: Appearance.spaceLarge

    function usedOf(total, free) {
        return `${((total - free) / 1048576).toFixed(1)} / ${(total / 1048576).toFixed(1)} GiB`;
    }

    function memoryDetails() {
        return `Memory: ${root.usedOf(ResourceUsage.memoryTotal, ResourceUsage.memoryFree)}\n`
            + `Swap: ${ResourceUsage.swapTotal ? root.usedOf(ResourceUsage.swapTotal, ResourceUsage.swapFree) : "Disabled"}`
    }

    Repeater {
        model: ["MEM", "CPU"]
        delegate: StyledText {
            id: meter
            required property string modelData
            readonly property bool memory: modelData === "MEM"
            readonly property real usage: memory ? ResourceUsage.memoryUsedPercentage : ResourceUsage.cpuUsage

            height: Appearance.barHeight
            text: `${modelData} ${String(Math.round(usage * 100)).padStart(3, " ")}%`
            textFormat: Text.PlainText
            font.pixelSize: Appearance.textMedium
            color: memory ? Appearance.colPrimary : Appearance.colSecondary

            HoverHandler { id: hover }
            Tooltip {
                anchor.item: meter
                visible: hover.hovered
                text: meter.memory ? root.memoryDetails() : [meter.text, ...ResourceUsage.cpuCoreUsages.map((usage, core) =>
                    `Core ${core}: ${Math.round(usage * 100)}%`)].join("\n")
            }
        }
    }

    StyledText {
        height: Appearance.barHeight
        text: Network.label
        textFormat: Text.PlainText
        font.pixelSize: Appearance.textMedium
        color: Appearance.colTertiary
    }
}
