pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets
import qs.services

Item {
    id: root

    implicitWidth: layout.implicitWidth + layout.anchors.leftMargin + layout.anchors.rightMargin
    implicitHeight: Appearance.barHeight

    function formatUsage(total, free) {
        const used = total - free;
        return `${(used / 1048576).toFixed(1)} / ${(total / 1048576).toFixed(1)} GiB`;
    }

    function formatCpuUsage() {
        return [`CPU 总体：${Math.round(ResourceUsage.cpuUsage * 100)}%`, ...ResourceUsage.cpuCoreUsages.map((usage, core) => `核心 ${core}：${Math.round(usage * 100)}%`)].join("\n");
    }

    function formatMemoryUsage() {
        const memory = root.formatUsage(ResourceUsage.memoryTotal, ResourceUsage.memoryFree);
        const swap = ResourceUsage.swapTotal > 0 ? root.formatUsage(ResourceUsage.swapTotal, ResourceUsage.swapFree) : "未启用";
        return `内存：${memory}\nSWAP：${swap}`;
    }

    RowLayout {
        id: layout
        anchors.fill: parent
        anchors.leftMargin: Appearance.spaceMicro
        anchors.rightMargin: Appearance.spaceMicro
        spacing: Appearance.spaceSmall

        Repeater {
            model: 2
            delegate: MouseArea {
                id: meter

                required property int index
                readonly property bool isMemory: index === 0
                readonly property real percentage: isMemory ? ResourceUsage.memoryUsedPercentage : ResourceUsage.cpuUsage
                readonly property int warningThreshold: 90
                implicitWidth: meterLayout.implicitWidth
                implicitHeight: Appearance.barHeight
                hoverEnabled: true

                Tooltip {
                    target: meter
                    text: meter.isMemory ? root.formatMemoryUsage() : root.formatCpuUsage()
                }

                RowLayout {
                    id: meterLayout
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Appearance.spaceMicro

                    MaterialSymbol {
                        text: meter.isMemory ? "memory" : "planner_review"
                        fill: 1
                        iconSize: Appearance.iconMedium
                        color: meter.percentage * 100 >= meter.warningThreshold ? Appearance.colError : Appearance.colOnSecondaryContainer
                    }

                    StyledText {
                        id: usageLabel
                        // Native rendering can extend the ink a pixel past the measured advance.
                        Layout.preferredWidth: Math.ceil(usageMetrics.advanceWidth) + 1
                        Layout.minimumWidth: Layout.preferredWidth
                        Layout.maximumWidth: Layout.preferredWidth
                        horizontalAlignment: Text.AlignRight
                        text: `${Math.round(meter.percentage * 100)}%`
                        color: Appearance.colOnSurfaceVariant
                        font.pixelSize: Appearance.textSmall

                        TextMetrics {
                            id: usageMetrics
                            font: usageLabel.font
                            renderType: usageLabel.renderType
                            text: "000%"
                        }
                    }
                }
            }
        }
    }
}
