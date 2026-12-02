import QtQuick
import qs.modules.common

Item {
    id: root

    anchors.fill: parent
    required property int index
    property int buttonWidth: 26
    property int indicatorMargin: Appearance.spaceMicro
    property int indicatorSize: 22
    property real fastIndex: index
    property real slowIndex: index
    property alias color: indicatorRect.color

    Behavior on fastIndex {
        NumberAnimation {
            duration: 100
            easing.type: Easing.OutSine
        }
    }

    Behavior on slowIndex {
        NumberAnimation {
            duration: 300
            easing.type: Easing.OutSine
        }
    }

    Rectangle {
        id: indicatorRect
        anchors.verticalCenter: parent.verticalCenter
        property real position: Math.min(root.fastIndex, root.slowIndex) * root.buttonWidth + root.indicatorMargin
        property real length: Math.abs(root.fastIndex - root.slowIndex) * root.buttonWidth + root.indicatorSize

        x: position
        implicitWidth: length
        implicitHeight: root.indicatorSize
        radius: height / 2
        color: Appearance.colPrimary
    }
}
