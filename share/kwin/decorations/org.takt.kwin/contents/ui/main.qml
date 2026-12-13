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
    readonly property bool dolphin: /(?:^|\s)Dolphin$/.test(decoration.client.caption)
    readonly property int trim: [0,0,3,5,8,12,18,27,40][decorationSettings.borderSize] ?? 5
    readonly property int sill: decorationSettings.borderSize === DecorationOptions.BorderNoSides ? 4 : trim
    readonly property int buttonHeight: Math.max(38, 2 * Math.ceil(caption.implicitHeight / 2) + 16)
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
        border.color: frame.focused ? "#553249" : "#858582"
    }
    Rectangle {
        id: rail
        x: body.x; y: body.y
        width: body.width; height: frame.railHeight
        color: "#f3f3f1"
        gradient: frame.focused ? plumGradient : null
        Gradient {
            id: plumGradient
            GradientStop { position: 0; color: "#70435f" }
            GradientStop { position: 1; color: "#59364e" }
        }
        border.color: frame.focused ? "#553249" : "#858582"
        border.width: frame.full || frame.trim === 0 ? 0 : 1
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
