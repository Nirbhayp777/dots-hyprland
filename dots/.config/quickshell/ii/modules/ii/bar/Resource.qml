import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    required property string iconName
    required property double percentage
    property int warningThreshold: 100
    property bool shown: true
    clip: true
    visible: width > 0 && height > 0
    implicitWidth: resourceRowLayout.x < 0 ? 0 : resourceRowLayout.implicitWidth
    implicitHeight: Appearance.sizes.barHeight
    readonly property bool warning: percentage * 100 >= warningThreshold
    readonly property real clampedPercentage: Math.max(0, Math.min(1, percentage))
    property color activeColor: root.warning ? Appearance.colors.colBarError : Appearance.colors.colBarInk

    Behavior on activeColor {
        animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
    }

    RowLayout {
        id: resourceRowLayout
        spacing: 4
        x: shown ? 0 : -resourceRowLayout.width
        anchors {
            verticalCenter: parent.verticalCenter
        }

        MaterialSymbol {
            Layout.alignment: Qt.AlignVCenter
            font.weight: Font.Medium
            fill: 0
            text: root.iconName
            iconSize: Appearance.font.pixelSize.larger
            color: root.activeColor
        }

        StyledText {
            id: percentageText
            Layout.alignment: Qt.AlignVCenter
            color: root.activeColor
            font.pixelSize: Appearance.font.pixelSize.small
            font.weight: Font.Medium
            text: `${Math.round(root.clampedPercentage * 100)}%`
        }

        Behavior on x {
            animation: Appearance.animation.elementMove.numberAnimation.createObject(this)
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        enabled: resourceRowLayout.x >= 0 && root.width > 0 && root.visible
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Appearance.animation.elementMove.duration
            easing.type: Appearance.animation.elementMove.type
            easing.bezierCurve: Appearance.animation.elementMove.bezierCurve
        }
    }
}
