import QtQuick
import qs

// Square trough like waybar's sliders; drag, click or scroll to change.
Item {
    id: root

    property real value // 0..1
    property color accent: Theme.colors[4]

    signal moved(real value)

    implicitWidth: 200
    implicitHeight: 20

    function set(v) {
        root.moved(Math.max(0, Math.min(1, v)));
    }

    Rectangle {
        id: trough
        width: parent.width
        height: 8
        anchors.verticalCenter: parent.verticalCenter
        color: Qt.alpha(Theme.foreground, 0.2)

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.value))
            height: parent.height
            color: root.accent
        }
    }

    Rectangle {
        width: 6
        height: root.height
        x: trough.width * Math.max(0, Math.min(1, root.value)) - width / 2
        color: Theme.foreground
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: event => root.set(event.x / width)
        onPositionChanged: event => root.set(event.x / width)
        onWheel: event => root.set(root.value + event.angleDelta.y / 120 * 0.05 * (event.inverted ? -1 : 1))
    }
}
