pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.shared
import qs.shared.components

SearchPanel {
    id: launcher

    target: "launcher"
    placeholder: "Search applications"
    emptyText: "No applications found."
    search: query => {
        const matches = [];
        for (const entry of DesktopEntries.applications.values) {
            const app = entry as DesktopEntry;
            if (!app || app.noDisplay || !app.name)
                continue;
            const name = app.name.toLowerCase();
            let rank = 0;
            if (query && query !== name) {
                if (name.startsWith(query))
                    rank = 1;
                else if (name.includes(query))
                    rank = 2;
                else if ([app.genericName, app.id, app.comment, ...app.keywords].some(value => value.toLowerCase().includes(query)))
                    rank = 3;
                else
                    continue;
            }
            matches.push({app, rank});
        }
        matches.sort((a, b) => a.rank - b.rank || a.app.name.localeCompare(b.app.name) || a.app.id.localeCompare(b.app.id));
        return matches.map(match => match.app);
    }
    onAccepted: app => {
        if (!app?.id)
            return;
        const desktopId = app.id.endsWith(".desktop") ? app.id : app.id + ".desktop";
        close();
        Quickshell.execDetached(["uwsm", "app", "--", desktopId]);
    }

    resultDelegate: SearchResult {
        id: row

        required property DesktopEntry modelData
        label: modelData.name
        onActivated: launcher.accepted(modelData)

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Appearance.spaceLarge
            anchors.rightMargin: Appearance.spaceLarge
            spacing: Appearance.spaceLarge + Appearance.spaceMedium

            Item {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26

                Image {
                    id: icon
                    anchors.fill: parent
                    source: row.modelData.icon.startsWith("/") ? "file://" + row.modelData.icon : Quickshell.iconPath(row.modelData.icon, true)
                    sourceSize: Qt.size(26, 26)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                }
                StyledText {
                    anchors.centerIn: parent
                    visible: icon.status !== Image.Ready
                    text: "apps"
                    font.family: Appearance.iconFont
                    font.pixelSize: 22
                    color: row.selected ? Appearance.colOnPrimaryContainer : Appearance.colOnSurfaceVariant
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: row.modelData.name
                    textFormat: Text.PlainText
                    maximumLineCount: 1
                    elide: Text.ElideRight
                    font.weight: Font.Medium
                    color: row.selected ? Appearance.colOnPrimaryContainer : Appearance.colOnSurface
                }
                StyledText {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: row.modelData.genericName && row.modelData.genericName !== row.modelData.name
                        ? row.modelData.genericName : row.modelData.comment
                    textFormat: Text.PlainText
                    maximumLineCount: 1
                    elide: Text.ElideRight
                    font.pixelSize: Appearance.textSmall
                    color: row.selected ? Appearance.colOnPrimaryContainer : Appearance.colOnSurfaceVariant
                }
            }
        }
    }
}
