import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

RippleButton {
    id: button
    property string day
    property int isToday
    property bool bold

    Layout.fillWidth: false
    Layout.fillHeight: false
    implicitWidth: 38; 
    implicitHeight: 38;

    toggled: (isToday == 1)
    buttonRadius: Appearance.rounding.small
    colBackground: "transparent"
    colBackgroundHover: Appearance.colors.colBarHover
    colRipple: Appearance.colors.colBarPress
    colBackgroundToggled: Appearance.colors.colBarInk
    colBackgroundToggledHover: Appearance.colors.colBarInk
    colRippleToggled: Appearance.colors.colBarPress
    
    contentItem: StyledText {
        anchors.fill: parent
        text: day
        horizontalAlignment: Text.AlignHCenter
        font.weight: bold ? Font.DemiBold : Font.Normal
        color: (isToday == 1) ? Appearance.colors.colBarSurface : 
            (isToday == 0) ? Appearance.colors.colBarInk : 
            Appearance.colors.colBarInkMuted

        Behavior on color {
            animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
        }
    }
}

