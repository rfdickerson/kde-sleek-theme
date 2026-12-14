import "Contrast.js" as Contrast
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import QtQuick.Controls as QQC

// Both plots have a fixed 0–100% scale. Time advances even if a sensor
// stops reporting. Missing intervals are left empty, including at startup.
Item {
    id: plot
    readonly property color accent: Contrast.onLight(Kirigami.Theme.highlightColor, Qt.rgba(1,1,1,1))
    readonly property color ink: Kirigami.Theme.textColor
    required property int intervalMs
    required property int windowMs
    required property real reading
    property var example: null
    property bool continuous: false
    // Move the existing vector geometry between samples. Only append() rebuilds
    // the paths. The grid stays fixed and hit testing follows the translation.
    property real drift: 0
    readonly property bool scrolling: continuous && visible && !example && history.length > 0
                                     && Kirigami.Units.longDuration > 1
    onScrollingChanged: if (!scrolling) { scroll.stop(); drift = 0 }
    NumberAnimation {
        id: scroll
        target: plot; property: "drift"
        from: 0; to: plot.intervalMs * (plot.width - 2*plot.pad) / plot.windowMs
        duration: plot.intervalMs; easing.type: Easing.Linear
    }
    property var history: []
    property double now: Date.now()
    readonly property var points: example ? example.map((value,i) =>
        ({time:now - (example.length-1-i)*intervalMs, value:value})) : history
    readonly property int pad: 4
    readonly property int gapLimit: intervalMs * 1.75
    readonly property int hoverIndex: hover.hovered ? nearest(hover.point.position.x) : -1

    function append(time, value) {
        const previous = history.length ? history[history.length-1].time : 0
        const keep = time < previous ? [] : history.filter(p => time-p.time <= windowMs)
        if (Number.isFinite(value) && value >= 0 && value <= 100) {
            if (keep.length && time === previous) keep.pop()
            keep.push({time:time, value:value})
        }
        now = time
        history = keep
        scroll.stop()
        drift = 0
        if (scrolling) scroll.start()
    }
    function xFor(p) {
        return width - pad - (now-p.time) * (width-2*pad)/windowMs
    }
    function yFor(p) {
        return height - pad - p.value*(height-2*pad)/100
    }
    function nearest(x) {
        let best = -1
        let distance = Math.max(5,(width-2*pad)*intervalMs/windowMs*.6)
        for (let i=0; i<points.length; ++i) {
            const delta = Math.abs(xFor(points[i])-drift-x)
            if (delta < distance) { best = i; distance = delta }
        }
        return best
    }
    function sampleNow() { if (!example) append(Date.now(), reading) }
    Component.onCompleted: if (!example && reading >= 0) sampleNow()
    onReadingChanged: {
        if (!example && reading >= 0 && !history.length) Qt.callLater(function() { if (!history.length) sampleNow() })
    }
    Timer {
        interval: plot.intervalMs; repeat: true; running: !plot.example
        onTriggered: plot.sampleNow()
    }
    HoverHandler { id: hover; cursorShape: Qt.CrossCursor }
    Accessible.role: Accessible.Graphic
    Accessible.name: reading < 0 ? "Reading unavailable" : Math.round(reading) + "%, " + points.length + " readings"
    QQC.ToolTip.visible: hoverIndex >= 0
    QQC.ToolTip.text: {
        const p = points[hoverIndex]
        return p ? Qt.formatTime(new Date(p.time),"HH:mm:ss") + "   " + Math.round(p.value) + "%" : ""
    }
    // One polyline per uninterrupted run. Keep graph coordinates in logical
    // pixels so the renderer can stroke the path at the final display scale.
    readonly property var runs: {
        const result = []
        for (let i=0; i<points.length; ++i) {
            const p = points[i]
            if (!i || p.time - points[i-1].time > gapLimit) result.push([])
            result[result.length-1].push(Qt.point(xFor(p), yFor(p)))
        }
        return result
    }
    Repeater {
        model: 3
        Rectangle {
            required property int index
            x: plot.pad; y: plot.pad + index * (plot.height - 2*plot.pad)/2
            width: plot.width - 2*plot.pad; height: 1; color: Qt.alpha(plot.ink, .14)
        }
    }
    Repeater {
        model: 3
        Rectangle {
            required property int index
            x: plot.pad + (index+1)*(plot.width - 2*plot.pad)/4; y: plot.pad
            width: 1; height: plot.height - 2*plot.pad; color: Qt.alpha(plot.ink, .06)
        }
    }
    component Dot: Rectangle {
        required property point center
        x: center.x-radius; y: center.y-radius
        width: radius*2; height: width; color: plot.accent; antialiasing: true
    }
    Item {
        anchors.fill: parent
        clip: true
        Item {
            x: -plot.drift; width: parent.width; height: parent.height
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: "transparent"; strokeColor: plot.accent; strokeWidth: 2
                    joinStyle: ShapePath.RoundJoin
                    PathMultiline { paths: plot.runs }
                }
            }
            Repeater {
                model: plot.runs
                Dot {
                    required property int index
                    required property var modelData
                    center: modelData[modelData.length-1]
                    radius: index === plot.runs.length-1 ? 3 : 2
                }
            }
        }
    }
    Rectangle {
        visible: plot.hoverIndex >= 0
        x: visible ? plot.xFor(plot.points[plot.hoverIndex]) - plot.drift : 0
        y: plot.pad; width: 1; height: plot.height - 2*plot.pad
        color: Qt.alpha(plot.ink, .76)
        Dot {
            center: Qt.point(0, parent.visible ? plot.yFor(plot.points[plot.hoverIndex]) - plot.pad : 0)
            radius: 4
        }
    }
}
