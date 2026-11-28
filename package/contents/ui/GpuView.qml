import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: view
    property var ids: []
    property int rate
    readonly property var gpus: ids.filter(id => /^gpu\/gpu\d+\/usage$/.test(id)).sort()

    spacing: Kirigami.Units.largeSpacing
    implicitWidth: Kirigami.Units.gridUnit * 18
    implicitHeight: Kirigami.Units.gridUnit * 14

    Tr { id: tr }
    Colors { id: colors }
    Label { visible: view.gpus.length === 0; text: tr.s("Nenhuma GPU detectada", "No GPU detected"); opacity: 0.7 }

    Repeater {
        model: view.gpus
        ColumnLayout {
            id: card
            required property string modelData
            readonly property string base: modelData.replace(/usage$/, "")
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Kirigami.Units.smallSpacing

            component M: Metric { property string key; sensorId: card.base + key; updateRateLimit: view.rate }
            M { id: usage; key: "usage" }
            M { id: name; key: "name" }
            M { id: used; key: "usedVram" }
            M { id: total; key: "totalVram" }
            M { id: temp; key: "temperature" }
            M { id: power; key: "power" }
            M { id: core; key: "coreFrequency" }
            M { id: mem; key: "memoryFrequency" }

            Title { Layout.fillWidth: true; text: name.ok ? name.value : "GPU"; info: usage.text }
            History {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: Kirigami.Units.gridUnit * 2
                sample: usage.num
                line: colors.purple
            }
            RowLayout {
                Label { Layout.fillWidth: true; text: "VRAM" }
                Label { text: used.text + " / " + total.text; font.bold: true }
            }
            Bar { Layout.fillWidth: true; fraction: total.num > 0 ? used.num / total.num : 0
                  fill: colors.load(fraction * 100, colors.purple) }
            GridLayout {
                Layout.fillWidth: true
                columns: 4
                uniformCellWidths: true
                Repeater {
                    model: [
                        { label: tr.s("Temperatura", "Temperature"), metric: temp },
                        { label: tr.s("Potência", "Power"), metric: power },
                        { label: tr.s("Clock GPU", "Core clock"), metric: core },
                        { label: tr.s("Clock VRAM", "Memory clock"), metric: mem }
                    ]
                    Column {
                        id: stat
                        required property var modelData
                        Layout.fillWidth: true
                        // Sem isto, a largura do texto realimenta o layout e trava a página.
                        Layout.preferredWidth: 1
                        Label { width: parent.width; text: stat.modelData.label; opacity: 0.7 }
                        Label { width: parent.width; text: stat.modelData.metric.text; font.bold: true }
                    }
                }
            }
        }
    }
}
