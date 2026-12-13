import QtQuick
import org.kde.kirigami as Kirigami

Text {
    property int size: 13
    property bool numeric: false
    property bool strong: false
    property bool centered: false
    height: Math.ceil(size * 1.35)
    // Draw glyph outlines at the final scale, including fractional widget zoom.
    renderType: Text.CurveRendering
    font.kerning: !numeric
    font.family: numeric ? "IBM Plex Mono" : "IBM Plex Sans"
    font.pixelSize: size
    font.weight: strong && size >= 18 ? Font.Bold : numeric ? Font.Medium : strong ? Font.DemiBold : Font.Normal
    font.letterSpacing: size >= 18 ? -size * .025 : 0
    color: Kirigami.Theme.textColor
    textFormat: Text.PlainText
    horizontalAlignment: centered ? Text.AlignHCenter : Text.AlignLeft
    verticalAlignment: Text.AlignVCenter
    elide: Text.ElideRight
    maximumLineCount: 1
}
