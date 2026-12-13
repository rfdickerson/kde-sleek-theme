import QtQuick
import "../share/plasma/plasmoids/org.takt.dashboard/contents/ui" as Takt

Rectangle {
    width: 1288; height: 992; color: "#e4e4e1"
    Takt.Dashboard { anchors.fill: parent; anchors.margins: 20 }
}
