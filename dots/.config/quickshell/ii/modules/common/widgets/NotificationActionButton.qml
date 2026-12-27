import qs.modules.common
import qs.services
import QtQuick
import Quickshell.Services.Notifications

RippleButton {
    id: button
    property string buttonText
    property string urgency

    implicitHeight: 34
    leftPadding: 15
    rightPadding: 15
    buttonRadius: Appearance.rounding.small
    colBackground: (urgency == NotificationUrgency.Critical) ? Appearance.colors.colBarError : "transparent"
    colBackgroundHover: (urgency == NotificationUrgency.Critical) ? Appearance.colors.colBarError : Appearance.colors.colBarHover
    colRipple: Appearance.colors.colBarPress

    contentItem: StyledText {
        horizontalAlignment: Text.AlignHCenter
        text: buttonText
        color: (urgency == NotificationUrgency.Critical) ? Appearance.colors.colBarSurface : Appearance.colors.colBarInk
    }
}