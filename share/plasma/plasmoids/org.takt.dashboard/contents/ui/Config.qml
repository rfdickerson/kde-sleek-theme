import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_card: selection.currentIndex
    property alias cfg_city: city.text
    property alias cfg_agenda: agenda.text

    QQC.ComboBox {
        id: selection
        Kirigami.FormData.label: "Show"
        model: ["All six cards", "Clock & calendar", "System monitor", "Weather", "Media player", "Battery / power", "Network / connectivity"]
    }
    QQC.TextField {
        id: city
        Kirigami.FormData.label: "Weather city"
        placeholderText: "City or postal code"
        Layout.fillWidth: true
    }
    QQC.Label {
        text: "Leave blank to disable weather. Open-Meteo receives this search and the coordinates of the first result when the weather card is shown."
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
        Layout.preferredWidth: 340
    }
    QQC.ScrollView {
        Kirigami.FormData.label: "Local agenda"
        Layout.fillWidth: true
        Layout.preferredHeight: 150
        QQC.TextArea {
            id: agenda
            placeholderText: "2027-01-28 11:00-11:30 Standup"
            wrapMode: TextEdit.Wrap
            textFormat: TextEdit.PlainText
        }
    }
    QQC.Label {
        text: "Enter one event per line using YYYY-MM-DD HH:MM-HH:MM followed by the title."
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
        Layout.preferredWidth: 340
    }
}
