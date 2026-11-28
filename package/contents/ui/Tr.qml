import QtQuick

// Português para locais pt_*, inglês para os demais.
QtObject {
    readonly property bool pt: Qt.locale().name.startsWith("pt")
    function s(portuguese, english) { return pt ? portuguese : english }
}
