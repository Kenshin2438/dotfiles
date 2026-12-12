pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.shared
import qs.shared.components

SearchResult {
    id: row

    required property var modelData
    required property string previewSource
    readonly property bool isImage: !!modelData.format
    signal removeRequested()

    height: isImage ? 76 : 46
    label: isImage ? `${modelData.format.toUpperCase()} image` : modelData.text

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Appearance.spaceLarge
        anchors.rightMargin: Appearance.spaceLarge
        spacing: Appearance.spaceLarge

        Image {
            visible: row.isImage
            Layout.preferredWidth: 100
            Layout.preferredHeight: 68
            source: row.previewSource
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            cache: false
        }
        StyledText {
            visible: !row.isImage
            text: "subject"
            font.family: Appearance.iconFont
            color: row.selected ? Appearance.colOnPrimaryContainer : Appearance.colPrimary
        }
        StyledText {
            Layout.fillWidth: true
            text: row.label
            textFormat: Text.PlainText
            maximumLineCount: 2
            wrapMode: Text.Wrap
            elide: Text.ElideRight
            color: row.selected ? Appearance.colOnPrimaryContainer : Appearance.colOnSurface
        }
        AbstractButton {
            id: remove
            implicitWidth: 28
            implicitHeight: 28
            Accessible.name: "Remove from clipboard history"
            onClicked: row.removeRequested()
            background: Pill { color: remove.hovered ? Appearance.colSurfaceBright : "transparent" }
            contentItem: StyledText {
                horizontalAlignment: Text.AlignHCenter
                text: "close"
                font.family: Appearance.iconFont
                font.pixelSize: Appearance.iconMedium
            }
        }
    }
}
