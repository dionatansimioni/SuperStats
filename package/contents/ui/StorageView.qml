import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: view
    property var ids: []
    property int rate
    readonly property var volumes: {
        const own = ids.filter(id => /^disk\/(?!all\/)[^\/]+\/usedPercent$/.test(id)).sort()
        return own.length > 0 ? own : ["disk/all/usedPercent"]
    }

    spacing: Kirigami.Units.smallSpacing
    implicitWidth: Kirigami.Units.gridUnit * 22
    implicitHeight: Kirigami.Units.gridUnit * 14

    Tr { id: tr }
    Colors { id: colors }
    Metric { id: allRead; sensorId: "disk/all/read"; updateRateLimit: view.rate }
    Metric { id: allWrite; sensorId: "disk/all/write"; updateRateLimit: view.rate }

    Title {
        Layout.fillWidth: true
        text: tr.s("Armazenamento", "Storage")
        info: tr.s("Leitura ", "Read ") + allRead.text + "  ·  " + tr.s("Escrita ", "Write ") + allWrite.text
    }

    // Com muitos volumes, a lista rola.
    QQC2.ScrollView {
        id: scroll
        Layout.fillWidth: true
        Layout.fillHeight: true
        // Altura preferida fixa: o conteúdo não pode redimensionar a própria área de rolagem.
        Layout.preferredHeight: 1
        contentWidth: availableWidth
        clip: true

        ColumnLayout {
            width: scroll.availableWidth
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: view.volumes
                Rectangle {
                    id: card
                    required property string modelData
                    readonly property string base: modelData.replace(/usedPercent$/, "")
                    Layout.fillWidth: true
                    implicitHeight: body.implicitHeight + Kirigami.Units.smallSpacing * 2
                    radius: Kirigami.Units.cornerRadius
                    color: colors.card

                    component M: Metric { property string key; sensorId: card.base + key; updateRateLimit: view.rate }
                    M { id: percent; key: "usedPercent" }
                    M { id: name; key: card.base === "disk/all/" ? "" : "name" }
                    M { id: used; key: "used" }
                    M { id: free; key: "free" }
                    M { id: total; key: "total" }
                    M { id: read; key: "read" }
                    M { id: write; key: "write" }

                    ColumnLayout {
                        id: body
                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: Kirigami.Units.smallSpacing }
                        spacing: 3
                        RowLayout {
                            Layout.fillWidth: true
                            Kirigami.Icon { source: "drive-harddisk"; implicitWidth: Kirigami.Units.iconSizes.small; implicitHeight: implicitWidth }
                            Label { Layout.fillWidth: true; font.bold: true
                                    text: card.base === "disk/all/" ? tr.s("Todos os discos", "All disks")
                                        : name.ok ? name.value : card.base.split("/")[1] }
                            Label { text: percent.ok ? Math.round(percent.num) + "%" : "—"; font.bold: true
                                    font.pixelSize: Kirigami.Units.gridUnit * 1.2
                                    color: colors.load(percent.num, Kirigami.Theme.textColor) }
                        }
                        Bar { Layout.fillWidth: true; fraction: percent.num / 100; fill: colors.load(percent.num, colors.green) }
                        RowLayout {
                            Layout.fillWidth: true
                            Label { Layout.fillWidth: true; opacity: 0.75
                                    text: used.text + tr.s(" usados · ", " used · ") + free.text + tr.s(" livres de ", " free of ") + total.text }
                            Label { text: tr.s("L ", "R ") + read.text; color: colors.blue }
                            Label { text: tr.s("E ", "W ") + write.text; color: colors.amber }
                        }
                    }
                }
            }
        }
    }
}
