import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell.Services.UPower
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import qs.modules.common.panels.lock
import qs.modules.ii.bar as Bar
import qs.modules.ii.background.widgets.music
import Quickshell
import Quickshell.Services.SystemTray

MouseArea {
    id: root
    required property LockContext context
    property bool active: false
    readonly property bool requirePasswordToPower: Config.options.lock.security.requirePasswordToPower

    // Translucent shell palette with active accent ink.
    readonly property color panelBg: Qt.rgba(0.025, 0.03, 0.055, 0.63)
    readonly property color panelInk: Appearance.colors.colBarInk
    readonly property color panelInkMuted: Appearance.colors.colBarInkMuted
    readonly property color panelHover: Appearance.colors.colBarHover
    readonly property color panelPress: Appearance.colors.colBarPress
    readonly property color panelBorder: Appearance.colors.colBarBorder

    // Force focus on entry
    function forceFieldFocus() {
        passwordBox.forceActiveFocus();
    }
    Connections {
        target: context
        function onShouldReFocus() {
            forceFieldFocus();
        }
    }
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    onPressed: mouse => {
        forceFieldFocus();
    }
    onPositionChanged: mouse => {
        forceFieldFocus();
    }

    // Toolbar appearing animation
    property real toolbarScale: 0.9
    property real toolbarOpacity: 0
    Behavior on toolbarScale {
        NumberAnimation {
            duration: Appearance.animation.elementMove.duration
            easing.type: Appearance.animation.elementMove.type
            easing.bezierCurve: Appearance.animationCurves.expressiveFastSpatial
        }
    }
    Behavior on toolbarOpacity {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }

    // Init
    Component.onCompleted: {
        forceFieldFocus();
        toolbarScale = 1;
        toolbarOpacity = 1;
    }

    // Key presses
    property bool ctrlHeld: false
    Keys.onPressed: event => {
        root.context.resetClearTimer();
        if (event.key === Qt.Key_Control) {
            root.ctrlHeld = true;
        }
        if (event.key === Qt.Key_Escape) { // Esc to clear
            root.context.currentText = "";
        }
        forceFieldFocus();
    }
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Control) {
            root.ctrlHeld = false;
        }
        forceFieldFocus();
    }

    // Interactive music setup (stays visible in idle mode on lock screen)
    DesktopMusicWidget {
        z: 0
        visible: GlobalStates.screenLocked
        hideWhenIdle: false
        forceNoLyrics: true
    }

    // Center island: password entry and unlock action.
    Item {
        id: mainIsland
        z: 10
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: 20
        }
        implicitWidth: mainIslandRow.implicitWidth + 10
        implicitHeight: 48
        scale: root.toolbarScale
        opacity: root.toolbarOpacity

        Behavior on anchors.bottomMargin {
            animation: Appearance.animation.elementMove.numberAnimation.createObject(this)
        }

        DropShadow {
            anchors.fill: mainIslandBg
            source: mainIslandBg
            horizontalOffset: 0
            verticalOffset: 8
            radius: 20
            samples: 41
            color: Qt.rgba(0, 0, 0, 0.24)
            cached: true
        }

        Rectangle {
            id: mainIslandBg
            anchors.fill: parent
            radius: 24
            color: root.panelBg
            border.width: 1.5
            border.color: root.panelBorder
        }

        Rectangle {
            anchors.fill: mainIslandBg
            radius: mainIslandBg.radius
            color: "transparent"
            gradient: Gradient {
                GradientStop { position: 0.0; color: ColorUtils.transparentize(root.panelInk, 0.91) }
                GradientStop { position: 0.48; color: "transparent" }
                GradientStop { position: 1.0; color: ColorUtils.transparentize(root.panelInk, 0.97) }
            }
            border.width: 0
        }
        Rectangle {
            anchors.top: mainIslandBg.top
            anchors.left: mainIslandBg.left
            anchors.right: mainIslandBg.right
            anchors.topMargin: 1
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            height: 1
            radius: 1
            color: ColorUtils.transparentize(root.panelInk, 0.56)
        }

        RowLayout {
            id: mainIslandRow
            anchors {
                fill: parent
                leftMargin: 5
                rightMargin: 5
            }
            spacing: 2

            // Fingerprint
            Loader {
                Layout.leftMargin: 8
                Layout.rightMargin: 4
                Layout.alignment: Qt.AlignVCenter
                active: root.context.fingerprintsConfigured
                visible: active

                sourceComponent: MaterialSymbol {
                    id: fingerprintIcon
                    fill: 1
                    text: "fingerprint"
                    iconSize: 22
                    color: root.panelInk
                }
            }

            TextField {
                id: passwordBox
                Layout.preferredWidth: 184
                Layout.fillHeight: true
                Layout.leftMargin: 6
                placeholderText: GlobalStates.screenUnlockFailed ? Translation.tr("Incorrect password") : Translation.tr("Enter password")
                placeholderTextColor: GlobalStates.screenUnlockFailed ? root.panelInk : root.panelInkMuted

                background: null
                verticalAlignment: TextInput.AlignVCenter
                padding: 8
                clip: true
                font {
                    family: Appearance.font.family.expressive
                    pixelSize: 16
                    weight: Font.Medium
                }
                selectedTextColor: materialShapeChars ? "transparent" : root.panelBg
                selectionColor: materialShapeChars ? "transparent" : root.panelInk

                // Password
                enabled: !root.context.unlockInProgress
                echoMode: TextInput.Password
                inputMethodHints: Qt.ImhSensitiveData

                // Synchronizing (across monitors) and unlocking
                onTextChanged: root.context.currentText = this.text
                onAccepted: {
                    root.context.tryUnlock(ctrlHeld);
                }
                Connections {
                    target: root.context
                    function onCurrentTextChanged() {
                        passwordBox.text = root.context.currentText;
                    }
                }

                Keys.onPressed: event => {
                    root.context.resetClearTimer();
                }

                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: passwordBox.width - 8
                        height: passwordBox.height
                        radius: height / 2
                    }
                }

                // Shake when wrong password
                ErrorShakeAnimation {
                    id: wrongPasswordShakeAnim
                    target: passwordBox
                }
                Connections {
                    target: GlobalStates
                    function onScreenUnlockFailedChanged() {
                        if (GlobalStates.screenUnlockFailed) wrongPasswordShakeAnim.restart();
                    }
                }

                // We're drawing dots manually in crisp panelInk color
                property bool materialShapeChars: Config.options.lock.materialShapeChars
                color: ColorUtils.transparentize(root.panelInk, materialShapeChars ? 1 : 0)
                Loader {
                    active: passwordBox.materialShapeChars
                    anchors {
                        fill: parent
                        leftMargin: passwordBox.padding
                        rightMargin: passwordBox.padding
                    }
                    sourceComponent: PasswordChars {
                        length: root.context.currentText.length
                        selectionStart: passwordBox.selectionStart
                        selectionEnd: passwordBox.selectionEnd
                        cursorPosition: passwordBox.cursorPosition
                        color: root.panelInk
                        selectedTextColor: root.panelBg
                        selectionColor: ColorUtils.transparentize(root.panelInk, 0.72)
                    }
                }
            }

            // Inverted minimal unlock button (same style as DesktopMusicWidget play/pause)
            Rectangle {
                id: confirmButton
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                Layout.alignment: Qt.AlignVCenter
                radius: 16
                color: root.panelInk
                scale: confirmArea.pressed ? 0.92 : (confirmArea.containsMouse ? 1.06 : 1.0)
                opacity: !root.context.unlockInProgress ? 1.0 : 0.45

                Behavior on scale {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: [0.08, 0.96, 0.18, 1.0, 1.0, 1.0]
                    }
                }

                MaterialSymbol {
                    anchors.centerIn: parent
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    iconSize: 20
                    text: {
                        if (root.context.targetAction === LockContext.ActionEnum.Unlock) {
                            return root.ctrlHeld ? "coffee" : "arrow_right_alt";
                        } else if (root.context.targetAction === LockContext.ActionEnum.Poweroff) {
                            return "power_settings_new";
                        } else if (root.context.targetAction === LockContext.ActionEnum.Reboot) {
                            return "restart_alt";
                        }
                    }
                    color: root.panelBg
                }

                MouseArea {
                    id: confirmArea
                    anchors.fill: parent
                    enabled: !root.context.unlockInProgress
                    hoverEnabled: true
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: root.context.tryUnlock()
                }
            }
        }
    }

    // Left island: account and keyboard status.
    Item {
        id: leftIsland
        z: 10
        anchors {
            right: mainIsland.left
            top: mainIsland.top
            bottom: mainIsland.bottom
            rightMargin: 8
        }
        implicitWidth: leftIslandRow.implicitWidth + 16
        scale: root.toolbarScale
        opacity: root.toolbarOpacity

        DropShadow {
            anchors.fill: leftIslandBg
            source: leftIslandBg
            horizontalOffset: 0
            verticalOffset: 8
            radius: 20
            samples: 41
            color: Qt.rgba(0, 0, 0, 0.24)
            cached: true
        }

        Rectangle {
            id: leftIslandBg
            anchors.fill: parent
            radius: 24
            color: root.panelBg
            border.width: 1.5
            border.color: root.panelBorder
        }

        Rectangle {
            anchors.fill: leftIslandBg
            radius: leftIslandBg.radius
            color: "transparent"
            gradient: Gradient {
                GradientStop { position: 0.0; color: ColorUtils.transparentize(root.panelInk, 0.91) }
                GradientStop { position: 0.48; color: "transparent" }
                GradientStop { position: 1.0; color: ColorUtils.transparentize(root.panelInk, 0.97) }
            }
            border.width: 0
        }
        Rectangle {
            anchors.top: leftIslandBg.top
            anchors.left: leftIslandBg.left
            anchors.right: leftIslandBg.right
            anchors.topMargin: 1
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            height: 1
            radius: 1
            color: ColorUtils.transparentize(root.panelInk, 0.56)
        }

        RowLayout {
            id: leftIslandRow
            anchors {
                fill: parent
                leftMargin: 6
                rightMargin: 6
            }
            spacing: 4

            // Username
            IconAndTextPair {
                icon: "account_circle"
                text: SystemInfo.username
            }

            // Keyboard layout (Xkb)
            Row {
                Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: 6
                Layout.rightMargin: 4
                spacing: 6

                MaterialSymbol {
                    anchors.verticalCenter: parent.verticalCenter
                    fill: 1
                    text: "keyboard_alt"
                    iconSize: Appearance.font.pixelSize.huge
                    color: root.panelInk
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: HyprlandXkb.currentLayoutCode
                    color: root.panelInk
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    animateChange: true
                }
            }

            // Keyboard layout (Fcitx)
            Bar.SysTray {
                Layout.rightMargin: 4
                Layout.alignment: Qt.AlignVCenter
                showSeparator: false
                showOverflowMenu: false
                pinnedItems: SystemTray.items.values.filter(i => i.id == "Fcitx")
                visible: pinnedItems.length > 0
            }
        }
    }

    // Right island: power and session actions.
    Item {
        id: rightIsland
        z: 10
        anchors {
            left: mainIsland.right
            top: mainIsland.top
            bottom: mainIsland.bottom
            leftMargin: 8
        }
        implicitWidth: rightIslandRow.implicitWidth + 12
        scale: root.toolbarScale
        opacity: root.toolbarOpacity

        DropShadow {
            anchors.fill: rightIslandBg
            source: rightIslandBg
            horizontalOffset: 0
            verticalOffset: 8
            radius: 20
            samples: 41
            color: Qt.rgba(0, 0, 0, 0.24)
            cached: true
        }

        Rectangle {
            id: rightIslandBg
            anchors.fill: parent
            radius: 24
            color: root.panelBg
            border.width: 1.5
            border.color: root.panelBorder
        }

        Rectangle {
            anchors.fill: rightIslandBg
            radius: rightIslandBg.radius
            color: "transparent"
            gradient: Gradient {
                GradientStop { position: 0.0; color: ColorUtils.transparentize(root.panelInk, 0.91) }
                GradientStop { position: 0.48; color: "transparent" }
                GradientStop { position: 1.0; color: ColorUtils.transparentize(root.panelInk, 0.97) }
            }
            border.width: 0
        }
        Rectangle {
            anchors.top: rightIslandBg.top
            anchors.left: rightIslandBg.left
            anchors.right: rightIslandBg.right
            anchors.topMargin: 1
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            height: 1
            radius: 1
            color: ColorUtils.transparentize(root.panelInk, 0.56)
        }

        RowLayout {
            id: rightIslandRow
            anchors {
                fill: parent
                leftMargin: 8
                rightMargin: 8
            }
            spacing: 2

            IconAndTextPair {
                visible: Battery.available
                icon: Battery.isCharging ? "bolt" : "battery_android_full"
                text: Math.round(Battery.percentage * 100)
                color: (Battery.isLow && !Battery.isCharging) ? Appearance.colors.colError : root.panelInk
            }

            Rectangle {
                id: sleepBtn
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                Layout.alignment: Qt.AlignVCenter
                radius: 16
                color: sleepArea.pressed ? root.panelPress : (sleepArea.containsMouse ? root.panelHover : "transparent")
                border.width: 0
                Behavior on color { ColorAnimation { duration: 110 } }
                MaterialSymbol { anchors.centerIn: parent; text: "dark_mode"; iconSize: 18; color: root.panelInk }
                MouseArea { id: sleepArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Session.suspend() }
            }

            Rectangle {
                id: powerBtn
                readonly property bool isToggled: root.context.targetAction === LockContext.ActionEnum.Poweroff
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                radius: 18
                color: isToggled ? root.panelInk : (powerArea.pressed ? root.panelPress : (powerArea.containsMouse ? root.panelHover : "transparent"))
                border.width: 0
                Behavior on color { ColorAnimation { duration: 110 } }
                MaterialSymbol { anchors.centerIn: parent; text: "power_settings_new"; iconSize: 20; color: powerBtn.isToggled ? root.panelBg : root.panelInk }
                MouseArea {
                    id: powerArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (!root.requirePasswordToPower) { root.context.unlocked(LockContext.ActionEnum.Poweroff); return; }
                        if (powerBtn.isToggled) root.context.resetTargetAction();
                        else { root.context.targetAction = LockContext.ActionEnum.Poweroff; root.context.shouldReFocus(); }
                    }
                }
            }

            Rectangle {
                id: rebootBtn
                readonly property bool isToggled: root.context.targetAction === LockContext.ActionEnum.Reboot
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                radius: 18
                color: isToggled ? root.panelInk : (rebootArea.pressed ? root.panelPress : (rebootArea.containsMouse ? root.panelHover : "transparent"))
                border.width: 0
                Behavior on color { ColorAnimation { duration: 110 } }
                MaterialSymbol { anchors.centerIn: parent; text: "restart_alt"; iconSize: 20; color: rebootBtn.isToggled ? root.panelBg : root.panelInk }
                MouseArea {
                    id: rebootArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (!root.requirePasswordToPower) { root.context.unlocked(LockContext.ActionEnum.Reboot); return; }
                        if (rebootBtn.isToggled) root.context.resetTargetAction();
                        else { root.context.targetAction = LockContext.ActionEnum.Reboot; root.context.shouldReFocus(); }
                    }
                }
            }
        }
    }

    component IconAndTextPair: Row {
        id: pair
        required property string icon
        required property string text
        property color color: root.panelInk

        spacing: 5
        Layout.alignment: Qt.AlignVCenter
        Layout.leftMargin: 6
        Layout.rightMargin: 6

        MaterialSymbol {
            anchors.verticalCenter: parent.verticalCenter
            fill: 1
            text: pair.icon
            iconSize: Appearance.font.pixelSize.huge
            animateChange: true
            color: pair.color
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: pair.text
            color: pair.color
            font.pixelSize: 16
            font.weight: Font.Medium
        }
    }
}
