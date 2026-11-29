import QtQuick
import qs

Row {
    id: root

    required property string screenName

    height: Theme.barHeight

    Repeater {
        model: NiriIpc.workspaces

        Module {
            visible: model.output === root.screenName
            padding: 9 // waybar GTK buttons
            text: Theme.icon(model.isActive ? 0xF012F : 0xF0130)
            color: model.isActive ? Theme.colors[2] : Theme.foreground
            onClicked: NiriIpc.focusWorkspaceById(model.id)
        }
    }
}
