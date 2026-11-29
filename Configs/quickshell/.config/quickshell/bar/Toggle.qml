import QtQuick
import qs

Rectangle {
    id: root

    property bool checked
    property color accent: Theme.colors[2]

    signal toggled

    implicitWidth: 40
    implicitHeight: 20
    color: checked ? accent : Qt.alpha(Theme.foreground, 0.2)

    Rectangle {
        width: 14
        height: 14
        y: 3
        x: root.checked ? root.width - width - 3 : 3
        color: Theme.background

        Behavior on x {
            NumberAnimation {
                duration: 120
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
