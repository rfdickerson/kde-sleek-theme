import "Contrast.js" as Contrast
import QtQuick
import org.kde.kirigami as Kirigami
import "Metrics.js" as M

Item {
    id: card
    // The dashboard may be hosted by a different Plasma style.
    Kirigami.Theme.inherit: false
    Kirigami.Theme.backgroundColor: "#ffffff"
    Kirigami.Theme.textColor: "#161616"
    Kirigami.Theme.positiveTextColor: "#0e6027"
    readonly property color accent: Contrast.onLight(Kirigami.Theme.highlightColor, Qt.rgba(1,1,1,1))
    readonly property color ink: Kirigami.Theme.textColor
    readonly property color secondary: "#525252"
    property string title
    property string icon
    property string contextText
    property int section: 0
    property color candyAccent: accent
    property bool inViewport: true
    // Plasma reports a 1 ms long duration at its Instant setting.
    readonly property bool motion: inViewport && visible && !!Window.window
                                   && Window.window.visible && Window.window.visibility !== Window.Minimized
                                   && Kirigami.Units.longDuration > 1
    readonly property int transitionMs: motion ? Kirigami.Units.longDuration : 0
    readonly property int margin: 24
    readonly property int span: width - 2*margin
    readonly property int contentTop: 68
    readonly property int contentBottom: height - margin
    readonly property int split: 148
    property bool tall: false
    width: M.width; height: tall ? M.tallHeight : M.height

    Surface { anchors.fill: parent; prefix: "case" }
    // In a standalone widget use the Carbon symbol in place of the board index.
    Glyph {
        visible: !card.section; x: card.margin; y: 18
        width: 24; kind: card.icon; ink: card.candyAccent
    }
    Label {
        visible: !!card.section; x: card.margin; y: 12; height: 36
        text: String(card.section).padStart(2, "0"); size: 21; strong: true
        color: card.candyAccent
    }
    Label {
        x: card.margin + 40; y: 12; height: 36; width: 248
        text: card.title; size: 21; strong: true
    }
    Label {
        x: card.width/2 + 24; y: 16; height: 32; width: card.width - card.margin - x
        horizontalAlignment: Text.AlignRight; color: card.secondary
        text: card.contextText; size: 13
    }
    Rectangle { x: card.margin; y: 54; width: card.span; height: 2; color: card.ink }
    Rectangle {
        x: card.margin; y: 54; width: 40; height: 2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.lighter(card.candyAccent, 1.3) }
            GradientStop { position: 1; color: card.candyAccent }
        }
    }
}
