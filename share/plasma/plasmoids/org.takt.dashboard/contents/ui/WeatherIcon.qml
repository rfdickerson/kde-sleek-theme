import "Contrast.js" as Contrast
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Item {
    id: icon
    property int code: 2
    property bool animate: false
    readonly property int cycle: Math.max(2400, Kirigami.Units.longDuration * 24)
    readonly property bool moving: animate && visible && Kirigami.Units.longDuration > 1
    property real angle: 0
    property real drift: 0
    NumberAnimation on angle {
        running: icon.moving && icon.code <= 2
        loops: Animation.Infinite; from: 0; to: 45; duration: icon.cycle
    }
    SequentialAnimation on drift {
        running: icon.moving && icon.code > 0
        loops: Animation.Infinite
        NumberAnimation { from: 0; to: 4; duration: icon.cycle/2; easing.type: Easing.InOutSine }
        NumberAnimation { to: 0; duration: icon.cycle/2; easing.type: Easing.InOutSine }
    }
    readonly property color accent: Contrast.onLight(Kirigami.Theme.highlightColor, Qt.rgba(1,1,1,1))
    readonly property bool wet: code >= 51
    readonly property bool snow: (code >= 71 && code <= 77) || code === 85 || code === 86
    width: 48; height: width

    // Keep the paths in design coordinates. The scene graph handles display
    // density and the dashboard transform together.
    Item {
        width: 90; height: 90
        scale: icon.width / width; transformOrigin: Item.TopLeft
        Item {
            id: sun
            visible: icon.code <= 2
            rotation: icon.moving ? icon.angle : 0
            x: icon.code === 0 ? 45 : 55
            y: icon.code === 0 ? 45 : 33
            readonly property int sunRadius: icon.code === 0 ? 22 : 19
            Rectangle {
                radius: parent.sunRadius; width: radius*2; height: width
                x: -radius; y: -radius; color: icon.accent; antialiasing: true
            }
            Repeater {
                model: 8
                Item {
                    required property int index
                    rotation: index*45
                    Rectangle {
                        x: -2; y: sun.sunRadius + 6; width: 4; height: 7
                        color: icon.accent; antialiasing: true
                    }
                }
            }
        }
        Shape {
            visible: icon.code > 0
            x: icon.moving ? icon.drift : 0
            width: 90; height: 90
            y: icon.code <= 2 ? 0 : icon.wet ? -21 : -8
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: "#ffffff"; strokeColor: "#161616"; strokeWidth: 4
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M21 73 C-4 73 2 36 27 43 C37 22 64 29 66 46 C87 46 86 73 67 73 Z" }
            }
            ShapePath {
                strokeColor: icon.wet ? icon.accent : "transparent"
                strokeWidth: 6; capStyle: ShapePath.FlatCap; fillColor: "transparent"
                PathSvg {
                    path: icon.snow ? "M27 84v5 M45 84v5 M63 84v5"
                                    : "M27 84l-6 11 M45 84l-6 11 M63 84l-6 11"
                }
            }
        }
    }
}
