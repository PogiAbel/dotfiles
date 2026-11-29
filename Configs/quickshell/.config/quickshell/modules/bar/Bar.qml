import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.modules.common
import qs.modules.common.utils
import qs.modules.icons

Item {
    id: root
    property int position: Types.Position.Top
    // property string color: "white"
    property string color: {
        const file = Quickshell.readFile("~/.cache/wallust/colors.json");
        console.log("Raw JSON:", file);

        const colors = JSON.parse(file);
        console.log("Parsed JSON:", JSON.stringify(colors));
        console.log("Background:", colors.special.background);

        return colors.special.background;
    }
    property int size: 30

    PanelWindow {
        id: bar
        implicitHeight: root.size
        color: "transparent"
        anchors {
            top: root.position === Types.Position.Top
            bottom: root.position === Types.Position.Bottom
            left: true
            right: true
        }

        // Widget component definitions
        Component {
            id: separatorComponent
            SeparatorIcon {
                color: ColorUtils.transparentize(Config.data.theme.colors.foreground2, 0.5)
                angle: 90
                length: bar.height - bar.height * 0.4
                strokeSize: 4
                spacing: 1.5
                lineType: "dotted"
                dashLength: 1
                edgeRadius: 4
                Layout.alignment: Qt.AlignVCenter
            }
        }
        Component { id: workspacesComponent; Workspaces {} }
        Component { id: focusedWindowComponent; FocusedWindow {} }
        Component { id: cpuComponent; CPU {} }
        Component { id: ramComponent; RAM {} }
        Component { id: networkComponent; Network {} }
        Component {
            id: batteryComponent
            Battery {
                orientation: Types.stringToOrientation(Config.data.battery.orientation)
            }
        }
        Component {
            id: clockComponent
            Clock {
                size: Math.min(
                    root.size * Config.data.clock.scale - root.size * 0.2,
                    root.size,
                )
            }
        }

        readonly property var widgetComponents: {
            "battery": batteryComponent,
            "clock": clockComponent,
            "cpu": cpuComponent,
            "focusedWindow": focusedWindowComponent,
            "network": networkComponent,
            "ram": ramComponent,
            "separator": separatorComponent,
            "workspaces": workspacesComponent,
        }

        Rectangle {
            id: barContent
            anchors.fill: parent
            color: root.color
            // color: "white"

            LayoutSection {
                section: "left"
                widgetComponents: bar.widgetComponents

                anchors {
                    verticalCenter: parent.verticalCenter
                    left: parent.left
                    leftMargin: 6
                }
            }

            LayoutSection {
                section: "center"
                widgetComponents: bar.widgetComponents

                anchors {
                    horizontalCenter: parent.horizontalCenter
                    verticalCenter: parent.verticalCenter
                }
            }

            LayoutSection {
                section: "right"
                widgetComponents: bar.widgetComponents

                anchors {
                    verticalCenter: parent.verticalCenter
                    right: parent.right
                    rightMargin: 6
                }
            }
        }
    }
}
