import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

// Histórico dos últimos 60 segundos. "flip" desenha de cima para baixo.
Item {
    id: graph
    property real sample: 0
    property real ceiling: 100
    property color line: Kirigami.Theme.highlightColor
    property bool flip: false
    property var values: new Array(60).fill(0)
    readonly property real peak: Math.max(...values)

    function points() {
        const top = Math.max(ceiling, 1)
        return values.map((v, i) => {
            const y = Math.min(1, v / top) * (height - 2) + 1
            return Qt.point(i * width / (values.length - 1), flip ? y : height - y)
        })
    }
    readonly property var path: points()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            const next = graph.values.slice(1).concat(graph.sample)
            if (next.some((value, index) => value !== graph.values[index]))
                graph.values = next
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillColor: Qt.alpha(graph.line, 0.22)
            PathPolyline {
                path: [Qt.point(0, graph.flip ? 0 : graph.height)].concat(graph.path,
                       [Qt.point(graph.width, graph.flip ? 0 : graph.height)])
            }
        }
        ShapePath {
            strokeWidth: 2
            strokeColor: graph.line
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            PathPolyline { path: graph.path }
        }
    }
}
