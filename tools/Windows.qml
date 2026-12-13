import QtQuick
import QtQuick.Layouts
import org.kde.kwin.private.kdecoration as KWin
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC

Rectangle {
    width: 768; height: 328; color: "#e4e4e1"
    KWin.Bridge { id: plugin; plugin: "org.kde.kwin.aurorae"; theme: "org.takt.kwin" }
    KWin.Settings { id: prefs; bridge: plugin.bridge; borderSizesIndex: 3 }
    Repeater {
        model: 2
        Item {
            id: preview
            required property int index
            x: 24; y: 24 + index*152; width: 720; height: 128
            KWin.Decoration {
                x: -20; y: -16 // Offset Aurorae shadow padding in the preview.
                width: 760; height: 168
                bridge: plugin.bridge; settings: prefs
                windowColor: "#f3f3f1"; drawBackground: true
                Component.onCompleted: {
                    client.caption = preview.index ? "Desktop Settings" : "Home — Dolphin"
                    client.iconName = preview.index ? "preferences-desktop" : "system-file-manager"
                    client.active = preview.index === 0
                }
            }
            RowLayout {
                x: 28; y: 44; width: parent.width-56; height: 80; spacing: 8
                visible: preview.index === 0
                PC.Button { icon.name: "go-previous" }
                PC.Button { icon.name: "go-next" }
                PC.TextField { Layout.fillWidth: true; text: "Home" }
                PC.ToolButton { icon.name: "edit-find" }
                PC.ToolButton { icon.name: "application-menu" }
            }
            RowLayout {
                x: 28; y: 44; width: parent.width-56; height: 80; spacing: 24
                visible: preview.index === 1
                PC.CheckBox { text: "Show desktop icons"; checked: true }
                PC.Switch { text: "Lock layout" }
                Item { Layout.fillWidth: true }
                PC.Button { text: "Apply"; Layout.preferredWidth: 96 }
            }
        }
    }
}
