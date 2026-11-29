import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import qs

Module {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var networks: wifi ? wifi.networks.values.filter(n => n.name !== "") : []
    readonly property var network: networks.find(n => n.connected) ?? null
    readonly property var sorted: networks.slice().sort((a, b) =>
        (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength))

    property string expanded: "" // network waiting for a password
    property string error: ""

    readonly property var signalIcons: [0xF092F, 0xF091F, 0xF0922, 0xF0925, 0xF0928]

    function secured(n) {
        return n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Owe;
    }

    function enterprise(n) {
        return [WifiSecurityType.Wpa2Eap, WifiSecurityType.WpaEap, WifiSecurityType.Wpa3SuiteB192, WifiSecurityType.Leap].includes(n.security);
    }

    function activate(n) {
        error = "";
        if (n.connected) {
            n.disconnect();
        } else if (n.known || !secured(n)) {
            expanded = "";
            n.connect();
        } else if (enterprise(n)) {
            error = n.name + ": enterprise Wi-Fi, use nmtui (right-click)";
        } else {
            expanded = expanded === n.name ? "" : n.name;
        }
    }

    function status(n) {
        if (n.state === ConnectionState.Connecting) return "Connecting…";
        if (n.state === ConnectionState.Disconnecting) return "Disconnecting…";
        if (n.connected) return "Connected";
        return n.known ? "Saved" : "";
    }

    text: Theme.icon(wired ? 0xF0200
        : network ? Theme.pick(signalIcons, network.signalStrength)
        : !Networking.wifiEnabled ? 0xF092D : 0xF0929)
    color: wired ? Theme.colors[3] : network ? Theme.colors[2] : !Networking.wifiEnabled ? Theme.colors[1] : Theme.foreground
    pixelSize: Theme.pt(12)
    dimOnHover: true
    tooltip: menu.open ? "" : network ? network.name + "  " + Math.round(network.signalStrength * 100) + "%" : wired ? "Ethernet" : "Disconnected"
    onClicked: event => {
        if (event.button === Qt.RightButton)
            Quickshell.execDetached(["kitty", "-e", "nmtui"]);
        else
            menu.toggle();
    }

    Popup {
        id: menu
        anchorItem: root
        keyboard: true // password field
        menuWidth: 320
        onOpenChanged: {
            if (root.wifi)
                root.wifi.scannerEnabled = open;
            root.expanded = "";
            root.error = "";
        }

        RowLayout {
            Layout.fillWidth: true

            Label {
                Layout.fillWidth: true
                text: "Wi-Fi"
                font.bold: true
            }

            Toggle {
                checked: Networking.wifiEnabled
                onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            }
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            visible: root.wired
            text: Theme.icon(0xF0200) + "  Ethernet connected"
            color: Theme.colors[3]
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            visible: !Networking.wifiHardwareEnabled
            text: "Wi-Fi is blocked by a hardware switch"
            color: Theme.colors[1]
        }

        Label {
            Layout.fillWidth: true
            visible: root.error !== ""
            text: root.error
            color: Theme.colors[3]
            wrapMode: Text.Wrap
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Qt.alpha(Theme.foreground, 0.2)
            visible: Networking.wifiEnabled
        }

        Repeater {
            model: Networking.wifiEnabled ? root.sorted : []

            ColumnLayout {
                id: entry

                required property var modelData
                readonly property bool asking: root.expanded === modelData.name

                Layout.fillWidth: true
                spacing: 4

                MenuRow {
                    icon: Theme.icon(Theme.pick(root.signalIcons, entry.modelData.signalStrength))
                    text: entry.modelData.name + (root.secured(entry.modelData) ? "  " + Theme.icon(0xF033E) : "")
                    detail: root.status(entry.modelData)
                    highlighted: entry.modelData.connected
                    onClicked: root.activate(entry.modelData)
                }

                RowLayout {
                    visible: entry.asking
                    Layout.leftMargin: 8
                    Layout.rightMargin: 8
                    spacing: 6

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 28
                        color: "transparent"
                        border.width: 1
                        border.color: password.activeFocus ? Theme.colors[2] : Qt.alpha(Theme.foreground, 0.4)

                        TextInput {
                            id: password
                            anchors.fill: parent
                            anchors.margins: 6
                            verticalAlignment: TextInput.AlignVCenter
                            echoMode: show.checked ? TextInput.Normal : TextInput.Password
                            color: Theme.foreground
                            selectionColor: Theme.colors[2]
                            font.family: Theme.font
                            font.pixelSize: 14
                            clip: true
                            onAccepted: connectButton.clicked()

                            Label {
                                visible: password.text === ""
                                text: "Password"
                                opacity: 0.5
                            }
                        }
                    }

                    Toggle {
                        id: show
                        // show/hide password
                        implicitWidth: 28
                        onToggled: checked = !checked
                    }

                    MenuRow {
                        id: connectButton
                        Layout.fillWidth: false
                        implicitWidth: 80
                        text: "Connect"
                        highlighted: true
                        onClicked: if (password.text.length >= 8) {
                            entry.modelData.connectWithPsk(password.text);
                            root.expanded = "";
                        } else {
                            root.error = "Password must be at least 8 characters";
                        }
                    }
                }

                onAskingChanged: if (asking) {
                    password.text = "";
                    password.forceActiveFocus();
                }

                Connections {
                    target: entry.modelData
                    function onConnectionFailed(reason) {
                        root.error = entry.modelData.name + ": " + (reason === ConnectionFailReason.NoSecrets ? "wrong or missing password" : ConnectionFailReason.toString(reason));
                        if (reason === ConnectionFailReason.NoSecrets && root.secured(entry.modelData))
                            root.expanded = entry.modelData.name;
                    }
                }
            }
        }

        Label {
            visible: Networking.wifiEnabled && root.sorted.length === 0
            text: "Scanning…"
            opacity: 0.6
        }
    }
}
