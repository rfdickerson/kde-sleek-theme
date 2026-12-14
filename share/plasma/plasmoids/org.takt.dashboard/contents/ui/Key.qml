import "Contrast.js" as Contrast
import QtQuick
import org.kde.kirigami as Kirigami
import QtQuick.Controls as QQC

QQC.AbstractButton {
    id: key
    property string glyph
    property bool lit
    property bool primary
    property int iconSize: 20
    property string description: text
    hoverEnabled: true
    Accessible.name: description
    QQC.ToolTip.text: description
    QQC.ToolTip.visible: hovered && description.length > 0
    QQC.ToolTip.delay: 700
    background: Rectangle {
        color: key.primary ? (key.down || key.hovered ? "#393939" : "#161616")
                           : key.down || key.lit ? "#dededb" : key.hovered ? "#e5e5e3" : "#f3f3f1"
        Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }
        Rectangle {
            opacity: key.lit ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
            anchors.bottom: parent.bottom
            width: parent.width; height: 3; color: key.primary ? "white" : Contrast.onLight(key.Kirigami.Theme.highlightColor, parent.color)
        }
        Rectangle {
            anchors.fill: parent
            visible: key.visualFocus
            color: "transparent"
            border.width: 2
            border.color: key.primary ? "white" : Contrast.onLight(key.Kirigami.Theme.highlightColor, parent.color)
        }
    }
    contentItem: Item {
        opacity: key.enabled ? 1 : .45
        scale: key.down ? .92 : 1
        Behavior on scale { NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }
        Glyph {
            anchors.centerIn: parent
            visible: key.glyph !== ""
            kind: key.glyph; width: key.iconSize
            ink: key.primary ? "#ffffff" : key.Kirigami.Theme.textColor
        }
        Label {
            anchors.centerIn: parent
            visible: key.glyph === ""
            font.family: "IBM Plex Sans Condensed"; text: key.text; size: 13; strong: true
            width: key.width - 12; centered: true
        }
    }
}
