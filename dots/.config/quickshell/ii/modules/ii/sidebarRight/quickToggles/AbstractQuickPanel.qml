import QtQuick
import qs.modules.common

Rectangle {
    id: root

    radius: 12
    color: "transparent"
    border.width: 0

    signal openAudioOutputDialog()
    signal openAudioInputDialog()
    signal openBluetoothDialog()
    signal openNightLightDialog()
    signal openWifiDialog()
}
