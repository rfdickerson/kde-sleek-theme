// Render the greeter with fixture data and no authentication service.
import QtQuick
import "../share/sddm/themes/takt" as Login

Item {
    width: 1440
    height: 900
    ListModel {
        id: userModel
        property int lastIndex: 0
        ListElement { name: "alex" }
    }
    ListModel {
        id: sessionModel
        property int lastIndex: 0
        ListElement { name: "Plasma (Wayland)" }
    }
    QtObject {
        id: keyboard
        property var layouts: []
    }
    QtObject {
        id: sddm
        property bool canReboot: true
        property bool canPowerOff: true
        signal loginFailed()
        function login() { loginFailed() }
        function reboot() {}
        function powerOff() {}
    }
    Login.Main { anchors.fill: parent }
}
