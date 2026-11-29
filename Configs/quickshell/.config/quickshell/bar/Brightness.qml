import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs

Module {
    id: root

    readonly property string device: "intel_backlight"
    property real max: 0
    property real value: 0 // 0..1

    function set(v) {
        v = Math.max(0.01, Math.min(1, v)); // never fully black
        value = v;
        Quickshell.execDetached(["brightnessctl", "-q", "-d", device, "s", Math.round(v * 100) + "%"]);
    }

    text: Theme.icon(Theme.pick([0xF00DA, 0xF00DB, 0xF00DC, 0xF00DD, 0xF00DE, 0xF00DF, 0xF00E0], value))
    onScrolled: steps => set(value + steps * 0.01)
    onClicked: menu.toggle()

    FileView {
        path: "/sys/class/backlight/" + root.device + "/max_brightness"
        onLoaded: root.max = parseInt(text())
    }

    // sysfs has no change notifications, so poll (also catches the brightness keys)
    FileView {
        id: current
        path: "/sys/class/backlight/" + root.device + "/brightness"
        onLoaded: if (root.max > 0)
            root.value = parseInt(text()) / root.max
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: current.reload()
    }

    Popup {
        id: menu
        anchorItem: root
        menuWidth: 280

        Label {
            text: "Brightness"
            font.bold: true
        }

        RowLayout {
            spacing: 10

            Label {
                text: root.text
                font.pixelSize: Theme.fontSize
            }

            Slider {
                Layout.fillWidth: true
                value: root.value
                accent: Theme.colors[3]
                onMoved: v => root.set(v)
            }

            Label {
                Layout.preferredWidth: 40
                horizontalAlignment: Text.AlignRight
                text: Math.round(root.value * 100) + "%"
            }
        }
    }
}
