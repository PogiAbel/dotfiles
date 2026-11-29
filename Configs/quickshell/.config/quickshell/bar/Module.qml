import QtQuick
import qs

// One bar item: a glyph/text label with hover, click, scroll and tooltip.
Item {
    id: root

    property string text
    property color color: Theme.foreground
    property real pixelSize: Theme.fontSize
    property real padding: 6
    property bool dimOnHover: false
    property string tooltip
    readonly property bool hovered: mouse.containsMouse

    signal clicked(var mouse)
    // +1 per wheel notch up; touchpad natural scrolling is undone like waybar's reverse-scrolling
    signal scrolled(real steps)

    implicitWidth: label.implicitWidth + padding * 2
    height: Theme.barHeight

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.color
        font.family: Theme.font
        font.pixelSize: root.pixelSize
        opacity: root.dimOnHover && root.hovered ? 0.5 : 1
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: event => root.clicked(event)
        onWheel: event => root.scrolled(event.angleDelta.y / 120 * (event.inverted ? -1 : 1))
    }

    Tooltip {
        target: root
        text: root.tooltip
        show: root.hovered
    }
}
