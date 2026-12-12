import QtQuick
import qs.shared

Loader {
    id: root

    property bool shown: true

    opacity: shown ? 1 : 0
    visible: opacity > 0
    active: opacity > 0

    Behavior on opacity {
        NumberAnimation {
            duration: Appearance.animationDuration
        }
    }
}
