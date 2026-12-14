import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        Layout.minimumWidth: 0
        Layout.preferredWidth: 1
        Layout.maximumWidth: 1
    }

    // Scope all changes to the horizontal panel containing this helper.
    readonly property var panel: {
        if (Plasmoid.formFactor !== PlasmaCore.Types.Horizontal) return null
        for (let item = root.parent; item; item = item.parent)
            if (item.containment && item.containment.parent && item.panelMask !== undefined)
                return item.containment
        return null
    }
    PanelPaper {
        parent: root.panel?.parent ?? null
        anchors.fill: parent
        z: -1
        visible: !!root.panel
    }
    readonly property string taskPath: Qt.resolvedUrl("../images/tasks.svg").toString().replace(/^file:\/\//, "")
    readonly property var tasks: ({
        "systemsettings": "settings", "org.kde.discover": "discover",
        "org.kde.dolphin": "dolphin", "chatgpt": "chatgpt",
        "google-chrome": "chrome", "org.kde.kate": "kate",
        "org.kde.konsole": "konsole", "1password": "1password"
    })
    property var targets: []
    function collect(node, found, owner) {
        if (!node || node === root) return
        if (String(node).includes("StatusNotifierItem") || node.model?.AppId || node.appId)
            owner = node
        if (node instanceof Kirigami.Icon) {
            // Audio badges are separate icons inside a task. Never replace them.
            const src = String(node.source)
            const primary = src.startsWith("QIcon(") || src.includes("/org.takt.folio.tray/contents/images/")
            found.push({item:node, kind:"icon", owner:owner, primary:primary})
            return
        }
        if (node instanceof Text) {
            // Task captions are direct children of Plasma's Task delegate.
            // Keep the clock, workspace labels and notification counts native.
            const caption = /^Task(_QMLTYPE_|\()/.test(String(node.parent))
            found.push({item:node, kind:caption ? "caption" : "text"})
        }
        if (node instanceof KSvg.FrameSvgItem &&
            (node.imagePath === "widgets/tasks" || node.imagePath === taskPath))
            found.push({item:node, kind:"task"})
        for (const child of node.children) collect(child, found, owner)
    }
    function refresh() {
        const found = []
        collect(panel, found, null)
        if (found.length === targets.length && found.every((x,i) =>
            x.item === targets[i].item && x.kind === targets[i].kind && x.owner === targets[i].owner)) return
        targets = found
        console.info("Folio panel targets", found.length, "tasks", found.filter(x=>x.kind==="task").length,
                     "tray", found.filter(x=>x.owner).length)
    }
    onPanelChanged: Qt.callLater(refresh)
    Timer { interval: 1500; running: !!root.panel; repeat: true; onTriggered: root.refresh() }
    Instantiator {
        model: root.targets
        delegate: QtObject {
            id: entry
            required property var modelData
            readonly property var item: modelData.item
            readonly property var owner: modelData.owner
            readonly property var info: owner?.model
            readonly property string app: {
                if (!owner) return ""
                const task = info?.AppId || owner.appId
                if (task && modelData.primary) return root.tasks[task] || ""
                if (info?.Id === "Discover Notifier_org.kde.DiscoverNotifier") {
                    const status = String(info.IconName).replace(/-symbolic$/, "")
                    if (/^update-(high|medium|low|busy|none)$/.test(status)) return status
                }
                const key = info?.Id || owner.itemId || ""
                const tip = info?.ToolTipTitle || info?.Title || owner.toolTipMainText || ""
                if (/^1Password_status_icon_/.test(key)) return "1password"
                if (/^chrome_status_icon_/.test(key) && /^ChatGPT\b/i.test(tip)) return "chatgpt"
                return ""
            }
            readonly property bool attention: info?.status === PlasmaCore.Types.NeedsAttentionStatus
            property Binding fallbackIcon: Binding {
                target: entry.modelData.kind === "icon" && entry.modelData.primary &&
                        (entry.info?.AppId || entry.owner?.appId) ? entry.item : null
                property: "fallback"
                value: Qt.resolvedUrl("../images/application.svg").toString()
                when: !!target
            }
            property Binding captionWeight: Binding {
                target: entry.modelData.kind === "caption" ? entry.item : null
                property: "font.weight"
                value: Font.DemiBold
                when: !!target
            }
            property Binding colorBinding: Binding {
                target: entry.modelData.kind !== "task" ? entry.item : null
                property: "color"
                value: "white"
                when: !!target && !entry.attention
            }
            property Binding maskBinding: Binding {
                target: entry.modelData.kind === "icon" ? entry.item : null
                property: "isMask"
                value: true
                when: !!target && !entry.attention
            }
            property Binding art: Binding {
                target: entry.app || entry.modelData.kind === "task" ? entry.item : null
                property: entry.modelData.kind === "task" ? "imagePath" : "source"
                value: entry.modelData.kind === "task" ? root.taskPath : Qt.resolvedUrl("../images/" + entry.app + ".svg")
                when: !!target && !entry.attention
            }
            Component.onCompleted: if (app) console.info("Folio Carbon icon", app)
        }
    }
}
