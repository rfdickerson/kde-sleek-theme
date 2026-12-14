import "Contrast.js" as Contrast
import QtQuick
import org.kde.kirigami as Kirigami

Card {
    id: clock
    candyAccent: "#a73066"
    title: "Clock & calendar"; icon: "calendar"; tall: true
    contextText: Qt.formatDateTime(now, "ttt") ? "UTC" + Qt.formatDateTime(now, "ttt").replace("-", "−") : ""
    activeFocusOnTab: true
    Accessible.role: Accessible.Grouping
    Accessible.name: "Calendar, " + Qt.formatDate(picked, "dddd, MMMM d, yyyy")
    function pickDay(delta) {
        following = false
        picked = new Date(picked.getFullYear(),picked.getMonth(),picked.getDate()+delta,12)
    }
    function goToday() { following = true; picked = now }
    Keys.onLeftPressed: pickDay(-1)
    Keys.onRightPressed: pickDay(1)
    Keys.onUpPressed: pickDay(-7)
    Keys.onDownPressed: pickDay(7)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) {
            goToday()
            event.accepted = true
        }
    }
    required property date now
    property string agenda
    property date picked: now
    property bool following: true
    onNowChanged: if (following) picked = now

    readonly property string dayKey: Qt.formatDate(picked, "yyyy-MM-dd")
    readonly property var events: agenda.split("\n").map(s => s.trim()).filter(s => s.startsWith(dayKey + " ")).sort()
    function move(delta) {
        following = false
        picked = new Date(picked.getFullYear(),picked.getMonth()+delta,1,12)
    }

    readonly property string timeText: Qt.formatTime(now, "HH:mm")
    property string previousTime
    property date previousDay
    property bool initialized: false
    Component.onCompleted: {
        previousTime = timeText
        previousDay = picked
        initialized = true
    }
    onTimeTextChanged: {
        if (!initialized) return
        outgoing.text = previousTime
        previousTime = timeText
        if (motion) fade.restart()
    }
    Label {
        id: outgoing
        x: clock.margin; y: 56; height: 68; size: 48; strong: true
        opacity: fade.running ? 1 - current.opacity : 0
        Accessible.ignored: true
    }
    Label {
        id: current
        objectName: "clockTime"
        x: clock.margin; y: 56; height: 68; size: 48; strong: true
        text: clock.timeText
        NumberAnimation {
            id: fade; target: current; property: "opacity"
            from: 0; to: 1; duration: clock.transitionMs
        }
    }
    Label { x: clock.agendaLeft; y: 56; height: 68; text: Qt.formatDate(clock.now,"dddd, d MMMM yyyy"); size: 16; strong: true; width: clock.width - clock.margin - x; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 12 }
    Rule { x: clock.margin; y: 124; width: clock.span }

    readonly property int cellWidth: 40
    readonly property int calendarWidth: 7 * cellWidth
    readonly property int agendaLeft: margin + calendarWidth + 48
    readonly property int agendaWidth: width - margin - agendaLeft
    Key { x: clock.margin; y: 136; width: 40; height: 26; glyph: "left"; iconSize: 16; description: "Previous month"; onClicked: clock.move(-1) }
    Key { x: clock.margin + clock.calendarWidth - width; y: 136; width: 40; height: 26; glyph: "right"; iconSize: 16; description: "Next month"; onClicked: clock.move(1) }
    Label {
        x: clock.margin + clock.cellWidth; y: 136; height: 26; width: clock.calendarWidth - 2*clock.cellWidth
        font.family: "IBM Plex Sans Condensed"; centered: true; size: 14; text: Qt.formatDate(clock.picked,"MMMM yyyy"); strong: true
        TapHandler { onTapped: clock.goToday() }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
    }
    Repeater {
        model: 7
        Label {
            required property int index
            x: clock.margin + index*clock.cellWidth; y: 166; width: clock.cellWidth; centered: true
            text: Qt.locale().dayName(index+1, Locale.ShortFormat).slice(0,2)
            size: 12; color: clock.secondary
        }
    }
    // Only create the outgoing grid for the duration of a month change.
    onPickedChanged: {
        if (!initialized) return
        const month = picked.getFullYear()*12 + picked.getMonth()
        const old = previousDay.getFullYear()*12 + previousDay.getMonth()
        if (month !== old && motion) {
            pages.outgoingDay = previousDay
            pages.direction = month > old ? 1 : -1
            slide.restart()
        }
        previousDay = picked
    }
    Item {
        id: pages
        objectName: "months"
        x: clock.margin; y: 188; width: clock.calendarWidth; height: 110
        clip: true
        property date outgoingDay
        property int direction: 1
        property real progress: 1
        NumberAnimation {
            id: slide; target: pages; property: "progress"
            from: 0; to: 1; duration: clock.transitionMs; easing.type: Easing.OutCubic
        }
        Loader {
            active: slide.running; enabled: false
            x: -pages.direction * pages.progress * pages.width
            sourceComponent: MonthGrid { day: pages.outgoingDay }
        }
        MonthGrid {
            day: clock.picked
            x: pages.direction * (1-pages.progress) * pages.width
        }
    }
    component MonthGrid: Item {
        id: grid
        required property date day
        readonly property date month: new Date(day.getFullYear(), day.getMonth(), 1, 12)
        readonly property int offset: (month.getDay()+6)%7
        readonly property string selectedDate: Qt.formatDate(day, "yyyy-MM-dd")
        width: clock.calendarWidth; height: 110
        Repeater {
            id: days
            model: grid.offset + new Date(grid.month.getFullYear(),grid.month.getMonth()+1,0).getDate() > 35 ? 42 : 35
            Rectangle {
                required property int index
                readonly property date dateValue: new Date(grid.month.getFullYear(),grid.month.getMonth(),index-grid.offset+1,12)
                readonly property bool selected: Qt.formatDate(dateValue,"yyyy-MM-dd") === grid.selectedDate
                x: 2 + index%7*clock.cellWidth
                y: Math.floor(index/7)*(days.count===42 ? 18 : 22)
                width: clock.cellWidth-4; height: days.count===42 ? 17 : 20
                border.width: grid.enabled && clock.activeFocus && selected ? 2 : 0
                border.color: clock.ink
                color: selected ? clock.accent : hover.hovered ? Qt.alpha(clock.Kirigami.Theme.highlightColor, .18) : "transparent"
                Behavior on color {
                    enabled: grid.enabled && clock.motion && !slide.running
                    ColorAnimation { duration: Kirigami.Units.shortDuration }
                }
                Label {
                    anchors.centerIn: parent; text: dateValue.getDate(); size: 13
                    strong: selected
                    color: selected ? Contrast.textOn(clock.accent) : dateValue.getMonth() === grid.month.getMonth() ? clock.ink : clock.secondary
                }
                HoverHandler { id: hover }
                TapHandler { onTapped: { clock.forceActiveFocus(); clock.following = false; clock.picked = dateValue } }
            }
        }
    }
    Rule { x: clock.agendaLeft-24; y: 136; height: clock.contentBottom-y; vertical: true }
    Label { x: clock.agendaLeft; y: 136; height: 26; size: 14; text: "Agenda"; strong: true }
    Label {
        x: clock.agendaLeft+80; y: 136; height: 26; width: clock.agendaWidth-80
        horizontalAlignment: Text.AlignRight; color: clock.secondary; size: 12
        text: clock.dayKey === Qt.formatDate(clock.now,"yyyy-MM-dd") ? "Today" : Qt.formatDate(clock.picked,"ddd, d MMM")
    }
    Label { x: clock.agendaLeft; y: 176; visible: !clock.events.length; text: "No entries"; color: clock.secondary }
    ListView {
        x: clock.agendaLeft; y: 166; width: clock.agendaWidth; height: 132
        clip: true; interactive: contentHeight > height; model: clock.events; boundsBehavior: Flickable.StopAtBounds
        delegate: Item {
            required property string modelData
            required property int index
            readonly property var parts: modelData.split(/\s+/)
            width: clock.agendaWidth; height: 44
            Label { x: 0; y: 3; width: parent.width - x; text: parts.slice(2).join(" "); size: 14; strong: true }
            Label { x: 0; y: 21; width: parent.width - x; numeric: true; color: clock.secondary; text: (parts[1] || "").replace("-", " – "); size: 12 }
        }
    }
}
