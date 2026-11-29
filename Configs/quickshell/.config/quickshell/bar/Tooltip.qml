import QtQuick
import Quickshell
import qs

// Hover popup under a bar item: plain text, or custom children (calendar, cpu cores).
PopupWindow {
    id: root

    property Item target
    property string text
    property bool show
    default property alias content: box.data

    anchor.item: target
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    visible: show && (text !== "" || box.children.length > 1) // child 0 is the text label
    implicitWidth: box.childrenRect.width + 12
    implicitHeight: box.childrenRect.height + 8
    color: Theme.background

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 1
        border.color: Theme.foreground
    }

    Item {
        id: box
        x: 6
        y: 4

        Text {
            visible: root.text !== ""
            text: root.text
            color: Theme.foreground
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
        }
    }
}
