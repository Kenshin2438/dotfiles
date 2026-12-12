pragma ComponentBehavior: Bound

import Quickshell.Io

Process {
    required property var entry
    readonly property string source: output.text ? "data:image/png;base64," + output.text : ""

    running: !!entry.format
    command: ["bash", "-o", "pipefail", "-c",
        entry.format === "svg"
            ? 'cliphist decode "$1" | rsvg-convert --keep-aspect-ratio -w 200 -h 136 | base64 -w0'
            : 'cliphist decode "$1" | magick "$2:-[0]" -thumbnail "200x136>" -strip png:- | base64 -w0',
        "preview", entry.id, entry.format ?? ""]
    stdout: StdioCollector { id: output }
}
