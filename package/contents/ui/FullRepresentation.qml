import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.faces as Faces

Faces.SensorFace {
    id: root
    readonly property string view: controller.faceConfiguration.view
    // A página informa, por expressões regulares, quais dispositivos existem.
    readonly property var ids: Array.from(controller.highPrioritySensorIds)
        .concat(Array.from(controller.lowPrioritySensorIds))
    readonly property string source: ({
        cores: "CoresView.qml", memory: "MemoryView.qml", gpudetail: "GpuView.qml",
        network: "NetworkView.qml", storage: "StorageView.qml"
    })[view] || "GaugeView.qml"

    Layout.minimumWidth: Kirigami.Units.gridUnit * 10
    // Abaixo destas alturas o conteúdo se sobrepõe; a página passa a rolar.
    Layout.minimumHeight: Kirigami.Units.gridUnit * (({
        cores: 14, memory: 16, gpudetail: 15, network: 16, storage: 16
    })[view] || 12)

    contentItem: Item {
        implicitWidth: loader.item ? loader.item.implicitWidth : Kirigami.Units.gridUnit * 14
        implicitHeight: loader.item ? loader.item.implicitHeight : Kirigami.Units.gridUnit * 14

        Loader {
            id: loader
            anchors.fill: parent
            function load() {
                const props = { ids: Qt.binding(() => root.ids),
                                rate: Qt.binding(() => root.controller.updateRateLimit) }
                if (root.source === "GaugeView.qml") {
                    props.kind = Qt.binding(() => ["ram", "gpu"].includes(root.view) ? root.view : "cpu")
                }
                setSource(root.source, props)
            }
            Component.onCompleted: load()
        }
        Connections {
            target: root
            function onSourceChanged() { loader.load() }
        }
    }
}
