import QtQuick

Card {
    id: weather
    candyAccent: "#a34f23"
    title: "Weather"; icon: "sun"
    contextText: report?.place || ""
    signal configureRequested()
    property string city
    property var sample
    property var report: sample || null
    property string message: "Choose a city for the forecast"
    property int generation: 0
    property bool failed: false
    function conditions(c) {
        if (c < 4) return ["Clear", "Mostly clear", "Partly cloudy", "Overcast"][c]
        if (c < 50) return "Fog"
        if (c < 60) return "Drizzle"
        if (c < 70) return "Rain"
        if (c < 80 || c===85 || c===86) return "Snow"
        return c >= 95 ? "Thunderstorms" : "Showers"
    }
    function get(url, serial, callback) {
        const request = new XMLHttpRequest()
        request.open("GET",url)
        request.onreadystatechange = function() {
            if (request.readyState !== XMLHttpRequest.DONE || weather.generation !== serial) return
            try {
                if (request.status !== 200) throw new Error()
                callback(JSON.parse(request.responseText))
            } catch (err) {
                weather.failed = true
                weather.report = null
                weather.message = "Weather unavailable · Click to retry"
            }
        }
        request.send()
    }
    function refresh() {
        if (sample) return
        failed = false
        const serial = ++generation
        if (!city.trim()) {
            report = null
            message = "Choose a city for the forecast"
            return
        }
        message = "Looking up the forecast…"
        get("https://geocoding-api.open-meteo.com/v1/search?count=1&name="+encodeURIComponent(city.trim()),serial, locations => {
            if (!locations.results?.length) {
                report = null
                failed = true
                message = "City not found"
                return
            }
            const place = locations.results[0]
            get("https://api.open-meteo.com/v1/forecast?latitude="+place.latitude+"&longitude="+place.longitude+
                "&current=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min,weather_code&timezone=auto&forecast_days=6",serial, data => {
                const daily = data.daily
                const days = daily.time.map((date,i) => ({
                    name: Qt.formatDate(new Date(date+"T12:00:00"),"ddd"), code: daily.weather_code[i],
                    high: Math.round(daily.temperature_2m_max[i]), low: Math.round(daily.temperature_2m_min[i])
                }))
                weather.report = { place: place.name+", "+place.country_code, temp: Math.round(data.current.temperature_2m),
                                   code: data.current.weather_code, updated: Qt.formatTime(new Date(), "HH:mm"), days: days }
            })
        })
    }
    Component.onCompleted: Qt.callLater(refresh)
    onCityChanged: { if (!sample) { ++generation; report = null; Qt.callLater(refresh) } }
    Timer { interval: 1800000; running: !!weather.city && !weather.sample; repeat: true; onTriggered: weather.refresh() }
    WeatherIcon { animate: weather.motion && !!weather.report; x: weather.margin; y: 68; width: 72; code: weather.report?.code ?? 2 }
    Rectangle {
        visible: weather.failed
        x: 112; y: 80; width: weather.width - weather.margin - x; height: 44
        color: "#fff1f1"
        Rectangle { width: 3; height: parent.height; color: "#da1e28" }
        Glyph { x: 12; y: 12; kind: "error"; ink: "#da1e28" }
    }
    Label {
        x: weather.failed ? 152 : 124; y: 68; height: 68; width: weather.width - weather.margin - x
        text: weather.message; visible: !weather.report; strong: true; size: 14
        TapHandler { enabled: !!weather.city.trim(); onTapped: weather.refresh() }
    }
    Item {
        visible: !!weather.report
        Label {
            x: 120; y: 60; width: 164; height: 52; size: 40
            fontSizeMode: Text.HorizontalFit; minimumPixelSize: 26; strong: true
            text: (weather.report?.temp ?? "")+"°C"
        }
        Label { x: 120; y: 112; width: 160; height: 24; size: 14; text: weather.conditions(weather.report?.code ?? 0) }
        Repeater {
            model: ["High","Low"]
            Item {
                required property int index
                required property string modelData
                x: 324; y: 74 + index*30; width: 96; height: 24
                Label { text: modelData; height: parent.height; color: weather.secondary }
                Label {
                    anchors.right: parent.right; height: parent.height; numeric: true; strong: true; size: 14
                    text: (weather.report?.days[0][index ? "low" : "high"] ?? "") + "°"
                }
            }
        }
        Label { x: 420; y: 74; width: weather.width-weather.margin-x; height: 24; horizontalAlignment: Text.AlignRight; text: weather.report?.updated ? "Updated " + weather.report.updated : ""; size: 12; color: weather.secondary }
    }
    Rule { x: weather.margin; y: weather.split; width: weather.span }
    Item {
        id: forecast
        x: weather.margin; y: weather.split; width: weather.span; height: weather.contentBottom-y
        Repeater {
            model: weather.report?.days.slice(1) || []
            Item {
                required property int index
                required property var modelData
                x: 2 + width*index; width: (forecast.width-4)/5; height: forecast.height
                Accessible.name: modelData.name + ", " + weather.conditions(modelData.code) + ", high " + modelData.high + ", low " + modelData.low
                Label { y: 10; width: parent.width; height: 22; centered: true; text: modelData.name; strong: true }
                WeatherIcon { anchors.centerIn: parent; width: 40; code: modelData.code }
                Label {
                    y: parent.height-26; height: 22; width: parent.width; centered: true; numeric: true
                    text: modelData.high+"° / "+modelData.low+"°"; size: 12
                    fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11
                }
            }
        }
    }
    Key {
        visible: !weather.report
        x: weather.margin; y: 182; width: 156; height: 40
        text: weather.city.trim() ? "Change city" : "Set city"
        onClicked: weather.configureRequested()
    }
    Label {
        x: weather.report ? 420 : 200; y: weather.report ? 104 : 191
        height: 22; width: weather.width-weather.margin-x; horizontalAlignment: Text.AlignRight
        size: weather.report ? 12 : 13; color: Qt.tint(weather.accent, Qt.alpha(weather.ink, .4)); text: weather.report ? "Open-Meteo" : "Weather data by Open-Meteo"
        Accessible.role: Accessible.Link
        Accessible.name: text
        function openSource() { Qt.openUrlExternally("https://open-meteo.com/") }
        Accessible.onPressAction: openSource()
        activeFocusOnTab: true
        font.underline: activeFocus || linkHover.hovered
        Keys.onReturnPressed: openSource()
        HoverHandler { id: linkHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: parent.openSource() }
    }
}
