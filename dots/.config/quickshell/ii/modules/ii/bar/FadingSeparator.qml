import QtQuick
import qs.modules.common
import qs.modules.common.functions

Rectangle {
    id: root
    property bool vertical: false
    property real thickness: 1
    property color lineColor: Appearance.colors.colBarInk
    property real midOpacity: 0.55
    property real edgeOpacity: 0.0

    implicitWidth: root.vertical ? root.thickness : 120
    implicitHeight: root.vertical ? 120 : root.thickness
    color: "transparent"

    gradient: Gradient {
        orientation: root.vertical ? Gradient.Vertical : Gradient.Horizontal
        GradientStop {
            position: 0.0
            color: ColorUtils.transparentize(root.lineColor, 1.0 - root.edgeOpacity)
        }
        GradientStop {
            position: 0.5
            color: ColorUtils.transparentize(root.lineColor, 1.0 - root.midOpacity)
        }
        GradientStop {
            position: 1.0
            color: ColorUtils.transparentize(root.lineColor, 1.0 - root.edgeOpacity)
        }
    }
}
