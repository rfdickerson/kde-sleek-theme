// Layout study with representative open windows.
import QtQuick
import "../share/plasma/plasmoids/org.takt.folio.tray/contents/ui"
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC
import org.kde.ksvg as KSvg
import org.kde.kirigami as K

Rectangle {
    width: 1600; height: 900
    color: "#708090"
    KSvg.FrameSvgItem {
        x: -14; y: -14; width: parent.width + 28; height: 66
        imagePath: "widgets/panel-background"
        prefix: "shadow"
    }
    KSvg.FrameSvgItem {
        width: parent.width; height: 38
        imagePath: "widgets/panel-background"
        PanelPaper { anchors.fill: parent }
        K.Icon { isMask: true; color: "white"; x: 14; y: 9; width: 20; height: 20; source: "application-menu" }
        Row {
            x: 48; y: 12; spacing: 3
            Repeater {
                model: 2
                Rectangle {
                    required property int index
                    width: 19; height: 14
                    color: index ? "transparent" : K.Theme.highlightColor
                    border.color: index ? "#99999c" : "transparent"
                }
            }
        }
        Row {
            x: 104; spacing: 4; y: 2
            Repeater {
                model: [["settings","System Settings"],["discover","Discover"],["dolphin","Home — Dolphin"],["chatgpt","ChatGPT"],["chrome","Chrome"]]
                KSvg.FrameSvgItem {
                    required property var modelData
                    required property int index
                    width: 172; height: 34
                    imagePath: Qt.resolvedUrl("../share/plasma/plasmoids/org.takt.folio.tray/contents/images/tasks.svg").toString().replace("file://", "")
                    prefix: index === 0 ? "north-focus" : "north-normal"
                    K.Icon { isMask: true; color: "white"; width: 20; height: 20; x: 10; y: 7; source: Qt.resolvedUrl("../share/plasma/plasmoids/org.takt.folio.tray/contents/images/" + modelData[0] + ".svg") }
                    PC.Label {
                        x: 40; anchors.verticalCenter: parent.verticalCenter
                        text: modelData[1]; color: "white"
                        font.family: "IBM Plex Sans"; font.pixelSize: 13; font.weight: Font.DemiBold
                    }
                }
            }
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 18
            height: 38; spacing: 16
            Repeater {
                model: ["arrow-up","../share/plasma/plasmoids/org.takt.folio.tray/contents/images/1password.svg","../share/plasma/plasmoids/org.takt.folio.tray/contents/images/chatgpt.svg","../share/plasma/plasmoids/org.takt.folio.tray/contents/images/update-high.svg","audio-volume-medium-symbolic","network-bluetooth-symbolic","brightness-high-symbolic","network-wireless-80-symbolic"]
                K.Icon { isMask: true; color: "white"; required property string modelData; source: modelData.includes("/") ? Qt.resolvedUrl(modelData) : modelData; width: 18; height: 18; y: 10 }
            }
            PC.Label {
                anchors.verticalCenter: parent.verticalCenter; text: "10:24"; color: "white"
                font.family: "IBM Plex Sans"; font.pixelSize: 15; font.weight: Font.DemiBold
            }

        }
    }
}
