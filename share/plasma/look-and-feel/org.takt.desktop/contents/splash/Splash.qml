import QtQuick

Rectangle {
    id: screen
    property int stage: 0
    color: "#f3f3f1"
    // Follow session startup milestones without adding a timer or delaying login.
    Row {
        anchors.centerIn: parent
        spacing: 20
        Item {
            width: 64; height: 80
            Repeater {
                model: 6
                Rectangle {
                    required property int index
                    width: 48; height: 6
                    x: 8; y: 56
                    transform: Rotation { origin.x: 0; origin.y: 3; angle: -15 * (5 - index) }
                    color: index >= Math.max(1,screen.stage) ? "#c3c3bf" :
                           index === Math.min(5, Math.max(0, screen.stage - 1)) ? "#d52418" : "#161616"
                }
            }
        }
        Text {
            height: 80
            verticalAlignment: Text.AlignVCenter
            text: "Takt"
            color: "#161616"
            font.family: "IBM Plex Sans"
            font.pixelSize: 64
            font.weight: Font.DemiBold
            font.letterSpacing: -2
        }
    }
}
