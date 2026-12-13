import QtQuick
import org.kde.kirigami as Kirigami

// Solid shapes avoid seams between adjacent SVG tiles at fractional scales.
Rectangle {
    id: meter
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
        color: Kirigami.Theme.highlightColor
    }
}
