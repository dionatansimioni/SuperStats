import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.faces as Faces

// No painel, um ponteiro pequeno de CPU, memória ou GPU.
Faces.CompactSensorFace {
    id: root
    readonly property string view: controller.faceConfiguration.view

    Layout.minimumWidth: defaultMinimumSize * 2
    Layout.minimumHeight: defaultMinimumSize * 2

    contentItem: GaugeView {
        kind: ["ram", "gpu"].includes(root.view) ? root.view : "cpu"
        ids: Array.from(root.controller.highPrioritySensorIds)
        rate: root.controller.updateRateLimit
    }
}
