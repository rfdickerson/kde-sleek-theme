import QtQuick

Rectangle {
    property bool vertical: false
    width: vertical ? 1 : 100
    height: vertical ? 100 : 1
    // Blend over the card so fractional coverage cannot punch a hole in its background.
    color: Qt.alpha("#161616", .2)
}
