import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs

Module {
    id: root

    property real usage: 0 // all cores, 0..1
    property var cores: [] // per core, 0..1
    property var prev: []
    property string ghz: ""

    text: Theme.icon(Theme.pick([0x2801, 0x2809, 0x2819, 0x281B, 0x281F, 0x283F], usage))
    pixelSize: Theme.pt(14)
    dimOnHover: true
    onClicked: Quickshell.execDetached(["kitty", "-e", "btm"])

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            // "cpu" then "cpu0".."cpuN": user nice system idle iowait irq softirq steal ...
            const now = text().split("\n").filter(l => l.startsWith("cpu")).map(l => {
                const t = l.trim().split(/\s+/).slice(1).map(Number);
                return { idle: t[3] + t[4], total: t.reduce((a, b) => a + b, 0) };
            });
            if (root.prev.length === now.length) {
                const load = now.map((c, i) => {
                    const dt = c.total - root.prev[i].total;
                    return dt > 0 ? 1 - (c.idle - root.prev[i].idle) / dt : 0;
                });
                root.usage = load[0];
                root.cores = load.slice(1);
            }
            root.prev = now;
        }
    }

    FileView {
        id: cpuinfo
        path: "/proc/cpuinfo"
        onLoaded: {
            const mhz = text().match(/^cpu MHz\s*:\s*[\d.]+/gm).map(l => parseFloat(l.split(":")[1]));
            root.ghz = (mhz.reduce((a, b) => a + b, 0) / mhz.length / 1000).toFixed(2);
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            stat.reload();
            if (root.hovered)
                cpuinfo.reload();
        }
    }

    Tooltip {
        target: root
        show: root.hovered

        ColumnLayout {
            spacing: 6

            Label {
                text: "CPU " + Math.round(root.usage * 100) + "%  ·  " + root.ghz + " GHz"
                font.bold: true
            }

            GridLayout {
                columns: 2
                rowSpacing: 4
                columnSpacing: 16

                Repeater {
                    model: root.cores

                    RowLayout {
                        spacing: 6

                        Label {
                            Layout.preferredWidth: 28
                            text: "C" + index
                            opacity: 0.6
                        }

                        Rectangle {
                            Layout.preferredWidth: 80
                            Layout.preferredHeight: 8
                            color: Qt.alpha(Theme.foreground, 0.2)

                            Rectangle {
                                width: parent.width * modelData
                                height: parent.height
                                color: modelData > 0.8 ? Theme.colors[3] : modelData > 0.5 ? Theme.colors[6] : Theme.colors[5]
                            }
                        }

                        Label {
                            Layout.preferredWidth: 36
                            horizontalAlignment: Text.AlignRight
                            text: Math.round(modelData * 100) + "%"
                        }
                    }
                }
            }
        }
    }
}
