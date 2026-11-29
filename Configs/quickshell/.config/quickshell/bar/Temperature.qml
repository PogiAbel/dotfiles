import QtQuick
import Quickshell.Io
import qs

Module {
    id: root

    property int celsius: 0

    text: celsius + "°C"

    // hwmon numbering changes between boots, so find the CPU sensor by name
    Process {
        running: true
        command: ["sh", "-c", "grep -l '^coretemp$' /sys/class/hwmon/*/name | head -1"]
        stdout: StdioCollector {
            onStreamFinished: if (text.trim() !== "")
                sensor.path = text.trim().replace(/name$/, "temp1_input")
        }
    }

    FileView {
        id: sensor
        onLoaded: root.celsius = Math.round(parseInt(text()) / 1000)
    }

    Timer {
        interval: 10000
        running: sensor.path !== ""
        repeat: true
        onTriggered: sensor.reload()
    }
}
