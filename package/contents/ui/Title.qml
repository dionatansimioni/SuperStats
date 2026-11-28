import QtQuick
import QtQuick.Layouts

RowLayout {
    property alias text: title.text
    property alias info: side.text
    Label { id: title; Layout.fillWidth: true; font.bold: true; font.capitalization: Font.AllUppercase; font.letterSpacing: 1 }
    Label { id: side; opacity: 0.7 }
}
