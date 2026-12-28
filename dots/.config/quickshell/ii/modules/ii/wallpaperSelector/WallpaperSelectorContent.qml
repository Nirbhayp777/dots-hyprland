import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io

MouseArea {
    id: root
    property int columns: 4
    property real previewCellAspectRatio: 4 / 3
    readonly property bool useDarkMode: Appearance.m3colors.darkmode

    function updateThumbnails() {
        const totalImageMargin = (Appearance.sizes.wallpaperSelectorItemMargins + Appearance.sizes.wallpaperSelectorItemPadding) * 2;
        const thumbnailSizeName = Images.thumbnailSizeNameForDimensions(grid.cellWidth - totalImageMargin, grid.cellHeight - totalImageMargin);
        Wallpapers.generateThumbnail(thumbnailSizeName);
    }

    Connections {
        target: Wallpapers
        function onDirectoryChanged() {
            root.updateThumbnails();
        }
        function onDynamicModeChanged() {
            root.updateThumbnails();
        }
    }

    function handleFilePasting(event) {
        const currentClipboardEntry = Cliphist.entries[0];
        if (/^\d+\tfile:\/\/\S+/.test(currentClipboardEntry)) {
            const url = StringUtils.cleanCliphistEntry(currentClipboardEntry);
            Wallpapers.setDirectory(FileUtils.trimFileProtocol(decodeURIComponent(url)));
            event.accepted = true;
        } else {
            event.accepted = false; // No image, let text pasting proceed
        }
    }

    function selectWallpaperPath(filePath) {
        if (filePath && filePath.length > 0) {
            Wallpapers.select(filePath, root.useDarkMode);
            filterField.text = "";
        }
    }

    acceptedButtons: Qt.BackButton | Qt.ForwardButton
    onPressed: event => {
        if (event.button === Qt.BackButton) {
            Wallpapers.navigateBack();
        } else if (event.button === Qt.ForwardButton) {
            Wallpapers.navigateForward();
        }
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            GlobalStates.wallpaperSelectorOpen = false;
            event.accepted = true;
        } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_V) { // Intercept Ctrl+V to handle "paste to go to" in pickers
            root.handleFilePasting(event);
        } else if (event.modifiers & Qt.AltModifier && event.key === Qt.Key_Up) {
            Wallpapers.navigateUp();
            event.accepted = true;
        } else if (event.modifiers & Qt.AltModifier && event.key === Qt.Key_Left) {
            Wallpapers.navigateBack();
            event.accepted = true;
        } else if (event.modifiers & Qt.AltModifier && event.key === Qt.Key_Right) {
            Wallpapers.navigateForward();
            event.accepted = true;
        } else if (event.key === Qt.Key_Left) {
            grid.moveSelection(-1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Right) {
            grid.moveSelection(1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Up) {
            grid.moveSelection(-grid.columns);
            event.accepted = true;
        } else if (event.key === Qt.Key_Down) {
            grid.moveSelection(grid.columns);
            event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            grid.activateCurrent();
            event.accepted = true;
        } else if (event.key === Qt.Key_Backspace) {
            if (filterField.text.length > 0) {
                filterField.text = filterField.text.substring(0, filterField.text.length - 1);
            }
            filterField.forceActiveFocus();
            event.accepted = true;
        } else if (event.modifiers & Qt.ControlModifier && event.key === Qt.Key_L) {
            addressBar.focusBreadcrumb();
            event.accepted = true;
        } else if (event.key === Qt.Key_Slash) {
            filterField.forceActiveFocus();
            event.accepted = true;
        } else {
            if (event.text.length > 0) {
                filterField.text += event.text;
                filterField.cursorPosition = filterField.text.length;
                filterField.forceActiveFocus();
            }
            event.accepted = true;
        }
    }

    implicitHeight: mainLayout.implicitHeight
    implicitWidth: mainLayout.implicitWidth

    DropShadow {
        anchors.fill: wallpaperGridBackground
        source: wallpaperGridBackground
        horizontalOffset: 0
        verticalOffset: 8
        radius: 20
        samples: 41
        color: Appearance.colors.colBarShadow
        cached: true
    }
    Rectangle {
        id: wallpaperGridBackground
        anchors {
            fill: parent
            margins: Appearance.sizes.elevationMargin
        }
        focus: true
        border.width: 2
        border.color: Appearance.colors.colBarBorder
        color: Appearance.colors.colBarSurface
        radius: 20

        property int calculatedRows: Math.ceil(grid.count / grid.columns)

        implicitWidth: gridColumnLayout.implicitWidth
        implicitHeight: gridColumnLayout.implicitHeight

        RowLayout {
            id: mainLayout
            anchors.fill: parent
            spacing: -4

            Rectangle {
                Layout.fillHeight: true
                Layout.margins: 4
                implicitWidth: quickDirColumnLayout.implicitWidth
                implicitHeight: quickDirColumnLayout.implicitHeight
                color: "transparent"
                border.width: 0
                radius: wallpaperGridBackground.radius - Layout.margins

                ColumnLayout {
                    id: quickDirColumnLayout
                    anchors.fill: parent
                    spacing: 0

                    StyledText {
                        Layout.margins: 12
                        font {
                            pixelSize: Appearance.font.pixelSize.normal
                            weight: Font.DemiBold
                        }
                        color: Appearance.colors.colBarInk
                        text: Translation.tr("Pick a wallpaper")
                    }
                    ListView {
                        // Quick dirs
                        Layout.fillHeight: true
                        Layout.margins: 4
                        implicitWidth: 140
                        clip: true
                        model: [
                            {
                                icon: "home",
                                name: "Home",
                                path: Directories.home
                            },
                            {
                                icon: "docs",
                                name: "Documents",
                                path: Directories.documents
                            },
                            {
                                icon: "download",
                                name: "Downloads",
                                path: Directories.downloads
                            },
                            {
                                icon: "image",
                                name: "Pictures",
                                path: Directories.pictures
                            },
                            {
                                icon: "movie",
                                name: "Videos",
                                path: Directories.videos
                            },
                            {
                                icon: "",
                                name: "---",
                                path: "INTENTIONALLY_INVALID_DIR"
                            },
                            {
                                icon: "wallpaper",
                                name: "Wallpapers",
                                path: `${Directories.pictures}/Wallpapers`
                            },
                            ...(Config.options.policies.weeb === 1 ? [
                                    {
                                        icon: "favorite",
                                        name: "Homework",
                                        path: `${Directories.pictures}/homework`
                                    }
                                ] : []),]
                        delegate: RippleButton {
                            id: quickDirButton
                            required property var modelData
                            anchors {
                                left: parent.left
                                right: parent.right
                            }
                            onClicked: Wallpapers.setDirectory(quickDirButton.modelData.path)
                            enabled: modelData.icon.length > 0
                            toggled: Wallpapers.directory === Qt.resolvedUrl(modelData.path)
                            colBackground: "transparent"
                            colBackgroundHover: Appearance.colors.colBarHover
                            colRipple: Appearance.colors.colBarPress
                            colBackgroundToggled: Appearance.colors.colBarInk
                            colBackgroundToggledHover: Appearance.colors.colBarInk
                            colRippleToggled: Appearance.colors.colBarPress
                            buttonRadius: height / 2
                            implicitHeight: 38

                            contentItem: RowLayout {
                                MaterialSymbol {
                                    color: quickDirButton.toggled ? Appearance.colors.colBarSurface : Appearance.colors.colBarInkMuted
                                    iconSize: Appearance.font.pixelSize.larger
                                    text: quickDirButton.modelData.icon
                                    fill: quickDirButton.toggled ? 1 : 0
                                }
                                StyledText {
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignLeft
                                    color: quickDirButton.toggled ? Appearance.colors.colBarSurface : Appearance.colors.colBarInkMuted
                                    text: quickDirButton.modelData.name
                                }
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                id: gridColumnLayout
                Layout.fillWidth: true
                Layout.fillHeight: true

                AddressBar {
                    id: addressBar
                    Layout.margins: 4
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    directory: Wallpapers.effectiveDirectory
                    onNavigateToDirectory: path => {
                        Wallpapers.setDirectory(path.length == 0 ? "/" : path);
                    }
                    radius: wallpaperGridBackground.radius - Layout.margins
                }

                Item {
                    id: gridDisplayRegion
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    StyledIndeterminateProgressBar {
                        id: indeterminateProgressBar
                        visible: Wallpapers.thumbnailGenerationRunning && value == 0
                        anchors {
                            bottom: parent.top
                            left: parent.left
                            right: parent.right
                            leftMargin: 4
                            rightMargin: 4
                        }
                    }

                    StyledProgressBar {
                        visible: Wallpapers.thumbnailGenerationRunning && value > 0
                        value: Wallpapers.thumbnailGenerationProgress
                        highlightColor: Appearance.colors.colBarInk
                        trackColor: Appearance.colors.colBarTrack
                        anchors.fill: indeterminateProgressBar
                    }

                    GridView {
                        id: grid
                        visible: Wallpapers.folderModel.count > 0

                        readonly property int columns: root.columns
                        readonly property int rows: Math.max(1, Math.ceil(count / columns))
                        property int currentIndex: 0

                        anchors.fill: parent
                        cellWidth: width / root.columns
                        cellHeight: cellWidth / root.previewCellAspectRatio
                        interactive: true
                        clip: true
                        keyNavigationWraps: true
                        boundsBehavior: Flickable.StopAtBounds
                        bottomMargin: extraOptions.implicitHeight
                        ScrollBar.vertical: StyledScrollBar {
                            id: gridScrollBar
                            contentItem: Rectangle {
                                implicitWidth: 4
                                implicitHeight: gridScrollBar.visualSize
                                radius: width / 2
                                color: Appearance.colors.colBarInk
                                opacity: gridScrollBar.policy === ScrollBar.AlwaysOn || (gridScrollBar.active && gridScrollBar.size < 1.0) ? 0.55 : 0
                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 350
                                        easing.type: Appearance.animation.elementMoveFast.type
                                        easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve
                                    }
                                }
                            }
                        }

                        Component.onCompleted: {
                            root.updateThumbnails();
                        }

                        function moveSelection(delta) {
                            currentIndex = Math.max(0, Math.min(grid.model.count - 1, currentIndex + delta));
                            positionViewAtIndex(currentIndex, GridView.Contain);
                        }

                        function activateCurrent() {
                            const filePath = grid.model.get(currentIndex, "filePath");
                            root.selectWallpaperPath(filePath);
                        }

                        model: Wallpapers.folderModel
                        onModelChanged: currentIndex = 0
                        delegate: WallpaperDirectoryItem {
                            required property var modelData
                            required property int index
                            readonly property bool isCurrentItem: index === grid?.currentIndex || containsMouse
                            readonly property bool isActiveWallpaper: fileModelData.filePath === Wallpapers.activeWallpaperPath
                            fileModelData: modelData
                            width: grid.cellWidth
                            height: grid.cellHeight
                            colBackground: isCurrentItem ? Appearance.colors.colBarInk : (isActiveWallpaper ? Appearance.colors.colBarSubtleFill : "transparent")
                            colText: isCurrentItem ? Appearance.colors.colBarSurface : (isActiveWallpaper ? Appearance.colors.colBarInk : Appearance.colors.colBarInkMuted)
                            border.width: (!isCurrentItem && isActiveWallpaper) ? 1 : 0
                            border.color: Appearance.colors.colBarBorder

                            onEntered: {
                                grid.currentIndex = index;
                            }

                            onActivated: {
                                root.selectWallpaperPath(fileModelData.filePath);
                            }
                        }

                        layer.enabled: true
                        layer.effect: OpacityMask {
                            maskSource: Rectangle {
                                width: gridDisplayRegion.width
                                height: gridDisplayRegion.height
                                radius: wallpaperGridBackground.radius
                            }
                        }
                    }
                }
            }
        }

        Row {
            id: extraOptions
            anchors {
                bottom: parent.bottom
                horizontalCenter: parent.horizontalCenter
                bottomMargin: 8
            }
            spacing: 6
            Toolbar {
                enableShadow: false
                colBackground: Appearance.colors.colBarSurface
                border.width: 0

                IconToolbarButton {
                    implicitWidth: height
                    colBackground: "transparent"
                    colBackgroundHover: Appearance.colors.colBarHover
                    colRipple: Appearance.colors.colBarPress
                    colBackgroundToggled: Appearance.colors.colBarInk
                    colBackgroundToggledHover: Appearance.colors.colBarInk
                    colRippleToggled: Appearance.colors.colBarPress
                    colText: toggled ? Appearance.colors.colBarSurface : Appearance.colors.colBarInkMuted
                    onClicked: {
                        Wallpapers.openFallbackPicker(root.useDarkMode);
                        GlobalStates.wallpaperSelectorOpen = false;
                    }
                    altAction: () => {
                        Wallpapers.openFallbackPicker(root.useDarkMode);
                        GlobalStates.wallpaperSelectorOpen = false;
                        Config.options.wallpaperSelector.useSystemFileDialog = true;
                    }
                    text: "open_in_new"
                    StyledToolTip {
                        text: Translation.tr("Use the system file picker instead\nRight-click to make this the default behavior")
                    }
                }

                IconToolbarButton {
                    implicitWidth: height
                    colBackground: "transparent"
                    colBackgroundHover: Appearance.colors.colBarHover
                    colRipple: Appearance.colors.colBarPress
                    colBackgroundToggled: Appearance.colors.colBarInk
                    colBackgroundToggledHover: Appearance.colors.colBarInk
                    colRippleToggled: Appearance.colors.colBarPress
                    colText: toggled ? Appearance.colors.colBarSurface : Appearance.colors.colBarInkMuted
                    onClicked: {
                        Wallpapers.randomFromCurrentFolder();
                    }
                    text: "ifl"
                    StyledToolTip {
                        text: Translation.tr("Pick random from this folder")
                    }
                }

                IconToolbarButton {
                    implicitWidth: height
                    toggled: Wallpapers.dynamicMode
                    colBackground: "transparent"
                    colBackgroundHover: Appearance.colors.colBarHover
                    colRipple: Appearance.colors.colBarPress
                    colBackgroundToggled: Appearance.colors.colBarInk
                    colBackgroundToggledHover: Appearance.colors.colBarInk
                    colRippleToggled: Appearance.colors.colBarPress
                    colText: toggled ? Appearance.colors.colBarSurface : Appearance.colors.colBarInkMuted
                    onClicked: Wallpapers.toggleDynamicMode(root.useDarkMode)
                    text: Wallpapers.dynamicMode ? "movie" : "image"
                    StyledToolTip {
                        text: Wallpapers.dynamicMode
                            ? Translation.tr("Dynamic mode (video wallpapers)\nClick to switch to static images")
                            : Translation.tr("Static mode (image wallpapers)\nClick to switch to dynamic videos")
                    }
                }

                ToolbarTextField {
                    id: filterField
                    placeholderText: focus ? Translation.tr("Search wallpapers") : Translation.tr("Hit \"/\" to search")

                    // Style
                    clip: true
                    colBackground: Appearance.colors.colBarSubtleFill
                    color: Appearance.colors.colBarInk
                    placeholderTextColor: Appearance.colors.colBarInkMuted
                    selectionColor: Appearance.colors.colBarInk
                    selectedTextColor: Appearance.colors.colBarSurface
                    font.pixelSize: Appearance.font.pixelSize.small

                    // Search
                    onTextChanged: {
                        Wallpapers.searchQuery = text;
                    }

                    Keys.onPressed: event => {
                        if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_V) { // Intercept Ctrl+V to handle "paste to go to" in pickers
                            root.handleFilePasting(event);
                            return;
                        } else if (text.length !== 0) {
                            // No filtering, just navigate grid
                            if (event.key === Qt.Key_Down) {
                                grid.moveSelection(grid.columns);
                                event.accepted = true;
                                return;
                            }
                            if (event.key === Qt.Key_Up) {
                                grid.moveSelection(-grid.columns);
                                event.accepted = true;
                                return;
                            }
                        }
                        event.accepted = false;
                    }
                }
            }

            ToolbarPairedFab {
                iconText: "close"
                enableShadow: false
                colBackground: Appearance.colors.colBarSubtleFill
                colBackgroundHover: Appearance.colors.colBarHover
                colRipple: Appearance.colors.colBarPress
                colOnBackground: Appearance.colors.colBarInkMuted
                onClicked: GlobalStates.wallpaperSelectorOpen = false;
                StyledToolTip {
                    text: Translation.tr("Cancel wallpaper selection")
                }
            }
        }
    }

    Connections {
        target: GlobalStates
        function onWallpaperSelectorOpenChanged() {
            if (GlobalStates.wallpaperSelectorOpen && monitorIsFocused) {
                filterField.forceActiveFocus();
            }
        }
    }

    Connections {
        target: Wallpapers
        function onChanged() {
            GlobalStates.wallpaperSelectorOpen = false;
        }
    }
}
