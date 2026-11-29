import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs

Module {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool blocked: !adapter || adapter.state === BluetoothAdapterState.Blocked
    readonly property bool on: !blocked && adapter.enabled
    readonly property var devices: adapter ? adapter.devices.values : []
    readonly property var connected: devices.filter(d => d.connected)

    // connected, then paired, then nearby (only while scanning)
    readonly property var listed: devices.filter(d => d.paired || d.connected || adapter.discovering)
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))

    function deviceIcon(icon) {
        if (/headset|headphone|audio/.test(icon)) return 0xF02CB;
        if (/mouse/.test(icon)) return 0xF037D;
        if (/keyboard/.test(icon)) return 0xF030C;
        if (/phone/.test(icon)) return 0xF03F2;
        if (/computer/.test(icon)) return 0xF0322;
        return 0xF00AF;
    }

    function status(d) {
        if (d.pairing) return "Pairing…";
        if (d.state === BluetoothDeviceState.Connecting) return "Connecting…";
        if (d.state === BluetoothDeviceState.Disconnecting) return "Disconnecting…";
        if (d.connected) return d.batteryAvailable ? Math.round(d.battery * 100) + "%" : "Connected";
        return d.paired ? "Paired" : "";
    }

    function activate(d) {
        if (d.connected) {
            d.disconnect();
        } else if (d.paired) {
            d.connect();
        } else {
            d.trusted = true; // reconnect automatically next time
            d.pair(); // connects once paired, see Connections below
        }
    }

    text: Theme.icon(!on ? 0xF00B2 : connected.length > 0 ? 0xF00B1 : 0xF00AF)
    color: blocked ? Theme.colors[1] : connected.length > 0 ? Theme.colors[4] : Theme.foreground
    pixelSize: Theme.pt(14)
    dimOnHover: true
    tooltip: menu.open ? "" : connected.map(d => d.name + (d.batteryAvailable ? " | Battery: " + Math.round(d.battery * 100) + "%" : "")).join("\n")
    onClicked: menu.toggle()
    onOnChanged: if (on && menu.open)
        adapter.discovering = true

    // the switch unblocks rfkill first, then powers the adapter once BlueZ sees it
    property bool powerOnUnblock: false
    onBlockedChanged: if (!blocked && powerOnUnblock) {
        powerOnUnblock = false;
        adapter.enabled = true;
    }

    Popup {
        id: menu
        anchorItem: root
        // scan while the menu is open so new devices show up
        onOpenChanged: if (root.on)
            root.adapter.discovering = open

        RowLayout {
            Layout.fillWidth: true

            Label {
                Layout.fillWidth: true
                text: "Bluetooth"
                font.bold: true
            }

            Toggle {
                checked: root.on
                accent: Theme.colors[4]
                onToggled: {
                    // ThinkPad rfkill block powers the chip off, so there may be no adapter yet
                    if (root.blocked) {
                        root.powerOnUnblock = true;
                        Quickshell.execDetached(["rfkill", "unblock", "bluetooth"]);
                    } else if (root.adapter) {
                        root.adapter.enabled = !root.adapter.enabled;
                    }
                }
            }
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            visible: root.blocked
            text: "Blocked (rfkill), use the switch to unblock"
            color: Theme.colors[1]
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Qt.alpha(Theme.foreground, 0.2)
            visible: root.on
        }

        Repeater {
            model: root.on ? root.listed : []

            MenuRow {
                required property var modelData
                icon: Theme.icon(root.deviceIcon(modelData.icon))
                text: modelData.name || modelData.address
                detail: root.status(modelData)
                highlighted: modelData.connected
                accent: Theme.colors[4]
                onClicked: root.activate(modelData)

                Connections {
                    target: modelData
                    function onPairedChanged() {
                        if (modelData.paired)
                            modelData.connect();
                    }
                }
            }
        }

        Label {
            visible: root.on
            text: root.adapter?.discovering ? "Scanning…" : (root.listed.length === 0 ? "No devices" : "")
            opacity: 0.6
        }
    }
}
