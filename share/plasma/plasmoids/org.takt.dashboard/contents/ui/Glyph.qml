import QtQuick
import org.kde.kirigami as Kirigami

Kirigami.Icon {
    property string kind
    property color ink: Kirigami.Theme.textColor
    width: 20
    height: width
    isMask: true
    color: ink
    source: kind ? Qt.resolvedUrl("../images/carbon/" + kind + ".svg") : ""
}
