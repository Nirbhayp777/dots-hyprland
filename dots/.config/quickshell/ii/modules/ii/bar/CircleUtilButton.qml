import qs.modules.common
import qs.modules.common.widgets
import QtQuick

RippleButton {
    id: button

    required default property Item content
    property bool extraActiveCondition: false

    implicitHeight: Math.max(content.implicitHeight, 26, content.implicitHeight)
    implicitWidth: implicitHeight
    buttonRadius: Appearance.rounding.full
    activeFocusOnTab: true
    colBackground: "transparent"
    colBackgroundHover: Appearance.colors.colBarHover
    colRipple: Appearance.colors.colBarPress
    colBackgroundToggled: Appearance.colors.colBarInk
    colBackgroundToggledHover: Appearance.colors.colBarInk
    colRippleToggled: Appearance.colors.colBarPress
    contentItem: content

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        radius: button.buttonRadius
        border.width: button.activeFocus ? 2 : 0
        border.color: Appearance.colors.colBarInk
        z: 1
    }

}
