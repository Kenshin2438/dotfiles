import QtQuick
import qs.shared
import qs.shared.components

Item {
    id: indicator

    implicitWidth: Appearance.iconMedium
    implicitHeight: Appearance.barHeight
    Accessible.name: details.text

    StyledText {
        anchors.centerIn: parent
        text: !Network.hasRoute ? "wifi_off" : Network.wireless ? "wifi" : "lan"
        font.family: Appearance.iconFont
        font.pixelSize: Appearance.iconMedium
        color: Network.hasRoute ? Appearance.colTertiary : Appearance.colOnSurfaceVariant
    }

    HoverHandler { id: hover }
    Tooltip {
        id: details
        anchor.item: indicator
        visible: hover.hovered
        text: Network.hasRoute ? `Interface: ${Network.device}\nIP: ${Network.address}` : "Offline"
    }
}
