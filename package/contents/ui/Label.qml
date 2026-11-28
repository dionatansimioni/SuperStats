import QtQuick
import org.kde.kirigami as Kirigami

Text {
    color: Kirigami.Theme.textColor
    font.family: Kirigami.Theme.defaultFont.family
    font.pixelSize: Kirigami.Theme.defaultFont.pixelSize > 0 ? Kirigami.Theme.defaultFont.pixelSize : Kirigami.Units.gridUnit * 0.75
    textFormat: Text.PlainText
    elide: Text.ElideRight
}
