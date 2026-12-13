import QtQuick
import QtQuick.Shapes
import org.kde.kwin.decoration

DecorationButton {
    id: key
    required property string symbol
    readonly property bool activeWindow: decoration.client.active
    readonly property bool danger: symbol === "close" && (hovered || pressed)
    readonly property color ink: danger || activeWindow ? "#f4f4f4" : "#525252"
    opacity: enabled ? 1 : 0.45

    Rectangle {
        anchors.fill: parent
        color: {
            if (key.danger) return key.pressed ? "#a2191f" : "#da1e28"
            const strength = key.pressed ? 0.24 : key.hovered ? 0.14 : key.toggled ? 0.10 : 0
            return Qt.alpha(key.activeWindow ? "#ffffff" : "#161616", strength)
        }
        Behavior on color { ColorAnimation { duration: 90 } }
    }

    // Center the glyph independently of the full-height pointer target.
    Shape {
        anchors.centerIn: parent
        width: 16; height: 16
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: key.ink
            strokeWidth: key.symbol === "close" ? 1.5 : 1.25
            capStyle: ShapePath.FlatCap
            joinStyle: ShapePath.MiterJoin
            PathSvg {
                path: {
                    switch (key.symbol) {
                    case "minimize": return "M2 8.5H14"
                    case "maximize": return "M2.5 2.5H13.5V13.5H2.5Z"
                    case "restore": return "M2.5 5.5H10.5V13.5H2.5Z M5.5 4V2.5H13.5V10.5H12"
                    case "close": return "M2.75 2.75L13.25 13.25 M13.25 2.75L2.75 13.25"
                    case "above": return "M2.5 10.5L8 5L13.5 10.5"
                    case "below": return "M2.5 5.5L8 11L13.5 5.5"
                    case "shade": return "M2 4.5H14"
                    case "sticky": return "M3.5 3.5H12.5V12.5H3.5Z M6.5 8H9.5"
                    case "menu": return "M1.5 3.5H14.5 M1.5 7.5H14.5 M1.5 11.5H14.5"
                    case "help": return "M4.5 5C4.5 0.5 11.5 0.5 11.5 5C11.5 8 8 7.5 8 10.5 M8 12.5V14"
                    default: return ""
                    }
                }
            }
        }
    }
}
