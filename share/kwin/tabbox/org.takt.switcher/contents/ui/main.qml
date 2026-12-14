import QtQuick
import org.kde.kwin as KWin
import org.kde.plasma.core as PlasmaCore

KWin.TabBoxSwitcher {
    id: switcher

    Instantiator {
        active: switcher.visible
        delegate: PlasmaCore.Dialog {
            location: PlasmaCore.Types.Floating
            flags: Qt.ToolTip | Qt.X11BypassWindowManagerHint
            visible: true
            x: switcher.screenGeometry.x + (switcher.screenGeometry.width - width) / 2
            y: switcher.screenGeometry.y + (switcher.screenGeometry.height - height) / 2

            mainItem: WindowGrid {
                controller: switcher
                thumbnail: Component {
                    KWin.WindowThumbnail {
                        anchors.fill: parent
                        wId: parent.windowKey
                    }
                }
            }
        }
    }
}
