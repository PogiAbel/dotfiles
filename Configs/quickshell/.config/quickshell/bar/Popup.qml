import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs

// Click menu under a bar item. niri has no popup focus grab, so this is a transparent
// full-screen layer below the bar: clicking anywhere outside the box (or Escape) closes it.
PanelWindow {
    id: root

    required property Item anchorItem
    property bool open: false
    property bool keyboard: false // true when the menu has text fields
    property real menuWidth: 300
    default property alias content: column.data

    property real anchorX: 0

    function toggle() {
        open = !open;
    }

    onOpenChanged: {
        if (open) {
            anchorX = anchorItem.mapToItem(null, anchorItem.width / 2, 0).x;
            if (Popups.current && Popups.current !== root)
                Popups.current.open = false;
            Popups.current = root;
        } else if (Popups.current === root) {
            Popups.current = null;
        }
    }

    visible: open
    screen: anchorItem.QsWindow.window?.screen ?? null
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Normal // stay below the bar
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "quickshell-popup"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: open && keyboard ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    MouseArea {
        anchors.fill: parent
        onClicked: root.open = false
    }

    Rectangle {
        id: box
        x: Math.max(4, Math.min(root.width - width - 4, root.anchorX - width / 2))
        width: root.menuWidth
        height: column.implicitHeight + 24
        color: Theme.background
        border.width: 1
        border.color: Theme.foreground
        focus: true
        Keys.onEscapePressed: root.open = false

        MouseArea {
            anchors.fill: parent // keep clicks inside the box from closing it
        }

        ColumnLayout {
            id: column
            x: 12
            y: 12
            width: parent.width - 24
            spacing: 8
        }
    }
}
