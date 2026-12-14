// Preview the installed Plasma controls and Milou delegate with local sample results.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC
import org.kde.plasma.extras as Extras
import org.kde.milou as Milou
import org.kde.ksvg as KSvg

Rectangle {
    width: 780
    height: 244
    color: "#e4e4e1"
    KSvg.FrameSvgItem {
        anchors.fill: parent
        anchors.margins: 18
        imagePath: "dialogs/background"
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10
            RowLayout {
                PC.ToolButton { icon.name: "question" }
                Extras.SearchField {
                    Layout.fillWidth: true
                    text: "kate"
                    focus: true
                    onAccepted: results.forceActiveFocus()
                }
                PC.ToolButton { icon.name: "configure" }
                PC.ToolButton { icon.name: "window-pin" }
            }
            ListView {
                id: results
                Layout.fillWidth: true
                Layout.fillHeight: true
                section.property: "category"
                highlight: Extras.Highlight {}
                highlightMoveDuration: 0
                model: ListModel {
                    ListElement { category: "Applications"; display: "Kate"; subtext: "Advanced Text Editor"; decoration: "kate" }
                    ListElement { category: "Windows"; display: "Main.qml — Kate"; decoration: "window" }
                    ListElement { category: "Files"; display: "kate-notes.txt"; decoration: "text-plain" }
                    ListElement { category: "Files"; display: "kate-theme.json"; decoration: "text-x-script" }
                }
                delegate: Milou.ResultDelegate { width: results.width; actions: [] }
                function runCurrentIndex() {}
            }
        }
    }
}
