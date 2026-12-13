import QtQuick

Rectangle {
    width: 1616; height: 1072
    color: "#ffffff"
    Text {
        x: 32; y: 22
        font.family: "IBM Plex Sans"; font.pixelSize: 38; font.weight: Font.Bold
        color: "#161616"; text: "Takt"
    }
    Text {
        x: 122; y: 34
        font.family: "IBM Plex Sans"; font.pixelSize: 24
        color: "#525252"; text: "Widget accents"
    }
    Text {
        anchors.right: parent.right; anchors.rightMargin: 32; y: 41
        font.family: "IBM Plex Mono"; font.pixelSize: 16
        color: "#525252"; text: "KDE PLASMA 6"
    }
    Rectangle { x: 32; y: 90; width: 1552; height: 2; color: "#161616" }
    Repeater {
        model: [["Blue","#0F62FE","blue"], ["Orange","#EB6200","orange"],
                ["Pink","#E22686","pink"], ["Dark gray","#393939","dark-gray"]]
        Item {
            required property int index
            required property var modelData
            x: 32 + (index % 2) * 784
            y: 112 + Math.floor(index / 2)*480
            width: 768; height: 448
            Rectangle { y: 5; width: 24; height: 24; color: modelData[1] }
            Text {
                x: 36; height: 34; verticalAlignment: Text.AlignVCenter
                font.family: "IBM Plex Sans"; font.pixelSize: 24; font.weight: Font.Bold
                color: "#161616"; text: modelData[0]
            }
            Text {
                anchors.right: parent.right; height: 34; verticalAlignment: Text.AlignVCenter
                font.family: "IBM Plex Mono"; font.pixelSize: 18
                color: "#525252"; text: modelData[1]
            }
            Image { y: 48; source: "controls-" + modelData[2] + ".png" }
        }
    }
}
