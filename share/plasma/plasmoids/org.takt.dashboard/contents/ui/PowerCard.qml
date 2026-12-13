import QtQuick
import QtQuick.Controls.Basic as QQC
import org.kde.plasma.private.battery as Battery
import org.kde.plasma.private.batterymonitor as Power

Card {
    id: power
    candyAccent: "#287953"
    title: "Battery & power"; icon: "power"
    contextText: sample?.source || (battery.pluggedIn || !present ? "External power" : "On battery")
    property var sample
    Battery.BatteryControlModel { id: battery }
    Power.PowerProfilesControl { id: profiles }
    readonly property bool present: !!sample || battery.hasCumulative
    readonly property int percent: sample?.percent ?? battery.percent
    readonly property int minutes: Math.floor(battery.smoothedRemainingMsec/60000)
    readonly property bool onBattery: sample ? sample.source === "On battery" : present && !battery.pluggedIn
    readonly property bool low: onBattery && percent >= 0 && percent <= 20
    readonly property bool critical: low && percent <= 5
    readonly property string status: {
        if (sample) return sample.status
        if (!present) return "No internal battery"
        if (battery.state === Battery.BatteryControlModel.FullyCharged) return "Fully charged"
        if (battery.state === Battery.BatteryControlModel.Charging) return "Charging"
        if (battery.pluggedIn) return "Plugged in"
        return minutes ? "≈ " + Math.floor(minutes/60) + " h " + minutes%60 + " min remaining" : "On battery"
    }
    function pretty(name) {
        if (!name) return "Default"
        return name.charAt(0).toUpperCase() + name.slice(1).replace("-"," ")
    }
    Item {
        x: power.margin; y: power.contentTop; width: power.span; height: 68
        Rectangle { visible: power.present; x: 108; anchors.verticalCenter: parent.verticalCenter; width: 12; height: 16; color: power.ink }
        Rectangle {
            visible: power.present
            anchors.verticalCenter: parent.verticalCenter
            width: 112; height: 44; border.color: power.ink; border.width: 2; color: "#ffffff"
            Meter { fillAccent: power.candyAccent; anchors.fill: parent; anchors.margins: 5; smoothChanges: power.motion; fraction: power.present ? power.percent/100 : 0 }
        }
        Label {
            x: power.present ? 136 : 0; height: parent.height; width: power.present ? 116 : 256; centered: power.present; size: 40
            fontSizeMode: Text.HorizontalFit; minimumPixelSize: 29; strong: true; text: power.present ? power.percent + "%" : "AC"
        }
        Rule { x: 276; y: 4; height: parent.height-8; vertical: true }
        Glyph {
            visible: power.low; x: 300; y: 4; width: 16
            kind: power.critical ? "error" : "warning"
            ink: power.critical ? "#da1e28" : "#8a3800"
        }
        Label {
            x: power.low ? 324 : 300; width: parent.width-x; height: 24; size: 14
            fontSizeMode: Text.HorizontalFit; minimumPixelSize: 12
            text: power.critical ? "Critical battery · Connect power" : power.low ? "Low battery · " + power.status : power.status
        }
        Label { x: 300; anchors.verticalCenter: profilesMenu.verticalCenter; text: "Power mode" }
        QQC.ComboBox {
            id: profilesMenu
            objectName: "powerMode"
            anchors.right: parent.right; anchors.bottom: parent.bottom
            width: 144; height: 36; leftPadding: 12; rightPadding: 30
            model: power.sample ? ["balanced"] : profiles.profiles
            currentIndex: power.sample ? 0 : profiles.profiles.indexOf(profiles.activeProfile)
            enabled: count > 0
            onActivated: index => profiles.setProfile(model[index])
            background: Surface {
                asset: "button"; prefix: "normal"
                Surface {
                    anchors.fill: parent; asset: "button"
                    prefix: profilesMenu.down ? "pressed" : profilesMenu.visualFocus ? "focus" : "hover"
                    opacity: profilesMenu.down || profilesMenu.hovered || profilesMenu.visualFocus ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: power.transitionMs / 2 } }
                }
            }
            indicator: Glyph {
                x: parent.width-width-12; anchors.verticalCenter: parent.verticalCenter
                width: 14; kind: "right"; ink: power.ink
                rotation: profilesMenu.popup.visible ? 270 : 90
                Behavior on rotation { NumberAnimation { duration: power.transitionMs; easing.type: Easing.OutCubic } }
            }
            popup: QQC.Popup {
                y: profilesMenu.height + 4
                width: profilesMenu.width
                padding: 4
                implicitHeight: menuRows.contentHeight + topPadding + bottomPadding
                contentItem: ListView {
                    id: menuRows
                    clip: true
                    model: profilesMenu.delegateModel
                    currentIndex: profilesMenu.highlightedIndex
                }
                background: Rectangle {
                    color: "#ffffff"
                    border.color: "#858582"
                }
            }
            delegate: QQC.ItemDelegate {
                id: profileRow
                required property int index
                required property string modelData
                width: ListView.view.width
                height: 32
                leftPadding: 10; rightPadding: 10
                text: power.pretty(modelData)
                highlighted: profilesMenu.highlightedIndex === index
                contentItem: Label {
                    font.family: "IBM Plex Sans Condensed"; text: profileRow.text
                    strong: profilesMenu.currentIndex === profileRow.index
                }
                background: Rectangle {
                    color: profileRow.highlighted || profileRow.hovered ? "#f0e6ed" : "#ffffff"
                    Rectangle {
                        visible: profileRow.highlighted || profileRow.hovered
                        anchors.left: parent.left
                        width: 3; height: parent.height; color: "#70435f"
                    }
                }
            }
            contentItem: Label { font.family: "IBM Plex Sans Condensed"; text: power.pretty(profilesMenu.currentText); color: power.ink; strong: true; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11 }
        }
    }

    Rule { x: power.margin; y: power.split; width: power.span }
    Item {
        id: history
        x: power.margin; y: power.split+8; width: power.span; height: power.contentBottom-y
        visible: power.present
        Label { text: "Charge"; size: 13; strong: true }
        Label {
            anchors.right: parent.right; text: "Last 60 min"; size: 12; color: power.secondary
        }
        Repeater {
            model: ["100%","50%","0%"]
            Label {
                required property int index
                required property string modelData
                width: 36; height: 16
                y: plot.y + plot.pad + index*(plot.height-2*plot.pad)/2 - height/2
                horizontalAlignment: Text.AlignRight
                text: modelData; numeric: true; size: 12; color: power.secondary
            }
        }
        Plot {
            id: plot
            x: 44; y: 24; width: history.width-x; height: 54
            reading: power.present ? power.percent : -1
            intervalMs: 60000; windowMs: 3600000
            example: power.sample?.history ?? null
        }
        Repeater {
            model: ["−60 min", "−45", "−30", "−15", "Now"]
            Label {
                required property int index
                required property string modelData
                x: plot.x + plot.pad + index*(plot.width-2*plot.pad)/4 - (index === 0 ? 0 : index === 4 ? width : width/2)
                y: 80; text: modelData; numeric: true; size: 12; color: power.secondary
            }
        }
    }
    Label {
        x: power.margin; y: power.split+20; width: power.span; color: power.secondary
        visible: !power.present; text: "Charge history is available on devices with a battery."
    }
}
