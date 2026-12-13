import QtQuick
import QtTest
import org.kde.kirigami as Kirigami
import "../share/plasma/plasmoids/org.takt.dashboard/contents/ui" as Takt

TestCase {
    id: root
    name: "Motion"
    width: 1248; height: 952; visible: true; when: windowShown
    readonly property bool instant: Kirigami.Units.longDuration <= 1

    Takt.ClockCard { id: clock; now: new Date(2025, 0, 31, 23, 59) }
    Takt.MediaCard { id: media; x: 620; sample: ({}) }
    Takt.NetworkCard { id: network; y: 340; sample: ({strength: 76}) }
    Takt.Meter { id: meter; y: 640; width: 240; smoothChanges: true; fraction: .25 }
    Takt.WeatherIcon { id: weather; y: 680; animate: true }
    Takt.Plot {
        id: chart
        x: 620; y: 340; width: 248; height: 54
        intervalMs: 2000; windowMs: 60000; reading: -1; continuous: true
    }

    function test_clock() {
        const time = findChild(clock, "clockTime")
        const pages = findChild(clock, "months")
        compare(clock.motion, !instant)
        clock.now = new Date(2025, 1, 1, 0, 0)
        compare(time.text, "00:00")
        compare(time.opacity, instant ? 1 : 0)
        compare(pages.progress, instant ? 1 : 0)
        clock.move(1)
        clock.move(-1)
        compare(clock.dayKey, "2025-02-01")
        if (!instant) compare(pages.direction, -1)
        tryCompare(pages, "progress", 1)
        tryCompare(time, "opacity", 1)
        clock.inViewport = false
        clock.move(1)
        compare(pages.progress, 1)
        clock.inViewport = true
    }

    function test_progress() {
        media.sample = {playing:true, position:5000000, length:10000000}
        if (!instant) tryVerify(() => media.advance > 0, 500)
        else compare(media.advance, 0)
        compare(media.elapsed, 5000000)
        media.sample = {playing:false, position:5500000, length:10000000}
        compare(media.advance, 0)
        compare(media.elapsed, 5500000)
    }

    function test_meter() {
        meter.fraction = .78
        compare(meter.displayed, instant ? .78 : .25)
        tryCompare(meter, "displayed", .78)
        meter.fraction = 1.2
        tryCompare(meter, "displayed", 1)
    }

    function test_plot() {
        chart.append(100000, 30)
        chart.append(102000, 70)
        if (!instant) tryVerify(() => chart.drift > 0, 500)
        else compare(chart.drift, 0)
        compare(chart.nearest(244 - chart.drift), 1)
        chart.visible = false
        compare(chart.drift, 0)
        chart.append(104000, -1)
        chart.append(106000, 40)
        compare(chart.runs.length, 2)
        compare(chart.drift, 0)
    }

    function test_weather() {
        if (!instant) tryVerify(() => weather.angle > 0 && weather.drift > 0, 500)
        else compare(weather.angle, 0)
        weather.animate = false
        const angle = weather.angle
        wait(60)
        compare(weather.angle, angle)
    }

    function test_network() {
        const signal = findChild(network, "signal")
        const down = findChild(network, "download")
        network.sample = {strength: 56, downRate: 512}
        if (!instant) tryVerify(() => down.y > 6 && signal.scale > 1, 500)
        tryCompare(down, "y", 6)
        tryCompare(signal, "scale", 1)
    }

    function test_artwork() {
        const cover = findChild(media, "cover")
        const a = Qt.resolvedUrl("../controls.png")
        const b = Qt.resolvedUrl("../windows.png")
        media.sample = {artUrl:a}
        tryVerify(() => cover.front && cover.front.source.toString() === a.toString())
        const old = cover.front
        tryCompare(old, "opacity", 1)
        media.sample = {artUrl:b}
        tryVerify(() => cover.front !== old)
        if (!instant) {
            verify(cover.front.opacity < 1)
            compare(old.opacity, 1)
        }
        tryCompare(cover.front, "opacity", 1)
        compare(old.opacity, 0)
        media.sample = {artUrl:a}
        media.sample = {}
        tryCompare(cover.front, "opacity", 0)
    }
}
