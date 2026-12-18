import QtQuick
import QtQuick.Layouts
import qs.shared
import qs.shared.components

RowLayout {
    id: root

    required property int percentage
    required property bool muted

    spacing: Appearance.spaceLarge

    Pill {
        id: track
        Layout.fillWidth: true
        implicitHeight: Appearance.spaceLarge
        color: Appearance.colSurfaceContainerHighest

        Pill {
            visible: !root.muted
            width: track.width * Math.max(0, Math.min(100, root.percentage)) / 100
            height: track.height
            color: Appearance.colPrimary

            Behavior on width {
                enabled: root.visible
                SmoothNumberAnimation {}
            }
        }
    }
    StyledText {
        Layout.preferredWidth: Math.max(4 * Appearance.textMedium, implicitWidth)
        horizontalAlignment: Text.AlignRight
        text: root.muted ? "Muted" : `${root.percentage}%`
    }
}
