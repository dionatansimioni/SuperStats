import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: bar
    property real fraction: 0
    property color fill: Kirigami.Theme.highlightColor

    Colors { id: colors }
    implicitHeight: Kirigami.Units.gridUnit * 0.6
    radius: height / 2
    color: colors.track

    Rectangle {
        height: parent.height
        width: bar.fraction > 0 ? Math.max(height, parent.width * Math.min(1, bar.fraction)) : 0
        radius: height / 2
        color: bar.fill
        Behavior on width { NumberAnimation { duration: Kirigami.Units.longDuration * 2; easing.type: Easing.OutCubic } }
    }
}
