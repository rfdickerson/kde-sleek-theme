import QtQuick
import QtTest
import "../share/kwin/tabbox/org.takt.switcher/contents/ui"

Item {
    width: 1200
    height: 800
    ListModel {
        id: windows
        property int activated: -1
        function activate(index) { activated = index }
    }
    QtObject {
        id: backend
        property var model: windows
        property rect screenGeometry: Qt.rect(0, 0, 1200, 800)
        property int currentIndex: 0
    }
    WindowGrid {
        id: view
        controller: backend
        thumbnail: Component {
            Rectangle {
                color: parent.windowKey === "id1" ? "blue" : "white"
            }
        }
    }
    TestCase {
        name: "Switcher"
        when: windowShown
        function test_switching() {
            for (let i = 0; i < 32; i++)
                windows.append({caption: "Window " + i, windowId: "id" + i, icon: "folder"})
            wait(30)
            verify(view.width <= 1200 && view.height <= 800)
            view.forceActiveFocus()
            backend.currentIndex = 1
            wait(10)
            keyClick(Qt.Key_Right)
            compare(backend.currentIndex, 2)
            backend.currentIndex = 31
            wait(30)
            keyClick(Qt.Key_Left)
            compare(backend.currentIndex, 30)
            backend.currentIndex = 0
            wait(30)
            mouseClick(view, view.tileWidth + 50, 60)
            compare(windows.activated, 1)
            backend.screenGeometry = Qt.rect(0, 0, 420, 720)
            compare(view.columns, 1)
            verify(view.width <= 420 && view.height <= 720)
            windows.clear()
            verify(view.width > 0)
        }
    }
}
