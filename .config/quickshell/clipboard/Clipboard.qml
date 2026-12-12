import Quickshell

Scope {
    ClipboardHistory {
        id: history
        active: panel.visible
        onCopied: panel.close()
    }

    ClipboardPanel {
        id: panel
        loadFailed: history.loadFailed
        search: query => history.search(query)
        onAccepted: entry => history.copy(entry)
        onRemoveRequested: entry => history.remove(entry)
    }
}
