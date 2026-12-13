import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PC

Rectangle {
    width: 768; height: 400; color: "#e4e4e1"
    KSvg.FrameSvgItem {
        x: 24; y: 24; width: 720; height: 144
        imagePath: "widgets/background"
        RowLayout {
            x: 28; y: 28; width: parent.width-56; height: 36; spacing: 16
            PC.Button { text: "Takt" }
            PC.Button { text: "Active"; checked: true }
            PC.TextField { placeholderText: "Search"; Layout.fillWidth: true }
            PC.CheckBox { text: "Accent"; checked: true }
        }
        RowLayout {
            x: 28; y: 84; width: parent.width-56; height: 32; spacing: 32
            PC.ProgressBar { Layout.preferredWidth: 316; value: 0.67 }
            PC.Slider { Layout.preferredWidth: 316; value: 0.52 }
        }
    }
    KSvg.FrameSvgItem {
        x: 24; y: 192; width: 720; height: 52
        imagePath: "widgets/panel-background"
        Row {
            anchors.centerIn: parent; spacing: 6
            Repeater {
                model: ["Normal","Focus","Hover","Attention","Minimized"]
                KSvg.FrameSvgItem {
                    required property string modelData
                    width: 136; height: 36; imagePath: "widgets/tasks"; prefix: modelData.toLowerCase()
                    PC.Label { anchors.centerIn: parent; text: modelData }
                }
            }
        }
    }
    KSvg.FrameSvgItem {
        x: 24; y: 268; width: 720; height: 108; imagePath: "dialogs/background"
        KSvg.FrameSvgItem {
            x: 8; y: 8; width: parent.width-16; height: 36
            imagePath: "widgets/plasmoidheading"; prefix: "header"
            PC.Label { x: 20; anchors.verticalCenter: parent.verticalCenter; text: "Takt"; font.weight: Font.DemiBold }
        }
        RowLayout {
            x: 28; y: 44; width: parent.width-56; height: 56; spacing: 32
            PC.RadioButton { text: "Selected"; checked: true }
            PC.Switch { text: "On"; checked: true }
            PC.Switch { text: "Off"; checked: false }
            Item { Layout.fillWidth: true }
        }
    }
}
