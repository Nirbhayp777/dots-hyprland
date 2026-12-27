import qs.modules.common
import qs.modules.common.widgets
import QtQuick

GroupButton {
    id: button
    property string buttonIcon
    baseWidth: 40
    baseHeight: 40
    clickedWidth: baseWidth + 20
    toggled: false
    buttonRadius: (altAction && toggled) ? Appearance?.rounding.normal : Math.min(baseHeight, baseWidth) / 2
    buttonRadiusPressed: Appearance?.rounding?.small
    colBackground: "transparent"
    colBackgroundHover: Appearance.colors.colBarHover
    colBackgroundActive: Appearance.colors.colBarPress
    colBackgroundToggled: Appearance.colors.colBarInk
    colBackgroundToggledHover: Appearance.colors.colBarInk
    colBackgroundToggledActive: Appearance.colors.colBarPress

    contentItem: MaterialSymbol {
        anchors.centerIn: parent
        iconSize: 22
        fill: toggled ? 1 : 0
        color: toggled ? Appearance.colors.colBarSurface : Appearance.colors.colBarInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: buttonIcon

        Behavior on color {
            animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
        }
    }

}
