pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

Decoration {
    id: frame
    alpha: true
    DecorationOptions { id: options; deco: decoration }

    readonly property bool full: decoration.client.maximized
    readonly property bool focused: decoration.client.active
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
    readonly property bool dolphin: /(?:^|\s)Dolphin$/.test(decoration.client.caption)
    readonly property int trim: [0,0,7,9,12,16,22,31,44][decorationSettings.borderSize] ?? 9
    readonly property int sill: decorationSettings.borderSize === DecorationOptions.BorderNoSides ? 8 : trim
    readonly property int buttonHeight: Math.max(38, 2 * Math.ceil(caption.implicitHeight / 2) + 16)
    readonly property color frameEdge: focused ? titleShade : "#858582"
    readonly property int stripeHeight: 2
    readonly property int railHeight: buttonHeight + stripeHeight

    function setFrame() {
        borders.setSideBorders(trim)
        borders.bottom = sill
        borders.top = railHeight
        maximizedBorders.setTitle(railHeight)
        extendedBorders.setSideBorders(Math.max(0, 5-trim))
        extendedBorders.bottom = Math.max(0, 5-sill)
    }
    Component.onCompleted: {
        // Aurorae finds its padding object by name. Set the inherited object
        // so cropping the frame and extracting the shadow use the same margins.
        padding.left = 20
        padding.right = 20
        padding.top = 16
        padding.bottom = 24
        setFrame()
        decoration.installTitleItem(rail)
    }
    onTrimChanged: setFrame()
    onSillChanged: setFrame()
    onRailHeightChanged: setFrame()

    Item {
        anchors.fill: parent
        visible: !frame.full
        Repeater {
            model: 16
            Rectangle {
                required property int index
                readonly property int spread: 16 - index
                x: frame.padding.left - spread
                y: frame.padding.top - spread + 4
                width: body.width + 2 * spread
                height: body.height + 2 * spread
                radius: spread
                antialiasing: true
                color: Qt.rgba(0, 0, 0, (frame.focused ? 0.040 : 0.025) * (index + 1) / 16)
            }
        }
    }
    Rectangle {
        id: body
        anchors.fill: parent
        anchors.leftMargin: frame.full ? 0 : frame.padding.left
        anchors.rightMargin: frame.full ? 0 : frame.padding.right
        anchors.topMargin: frame.full ? 0 : frame.padding.top
        anchors.bottomMargin: frame.full ? 0 : frame.padding.bottom
        visible: !frame.full
        color: "#f3f3f1"
    }
    // Paint the outer edges above both surfaces so the accent stripe
    // cannot interrupt the outline where the title bar meets the sides.
    Item {
        anchors.fill: body
        visible: !frame.full
        z: 1
        component Edge: Rectangle { color: frame.frameEdge }
        Edge { anchors.left: parent.left; height: parent.height; width: frame.trim > 0 ? 1 : 0 }
        Edge { anchors.right: parent.right; height: parent.height; width: frame.trim > 0 ? 1 : 0 }
        Edge { anchors.top: parent.top; width: parent.width; height: frame.trim > 0 ? 1 : 0 }
        Edge { anchors.bottom: parent.bottom; width: parent.width; height: frame.sill > 0 ? 1 : 0 }
    }
    Rectangle {
        id: rail
        x: body.x; y: body.y
        width: body.width; height: frame.railHeight
        color: "#f3f3f1"
        gradient: frame.focused ? accentGradient : null
        Gradient {
            id: accentGradient
            GradientStop { position: 0; color: frame.titleTint }
            GradientStop { position: 1; color: frame.titleShade }
        }
        clip: true
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            color: frame.focused ? frame.accent : "#d2d2cf"
            height: frame.focused ? frame.stripeHeight : 1
        }

        component Key: TitleKey {
            width: Math.max(40, frame.buttonHeight)
            height: frame.buttonHeight
        }

        component KeysRow: ButtonGroup {
            spacing: 0; explicitSpacer: 12
            menuButton: Component {
                Item {
                    width: 40; height: frame.buttonHeight
                    HoverHandler { id: pointer }
                    Rectangle {
                        anchors.fill: parent
                        color: Qt.alpha(frame.focused ? "#ffffff" : "#161616",
                                        menu.pressed ? 0.24 : pointer.hovered ? 0.14 : 0)
                        Behavior on color { ColorAnimation { duration: 90 } }
                    }
                    // Keep Aurorae's press-and-hold and double-click behavior.
                    MenuButton { id: menu; anchors.fill: parent; opacity: 0 }
                    Kirigami.Icon {
                        visible: !frame.dolphin
                        anchors.centerIn: parent
                        width: 20; height: 20
                        source: decoration.client.icon
                        color: frame.focused ? "#f4f4f4" : "#393939"
                    }
                    Shape {
                        visible: frame.dolphin
                        anchors.centerIn: parent
                        width: 20; height: 20
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: -1
                            fillColor: frame.focused ? "#e2b8d0" : "#59354e"
                            PathSvg { path: "M1 3H7L9 5H19V16H1Z" }
                        }
                        ShapePath {
                            strokeWidth: -1
                            fillColor: frame.focused ? "#fff4fa" : "#86516f"
                            PathSvg { path: "M1 8H7L9 6.5H19V17H1Z" }
                        }
                    }
                }
            }
            appMenuButton: Component { Key { symbol: "menu"; buttonType: DecorationOptions.DecorationButtonApplicationMenu; visible: decoration.client.hasApplicationMenu } }
            minimizeButton: Component { Key { symbol: "minimize"; buttonType: DecorationOptions.DecorationButtonMinimize } }
            maximizeButton: Component { Key { symbol: frame.full ? "restore" : "maximize"; buttonType: DecorationOptions.DecorationButtonMaximizeRestore } }
            closeButton: Component { Key { symbol: "close"; buttonType: DecorationOptions.DecorationButtonClose } }
            allDesktopsButton: Component { Key { symbol: "sticky"; buttonType: DecorationOptions.DecorationButtonOnAllDesktops } }
            keepAboveButton: Component { Key { symbol: "above"; buttonType: DecorationOptions.DecorationButtonKeepAbove } }
            keepBelowButton: Component { Key { symbol: "below"; buttonType: DecorationOptions.DecorationButtonKeepBelow } }
            shadeButton: Component { Key { symbol: "shade"; buttonType: DecorationOptions.DecorationButtonShade } }
            helpButton: Component { Key { symbol: "help"; buttonType: DecorationOptions.DecorationButtonQuickHelp; visible: decoration.client.providesContextHelp } }
        }
        KeysRow { id: start; x: 0; buttons: options.titleButtonsLeft }
        Text {
            id: caption
            x: start.width ? start.width + 4 : 16
            width: Math.max(0, Math.min(implicitWidth, end.x - x - 16))
            height: parent.height - frame.stripeHeight
            verticalAlignment: Text.AlignVCenter
            text: decoration.client.caption
            textFormat: Text.PlainText; elide: Text.ElideMiddle
            color: frame.focused ? "#ffffff" : "#525252"
            font.family: "IBM Plex Sans"
            font.weight: Font.DemiBold
            font.pointSize: Math.max(10.5, options.titleFont.pointSize)
        }
        KeysRow { id: end; x: rail.width - width; buttons: options.titleButtonsRight }
    }
}
