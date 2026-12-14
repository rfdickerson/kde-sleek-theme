import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: paper
    readonly property color accent: Kirigami.Theme.highlightColor
    readonly property color titleTint: readableTint(accent)
    readonly property color titleShade: Qt.darker(titleTint, 1.22)

    function luminance(color) {
        function linear(value) {
            return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b)
    }

    function readableTint(color) {
        // Keep at least 4.5:1 contrast against the light title-bar controls.
        if (luminance(color) <= 0.168) return color
        let low = 0
        let high = 1
        for (let i = 0; i < 12; ++i) {
            const scale = (low + high) / 2
            const tint = Qt.rgba(color.r * scale, color.g * scale, color.b * scale, 1)
            if (luminance(tint) <= 0.168) low = scale
            else high = scale
        }
        return Qt.rgba(color.r * low, color.g * low, color.b * low, 1)
    }
    gradient: Gradient {
        GradientStop { position: 0; color: paper.titleTint }
        GradientStop { position: 1; color: paper.titleShade }
    }
}
