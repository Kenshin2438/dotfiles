pragma ComponentBehavior: Bound

import QtQuick

KeyboardLock {
    id: root

    required property OsdWindow window
    required property string symbol
    required property string label

    onToggled: root.window.present(root.symbol, status)

    Component {
        id: status
        StatusOsd {
            label: root.label
            active: root.active
        }
    }
}
