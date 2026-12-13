import QtQuick
import QtQuick.Shapes
import org.kde.plasma.private.mpris as Mpris

Card {
    id: media
    candyAccent: "#7748ad"
    title: "Media player"; icon: "music"
    contextText: player?.track ? player.identity || "" : ""
    property var sample
    Mpris.Mpris2Model { id: players }
    readonly property var player: sample || players.currentPlayer
    readonly property bool playing: sample ? (sample.playing ?? true) : player?.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property real duration: Math.max(0,player?.length || 0)
    readonly property real elapsed: Math.max(0,player?.position || 0)
    // Interpolate just one polling interval. Never seek the player or keep
    // advancing the display after playback pauses or stops responding.
    property real advance: 0
    readonly property bool interpolate: motion && playing && duration > 0 && (!sample || sample.playing === true)
    onElapsedChanged: syncProgress()
    onInterpolateChanged: syncProgress()
    function syncProgress() {
        if (!progress) return
        progress.stop()
        advance = 0
        if (interpolate) progress.start()
    }
    NumberAnimation {
        id: progress
        target: media; property: "advance"; from: 0
        to: 1000000 * (media.player?.rate ?? 1)
        duration: 1000; easing.type: Easing.Linear
    }
    function time(usec) {
        const s = Math.floor(usec/1000000)
        return Math.floor(s/60) + ":" + String(s%60).padStart(2,"0")
    }
    Timer {
        interval: 1000; repeat: true; running: !media.sample && media.playing && media.visible && media.inViewport
        onTriggered: media.player?.updatePosition()
    }
    Rectangle {
        id: cover
        objectName: "cover"
        x: media.margin; y: media.contentTop; width: media.contentBottom-y; height: width; clip: true
        // A two-ink print beneath the player's cover art.
        color: "#e9e9e6"
        Item {
            visible: !cover.front || cover.front.opacity < 1
            width: 192; height: 192
            scale: cover.width / width; transformOrigin: Item.TopLeft
            Rectangle {
                x: 106; y: 10; width: 76; height: width; radius: 38
                color: media.accent; antialiasing: true
            }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: media.ink; strokeWidth: 8; fillColor: "transparent"
                    capStyle: ShapePath.FlatCap
                    PathSvg {
                        path: {
                            let arcs = ""
                            for (let r = 24; r <= 152; r += 16)
                                arcs += "M0 " + (192-r) + "A" + r + " " + r + " 0 0 1 " + r + " 192 "
                            return arcs
                        }
                    }
                }
            }
        }
        // Load into the unused layer and keep the current image visible until
        // the replacement is ready. An empty or failed URL reveals the print.
        property url requested: media.player?.artUrl || ""
        property Image front: null
        property Image pending: null
        property bool initialized: false
        Component.onCompleted: { initialized = true; loadArt() }
        onRequestedChanged: if (initialized) loadArt()
        function clearArt() {
            // The outgoing layer may still be visible if the track changed
            // twice within the same fade.
            first.opacity = 0
            second.opacity = 0
        }
        function loadArt() {
            pending = null
            if (front && front.source === requested && front.status === Image.Ready) {
                front.opacity = 1
                return
            }
            if (!requested.toString()) {
                clearArt()
                return
            }
            pending = front === first ? second : first
            pending.z = 0
            pending.opacity = 0
            pending.source = requested
            if (pending) present(pending)
        }
        function present(image) {
            if (image !== pending || image.status === Image.Loading) return
            pending = null
            if (image.status !== Image.Ready) {
                clearArt()
                return
            }
            if (front) front.z = 0
            front = image
            image.z = 1
            image.opacity = 1
        }
        component Artwork: Image {
            id: artwork
            anchors.fill: parent; fillMode: Image.PreserveAspectCrop
            asynchronous: true; mipmap: true
            sourceSize.width: Math.ceil(width * Screen.devicePixelRatio)
            opacity: 0
            onStatusChanged: cover.present(this)
            onOpacityChanged: if (opacity === 1 && cover.front === this) {
                const old = this === first ? second : first
                old.opacity = 0
            }
            Behavior on opacity {
                enabled: media.motion && artwork.z === 1
                NumberAnimation { duration: media.transitionMs; easing.type: Easing.InOutSine }
            }
        }
        Artwork { id: first }
        Artwork { id: second }
    }
    readonly property int columnX: cover.x + cover.width + 24
    readonly property int columnWidth: width - margin - columnX
    readonly property int textWidth: columnWidth - 56
    Label { x: media.columnX; y: 64; height: 30; width: media.textWidth; font.family: "IBM Plex Serif"; font.letterSpacing: 0; text: media.player?.track || media.player?.identity || "Nothing playing"; size: 21; strong: true }
    Label { x: media.columnX; y: 96; height: 22; width: media.textWidth; text: media.player?.artist || (media.player ? "" : "Start a media player"); size: 14 }
    Label { x: media.columnX; y: 120; height: 20; width: media.textWidth; font.family: "IBM Plex Serif"; font.italic: true; text: media.player?.album || ""; color: media.secondary; size: 13 }
    Key {
        x: media.width-media.margin-width; y: 84; width: 44; height: 36; glyph: "list"; description: "Show player"
        enabled: !!media.player?.canRaise
        onClicked: media.player.Raise()
    }
    Rule { x: media.columnX; y: media.split; width: media.columnWidth }
    Item {
        x: media.columnX; y: media.split+2; width: media.columnWidth; height: transport.y-y
        Label {
            id: positionText; anchors.verticalCenter: parent.verticalCenter
            numeric: true; text: media.time(media.elapsed)
        }
        Meter {
            fillAccent: media.candyAccent
            anchors.left: positionText.right; anchors.right: durationText.left
            anchors.leftMargin: 12; anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            height: 6; fraction: media.duration ? (media.elapsed + media.advance)/media.duration : 0
            TapHandler {
                margin: 8
                enabled: !!media.player?.canSeek && media.duration > 0
                onTapped: (point) => media.player.position = Math.round(media.duration * point.position.x / parent.width)
            }
        }
        Label {
            id: durationText; anchors.verticalCenter: parent.verticalCenter; anchors.right: parent.right
            numeric: true; text: media.time(media.duration)
        }
    }
    Row {
        id: transport
        x: media.columnX; y: media.contentBottom-height; width: media.columnWidth
        height: 44; spacing: (width - 5*60)/4
        Key {
            width: 60; height: transport.height; glyph: "shuffle"; description: "Shuffle"
            enabled: !!media.player && media.player.shuffle !== Mpris.ShuffleStatus.Unknown
            lit: media.player?.shuffle === Mpris.ShuffleStatus.On
            onClicked: media.player.shuffle = lit ? Mpris.ShuffleStatus.Off : Mpris.ShuffleStatus.On
        }
        Key {
            width: 60; height: transport.height; glyph: "previous"; description: "Previous"
            enabled: !!media.player?.canGoPrevious; onClicked: media.player.Previous()
        }
        Key {
            width: 60; height: transport.height; glyph: media.playing ? "pause" : "play"; iconSize: 24; primary: true
            description: media.playing ? "Pause" : "Play"
            enabled: media.playing ? !!media.player?.canPause : !!media.player?.canPlay
            onClicked: media.player.PlayPause()
        }
        Key {
            width: 60; height: transport.height; glyph: "next"; description: "Next"
            enabled: !!media.player?.canGoNext; onClicked: media.player.Next()
        }
        Key {
            width: 60; height: transport.height; glyph: "repeat"; description: "Repeat playlist"
            enabled: !!media.player && media.player.loopStatus !== Mpris.LoopStatus.Unknown
            lit: media.player?.loopStatus === Mpris.LoopStatus.Playlist || media.player?.loopStatus === Mpris.LoopStatus.Track
            onClicked: media.player.loopStatus = lit ? Mpris.LoopStatus.None : Mpris.LoopStatus.Playlist
        }
    }
}
