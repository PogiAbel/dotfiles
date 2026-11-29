pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Colors follow wallust, which rewrites colors.json on every wallpaper change (theme-sync.sh).
Singleton {
    id: root

    readonly property string font: "JetBrainsMono Nerd Font Propo"
    readonly property real fontSize: 16
    readonly property int barHeight: 40

    property color background: "#030E14"
    property color foreground: "#A9B7BD"
    property var colors: ["#3A2F1C", "#41606D", "#9F7178", "#E46D31", "#A28F94", "#87AEBA", "#FABD3B", "#7C9098",
        "#56646A", "#41606D", "#9F7178", "#E46D31", "#A28F94", "#87AEBA", "#FABD3B", "#7C9098"]

    // waybar's <span size='14pt'>
    function pt(points) {
        return points * 4 / 3;
    }

    function icon(codepoint) {
        return String.fromCodePoint(codepoint);
    }

    // Same mapping as waybar's format-icons: equal buckets over 0..1
    function pick(icons, fraction) {
        return icons[Math.max(0, Math.min(icons.length - 1, Math.floor(fraction * icons.length)))];
    }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/wallust/colors.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const json = JSON.parse(text());
                root.background = json.special.background;
                root.foreground = json.special.foreground;
                root.colors = Array.from({ length: 16 }, (_, i) => json.colors["color" + i]);
            } catch (e) {
                console.warn("Theme: bad wallust colors.json:", e);
            }
        }
    }
}
