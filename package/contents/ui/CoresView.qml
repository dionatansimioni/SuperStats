import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: view
    property var ids: []
    property int rate
    // Ordem numérica: cpu2 antes de cpu10.
    readonly property var cores: ids.filter(id => /^cpu\/cpu\d+\/usage$/.test(id))
        .sort((x, y) => Number(x.match(/\d+/)[0]) - Number(y.match(/\d+/)[0]))

    spacing: Kirigami.Units.smallSpacing
    implicitWidth: Kirigami.Units.gridUnit * 20
    implicitHeight: Kirigami.Units.gridUnit * 14

    Tr { id: tr }
    Colors { id: colors }
    Metric { id: load; sensorId: "cpu/loadaverages/loadaverage1"; updateRateLimit: view.rate }

    Title {
        Layout.fillWidth: true
        text: tr.s("Carga por núcleo", "Per-core load")
        info: view.cores.length + tr.s(" threads  ·  carga ", " threads  ·  load ") + load.text
    }

    GridLayout {
        id: grid
        readonly property int rowCount: Math.ceil(view.cores.length / Math.max(1, columns))
        // Igual para todas as células, para os rótulos aparecerem de forma uniforme.
        readonly property real rowHeight: view.height / Math.max(1, rowCount)
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredHeight: 1
        uniformCellWidths: true
        uniformCellHeights: true
        columnSpacing: Kirigami.Units.smallSpacing
        rowSpacing: Kirigami.Units.smallSpacing
        // Mais colunas quanto mais núcleos e mais larga a área.
        columns: Math.max(1, Math.min(view.cores.length,
                 Math.ceil(Math.sqrt(view.cores.length * Math.max(1, view.width) / Math.max(1, view.height) / 1.3))))

        Repeater {
            model: view.cores
            Rectangle {
                id: cell
                required property string modelData
                required property int index
                readonly property string base: modelData.replace(/usage$/, "")
                Layout.fillWidth: true
                Layout.fillHeight: true
                // Tamanho preferido fixo: o texto não pode influenciar o layout.
                Layout.preferredWidth: 1
                Layout.preferredHeight: 1
                radius: Kirigami.Units.cornerRadius
                color: colors.card
                clip: true

                Metric { id: usage; sensorId: cell.modelData; updateRateLimit: view.rate }
                Metric { id: freq; sensorId: cell.base + "frequency"; updateRateLimit: view.rate }
                Metric { id: temp; sensorId: cell.base + "temperature"; updateRateLimit: view.rate }

                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: parent.height * Math.min(1, Math.round(usage.num) / 100)
                    radius: parent.radius
                    color: Qt.alpha(colors.load(usage.num, colors.blue), 0.38)
                    Behavior on height { NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }
                }
                Column {
                    anchors.centerIn: parent
                    width: parent.width - 4
                    Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; opacity: 0.7
                            visible: grid.rowHeight > font.pixelSize * 3.5
                            text: "#" + cell.index }
                    Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; font.bold: true
                            font.pixelSize: Math.max(9, Math.min(cell.height * 0.26, cell.width * 0.26))
                            text: usage.ok ? Math.round(usage.num) + "%" : "—" }
                    Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; opacity: 0.7
                            visible: grid.rowHeight > font.pixelSize * 5.5 && text.length > 0
                            text: [freq.num > 0 ? freq.text : "", temp.num > 0 ? temp.text : ""].filter(t => t).join(" · ") }
                }
            }
        }
    }
}
