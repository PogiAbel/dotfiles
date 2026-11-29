import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs

Module {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false

    function setVolume(v) {
        if (sink)
            sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    text: Theme.icon(muted ? 0xF075F : Theme.pick([0xF057F, 0xF0580, 0xF057E], volume))
    color: muted ? Theme.colors[3] : Theme.foreground
    pixelSize: Theme.pt(14)
    dimOnHover: true
    tooltip: menu.open ? "" : "Volume: " + Math.round(volume * 100) + "%\n" + (sink?.description ?? "")
    onScrolled: steps => setVolume(volume + steps * 0.01)
    onClicked: event => {
        if (event.button === Qt.RightButton)
            Quickshell.execDetached(["pavucontrol", "-t", "3"]);
        else
            menu.toggle();
    }

    PwObjectTracker {
        objects: [root.sink]
    }

    Popup {
        id: menu
        anchorItem: root
        menuWidth: 280

        Label {
            Layout.fillWidth: true
            text: root.sink?.description ?? "No output"
            elide: Text.ElideRight
            font.bold: true
        }

        RowLayout {
            spacing: 10

            Label {
                text: root.text
                color: root.color
                font.pixelSize: Theme.pt(14)

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.sink)
                        root.sink.audio.muted = !root.muted
                }
            }

            Slider {
                Layout.fillWidth: true
                value: root.volume
                accent: root.muted ? Qt.alpha(Theme.colors[4], 0.4) : Theme.colors[4]
                onMoved: v => root.setVolume(v)
            }

            Label {
                Layout.preferredWidth: 40
                horizontalAlignment: Text.AlignRight
                text: Math.round(root.volume * 100) + "%"
            }
        }
    }
}
