import "Contrast.js" as Contrast
import QtQuick
import org.kde.kirigami as Kirigami

// Solid shapes avoid seams between adjacent SVG tiles at fractional scales.
Rectangle {
    id: meter
    property color fillAccent: Kirigami.Theme.highlightColor
    property real fraction: 0
    property bool smoothChanges: false
    property real displayed: Math.max(0, Math.min(1, fraction))
    Behavior on displayed {
        enabled: meter.smoothChanges && meter.visible && Kirigami.Units.longDuration > 1
        NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.InOutCubic }
    }
    height: 18
    color: "#dededb"
    Rectangle {
        width: meter.displayed * meter.width
        height: meter.height
        id: fill
        readonly property color accent: Contrast.onLight(meter.fillAccent, meter.color)
        gradient: Gradient {
            GradientStop { position: 0; color: fill.accent }
            GradientStop { position: 1; color: Qt.rgba(fill.accent.r * .88, fill.accent.g * .88, fill.accent.b * .88, 1) }
        }
    }
}
