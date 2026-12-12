pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool available: observedSink !== null
    property PwNode observedSink: null
    property int percentage: 0
    property bool muted: false
    signal changed()

    function sample() {
        if (!sink?.ready || !sink.audio || sink.audio.volumes.length === 0) {
            observedSink = null;
            return;
        }

        const newPercentage = Math.round(sink.audio.volume * 100);
        const newMuted = sink.audio.muted;
        // A newly discovered output is a baseline, not a volume adjustment.
        const notify = observedSink === sink && (percentage !== newPercentage || muted !== newMuted);
        observedSink = sink;
        percentage = newPercentage;
        muted = newMuted;
        if (notify)
            changed();
    }

    onSinkChanged: Qt.callLater(root.sample)

    PwObjectTracker {
        objects: [root.sink]
    }

    Connections {
        target: root.sink
        function onReadyChanged() { Qt.callLater(root.sample); }
    }

    Connections {
        target: root.sink?.audio ?? null
        function onVolumesChanged() { Qt.callLater(root.sample); }
        function onMutedChanged() { Qt.callLater(root.sample); }
    }
}
