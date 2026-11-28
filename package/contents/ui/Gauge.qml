import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

// Mostrador de ponteiro, de 0 a 100 %, com varredura de 270°.
Item {
    id: gauge
    property real value: 0
    property bool ok: true
    property string title
    property string detail
    property color accent: Kirigami.Theme.highlightColor

    implicitWidth: Kirigami.Units.gridUnit * 14
    implicitHeight: implicitWidth

    Colors { id: colors }

    // O desenho ocupa 2r na largura e cerca de 1,9r na altura (com a leitura embaixo).
    readonly property real r: Math.max(10, Math.min(width / 2, height / 2.12) - 2)
    readonly property real cx: width / 2
    readonly property real cy: Math.max(r, (height - r * 2.12) / 2 + r)
    // Ângulo em graus, com 0 apontando para cima.
    function angle(v) { return -135 + 2.7 * v }
    function px(v, radius) { return cx + radius * Math.sin(angle(v) * Math.PI / 180) }
    function py(v, radius) { return cy - radius * Math.cos(angle(v) * Math.PI / 180) }

    // Valor inteiro e animação curta: o ponteiro descansa entre leituras e poupa CPU.
    property real shown: ok ? Math.round(Math.max(0, Math.min(100, value))) : 0
    Behavior on shown {
        NumberAnimation { duration: Kirigami.Units.longDuration * 1.5; easing.type: Easing.OutBack }
    }

    component Arc: ShapePath {
        id: arc
        property real from: 0
        property real to: 100
        property real radius: gauge.r
        fillColor: "transparent"
        capStyle: ShapePath.FlatCap
        PathAngleArc {
            centerX: gauge.cx; centerY: gauge.cy
            radiusX: arc.radius; radiusY: arc.radius
            startAngle: gauge.angle(arc.from) - 90
            sweepAngle: 2.7 * (arc.to - arc.from)
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        Arc { radius: gauge.r * 0.95; strokeWidth: gauge.r * 0.09; strokeColor: colors.track }
        Arc { radius: gauge.r * 0.875; strokeWidth: gauge.r * 0.025; from: 85; strokeColor: colors.red }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        Arc { radius: gauge.r * 0.95; strokeWidth: gauge.r * 0.09
              to: Math.max(0.01, Math.min(100, gauge.shown))
              strokeColor: colors.load(gauge.shown, gauge.accent) }
    }

    Repeater {
        model: 51
        Rectangle {
            required property int index
            readonly property real v: index * 2
            readonly property bool major: index % 5 === 0
            width: major ? Math.max(2, gauge.r * 0.022) : 1
            height: gauge.r * (major ? 0.11 : 0.055)
            x: gauge.px(v, gauge.r * 0.85 - height / 2) - width / 2
            y: gauge.py(v, gauge.r * 0.85 - height / 2) - height / 2
            rotation: gauge.angle(v)
            antialiasing: true
            color: v >= 85 ? colors.red : Qt.alpha(Kirigami.Theme.textColor, major ? 0.9 : 0.4)
        }
    }

    Repeater {
        model: 11
        Label {
            required property int index
            text: index * 10
            x: gauge.px(index * 10, gauge.r * 0.6) - width / 2
            y: gauge.py(index * 10, gauge.r * 0.6) - height / 2
            font.pixelSize: Math.max(7, gauge.r * 0.1)
            font.bold: true
            color: index >= 9 ? colors.red : Kirigami.Theme.textColor
        }
    }

    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        y: gauge.cy - gauge.r * 0.36
        text: gauge.title
        font.pixelSize: Math.max(8, gauge.r * 0.12)
        font.letterSpacing: 2
        opacity: 0.65
    }

    Shape {
        objectName: "needle"
        x: gauge.cx; y: gauge.cy
        // A origem do desenho é o eixo; o padrão do Qt seria girar pelo meio do item.
        transformOrigin: Item.TopLeft
        rotation: gauge.angle(gauge.shown)
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillColor: colors.red
            startX: -gauge.r * 0.035; startY: 0
            PathLine { x: -gauge.r * 0.006; y: -gauge.r * 0.82 }
            PathLine { x: gauge.r * 0.006; y: -gauge.r * 0.82 }
            PathLine { x: gauge.r * 0.035; y: 0 }
            PathLine { x: gauge.r * 0.025; y: gauge.r * 0.17 }
            PathLine { x: -gauge.r * 0.025; y: gauge.r * 0.17 }
        }
    }
    Rectangle {
        width: gauge.r * 0.17; height: width; radius: width / 2
        x: gauge.cx - radius; y: gauge.cy - radius
        color: Kirigami.Theme.backgroundColor
        border.width: Math.max(2, gauge.r * 0.025)
        border.color: Kirigami.Theme.textColor
    }

    Column {
        id: footer
        width: parent.width
        y: gauge.cy + gauge.r * 0.34
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: gauge.ok ? Math.round(gauge.value) + "%" : "—"
            font.pixelSize: Math.max(12, gauge.r * 0.3)
            font.bold: true
        }
        Item { width: 1; height: gauge.r * 0.16 }
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: gauge.detail
            font.pixelSize: Math.max(9, gauge.r * 0.11)
        }
    }
}
