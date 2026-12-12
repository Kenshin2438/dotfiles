pragma ComponentBehavior: Bound

import qs.shared.components

SearchPanel {
    id: panel

    required property bool loadFailed
    signal removeRequested(var entry)

    target: "clipboard"
    placeholder: "Search clipboard"
    emptyText: loadFailed ? "Unable to load clipboard history." : "Clipboard history is empty."
    resultDelegate: ClipboardResult {
        id: result
        previewSource: preview.source
        ClipboardPreview {
            id: preview
            entry: result.modelData
        }
        onActivated: panel.accepted(modelData)
        onRemoveRequested: panel.removeRequested(modelData)
    }
}
