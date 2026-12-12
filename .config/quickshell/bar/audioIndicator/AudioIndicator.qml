import QtQuick
import QtQuick.Layouts
import qs.shared
import qs.shared.components

RowLayout {
    id: indicator

    required property bool available
    required property bool muted
    required property int percentage

    spacing: Appearance.spaceMedium

    StyledText {
        text: !indicator.available || indicator.muted ? "volume_off"
            : indicator.percentage === 0 ? "volume_mute"
            : indicator.percentage < 50 ? "volume_down" : "volume_up"
        font.family: Appearance.iconFont
        font.pixelSize: Appearance.iconMedium
        color: !indicator.available ? Appearance.colOnSurfaceVariant
            : indicator.muted ? Appearance.colError : Appearance.colPrimary
    }
    StyledText {
        text: !indicator.available ? "—" : indicator.muted ? "Muted" : `${indicator.percentage}%`
        font.pixelSize: Appearance.textMedium
    }
}
