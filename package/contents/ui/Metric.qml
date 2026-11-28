import QtQuick
import org.kde.ksysguard.sensors as Sensors

// Um sensor com leitura segura: "ok" é falso enquanto não houver dado.
Sensors.Sensor {
    readonly property bool ok: status === Sensors.Sensor.Ready && value !== undefined
    readonly property real num: ok ? Number(value) || 0 : 0
    readonly property string text: ok ? formattedValue : "—"
}
