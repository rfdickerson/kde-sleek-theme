import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Planar ? fullRepresentation : null
    fullRepresentation: Dashboard {
        onConfigureRequested: root.Plasmoid.internalAction("configure")?.trigger()
        mode: Plasmoid.configuration.card
        agenda: Plasmoid.configuration.agenda
        city: Plasmoid.configuration.city
        Layout.minimumWidth: 310
        Layout.minimumHeight: mode ? 145 : 400
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight
    }
}
