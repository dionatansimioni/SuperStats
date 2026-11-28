import QtQuick
import QtTest
import "../../package/contents/ui"

TestCase {
    name: "Tr"
    Tr { id: tr }

    function test_languages_data() {
        return [
            { tag: "português", language: "pt-BR", expected: "Rede" },
            { tag: "espanhol", language: "es-Latn-ES", expected: "Red" },
            { tag: "inglês", language: "en-US", expected: "Network" },
            { tag: "sem catálogo", language: "de-DE", expected: "Network" },
            { tag: "locale C", language: "C", expected: "Network" }
        ]
    }
    function test_languages(data) {
        tr.language = data.language
        compare(tr.s("Network"), data.expected)
    }

    function test_values() {
        tr.language = "pt-BR"
        compare(tr.s("%1 of %2", "4 GiB", "8 GiB"), "4 GiB de 8 GiB")
        // Um valor que contém marcador ou "$" é inserido literalmente.
        compare(tr.s("Module %1: %2", "%2", "$&"), "Pente %2: $&")
    }
}
