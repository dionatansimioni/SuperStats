import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: form
    property string cfg_view

    Tr { id: tr }

    QQC2.ComboBox {
        Kirigami.FormData.label: tr.s("Visão:", "View:")
        textRole: "label"
        valueRole: "key"
        model: [
            { key: "cpu", label: tr.s("Ponteiro: CPU", "Gauge: CPU") },
            { key: "ram", label: tr.s("Ponteiro: memória", "Gauge: memory") },
            { key: "gpu", label: tr.s("Ponteiro: GPU", "Gauge: GPU") },
            { key: "cores", label: tr.s("Carga por núcleo", "Per-core load") },
            { key: "memory", label: tr.s("Detalhes da memória", "Memory details") },
            { key: "gpudetail", label: tr.s("Detalhes da GPU", "GPU details") },
            { key: "network", label: tr.s("Rede", "Network") },
            { key: "storage", label: tr.s("Armazenamento", "Storage") }
        ]
        onActivated: form.cfg_view = currentValue
        Component.onCompleted: currentIndex = indexOfValue(form.cfg_view)
    }
}
