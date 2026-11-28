import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: form
    property string cfg_view

    Tr { id: tr }

    QQC2.ComboBox {
        Kirigami.FormData.label: tr.s("View:")
        textRole: "label"
        valueRole: "key"
        model: [
            { key: "cpu", label: tr.s("Gauge: CPU") },
            { key: "ram", label: tr.s("Gauge: memory") },
            { key: "gpu", label: tr.s("Gauge: GPU") },
            { key: "cores", label: tr.s("Per-core load") },
            { key: "memory", label: tr.s("Memory details") },
            { key: "gpudetail", label: tr.s("GPU details") },
            { key: "network", label: tr.s("Network") },
            { key: "storage", label: tr.s("Storage") }
        ]
        onActivated: form.cfg_view = currentValue
        Component.onCompleted: currentIndex = indexOfValue(form.cfg_view)
    }
}
