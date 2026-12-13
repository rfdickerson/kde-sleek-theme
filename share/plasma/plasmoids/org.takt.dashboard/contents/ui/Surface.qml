import QtQuick
import org.kde.ksvg as KSvg

KSvg.FrameSvgItem {
    property string asset: "frame"
    imagePath: decodeURIComponent(Qt.resolvedUrl("../images/" + asset + ".svg").toString().replace(/^file:\/\//, ""))
    prefix: "sunken"
}
