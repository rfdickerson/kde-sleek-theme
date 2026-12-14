import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: "#e4e4e1"
    readonly property color accent: "#d52418"
    property date now: new Date()
    property bool pending: false
    readonly property bool compact: height < 610 || width < 720

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }
    // Pin each motif to its corner without stretching circles on tall displays.
    Repeater {
        model: root.compact ? 0 : 2
        delegate: Item {
            required property int index
            width: Math.min(root.width / 4, (root.width - 408) / 2)
            height: root.height
            x: index ? root.width - width : 0
            clip: true
            Image {
                source: "Signal.png"
                height: Math.min(root.height, parent.width * 3)
                width: height * 16 / 9
                x: parent.index ? parent.width - width : 0
                y: parent.index ? 0 : parent.height - height
            }
        }
    }
    function submit() {
        if (pending || !user.editText.trim() || session.currentIndex < 0)
            return
        pending = true
        failure.text = ""
        sddm.login(user.editText.trim(), password.text, session.currentIndex)
        password.clear()
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            root.pending = false
            failure.text = qsTr("Sign-in failed. Try again.")
            password.forceActiveFocus()
        }
    }
    component ActionButton: Button {
        font.family: "IBM Plex Sans"
        font.pixelSize: 15
        icon.width: 20
        icon.height: 20
        icon.color: "#161616"
        implicitHeight: 42
        background: Rectangle {
            color: parent.down ? "#cacac6" : parent.hovered ? "white" : "transparent"
            border.width: parent.visualFocus ? 2 : 0
            border.color: root.accent
        }
    }
    component Choice: ComboBox {
        font.family: "IBM Plex Sans"
        font.pixelSize: 17
        palette.text: "#161616"
        palette.buttonText: "#161616"
        palette.base: "white"
        palette.window: "white"
        palette.highlight: root.accent
        implicitHeight: 44
        background: Rectangle {
            color: "transparent"
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 2
                color: parent.parent.activeFocus ? root.accent : "#161616"
            }
        }
    }
    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(384, parent.width - 32)
        spacing: root.compact ? 6 : 14
        Text {
            Layout.fillWidth: true
            text: Qt.formatTime(root.now, "HH:mm")
            color: "#161616"
            font.family: "IBM Plex Sans"
            font.weight: Font.DemiBold
            font.pixelSize: root.compact ? 60 : 132
            fontSizeMode: Text.HorizontalFit
        }
        Text {
            Layout.fillWidth: true
            Layout.bottomMargin: root.compact ? 6 : 28
            text: Qt.formatDate(root.now, "dddd, d MMMM yyyy")
            font.family: "IBM Plex Mono"
            font.pixelSize: 17
            color: "#161616"
            wrapMode: Text.Wrap
        }
        Choice {
            id: user
            Layout.fillWidth: true
            editable: true
            enabled: !root.pending
            Accessible.name: qsTr("Username")
            model: userModel
            textRole: "name"
            currentIndex: userModel.lastIndex
            onAccepted: password.forceActiveFocus()
            onActivated: password.forceActiveFocus()
            onEditTextChanged: if (password) password.clear()
        }
        RowLayout {
            Layout.fillWidth: true
            TextField {
                id: password
                Layout.fillWidth: true
                implicitHeight: 46
                enabled: !root.pending
                echoMode: TextInput.Password
                placeholderText: qsTr("Password")
                placeholderTextColor: "#535351"
                color: "#161616"
                font.family: "IBM Plex Sans"
                font.pixelSize: 17
                onAccepted: root.submit()
                background: Rectangle {
                    color: "white"
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 3
                        color: password.activeFocus ? root.accent : "#161616"
                    }
                }
            }
            ActionButton {
                text: root.pending ? "…" : qsTr("Sign in")
                enabled: !root.pending && session.currentIndex >= 0
                implicitHeight: 46
                implicitWidth: Math.max(92, contentItem.implicitWidth + 24)
                palette.buttonText: "white"
                background: Rectangle {
                    color: parent.hovered || parent.visualFocus ? "#161616" : root.accent
                }
                onClicked: root.submit()
            }
        }
        Text {
            id: failure
            Layout.fillWidth: true
            color: "#aa1d13"
            font.family: "IBM Plex Sans"
            font.pixelSize: 15
            Layout.minimumHeight: 22
            wrapMode: Text.Wrap
        }
        RowLayout {
            Image { source: "screen.svg"; sourceSize: Qt.size(20, 20) }
            Choice {
                id: session
                Layout.fillWidth: true
                Accessible.name: qsTr("Session")
                model: sessionModel
                textRole: "name"
                currentIndex: sessionModel.lastIndex >= 0 && sessionModel.lastIndex < count
                              ? sessionModel.lastIndex : (count ? 0 : -1)
                displayText: count ? currentText : qsTr("No sessions available")
                enabled: !root.pending
            }
            ActionButton {
                visible: keyboard.layouts.length > 1
                text: visible ? keyboard.layouts[keyboard.currentLayout].shortName : ""
                onClicked: keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
            }
        }
        RowLayout {
            ActionButton {
                visible: sddm.canReboot
                icon.source: "restart.svg"
                text: qsTr("Restart")
                onClicked: sddm.reboot()
            }
            ActionButton {
                visible: sddm.canPowerOff
                icon.source: "power.svg"
                text: qsTr("Shut down")
                onClicked: sddm.powerOff()
            }
        }
    }
    Component.onCompleted: (user.editText ? password : user).forceActiveFocus()
}
