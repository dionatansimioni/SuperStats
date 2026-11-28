import QtQuick
import "lang/es.js" as Spanish
import "lang/pt.js" as Portuguese

// Tradução embutida no pacote, para funcionar também em instalações pela loja.
// O inglês é o texto de origem. Para um novo idioma, crie lang/xx.js e inclua aqui.
QtObject {
    property string language: Qt.locale().uiLanguages[0] || "en"
    readonly property var catalog: ({ es: Spanish.strings, pt: Portuguese.strings })[language.split(/[-_]/)[0]] || ({})

    function s(text, ...values) {
        return (catalog[text] || text).replace(/%(\d)/g, (mark, n) => n <= values.length ? values[n - 1] : mark)
    }
}
