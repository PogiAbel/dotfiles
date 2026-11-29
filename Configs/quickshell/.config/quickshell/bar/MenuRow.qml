import QtQuick
import QtQuick.Layouts
import qs

// Clickable list row: icon, name, status text on the right.
Rectangle {
    id: root

    property string icon
    property string text
    property string detail
    property bool highlighted
    property color accent: Theme.colors[2]

    signal clicked

    Layout.fillWidth: true
    implicitHeight: 32
    // selected = bold text on a tint + edge stripe; readable whatever accent wallust picks
    color: mouse.containsMouse || highlighted ? Qt.alpha(Theme.foreground, 0.1) : "transparent"

    Rectangle {
        visible: root.highlighted
        width: 3
        height: parent.height
        color: Theme.foreground
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 8

        Label {
            text: root.icon
            color: root.highlighted ? root.accent : Theme.foreground
            font.pixelSize: Theme.pt(12)
        }

        Label {
            Layout.fillWidth: true
            text: root.text
            elide: Text.ElideRight
            font.bold: root.highlighted
        }

        Label {
            text: root.detail
            opacity: 0.7
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
