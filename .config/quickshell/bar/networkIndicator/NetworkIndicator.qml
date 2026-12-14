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
        text: !Network.hasRoute ? "wifi_off" : Network.wifiDevice ? "wifi" : "lan"
        font.family: Appearance.iconFont
        font.pixelSize: Appearance.iconMedium
        color: Network.hasRoute ? Appearance.colTertiary : Appearance.colOnSurfaceVariant
    }

    HoverHandler { id: hover }
    Tooltip {
        id: details
        anchor.item: indicator
        visible: hover.hovered
        text: {
            if (!Network.hasRoute)
                return "Offline";

            const connection = `Interface: ${Network.device}\nIP: ${Network.address}`;
            return Network.ssid ? `Wi-Fi: ${Network.ssid}\n${connection}` : connection;
        }
    }
}
