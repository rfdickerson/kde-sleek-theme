import QtQuick
import QtQuick.Controls as QQC
import "Metrics.js" as M

Item {
    id: board
    signal configureRequested()
    property var sample
    property string city
    property string agenda
    property int mode: 0
    property date now: sample?.now || new Date()
    Timer { interval: 5000; running: !board.sample; repeat: true; onTriggered: board.now = new Date() }
    readonly property bool narrow: !mode && (width < 832 || height > width * 1.5)
    readonly property int columns: mode || narrow ? 1 : 2
    readonly property int designWidth: columns * (M.width + M.gap)
    readonly property int designHeight: mode ? M.cardHeight(mode-1) + M.gap
                                             : rowOffset(6/columns)
    function rowOffset(row) {
        const tallRows = Math.min(row, 2/columns)
        return row * (M.height + M.gap) + tallRows * (M.tallHeight - M.height)
    }
    implicitWidth: mode ? M.width+M.gap : 2*(M.width+M.gap)
    implicitHeight: mode ? designHeight : M.tallHeight + 2*M.height + 3*M.gap
    // Preserve a readable type size when a short viewport cannot fit every row.
    readonly property real fit: Math.min(width/designWidth, height/designHeight)
    readonly property bool scrollable: !mode && fit < 2/3 && height < designHeight * Math.min(1, width/designWidth)
    readonly property int rail: scrollable ? Math.max(20, Math.ceil(scrollBar.implicitWidth)) : 0
    readonly property real zoom: scrollable ? Math.max(0, Math.min(1, (width-rail)/designWidth)) : fit
    Flickable {
        id: viewport
        anchors.fill: parent
        clip: true
        contentWidth: width
        contentHeight: Math.max(height, board.designHeight*board.zoom)
        interactive: board.scrollable
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick
        onInteractiveChanged: if (!interactive) contentY = 0
        QQC.ScrollBar.vertical: QQC.ScrollBar { id: scrollBar; policy: board.scrollable ? QQC.ScrollBar.AsNeeded : QQC.ScrollBar.AlwaysOff }
        Item {
            width: board.designWidth; height: board.designHeight
            x: (viewport.width - board.rail - width * scale)/2
            y: (viewport.contentHeight - height * scale)/2
            scale: board.zoom; transformOrigin: Item.TopLeft
            Repeater {
                model: [clockView, systemView, weatherView, mediaView, powerView, networkView]
                Loader {
                    id: slot
                    required property int index
                    required property Component modelData
                    active: !board.mode || board.mode === index + 1
                    x: M.gap/2 + (index % board.columns) * (M.width + M.gap)
                    y: M.gap/2 + (board.mode ? 0 : board.rowOffset(Math.floor(index / board.columns)))
                    sourceComponent: modelData
                    Binding {
                        target: slot.item
                        property: "inViewport"
                        when: !!slot.item
                        value: !board.scrollable ||
                               ((slot.y + slot.height) * board.zoom > viewport.contentY &&
                                slot.y * board.zoom < viewport.contentY + viewport.height)
                    }
                    Binding {
                        target: slot.item
                        property: "section"
                        value: board.mode ? 0 : slot.index + 1
                        when: !!slot.item
                    }
                }
            }
        }
    }
    Component { id: clockView; ClockCard { now: board.now; agenda: board.agenda } }
    Component { id: systemView; SystemCard { sample: board.sample?.system } }
    Component { id: weatherView; WeatherCard { sample: board.sample?.weather; city: board.city; onConfigureRequested: board.configureRequested() } }
    Component { id: mediaView; MediaCard { sample: board.sample?.media } }
    Component { id: powerView; PowerCard { sample: board.sample?.power } }
    Component { id: networkView; NetworkCard { sample: board.sample?.network } }
}
