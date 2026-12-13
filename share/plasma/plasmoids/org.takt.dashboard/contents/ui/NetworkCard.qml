import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.networkmanagement as NM
import org.kde.ksysguard.sensors as Sensors

Card {
    id: network
    candyAccent: "#495caa"
    title: "Network"; icon: "wifi"
    contextText: wifi ? "Wi-Fi" : wired ? "Ethernet" : ""
    property var sample
    Sensors.Sensor { id: down; sensorId: network.sample ? "" : "network/all/download" }
    Sensors.Sensor { id: up; sensorId: network.sample ? "" : "network/all/upload" }
    Repeater {
        id: links
        model: NM.NetworkModel {}
        Item {
            required property var model
            readonly property int linkType: model.Type
            readonly property bool active: model.ConnectionState === NM.Enums.Activated
            readonly property string label: model.Name || model.ItemUniqueName || ""
            readonly property int strength: model.Signal || 0
            readonly property string security: model.SecurityTypeString || ""
        }
    }
    function active(type) {
        for (let i=0; i<links.count; i++) {
            const item = links.itemAt(i)
            if (item && item.active && item.linkType===type) return item
        }
        return null
    }
    readonly property var wifi: sample || active(NM.Enums.Wireless)
    readonly property var wired: sample ? null : active(NM.Enums.Wired)
    readonly property bool vpn: sample ? !!sample.vpn : !!active(NM.Enums.Vpn)
    readonly property int signalLevel: wifi?.strength ?? 0
    Item {
        x: network.margin; y: network.contentTop
        width: network.span; height: 68
        Glyph {
            objectName: "signal"
            anchors.verticalCenter: parent.verticalCenter; width: 56
            kind: network.wifi ? "wifi" : "wired"
            ink: network.wifi || network.wired ? network.accent : network.secondary
            opacity: network.wifi ? .45 + .55 * Math.min(1, network.signalLevel/90) : 1
            Behavior on opacity { NumberAnimation { duration: network.transitionMs } }
            Behavior on ink { ColorAnimation { duration: network.transitionMs } }
            Connections {
                target: network
                function onSignalLevelChanged() {
                    if (network.motion && network.wifi) pulse.restart()
                }
            }
            SequentialAnimation on scale {
                id: pulse; running: false
                NumberAnimation { to: 1.07; duration: network.transitionMs/2; easing.type: Easing.OutCubic }
                NumberAnimation { to: 1; duration: network.transitionMs; easing.type: Easing.InOutSine }
            }
        }
        Label {
            x: 72; y: 4; width: 218; height: 32; strong: true; size: 22
            text: network.wifi?.label || network.wired?.label || "No active link"
            fontSizeMode: Text.HorizontalFit; minimumPixelSize: 13
        }
        Label {
            x: 72; y: 38; height: 24; width: 220; color: network.secondary; size: 13
            text: network.wifi ? ["Signal " + network.signalLevel + "%", network.wifi.security].filter(Boolean).join("   ·   ") :
                  network.wired ? "Connected" : "Wi-Fi and Ethernet disconnected"
        }
        Repeater {
            model: ["Down", "Up"]
            Item {
                required property int index
                required property string modelData
                x: 300; y: 4 + 32*index; height: 28; width: parent.width-x
                readonly property real rate: network.sample
                    ? (index ? network.sample.upRate : network.sample.downRate) ?? 0
                    : Number(index ? up.value : down.value)
                onRateChanged: if (rate > 0 && network.motion) transfer.restart()
                Glyph {
                    id: arrow
                    objectName: index ? "upload" : "download"
                    y: 6; width: 16; kind: index ? "upload" : "download"
                    ParallelAnimation {
                        id: transfer
                        SequentialAnimation {
                            NumberAnimation {
                                target: arrow; property: "y"; to: index ? 3 : 9
                                duration: network.transitionMs/2; easing.type: Easing.OutCubic
                            }
                            NumberAnimation {
                                target: arrow; property: "y"; to: 6
                                duration: network.transitionMs; easing.type: Easing.InOutSine
                            }
                        }
                        ColorAnimation {
                            target: arrow; property: "ink"
                            from: network.accent; to: network.ink; duration: network.transitionMs * 1.5
                        }
                    }
                }
                Label { x: 24; height: parent.height; text: modelData; color: network.secondary }
                Label {
                    x: 78; width: parent.width-x; height: parent.height; numeric: true; size: 15
                    fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11; horizontalAlignment: Text.AlignRight
                    text: index ? (network.sample?.up || up.formattedValue || "—") : (network.sample?.down || down.formattedValue || "—")
                }
            }
        }
    }

    Rule { x: network.margin; y: network.split; width: network.span }
    component Status: Item {
        required property string name
        required property bool online
        required property string glyph
        width: 252; height: 68; y: network.split + 20
        Glyph { anchors.verticalCenter: parent.verticalCenter; width: 32; kind: parent.glyph }
        Label { x: 48; y: 6; height: 28; text: parent.name; size: 16; strong: true }
        Glyph {
            x: 48; y: 41; width: 16
            kind: parent.online ? "check" : "error"
            ink: parent.online ? network.Kirigami.Theme.positiveTextColor : network.secondary
        }
        Label { x: 72; y: 37; height: 24; text: parent.online ? "Connected" : "Disconnected"; color: network.secondary }
    }
    Status { x: network.margin; name: "VPN"; glyph: "lock"; online: network.vpn }
    Status { x: 324; name: "Ethernet"; glyph: "wired"; online: !!network.wired }
}
