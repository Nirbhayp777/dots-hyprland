import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    property bool borderless: Config.options.bar.borderless
    property bool showDate: Config.options.bar.verbose
    readonly property string displayDate: Qt.locale().toString(DateTime.clock.date, "ddd, dd MMM")
    signal clicked()

    implicitWidth: rowLayout.implicitWidth + 16
    implicitHeight: Appearance.sizes.barHeight

    RowLayout {
        id: rowLayout
        anchors.centerIn: parent
        spacing: 10

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            font.pixelSize: Appearance.font.pixelSize.normal
            font.weight: Font.Bold
            font.letterSpacing: 0.4
            color: Appearance.colors.colBarInk
            text: DateTime.time
        }

        Rectangle {
            visible: root.showDate
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: 1
            implicitHeight: 13
            radius: 1
            color: Appearance.colors.colBarSeparator
        }

        StyledText {
            visible: root.showDate
            Layout.alignment: Qt.AlignVCenter
            font.pixelSize: Appearance.font.pixelSize.smallie
            font.weight: Font.Medium
            font.letterSpacing: 0.2
            color: Appearance.colors.colBarInkMuted
            text: root.displayDate
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()

        ClockWidgetPopup {
            hoverTarget: Config.options.bar.tooltips.clickToShow ? null : mouseArea
        }
    }
}
