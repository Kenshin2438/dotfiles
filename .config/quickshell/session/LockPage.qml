pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import qs.shared
import qs.shared.components

Rectangle {
    id: page

    required property string wallpaperPath
    required property bool busy
    required property string failure
    signal submitted(string password)

    color: Appearance.colBackground
    clip: true

    Image {
        anchors.fill: parent
        anchors.margins: -48
        source: page.wallpaperPath ? `file://${page.wallpaperPath}` : ""
        sourceSize.width: 1280
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        layer.enabled: true
        layer.effect: MultiEffect {
            blurEnabled: true
            blurMax: 64
            blur: 1
        }
    }
    Rectangle {
        anchors.fill: parent
        color: Appearance.transparentize(Appearance.colBackground, 0.52)
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        anchors.centerIn: parent
        spacing: 24

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.date, "HH:mm")
            font.pixelSize: Math.min(104, page.width / 5, page.height / 5)
            font.weight: Font.Medium
            color: Appearance.colOnBackground
        }

        TextField {
            id: password

            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(300, page.width - 32)
            height: 48
            leftPadding: 46
            rightPadding: 20
            focus: true
            Component.onCompleted: forceActiveFocus()
            readOnly: page.busy
            echoMode: TextInput.Password
            passwordMaskDelay: 0
            inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
            placeholderText: page.busy ? "Please wait…" : "Password"
            Accessible.name: "Password"
            font.family: Appearance.mainFont
            font.pixelSize: Appearance.textLarge
            color: Appearance.colOnSurface
            placeholderTextColor: Appearance.colOnSurfaceVariant
            background: Pill {
                color: Appearance.transparentize(Appearance.colSurfaceContainerHigh, 0.15)
                border.color: error.visible ? Appearance.colError : Appearance.colPrimary
            }
            StyledText {
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: "lock"
                color: Appearance.colPrimary
                font.family: Appearance.iconFont
                font.pixelSize: 20
            }
            Keys.onEscapePressed: clear()
            onAccepted: {
                if (readOnly || !text.length)
                    return;
                page.submitted(text);
                clear();
            }
            onTextEdited: clearTimer.restart()
            Timer {
                id: clearTimer
                interval: 30000
                onTriggered: password.clear()
            }
            StyledText {
                id: error
                anchors.top: parent.bottom
                anchors.topMargin: Appearance.spaceLarge
                anchors.horizontalCenter: parent.horizontalCenter
                visible: page.failure !== "" && !password.text && !page.busy
                text: page.failure
                color: Appearance.colError
            }
        }
    }
}
