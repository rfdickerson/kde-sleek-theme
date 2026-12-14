import QtQuick
import QtTest
import "../share/plasma/plasmoids/org.takt.dashboard/contents/ui/Contrast.js" as Contrast
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC
import "../share/plasma/plasmoids/org.takt.dashboard/contents/ui" as Takt

TestCase {
    id: testRoot
    name: "Takt"
    when: windowShown
    width: 1248; height: 952; visible: true
    Takt.Dashboard { id: board; width: 1248; height: 952 }
    Takt.Config { id: settings; visible: false }
    function cards(item) {
        if (item instanceof Takt.Card) return [item]
        let result = []
        for (let child of item.children)
            result = result.concat(cards(child))
        return result
    }
    Takt.Label { id: reading; visible: false; numeric: true; text: "42%" }
    Takt.Label { id: title; visible: false; strong: true; text: "Memory" }
    Takt.Meter { id: meter; width: 128; height: 20; fraction: .5 }
    PC.ProgressBar { id: progress; y: 24; width: 128; height: 20; value: .5 }
    // QtTest crops item grabs in logical units. Sample the window at device
    // coordinates instead so the control offsets scale with the display.
    function pixelAt(image, item, x, y) {
        const p = item.mapToItem(testRoot, x, y)
        const dpr = testRoot.Screen.devicePixelRatio
        return image.pixel(Math.floor(p.x * dpr), Math.floor(p.y * dpr))
    }
    function test_lightSurfaces() {
        const card = cards(board)[0]
        compare(card.margin, 24)
        compare(card.ink, "#161616")
        compare(card.Kirigami.Theme.backgroundColor, "#ffffff")
        for (const [index, item] of cards(board).entries()) compare(item.section, index + 1)
        const image = grabImage(testRoot)
        // Candy accents are confined to the details and progress fills.
        compare(pixelAt(image, card, 280, 28), "#ffffff")
        compare(pixelAt(image, card, 316, 280), "#ffffff")
        compare(new Set(cards(board).map(item => String(item.candyAccent))).size, 6)
        compare(pixelAt(image, card, 280, 55), card.ink)
        verify(!Qt.colorEqual(pixelAt(image, card, 32, 55), card.ink))
        // Clear of the dates and events.
        verify(pixelAt(image, card, 316, 180).hslLightness > .85)
        for (const control of [meter, progress]) {
            const track = pixelAt(image, control, control.width * .75, control.height / 2)
            verify(track.hslLightness > .8, "The unfilled track should stay light")
        }
    }
    function test_contrast() {
        const original = meter.fillAccent
        for (const [input, expected] of [["#ef75b8", "#be5d93"], ["#ffffff", "#7e7e7e"],
                                         ["#d52418", "#d52418"], ["#161616", "#161616"]]) {
            meter.fillAccent = input
            compare(meter.children[0].accent, expected)
            verify((Contrast.luminance(meter.color) + .05) /
                   (Contrast.luminance(meter.children[0].accent) + .05) >= 3)
        }
        meter.fillAccent = original
    }
    function test_accent() {
        waitForPolish(board)
        waitForRendering(meter, 500)
        const raw = cards(board)[0].Kirigami.Theme.highlightColor
        const image = grabImage(testRoot)
        for (const control of [meter, progress]) {
            const expected = control === meter ? Contrast.onLight(raw, meter.color) : raw
            const y = control.height / 2
            const sampleX = control.width * .25
            const middle = pixelAt(image, control, sampleX, y)
            // Each channel is shaded toward black without changing the accent hue.
            function near(channel, accentChannel) {
                return channel <= accentChannel + .02 && channel >= accentChannel * .86 - .02
            }
            verify(near(middle.r, expected.r) && near(middle.g, expected.g) && near(middle.b, expected.b))
            verify(pixelAt(image, control, sampleX, y - 1).hslLightness >
                   pixelAt(image, control, sampleX, y + 1).hslLightness)
            verify(!Qt.colorEqual(pixelAt(image, control, control.width * .75, y), middle))
        }
    }
    function test_plex() {
        compare(reading.renderType, Text.CurveRendering)
        compare(reading.font.pixelSize, 13)
        compare(title.font.pixelSize, 13)
        compare(reading.font.family, "IBM Plex Mono")
        compare(reading.font.weight, Font.Medium)
        compare(title.font.family, "IBM Plex Sans")
        compare(title.font.weight, Font.DemiBold)
        compare(reading.fontInfo.family, "IBM Plex Mono")
        compare(title.fontInfo.family, "IBM Plex Sans")
    }
    function test_power_menu() {
        board.mode = 5
        board.width = 624
        board.height = 304
        const power = cards(board)[0]
        power.sample = {source:"On battery", percent:78, status:"On battery"}
        const control = findChild(power, "powerMode")
        control.popup.open()
        tryVerify(() => control.popup.visible && control.popup.contentItem.contentHeight >= 32)
        compare(control.popup.background.color, "#ffffff")
        control.popup.close()
        board.mode = 0
        board.width = 1248
        board.height = 952
    }
    function test_battery_status() {
        board.mode = 5
        const power = cards(board)[0]
        power.sample = {source:"On battery", percent:20, status:"20 minutes remaining"}
        verify(power.low && !power.critical)
        power.sample = {source:"On battery", percent:5, status:"5 minutes remaining"}
        verify(power.low && power.critical)
        power.sample = {source:"External power", percent:5, status:"Charging"}
        verify(!power.low && !power.critical)
        board.mode = 0
    }
    function test_modes() {
        compare(cards(board).length,6)
        board.width = 624
        board.height = 1904
        verify(board.narrow)
        const titles = ["Clock & calendar", "System monitor", "Weather", "Media player", "Battery & power", "Network"]
        for (let i=0; i<6; i++) {
            settings.cfg_card = i+1
            board.mode = settings.cfg_card
            const active = cards(board)
            compare(active.length,1)
            compare(active[0].title,titles[i])
            compare(active[0].section, 0)
            compare(board.designHeight,active[0].height+24)
        }
        board.mode = 0
        board.width = 1248
        board.height = 952
    }
    function test_spacing_data() {
        return [
            { tag: "full", w:1248, h:952, columns:2 },
            { tag: "compact", w:936, h:714, columns:2 },
            { tag: "portrait", w:468, h:1428, columns:1 },
            { tag: "wide", w:1360, h:768, columns:2 }
        ]
    }
    function test_spacing(data) {
        board.mode = 0
        board.width = data.w
        board.height = data.h
        const all = cards(board)
        compare(all.length, 6)
        compare(board.columns, data.columns)
        const scale = Math.min(data.w / board.designWidth, data.h / board.designHeight)
        const bounds = all.map(c => c.mapToItem(board, Qt.rect(0,0,c.width,c.height)))
        for (let i=0; i<bounds.length; ++i) {
            const rect = bounds[i]
            verify(rect.x >= 0 && rect.y >= 0)
            verify(rect.x+rect.width <= data.w && rect.y+rect.height <= data.h)
            if (i >= data.columns) {
                const above = bounds[i-data.columns]
                fuzzyCompare(rect.y - above.y - above.height, 24*scale, .01)
                fuzzyCompare(rect.x, above.x, .01)
            }
            if (i%data.columns) {
                const left = bounds[i-1]
                fuzzyCompare(rect.x - left.x - left.width, 24*scale, .01)
                fuzzyCompare(rect.y, left.y, .01)
                fuzzyCompare(rect.height, left.height, .01)
            }
        }
        const first = bounds[0], last = bounds[5]
        fuzzyCompare(first.x, data.w-last.x-last.width, 1)
        fuzzyCompare(first.y, data.h-last.y-last.height, 1)
    }
    function test_preferredSize() {
        board.width = board.implicitWidth
        board.height = board.implicitHeight
        compare(board.zoom, 1)
        compare(board.scrollable, false)
    }
    function test_smallViewport() {
        board.mode = 0
        board.width = 560
        board.height = 608
        compare(board.columns, 1)
        verify(board.scrollable)
        const first = cards(board)[0]
        verify(first.inViewport)
        verify(!cards(board)[5].inViewport)
        const rect = first.mapToItem(board, Qt.rect(0,0,first.width,first.height))
        verify(rect.width >= 510)
        verify(rect.x + rect.width <= board.width-board.rail)

        board.width = 1248
        board.height = 952
        verify(!board.scrollable)
    }
    Takt.Plot {
        id: chart
        width: 248; height: 54; visible: false
        intervalMs: 2000; windowMs: 60000; reading: -1
    }
    function test_history() {
        chart.history = []
        chart.append(100000,72)
        compare(chart.points.length,1)
        compare(chart.xFor(chart.points[0]),244)
        compare(chart.nearest(180),-1)
        chart.append(102000,68)
        compare(chart.xFor(chart.points[0]),236)
        compare(chart.nearest(236),0)
        chart.append(104000,-1)
        chart.append(106000,55)
        compare(chart.points.length,3)
        compare(chart.runs.length, 2)
        compare(chart.runs[0].length, 2)
        compare(chart.runs[1].length, 1)
        compare(chart.nearest(236),-1)
        compare(chart.yFor({value:0}),50)
        compare(chart.yFor({value:100}),4)
        chart.append(167000,50)
        compare(chart.points.length,1)
        chart.append(163000,39)
        compare(chart.points.length,1)
        compare(chart.points[0].value,39)
    }
    function test_calendar() {
        board.mode = 1
        board.width = 624; board.height = 344
        board.now = new Date(2024,1,29,10,24)
        board.agenda = "2024-02-29 12:00 Lunch\n2024-02-29 09:30 Sync\n2024-03-01 09:00 Other"
        const clock = cards(board)[0]
        compare(clock.dayKey,"2024-02-29")
        compare(clock.events.length,2)
        verify(clock.events[0].endsWith("Sync"))
        clock.forceActiveFocus()
        keyClick(Qt.Key_Right)
        compare(clock.dayKey,"2024-03-01")
        keyClick(Qt.Key_Home)
        compare(clock.dayKey,"2024-02-29")
        mouseClick(clock,288,149)
        compare(clock.dayKey,"2024-03-01")
        compare(clock.events.length,1)
        mouseClick(clock,160,149)
        compare(clock.dayKey,"2024-02-29")
        board.mode = 0
        board.width = 1248; board.height = 952
    }
    function test_weather_opt_in() {
        board.mode = 3
        const weather = cards(board)[0]
        compare(weather.city,"")
        compare(weather.report,null)
        compare(weather.conditions(2),"Partly cloudy")
        compare(weather.conditions(71),"Snow")
        board.mode = 0
    }
}
