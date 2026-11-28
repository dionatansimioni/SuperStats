import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.formatter as Formatter

ColumnLayout {
    id: view
    property var ids: []
    property int rate
    // Sensores de temperatura dos pentes (spd5118 em DDR5, jc42 em DDR3/DDR4).
    readonly property var modules: ids.filter(id => /^lmsensors\/(spd5118|jc42)[^\/]*\/temp\d+$/.test(id)).sort()

    spacing: Kirigami.Units.smallSpacing
    implicitWidth: Kirigami.Units.gridUnit * 18
    implicitHeight: Kirigami.Units.gridUnit * 14

    Tr { id: tr }
    Colors { id: colors }
    Metric { id: total; sensorId: "memory/physical/total"; updateRateLimit: view.rate }
    Metric { id: app; sensorId: "memory/physical/application"; updateRateLimit: view.rate }
    Metric { id: cache; sensorId: "memory/physical/cache"; updateRateLimit: view.rate }
    Metric { id: buffer; sensorId: "memory/physical/buffer"; updateRateLimit: view.rate }
    Metric { id: available; sensorId: "memory/physical/free"; updateRateLimit: view.rate }
    Metric { id: swap; sensorId: "memory/swap/used"; updateRateLimit: view.rate }
    Metric { id: swapTotal; sensorId: "memory/swap/total"; updateRateLimit: view.rate }

    // O sensor "free" do KDE é a memória disponível, que inclui o cache liberável.
    // A parte realmente sem uso é o que sobra das outras três.
    readonly property real unused: Math.max(0, total.num - app.num - cache.num - buffer.num)
    readonly property var parts: [
        { name: tr.s("Aplicativos", "Applications"), bytes: app.num, color: colors.green },
        { name: "Cache", bytes: cache.num, color: colors.blue },
        { name: "Buffers", bytes: buffer.num, color: colors.purple },
        { name: tr.s("Sem uso", "Unused"), bytes: unused, color: Qt.alpha(Kirigami.Theme.textColor, 0.3) }
    ]

    Title { Layout.fillWidth: true; text: tr.s("Memória", "Memory"); info: total.text }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: Kirigami.Units.gridUnit
        Layout.maximumHeight: Kirigami.Units.gridUnit * 3
        color: colors.track
        radius: Kirigami.Units.cornerRadius
        clip: true
        Row {
            anchors.fill: parent
            Repeater {
                model: 4
                Rectangle {
                    required property int index
                    readonly property var modelData: view.parts[index]
                    height: parent.height
                    width: total.num > 0 ? parent.width * modelData.bytes / total.num : 0
                    color: modelData.color
                }
            }
        }
    }

    // Modelo fixo: recriar os itens a cada leitura consome muita CPU.
    Repeater {
        model: 4
        RowLayout {
            id: row
            required property int index
            readonly property var modelData: view.parts[index]
            Layout.fillWidth: true
            Rectangle { implicitWidth: Kirigami.Units.gridUnit * 0.7; implicitHeight: implicitWidth; radius: 3; color: row.modelData.color }
            Label { Layout.fillWidth: true; text: row.modelData.name }
            Label { text: total.ok ? Formatter.Formatter.formatValueWithPrecision(row.modelData.bytes, total.unit, 1) : "—"
                    font.bold: true }
            Label { Layout.preferredWidth: Kirigami.Units.gridUnit * 2.5; horizontalAlignment: Text.AlignRight; opacity: 0.7
                    text: total.num > 0 ? Math.round(100 * row.modelData.bytes / total.num) + "%" : "" }
        }
    }

    Label { Layout.fillWidth: true; opacity: 0.7
            text: tr.s("Disponível para novos programas: ", "Available to new programs: ") + available.text }

    Title { Layout.fillWidth: true; Layout.topMargin: Kirigami.Units.smallSpacing; text: "Swap"
            info: swapTotal.num > 0 ? swap.text + " / " + swapTotal.text : tr.s("desativado", "disabled") }
    Bar { Layout.fillWidth: true; fraction: swapTotal.num > 0 ? swap.num / swapTotal.num : 0
          fill: colors.load(fraction * 100, colors.amber) }

    Flow {
        Layout.fillWidth: true
        spacing: Kirigami.Units.largeSpacing
        visible: view.modules.length > 0
        Repeater {
            model: view.modules
            Label {
                id: module
                required property string modelData
                required property int index
                Metric { id: heat; sensorId: module.modelData; updateRateLimit: view.rate }
                text: tr.s("Pente ", "Module ") + (index + 1) + ": " + heat.text
            }
        }
    }

    Item { Layout.fillHeight: true }
}
