import QtQuick
import org.kde.kirigami as Kirigami

QtObject {
    readonly property bool dark: Kirigami.Theme.backgroundColor.hslLightness < 0.5
    readonly property color blue: dark ? "#3daee9" : "#1672a8"
    readonly property color purple: dark ? "#b48cf2" : "#7441b8"
    readonly property color green: dark ? "#3ecf8e" : "#14804f"
    readonly property color amber: dark ? "#f6a723" : "#a86200"
    readonly property color red: dark ? "#ff5964" : "#c41f30"
    readonly property color track: Qt.alpha(Kirigami.Theme.textColor, 0.11)
    readonly property color card: Qt.alpha(Kirigami.Theme.textColor, 0.05)
    function load(percent, base) { return percent >= 90 ? red : percent >= 75 ? amber : base }
}
