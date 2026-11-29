import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs

Module {
    id: root

    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool muted: source?.audio?.muted ?? false

    text: Theme.icon(muted ? 0xF036D : 0xF036C)
    color: muted ? Theme.colors[1] : Theme.foreground
    pixelSize: Theme.pt(14)
    dimOnHover: true
    onClicked: event => {
        if (event.button === Qt.RightButton)
            Quickshell.execDetached(["pavucontrol", "-t", "4"]);
        else if (source)
            source.audio.muted = !muted;
    }

    PwObjectTracker {
        objects: [root.source]
    }
}
