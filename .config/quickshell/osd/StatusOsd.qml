import QtQuick
import QtQuick.Layouts
import qs.shared
import qs.shared.components

RowLayout {
    id: root

    required property string label
    required property bool active

    spacing: Appearance.spaceLarge

    StyledText {
        Layout.fillWidth: true
        text: root.label
        elide: Text.ElideRight
    }
    StyledText {
        text: root.active ? "On" : "Off"
        color: root.active ? Appearance.colPrimary : Appearance.colOnSurfaceVariant
    }
}
