pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: history

    required property bool active
    readonly property bool loadFailed: reader.failed
    signal copied()

    function search(query: string): var {
        if (!query) return reader.entries;
        return reader.entries.filter(entry => {
            const text = entry.format ? `image 图片 ${entry.format}` : entry.text;
            return text.toLowerCase().includes(query);
        });
    }

    function copy(entry): void {
        if (copier.running) return;
        copier.exec(["sh", "-c", `
            decoded=$(mktemp -- "\${XDG_RUNTIME_DIR:?}/cliphist-decode.XXXXXXXXXX") || exit
            trap 'rm -f -- "$decoded"' EXIT
            trap 'exit 1' HUP INT TERM
            cliphist decode "$1" > "$decoded" && [ -s "$decoded" ] || exit 1
            { rm -f -- "$decoded" && exec wl-copy --type "$2"; } < "$decoded"
        `, "copy", entry.id, entry.mime]);
    }

    function remove(entry): void {
        if (!remover.running)
            remover.exec(["sh", "-c", 'printf %s "$1" | cliphist delete', "delete", entry.id]);
    }

    onActiveChanged: {
        if (active) {
            refresh.restart();
        } else {
            reader.entries = [];
            reader.failed = false;
        }
    }

    component Watcher: Process {
        required property string clipboardType
        command: ["wl-paste", "--type", clipboardType, "--watch", "sh", "-c", "cliphist store && echo changed"]
        running: true
        stdout: SplitParser {
            onRead: if (history.active) refresh.restart()
        }
    }
    Watcher { clipboardType: "text" }
    Watcher { clipboardType: "image" }

    Timer {
        id: refresh
        interval: 30
        onTriggered: {
            if (!history.active) return;
            if (reader.running) restart();
            else reader.running = true;
        }
    }

    Process {
        id: reader
        property var entries: []
        property bool failed: false

        function parse(line: string): var {
            const match = /^(\d+)\t([\s\S]*)$/.exec(line);
            if (!match) return null;
            const [, id, text] = match;
            const imageMatch = /^\[\[ binary data .* (png|jpeg|gif|bmp|tiff|webp|avif) \d+x\d+ \]\]$/.exec(text);
            if (imageMatch) return {id, format: imageMatch[1], mime: `image/${imageMatch[1]}`};
            // cliphist 0.7 emits raw previews for formats its image decoder doesn't recognize.
            if (/^RIFF[\s\S]{1,4}WEBPVP8/.test(text)) return {id, format: "webp", mime: "image/webp"};
            if (/^\x00\x00[\s\S]{1,2}ftypavi[fs]/.test(text)) return {id, format: "avif", mime: "image/avif"};
            if (/^\s*(?:<\?xml[^>]*>\s*)?<svg\b[^>]*\bxmlns=["']http:\/\/www\.w3\.org\/2000\/svg["']/.test(text))
                return {id, format: "svg", mime: "image/svg+xml"};
            return {id, text, mime: "text/plain;charset=utf-8"};
        }

        // Match cliphist 0.7's per-entry size limit so searches reach the end of stored text.
        command: ["cliphist", "-preview-width", "5000000", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (history.active)
                    reader.entries = text.split("\n").map(reader.parse).filter(Boolean);
            }
        }
        stderr: StdioCollector { id: errors }
        onExited: code => failed = history.active && code !== 0 && !errors.text.includes("please store something first")
    }

    Process {
        id: copier
        onExited: code => {
            if (code === 0) history.copied();
            else refresh.restart();
        }
    }

    Process {
        id: remover
        onExited: refresh.restart()
    }
}
