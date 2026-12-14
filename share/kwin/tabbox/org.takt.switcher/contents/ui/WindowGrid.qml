import "Contrast.js" as Contrast
import QtQuick
import org.kde.kirigami as Kirigami

FocusScope {
    id: root
    required property var controller
    required property Component thumbnail
    property color accent: Kirigami.Theme.highlightColor
    readonly property int availableWidth: Math.floor(controller.screenGeometry.width * 0.88) - 24
    readonly property int availableHeight: Math.floor(controller.screenGeometry.height * 0.78) - 24
    readonly property int columns: Math.max(1, Math.min(5, Math.floor(availableWidth / 242),
        grid.count === 4 && availableHeight >= 468 ? 2 : Math.ceil(Math.sqrt(grid.count * 1.45)), grid.count))
    readonly property int rows: Math.max(1, Math.ceil(grid.count / columns))
    readonly property int tileWidth: Math.min(324, Math.floor(availableWidth / columns))
    readonly property int tileHeight: Math.min(availableHeight, Math.round(tileWidth * 0.55) + 56)
    readonly property int visibleRows: Math.max(1, Math.floor(availableHeight / tileHeight))
    width: columns * tileWidth + 24
    height: Math.min(rows, visibleRows) * tileHeight + 24
    focus: true

    Rectangle {
        anchors.fill: parent
        color: "#f3f3f1"
    }

    GridView {
        id: grid
        anchors.fill: parent
        anchors.margins: 12
        cellWidth: root.tileWidth
        cellHeight: root.tileHeight
        model: root.controller.model
        currentIndex: root.controller.currentIndex
        keyNavigationWraps: true
        highlightMoveDuration: 0
        focus: true
        clip: true
        onCurrentIndexChanged: {
            if (currentIndex >= 0 && currentIndex < count && root.controller.currentIndex !== currentIndex)
                root.controller.currentIndex = currentIndex
        }

        delegate: MouseArea {
            id: card
            width: grid.cellWidth
            height: grid.cellHeight
            readonly property bool selected: GridView.isCurrentItem
            hoverEnabled: true
            Accessible.role: Accessible.ListItem
            Accessible.name: model.caption
            Accessible.selected: selected
            onClicked: root.controller.model.activate(index)

            Rectangle {
                anchors.fill: parent
                anchors.margins: 6
                color: card.selected ? "white" : card.containsMouse ? "#eaeae8" : "#f3f3f1"
                border.color: "#d2d2cf"

                Rectangle {
                    width: parent.width
                    height: card.selected ? 4 : 1
                    color: Contrast.onLight(root.accent, parent.color)
                    visible: card.selected || card.containsMouse
                }
                Loader {
                    anchors.fill: parent
                    anchors.margins: 12
                    anchors.bottomMargin: 44
                    property var windowKey: model.windowId
                    sourceComponent: root.thumbnail
                }
                Text {
                    id: number
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 12
                    font.family: "IBM Plex Mono"
                    font.pixelSize: 14
                    color: "#525252"
                    text: String(index + 1).padStart(2, "0")
                }
                Kirigami.Icon {
                    id: icon
                    anchors.left: number.right
                    anchors.leftMargin: 12
                    anchors.verticalCenter: number.verticalCenter
                    width: 18
                    height: 18
                    source: model.icon
                }
                Text {
                    anchors.left: icon.right
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: number.verticalCenter
                    text: model.caption
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    font.family: "IBM Plex Sans"
                    font.pixelSize: 15
                    font.weight: card.selected ? Font.DemiBold : Font.Normal
                    color: card.selected ? "#161616" : "#525252"
                }
            }
        }
    }
}
