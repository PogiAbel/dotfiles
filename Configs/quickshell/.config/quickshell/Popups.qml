pragma Singleton

import QtQuick
import Quickshell

// Only one bar menu open at a time: opening one closes the previous.
// While any menu is open, mako's "bar-menu" mode moves notifications out of the way.
Singleton {
    id: root

    property var current: null

    // switching menus goes open -> null -> open in one go; only tell mako the final state
    onCurrentChanged: makoSync.restart()

    Timer {
        id: makoSync
        interval: 50
        onTriggered: Quickshell.execDetached(["makoctl", "mode", root.current ? "-a" : "-r", "bar-menu"])
    }

    // in case the shell died with a menu open
    Component.onCompleted: Quickshell.execDetached(["makoctl", "mode", "-r", "bar-menu"])
}
