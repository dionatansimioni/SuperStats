import QtQuick
import QtTest
import "../../package/contents/ui"

TestCase {
    id: test
    name: "Gauge"
    width: 900
    height: 900
    visible: true
    when: windowShown

    Component { id: factory; Gauge {} }

    function test_needle_data() {
        const rows = []
        for (const size of [[300, 300], [640, 360], [220, 480]])
            for (const value of [0, 25, 50, 85, 100])
                rows.push({ tag: size.join("x") + " " + value + "%", w: size[0], h: size[1], v: value })
        return rows
    }

    // O eixo do ponteiro fica no centro do arco e a ponta indica o valor.
    function test_needle(data) {
        const gauge = createTemporaryObject(factory, test, { width: data.w, height: data.h, value: data.v })
        const needle = findChild(gauge, "needle")
        verify(needle)
        tryCompare(gauge, "shown", data.v)

        const pivot = needle.mapToItem(gauge, 0, 0)
        fuzzyCompare(pivot.x, gauge.cx, 0.5)
        fuzzyCompare(pivot.y, gauge.cy, 0.5)

        const tip = needle.mapToItem(gauge, 0, -gauge.r * 0.82)
        fuzzyCompare(tip.x, gauge.px(data.v, gauge.r * 0.82), 0.5)
        fuzzyCompare(tip.y, gauge.py(data.v, gauge.r * 0.82), 0.5)
    }

    function test_clamps_and_missing_data() {
        const gauge = createTemporaryObject(factory, test, { width: 300, height: 300, value: 250 })
        tryCompare(gauge, "shown", 100)
        gauge.value = -5
        tryCompare(gauge, "shown", 0)
        gauge.value = 60
        gauge.ok = false
        tryCompare(gauge, "shown", 0)
    }
}
