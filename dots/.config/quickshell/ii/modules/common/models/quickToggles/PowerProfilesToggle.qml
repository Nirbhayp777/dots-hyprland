import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

QuickToggleModel {
    id: root
    name: Translation.tr("Power Profile")
    toggled: PowerProfiles.profile !== PowerProfile.Balanced

    function labelFor(profile) {
        switch (profile) {
            case PowerProfile.PowerSaver: return Translation.tr("Power Saver")
            case PowerProfile.Balanced: return Translation.tr("Balanced")
            case PowerProfile.Performance: return Translation.tr("Performance")
        }
        return Translation.tr("Balanced")
    }

    function nextProfile() {
        if (PowerProfiles.hasPerformanceProfile) {
            switch (PowerProfiles.profile) {
                case PowerProfile.PowerSaver: return PowerProfile.Balanced
                case PowerProfile.Balanced: return PowerProfile.Performance
                case PowerProfile.Performance: return PowerProfile.PowerSaver
            }
        }
        return PowerProfiles.profile === PowerProfile.Balanced ? PowerProfile.PowerSaver : PowerProfile.Balanced
    }

    function notifyProfile(profile) {
        const label = labelFor(profile)
        const body = Translation.tr("Switched to %1 mode").arg(label)
        Quickshell.execDetached([
            "notify-send",
            "-a", "Power Profile",
            "-r", "9910",
            "-t", "2000",
            "-u", "low",
            label,
            body
        ])
    }

    icon: switch (PowerProfiles.profile) {
        case PowerProfile.PowerSaver: return "energy_savings_leaf"
        case PowerProfile.Balanced: return "airwave"
        case PowerProfile.Performance: return "local_fire_department"
    }
    statusText: labelFor(PowerProfiles.profile)

    mainAction: () => {
        const next = root.nextProfile()
        PowerProfiles.profile = next
        root.notifyProfile(next)
    }
    tooltipText: Translation.tr("Power Profile: %1\nClick to switch to %2").arg(labelFor(PowerProfiles.profile)).arg(labelFor(nextProfile()))
}
