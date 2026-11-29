import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs

Module {
    id: root

    readonly property var dev: UPower.displayDevice
    readonly property real level: dev.percentage // 0..1
    readonly property bool charging: dev.state === UPowerDeviceState.Charging
    readonly property bool plugged: !UPower.onBattery && !charging

    // power-profiles-daemon profiles, in menu order
    readonly property var profiles: [
        { profile: PowerProfile.PowerSaver, name: "Power Saver", icon: 0xF032A },
        { profile: PowerProfile.Balanced, name: "Balanced", icon: 0xF05D1 },
        { profile: PowerProfile.Performance, name: "Performance", icon: 0xF04C5 }
    ]

    function duration(s) {
        return Math.floor(s / 3600) + " h " + Math.floor(s % 3600 / 60) + " min";
    }

    visible: dev.isLaptopBattery
    text: {
        const pct = Math.round(level * 100) + "%";
        return charging ? Theme.icon(0xF5E7) + "  " + pct : plugged ? Theme.icon(0xF1E6) + "  " + pct : pct;
    }
    // same precedence as waybar's style.css: critical > charging > plugged
    color: level <= 0.15 ? Theme.colors[3] : charging ? Theme.colors[2] : plugged ? Theme.colors[4] : Theme.foreground
    onClicked: menu.toggle()

    Popup {
        id: menu
        anchorItem: root
        menuWidth: 260

        Label {
            Layout.fillWidth: true
            text: Theme.icon(Theme.pick([0xF244, 0xF243, 0xF242, 0xF241, 0xF240], root.level)) + "   "
                + Math.round(root.level * 100) + "%  ·  "
                + (root.charging ? "Charging, full in " + root.duration(root.dev.timeToFull)
                    : root.plugged ? "Plugged in"
                    : root.duration(root.dev.timeToEmpty) + " left")
            color: root.color
            font.bold: true
            elide: Text.ElideRight
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Qt.alpha(Theme.foreground, 0.2)
        }

        Repeater {
            model: root.profiles.filter(p => p.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)

            MenuRow {
                required property var modelData
                icon: Theme.icon(modelData.icon)
                text: modelData.name
                detail: PowerProfiles.profile === modelData.profile ? "Active" : ""
                highlighted: PowerProfiles.profile === modelData.profile
                accent: Theme.colors[2]
                onClicked: PowerProfiles.profile = modelData.profile
            }
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            visible: PowerProfiles.degradationReason !== PerformanceDegradationReason.None
            text: "Performance limited: " + PerformanceDegradationReason.toString(PowerProfiles.degradationReason)
            color: Theme.colors[3]
        }
    }
}
