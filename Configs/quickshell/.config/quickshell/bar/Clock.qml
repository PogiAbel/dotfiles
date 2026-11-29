import QtQuick
import QtQuick.Layouts
import Quickshell
import qs

Module {
    id: root

    text: Qt.formatDateTime(clock.date, "HH:mm")
    color: Theme.colors[4]

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Tooltip {
        target: root
        show: root.hovered

        ColumnLayout {
            spacing: 6

            Label {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatDate(clock.date, "yyyy MMMM d, dddd")
                color: Theme.colors[4]
                font.bold: true
            }

            GridLayout {
                columns: 7
                rowSpacing: 2
                columnSpacing: 2

                // weekday header, Monday first
                Repeater {
                    model: 7
                    Label {
                        Layout.preferredWidth: 30
                        horizontalAlignment: Text.AlignHCenter
                        text: Qt.locale().dayName((index + 1) % 7, Locale.ShortFormat).slice(0, 2)
                        opacity: 0.6
                    }
                }

                // 6 weeks starting at the Monday on/before the 1st
                Repeater {
                    model: 42
                    Rectangle {
                        readonly property date day: {
                            const d = clock.date, first = new Date(d.getFullYear(), d.getMonth(), 1);
                            return new Date(d.getFullYear(), d.getMonth(), 1 - (first.getDay() + 6) % 7 + index);
                        }
                        readonly property bool today: day.toDateString() === clock.date.toDateString()

                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 24
                        color: today ? Theme.colors[4] : "transparent"

                        Label {
                            anchors.centerIn: parent
                            text: parent.day.getDate()
                            color: parent.today ? Theme.background : Theme.foreground
                            opacity: parent.day.getMonth() === clock.date.getMonth() ? 1 : 0.35
                        }
                    }
                }
            }
        }
    }
}
