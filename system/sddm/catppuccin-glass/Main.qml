import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: c.crust

    // Catppuccin Mocha
    QtObject {
        id: c
        readonly property color crust:    "#11111B"
        readonly property color mantle:   "#181825"
        readonly property color base:     "#1E1E2E"
        readonly property color surface0: "#313244"
        readonly property color surface1: "#45475A"
        readonly property color overlay0: "#6C7086"
        readonly property color subtext:  "#A6ADC8"
        readonly property color text:     "#CDD6F4"
        readonly property color red:      "#F38BA8"
        readonly property color green:    "#A6E3A1"
        readonly property color accent:   config.accent  || "#CBA6F7"
        readonly property color accent2:  config.accent2 || "#89B4FA"
    }
    readonly property string fontFamily: config.font || "JetBrainsMono Nerd Font"
    readonly property real s: Math.min(width / 1920, height / 1080) // scale factor

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property bool busy: false

    // Hidden views used to read roles from the SDDM models
    ListView { id: users; width: 1; height: 1; opacity: 0; interactive: false; model: userModel; currentIndex: root.userIndex
        delegate: Item { width: 1; height: 1; property string uName: model.name; property string uReal: model.realName; property string uIcon: model.icon } }
    ListView { id: sessions; width: 1; height: 1; opacity: 0; interactive: false; model: sessionModel; currentIndex: root.sessionIndex
        delegate: Item { width: 1; height: 1; property string sName: model.name } }

    readonly property string userName: users.currentItem ? users.currentItem.uName : ""
    readonly property string displayName: users.currentItem ? (users.currentItem.uReal || users.currentItem.uName) : ""
    readonly property string userIcon: users.currentItem ? users.currentItem.uIcon : ""
    readonly property string sessionName: sessions.currentItem ? sessions.currentItem.sName : ""

    function doLogin() {
        if (busy) return
        busy = true
        errorText.text = ""
        sddm.login(userName, password.text, sessionIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            busy = false
            password.text = ""
            errorText.text = "Wrong password"
            shake.restart()
            password.forceActiveFocus()
        }
        function onLoginSucceeded() { fadeOut.start() }
    }

    // ---------- Background ----------
    Image {
        id: bg
        anchors.fill: parent
        source: config.background || "background.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        visible: false
    }
    MultiEffect {
        anchors.fill: parent
        source: bg
        blurEnabled: true
        blurMax: 64
        blur: Number(config.blur || 1.0)
        saturation: 0.15
        autoPaddingEnabled: false
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.07, 0.07, 0.11, Number(config.dim || 0.35)) }
            GradientStop { position: 1.0; color: Qt.rgba(0.07, 0.07, 0.11, Number(config.dim || 0.35) + 0.3) }
        }
    }

    // ---------- Clock ----------
    Column {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 110 * s
        spacing: 4 * s
        property date now: new Date()
        Timer { interval: 1000; running: true; repeat: true; onTriggered: clock.now = new Date() }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.now, "HH:mm")
            font.family: fontFamily; font.pixelSize: 132 * s; font.weight: Font.Bold
            color: c.text
            layer.enabled: true
            layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "#80000000"; shadowBlur: 1.0; shadowVerticalOffset: 4 }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(clock.now, "dddd, d MMMM")
            font.family: fontFamily; font.pixelSize: 26 * s
            color: c.subtext
        }
    }

    // ---------- Login card ----------
    Item {
        id: cardWrap
        width: 420 * s
        height: card.height
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: clock.bottom
        anchors.topMargin: 70 * s

        SequentialAnimation {
            id: shake
            NumberAnimation { target: card; property: "x"; to: -14; duration: 50 }
            NumberAnimation { target: card; property: "x"; to: 14;  duration: 70 }
            NumberAnimation { target: card; property: "x"; to: -8;  duration: 60 }
            NumberAnimation { target: card; property: "x"; to: 0;   duration: 50 }
        }

        Rectangle {
            id: card
            width: parent.width
            height: content.implicitHeight + 64 * s
            radius: 28 * s
            color: Qt.rgba(0.118, 0.118, 0.18, 0.55)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.08)

            Column {
                id: content
                anchors.centerIn: parent
                width: parent.width - 64 * s
                spacing: 18 * s

                // Avatar with gradient ring
                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 112 * s; height: width
                    Rectangle {
                        anchors.fill: parent; radius: width / 2
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: c.accent }
                            GradientStop { position: 1; color: c.accent2 }
                        }
                        RotationAnimation on rotation { from: 0; to: 360; duration: 8000; loops: Animation.Infinite }
                    }
                    Rectangle {
                        id: avatarBg
                        anchors.centerIn: parent
                        width: parent.width - 8 * s; height: width; radius: width / 2
                        color: c.surface0
                        Text {
                            anchors.centerIn: parent
                            visible: avatarImg.status !== Image.Ready
                            text: displayName.length ? displayName.charAt(0).toUpperCase() : "?"
                            font.family: fontFamily; font.pixelSize: 44 * s; font.bold: true
                            color: c.accent
                        }
                    }
                    Image {
                        id: avatarImg
                        anchors.fill: avatarBg
                        source: userIcon
                        fillMode: Image.PreserveAspectCrop
                        visible: false
                    }
                    MultiEffect {
                        anchors.fill: avatarBg
                        source: avatarImg
                        visible: avatarImg.status === Image.Ready
                        maskEnabled: true
                        maskSource: ShaderEffectSource {
                            sourceItem: Rectangle { width: avatarBg.width; height: avatarBg.height; radius: width / 2 }
                            hideSource: true
                        }
                    }
                }

                // User name with switcher arrows
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 12 * s
                    IconButton {
                        glyph: ""; size: 28 * s
                        visible: userModel.count > 1
                        onClicked: root.userIndex = (root.userIndex - 1 + userModel.count) % userModel.count
                    }
                    Text {
                        text: displayName
                        font.family: fontFamily; font.pixelSize: 24 * s; font.weight: Font.DemiBold
                        color: c.text
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    IconButton {
                        glyph: ""; size: 28 * s
                        visible: userModel.count > 1
                        onClicked: root.userIndex = (root.userIndex + 1) % userModel.count
                    }
                }

                // Password field
                Rectangle {
                    id: field
                    width: parent.width; height: 54 * s
                    radius: height / 2
                    color: Qt.rgba(0.07, 0.07, 0.11, 0.6)
                    border.width: password.activeFocus ? 2 : 1
                    border.color: errorText.text ? c.red : (password.activeFocus ? c.accent : c.surface1)
                    Behavior on border.color { ColorAnimation { duration: 200 } }

                    Text {
                        id: lockIcon
                        anchors.left: parent.left; anchors.leftMargin: 20 * s
                        anchors.verticalCenter: parent.verticalCenter
                        text: ""
                        font.family: fontFamily; font.pixelSize: 18 * s
                        color: password.activeFocus ? c.accent : c.overlay0
                    }
                    TextInput {
                        id: password
                        anchors.left: lockIcon.right; anchors.leftMargin: 14 * s
                        anchors.right: goBtn.left; anchors.rightMargin: 10 * s
                        anchors.verticalCenter: parent.verticalCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "●"
                        font.family: fontFamily; font.pixelSize: 18 * s
                        color: c.text
                        selectionColor: c.accent
                        clip: true
                        focus: true
                        enabled: !busy
                        onAccepted: doLogin()
                        onTextChanged: if (text.length) errorText.text = ""
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !password.text.length
                            text: "Password"
                            font: password.font
                            color: c.overlay0
                        }
                    }
                    Rectangle {
                        id: goBtn
                        anchors.right: parent.right; anchors.rightMargin: 6 * s
                        anchors.verticalCenter: parent.verticalCenter
                        width: 42 * s; height: width; radius: width / 2
                        scale: goMouse.pressed ? 0.92 : (goMouse.containsMouse ? 1.06 : 1)
                        Behavior on scale { NumberAnimation { duration: 120 } }
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: c.accent }
                            GradientStop { position: 1; color: c.accent2 }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: busy ? "" : ""
                            font.family: fontFamily; font.pixelSize: 18 * s
                            color: c.crust
                            RotationAnimation on rotation { running: busy; from: 0; to: 360; duration: 900; loops: Animation.Infinite }
                        }
                        MouseArea { id: goMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: doLogin() }
                    }
                }

                Text {
                    id: errorText
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 18 * s
                    text: ""
                    font.family: fontFamily; font.pixelSize: 15 * s
                    color: c.red
                }
            }
        }
    }

    // Caps lock hint
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: cardWrap.bottom; anchors.topMargin: 14 * s
        visible: keyboard.capsLock
        text: "  Caps Lock is on"
        font.family: fontFamily; font.pixelSize: 15 * s
        color: "#F9E2AF"
    }

    // ---------- Bottom bar ----------
    Rectangle {
        anchors.bottom: parent.bottom; anchors.bottomMargin: 36 * s
        anchors.horizontalCenter: parent.horizontalCenter
        height: 56 * s
        width: bar.implicitWidth + 28 * s
        radius: height / 2
        color: Qt.rgba(0.118, 0.118, 0.18, 0.55)
        border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.08)

        Row {
            id: bar
            anchors.centerIn: parent
            spacing: 6 * s

            // Session switcher
            Rectangle {
                height: 40 * s; width: sessRow.implicitWidth + 32 * s; radius: height / 2
                color: sessMouse.containsMouse ? c.surface0 : "transparent"
                Behavior on color { ColorAnimation { duration: 150 } }
                Row {
                    id: sessRow; anchors.centerIn: parent; spacing: 10 * s
                    Text { text: ""; font.family: fontFamily; font.pixelSize: 17 * s; color: c.accent2 }
                    Text { text: sessionName; font.family: fontFamily; font.pixelSize: 15 * s; color: c.text }
                    Text { text: ""; font.family: fontFamily; font.pixelSize: 11 * s; color: c.overlay0; anchors.verticalCenter: parent.verticalCenter; visible: sessionModel.rowCount() > 1 }
                }
                MouseArea {
                    id: sessMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: root.sessionIndex = (root.sessionIndex + 1) % sessionModel.rowCount()
                }
            }

            Rectangle { width: 1; height: 24 * s; color: c.surface1; anchors.verticalCenter: parent.verticalCenter }

            IconButton { glyph: String.fromCodePoint(0xF0904); tint: c.accent2; visible: sddm.canSuspend; onClicked: sddm.suspend() }
            IconButton { glyph: ""; tint: "#F9E2AF"; visible: sddm.canReboot; onClicked: sddm.reboot() }
            IconButton { glyph: ""; tint: c.red; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
        }
    }

    // Fade to black on successful login
    Rectangle {
        id: blackout; anchors.fill: parent; color: "black"; opacity: 0
        NumberAnimation on opacity { id: fadeOut; running: false; to: 1; duration: 400 }
    }

    Component.onCompleted: password.forceActiveFocus()

    // Small round icon button
    component IconButton: Rectangle {
        id: btn
        property string glyph
        property color tint: c.text
        property real size: 40 * s
        signal clicked()
        width: size; height: size; radius: size / 2
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
        color: m.containsMouse ? c.surface0 : "transparent"
        Behavior on color { ColorAnimation { duration: 150 } }
        Text {
            anchors.centerIn: parent
            text: btn.glyph
            font.family: fontFamily; font.pixelSize: btn.size * 0.45
            color: m.containsMouse ? btn.tint : c.subtext
            Behavior on color { ColorAnimation { duration: 150 } }
        }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: btn.clicked() }
    }
}
