pragma Singleton

import QtQuick
import Niri

// qml-niri plugin (github.com/imiric/qml-niri), installed by install.sh
Niri {
    Component.onCompleted: connect()
    onErrorOccurred: error => console.error("niri:", error)
}
