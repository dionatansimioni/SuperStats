import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.formatter as Formatter

ColumnLayout {
    id: view
    property var ids: []
    property int rate
    readonly property var links: {
        const own = ids.filter(id => /^network\/(?!all\/)[^\/]+\/download$/.test(id)).sort()
        // Sem interfaces individuais (sem NetworkManager), mostra o total.
        return own.length > 0 ? own : ["network/all/download"]
    }

    spacing: Kirigami.Units.largeSpacing
    implicitWidth: Kirigami.Units.gridUnit * 22
    implicitHeight: Kirigami.Units.gridUnit * 14

    Tr { id: tr }
    Colors { id: colors }
    Title { Layout.fillWidth: true; text: tr.s("Rede", "Network"); info: tr.s("últimos 60 s", "last 60 s") }

    // Com muitas interfaces, a lista rola.
    QQC2.ScrollView {
        id: scroll
        Layout.fillWidth: true
        Layout.fillHeight: true
        // Altura preferida fixa: o conteúdo não pode redimensionar a própria área de rolagem.
        Layout.preferredHeight: 1
        contentWidth: availableWidth
        clip: true

        ColumnLayout {
            id: cards
            width: scroll.availableWidth
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: view.links
                Rectangle {
                    id: card
                    required property string modelData
                    readonly property string base: modelData.replace(/download$/, "")
                    readonly property bool aggregate: base === "network/all/"
                    Layout.fillWidth: true
                    // Divide a altura entre as interfaces, sem passar do mínimo legível.
                    Layout.preferredHeight: Math.max(Kirigami.Units.gridUnit * 7,
                        (scroll.availableHeight - cards.spacing * (view.links.length - 1)) / view.links.length)
                    radius: Kirigami.Units.cornerRadius
                    color: colors.card

                    component M: Metric { property string key; sensorId: card.base + key; updateRateLimit: view.rate }
                    M { id: down; key: "download" }
                    M { id: up; key: "upload" }
                    M { id: name; key: card.aggregate ? "" : "network" }
                    M { id: ip; key: card.aggregate ? "" : "ipv4address" }

                    // Escala comum aos dois sentidos, com piso para o ruído não parecer tráfego.
                    readonly property real ceiling: Math.max(incoming.peak, outgoing.peak, 102400)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: Kirigami.Units.smallSpacing
                        spacing: 2

                        RowLayout {
                            Layout.fillWidth: true
                            Label { Layout.fillWidth: true; font.bold: true
                                    text: card.aggregate ? tr.s("Todas as interfaces", "All interfaces")
                                        : name.ok && String(name.value).length > 0 ? name.value : card.base.split("/")[1] }
                            Label { text: ip.ok ? ip.value : ""; opacity: 0.7 }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Label { text: "↓ " + down.text; color: colors.blue; font.bold: true; font.pixelSize: Kirigami.Units.gridUnit * 1.2 }
                            Label { Layout.fillWidth: true; horizontalAlignment: Text.AlignRight
                                    text: "↑ " + up.text; color: colors.amber; font.bold: true; font.pixelSize: Kirigami.Units.gridUnit * 1.2 }
                        }
                        // Download para cima, upload para baixo.
                        History { id: incoming; Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredHeight: 1
                                  sample: down.num; ceiling: card.ceiling; line: colors.blue }
                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: colors.track }
                        History { id: outgoing; Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredHeight: 1
                                  sample: up.num; ceiling: card.ceiling; line: colors.amber; flip: true }
                        Label {
                            Layout.fillWidth: true
                            opacity: 0.7
                            text: tr.s("Escala: ", "Scale: ") + (down.ok ? Formatter.Formatter.formatValueWithPrecision(card.ceiling, down.unit, 1) : "—")
                        }
                    }
                }
            }
        }
    }
}
