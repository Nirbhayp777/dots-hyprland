import qs
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.models.quickToggles
import qs.modules.common.widgets
import qs.services
import QtQuick
import Quickshell
import Quickshell.Services.UPower

AndroidQuickToggleButton {
    id: root
    toggleModel: PowerProfilesToggle {}

    readonly property bool isPerformance: PowerProfiles.profile === PowerProfile.Performance
    readonly property bool isPowerSaver: PowerProfiles.profile === PowerProfile.PowerSaver

    colBackgroundToggled: (altAction && expandedSize)
        ? "transparent"
        : isPerformance
            ? Appearance.colors.colBarError
            : isPowerSaver
                ? Appearance.colors.colBarTertiary
                : Appearance.colors.colBarInk
    colBackgroundToggledHover: (altAction && expandedSize)
        ? Appearance.colors.colBarHover
        : isPerformance
            ? Appearance.colors.colBarError
            : isPowerSaver
                ? Appearance.colors.colBarTertiary
                : Appearance.colors.colBarInk
    colBackgroundToggledActive: Appearance.colors.colBarPress
    colText: (toggled && !(altAction && expandedSize) && enabled)
        ? Appearance.colors.colBarSurface
        : ColorUtils.transparentize(Appearance.colors.colBarInk, enabled ? 0 : 0.7)
}
