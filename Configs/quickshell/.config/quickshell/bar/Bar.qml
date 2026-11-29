import QtQuick
import Quickshell
import qs

PanelWindow {
    id: bar

    required property var modelData

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: Theme.background

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Row {
        anchors.left: parent.left
        height: parent.height

        Module {
            text: Qt.formatDate(clock.date, "yyyy-MM-dd")
            color: Theme.colors[4]
        }

        Workspaces {
            screenName: bar.screen.name
        }
    }

    Clock {
        anchors.centerIn: parent
    }

    Row {
        anchors.right: parent.right
        height: parent.height

        Cpu {}
        Battery {}
        Temperature {}
        Microphone {}
        Audio {}
        Brightness {}
        Bluetooth {}
        Network {}
    }
}
