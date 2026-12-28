import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import QtQuick.Effects
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Wayland

LazyLoader {
    id: root

    property Item hoverTarget
    default property Item contentItem
    property real popupBackgroundMargin: 0
    readonly property real shadowMargin: Math.max(Appearance.sizes.elevationMargin, 28)

    active: hoverTarget && hoverTarget.containsMouse

    component: PanelWindow {
        id: popupWindow
        color: "transparent"

        anchors.left: !Config.options.bar.vertical || (Config.options.bar.vertical && !Config.options.bar.bottom)
        anchors.right: Config.options.bar.vertical && Config.options.bar.bottom
        anchors.top: Config.options.bar.vertical || (!Config.options.bar.vertical && !Config.options.bar.bottom)
        anchors.bottom: !Config.options.bar.vertical && Config.options.bar.bottom

        implicitWidth: popupBackground.implicitWidth + root.shadowMargin * 2 + root.popupBackgroundMargin
        implicitHeight: popupBackground.implicitHeight + root.shadowMargin * 2 + root.popupBackgroundMargin

        mask: Region {
            item: popupBackground
        }

        exclusionMode: ExclusionMode.Ignore
        exclusiveZone: 0
        margins {
            left: {
                if (!Config.options.bar.vertical) {
                    const centeredX = root.QsWindow?.mapFromItem(
                        root.hoverTarget,
                        (root.hoverTarget.width - popupBackground.implicitWidth) / 2, 0
                    ).x ?? 0;
                    const desiredX = centeredX - root.shadowMargin;
                    const edgePadding = 8;
                    const minX = edgePadding - root.shadowMargin;
                    const screenW = popupWindow.screen?.width ?? 0;
                    if (screenW > 0) {
                        const maxX = screenW - edgePadding - popupBackground.implicitWidth - root.shadowMargin;
                        return Math.max(minX, Math.min(desiredX, maxX));
                    }
                    return Math.max(minX, desiredX);
                }
                return Appearance.sizes.verticalBarWidth
            }
            top: {
                if (!Config.options.bar.vertical) return Appearance.sizes.barHeight;
                return root.QsWindow?.mapFromItem(
                    root.hoverTarget, 
                    (root.hoverTarget.height - popupBackground.implicitHeight) / 2, 0
                ).y;
            }
            right: Appearance.sizes.verticalBarWidth
            bottom: Appearance.sizes.barHeight
        }
        WlrLayershell.namespace: "quickshell:popup"
        WlrLayershell.layer: WlrLayer.Overlay

        DropShadow {
            anchors.fill: popupBackground
            source: popupBackground
            horizontalOffset: 0
            verticalOffset: 8
            radius: 20
            samples: 41
            color: Appearance.colors.colBarShadow
            cached: true
        }

        Rectangle {
            id: popupBackground
            readonly property real margin: 10
            anchors {
                fill: parent
                leftMargin: root.shadowMargin + root.popupBackgroundMargin * (!popupWindow.anchors.left)
                rightMargin: root.shadowMargin + root.popupBackgroundMargin * (!popupWindow.anchors.right)
                topMargin: root.shadowMargin + root.popupBackgroundMargin * (!popupWindow.anchors.top)
                bottomMargin: root.shadowMargin + root.popupBackgroundMargin * (!popupWindow.anchors.bottom)
            }
            implicitWidth: root.contentItem.implicitWidth + margin * 2
            implicitHeight: root.contentItem.implicitHeight + margin * 2
            color: Appearance.colors.colBarSurface
            radius: 20
            children: [root.contentItem]

            border.width: 2
            border.color: Appearance.colors.colBarBorder
        }
    }
}
