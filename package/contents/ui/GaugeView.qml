import QtQuick

Gauge {
    id: view
    property string kind: "cpu"
    property var ids: []
    property int rate

    function find(pattern) { return ids.find(id => pattern.test(id)) || "" }
    function join(parts) { return parts.filter(p => p.length > 0 && p !== "—").join("  ·  ") }

    Tr { id: tr }
    Colors { id: colors }

    Metric { id: main; updateRateLimit: view.rate
        sensorId: view.kind === "ram" ? "memory/physical/usedPercent" : view.kind + "/all/usage" }
    Metric { id: a; updateRateLimit: view.rate
        sensorId: view.kind === "cpu" ? "cpu/all/averageTemperature"
                : view.kind === "ram" ? "memory/physical/used"
                : view.find(/^gpu\/gpu\d+\/temperature$/) }
    Metric { id: b; updateRateLimit: view.rate
        sensorId: view.kind === "cpu" ? "cpu/all/averageFrequency"
                : view.kind === "ram" ? "memory/physical/total"
                : view.find(/^gpu\/gpu\d+\/power$/) }

    title: kind === "ram" ? "RAM" : kind.toUpperCase()
    accent: kind === "cpu" ? colors.blue : kind === "ram" ? colors.green : colors.purple
    value: main.num
    ok: main.ok
    // Temperatura 0 significa que não há sensor (comum em máquinas virtuais).
    detail: kind === "ram" ? (a.ok && b.ok ? a.text + tr.s(" de ", " of ") + b.text : "")
                           : join([a.num > 0 ? a.text : "", b.num > 0 ? b.text : ""])
}
