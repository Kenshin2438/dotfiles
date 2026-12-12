import QtQuick
import Quickshell
import qs.shared

PopupWindow {
    property alias text: label.text
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.bottom: -Appearance.spaceLarge
    mask: Region {}
    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        radius: Appearance.spaceLarge
        color: Appearance.colSurfaceContainer
        border.color: Appearance.colOutlineVariant

        StyledText {
            id: label
            leftPadding: Appearance.spaceLarge
            rightPadding: Appearance.spaceLarge
            topPadding: Appearance.spaceMedium
            bottomPadding: Appearance.spaceMedium
            font.pixelSize: Appearance.textMedium
            textFormat: Text.PlainText
        }
    }
}
