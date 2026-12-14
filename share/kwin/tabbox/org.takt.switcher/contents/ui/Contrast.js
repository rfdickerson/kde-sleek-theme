.pragma library

function luminance(c) {
    function linear(x) {
        x = Math.round(x * 255) / 255
        return x <= .04045 ? x / 12.92 : Math.pow((x + .055) / 1.055, 2.4)
    }
    return .2126 * linear(c.r) + .7152 * linear(c.g) + .0722 * linear(c.b)
}

// Takt surfaces are light. Find the brightest passing shade after RGB rounding.
function onLight(accent, surface, ratio = 3) {
    const limit = (luminance(surface) + .05) / ratio - .05
    if (luminance(accent) <= limit) return accent
    function scaled(factor) {
        function channel(x) { return Math.round(Math.round(x * 255) * factor / 256) / 255 }
        return Qt.rgba(channel(accent.r), channel(accent.g), channel(accent.b), 1)
    }
    let low = 0, high = 256
    while (high - low > 1) {
        const mid = Math.floor((low + high) / 2)
        if (luminance(scaled(mid)) <= limit) low = mid
        else high = mid
    }
    return scaled(low)
}

function textOn(background) {
    return luminance(background) > .179 ? "#000000" : "#ffffff"
}
