pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Shapes
import Vicinae

LauncherWindowBase {
    id: root

    readonly property bool isRootScreen: Launcher.atRoot
    readonly property bool isClipboardScreen: Launcher.commandViewHost instanceof ClipboardHistoryViewHost
    readonly property bool isInstallScreen: (Launcher.commandViewHost as ExtensionViewHost)?.pondInstall ?? false
    readonly property bool usesRootLayout: isRootScreen || isInstallScreen
    readonly property bool hasCompactChrome: usesRootLayout || isClipboardScreen
    readonly property bool panelAlert: isInstallScreen && Launcher.alertModel.visible
    readonly property bool queryEmpty: (searchBar.item as SearchBar)?.queryEmpty ?? true
    readonly property int panelTop: Math.round(Screen.height * 290 / 1117)
    readonly property real resultHeight: commandView?.implicitHeight ?? 170
    appearance.contentInset: usesRootLayout ? 24 : (isClipboardScreen ? 0 : Config.borderWidth)
    appearance.searchBarHeight: isRootScreen && cardGradient ? 70 : hasCompactChrome ? 64 : 60
    appearance.searchDividerVisible: !hasCompactChrome

    property int cornerRadius: Config.borderRounding
    property bool blurEnabled: Config.blurEnabled
    property bool shadowEnabled: shadowPadding > 0
    property bool nativeChrome: false
    property bool autoPlaceOnShow: true
    property int panelX: shadowPadding
    property int panelY: shadowPadding
    property Component contentEffect: null
    property Component searchBarComponent: SearchBar {
        commandView: root.commandView
    }
    property Component statusBarComponent: LauncherStatusBar {}
    readonly property Item commandView: (commandStack.currentItem as LauncherPage)?.view ?? null
    statusBarOverlap: floatingStatusBar.visible && root.appearance.floatingStatusBar ? floatingStatusBar.height - root.appearance.contentInset : 0
    statusBarTop: panelY + floatingStatusBar.y
    popupBackdrop: contentArea
    signal aboutToShow
    signal shown

    readonly property int _w: panelAlert ? panelAlertDialog.implicitWidth : (Launcher.overrideWidth || Config.windowWidth)
    readonly property int _h: panelAlert ? panelAlertDialog.implicitHeight : isInstallScreen ? (resultHeight > 16 ? appearance.searchBarHeight + 12 + Math.min(resultHeight, 16 + 5 * 48) : 258) : isRootScreen ? Math.min(queryEmpty ? 254 : Math.max(258, appearance.searchBarHeight + 12 + resultHeight), Config.windowHeight, Screen.height - panelTop - 24) : (Launcher.overrideHeight || (isClipboardScreen ? Math.min(464, Config.windowHeight) : Config.windowHeight))
    // A theme file holds one colour per key, so the Pond card gradients live here. Their stops carry the design's own alpha.
    readonly property Gradient cardGradient: ({
            "pond-hazel": hazelCard,
            "pond-wisteria": wisteriaCard,
            "pond-north": northCard
        })[Theme.id] ?? null
    readonly property int _contentH: Launcher.compacted ? root.appearance.searchBarHeight + 2 * root.appearance.contentInset : root._h
    readonly property int expandedHeight: root._h + 2 * shadowPadding

    width: root._w + 2 * shadowPadding
    height: expandedHeight
    minimumWidth: width
    maximumWidth: width
    minimumHeight: height
    maximumHeight: height
    title: qsTr("Vicinae Launcher")
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    color: "transparent"
    visible: false

    WindowMaterial.enabled: root.blurEnabled && !root.nativeChrome
    WindowMaterial.radius: root.cornerRadius
    WindowMaterial.region: Qt.rect(panelX, panelY, root._w, root._contentH)

    Item {
        id: shadowMask
        width: root._w + 2 * root.shadowPadding
        height: root.expandedHeight
        visible: false
        layer.enabled: true

        Rectangle {
            x: root.shadowPadding
            y: root.shadowPadding
            width: root._w
            height: root._contentH
            // With no border over it, the wallpaper shows in a seam around the corners unless the cut-out curves inside the card.
            radius: Config.borderRounding + (root.usesRootLayout && root.cardGradient ? 2 : 0)
            color: "white"
        }
    }

    Gradient {
        id: hazelCard
        GradientStop {
            position: 0
            color: Qt.alpha("#121108", 0.9)
        }
        GradientStop {
            position: 0.75
            color: Qt.alpha("#383325", 0.9)
        }
        GradientStop {
            position: 1
            color: Qt.alpha("#544833", 0.9)
        }
    }

    Gradient {
        id: wisteriaCard
        GradientStop {
            position: 0
            color: Qt.alpha("#1B1B33", 0.9)
        }
        GradientStop {
            position: 0.77459
            color: Qt.alpha("#5B5382", 0.9)
        }
        GradientStop {
            position: 0.92522
            color: Qt.alpha("#846D95", 0.9)
        }
        GradientStop {
            position: 0.97164
            color: Qt.alpha("#987A9F", 0.9)
        }
        GradientStop {
            position: 1
            color: Qt.alpha("#AD87A8", 0.9)
        }
    }

    Gradient {
        id: northCard
        GradientStop {
            position: 0
            color: Qt.alpha("#102025", 0.8)
        }
        GradientStop {
            position: 1
            color: Qt.alpha("#081015", 0.8)
        }
    }

    Item {
        id: shadowCaster
        x: root.panelX - root.shadowPadding
        y: root.panelY - root.shadowPadding
        width: shadowMask.width
        height: shadowMask.height
        visible: root.shadowEnabled && !root.nativeChrome

        RectangularShadow {
            x: root.shadowPadding
            y: root.shadowPadding + (root.hasCompactChrome ? 16 : 0)
            width: root._w
            height: root._contentH
            radius: root.cornerRadius
            blur: root.hasCompactChrome ? 48 : root.shadowPadding
            color: Qt.rgba(0, 0, 0, root.hasCompactChrome ? 0.46 : 0.3)
        }

        RectangularShadow {
            visible: root.hasCompactChrome
            x: root.shadowPadding
            y: root.shadowPadding + 5
            width: root._w
            height: root._contentH
            radius: root.cornerRadius
            blur: 14.4
            color: Qt.rgba(0, 0, 0, 0.5)
        }

        layer.enabled: root.shadowEnabled && !root.nativeChrome
        layer.effect: MultiEffect {
            maskEnabled: true
            maskInverted: true
            maskSource: shadowMask
        }
    }

    Item {
        id: content
        x: root.panelX
        y: root.panelY
        width: root._w
        height: root._h

        Rectangle {
            visible: Launcher.compacted
            width: root._w
            height: root.appearance.searchBarHeight + 2 * root.appearance.contentInset
            radius: root.cornerRadius
            color: root.appearance.windowBackground
        }

        SourceBlendRect {
            visible: Launcher.compacted && !root.nativeChrome
            width: root._w
            height: root.appearance.searchBarHeight + 2 * root.appearance.contentInset
            radius: root.cornerRadius
            overlay: true
            borderColor: Config.withAlpha(Theme.mainWindowBorder, Config.windowOpacity)
            borderWidth: Config.borderWidth
        }

        Rectangle {
            visible: !Launcher.compacted
            width: root._w
            height: root._h
            radius: root.cornerRadius
            color: root.appearance.windowBackground
            gradient: root.usesRootLayout ? root.cardGradient : null
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.appearance.contentInset
            anchors.topMargin: root.usesRootLayout ? 0 : root.appearance.contentInset
            anchors.bottomMargin: root.isInstallScreen || (root.isRootScreen && !root.queryEmpty) ? 12 : root.appearance.contentInset
            spacing: 0
            visible: !Launcher.hasOverlay && !root.panelAlert

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: root.searchBarOverlap > 0 ? 0 : root.appearance.searchBarHeight
                visible: Launcher.searchVisible
            }

            HorizontalLoadingBar {
                Layout.fillWidth: true
                implicitHeight: Launcher.searchVisible ? 1 : 0
                visible: Launcher.searchVisible && !Launcher.compacted && !root.hasCompactChrome
                loading: Launcher.isLoading
                dividerVisible: root.appearance.searchDividerVisible
            }

            Item {
                id: contentViewport
                Layout.leftMargin: root.usesRootLayout ? -12 : 0
                Layout.rightMargin: root.usesRootLayout ? -12 : 0
                Layout.fillWidth: true
                Layout.fillHeight: true

                Item {
                    anchors.fill: parent
                    anchors.bottomMargin: !root.appearance.floatingStatusBar && floatingStatusBar.visible ? floatingStatusBar.height - root.appearance.contentInset : 0
                    clip: true

                    Item {
                        id: contentArea
                        objectName: "contentArea"
                        width: contentViewport.width
                        height: root.appearance.floatingStatusBar ? contentViewport.height : parent.height
                        layer.enabled: root.contentEffect !== null
                        layer.effect: root.contentEffect

                        StackView {
                            id: commandStack
                            anchors.fill: parent
                            visible: !Launcher.compacted
                        }
                    }
                }
            }
        }

        Loader {
            id: searchBar
            x: root.isClipboardScreen ? 24 : root.appearance.contentInset
            y: root.usesRootLayout ? 0 : root.appearance.contentInset
            width: parent.width - 2 * x
            height: root.appearance.searchBarHeight
            visible: Launcher.searchVisible && !Launcher.hasOverlay && !root.panelAlert
            enabled: !Launcher.alertModel.visible
            sourceComponent: root.searchBarComponent

            function focusInput() {
                (item as SearchBar)?.focusInput();
            }
        }

        Loader {
            id: floatingStatusBar
            visible: !root.usesRootLayout && !Launcher.compacted && !Launcher.hasOverlay && Launcher.statusBarVisible
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: (item as Item)?.implicitHeight ?? 0
            sourceComponent: root.statusBarComponent
        }

        SourceBlendRect {
            visible: !Launcher.compacted && !root.nativeChrome
            anchors.fill: parent
            radius: root.cornerRadius
            overlay: true
            borderColor: root.usesRootLayout ? Qt.rgba(242 / 255, 242 / 255, 242 / 255, 0.1) : Config.withAlpha(Theme.mainWindowBorder, Config.windowOpacity)
            borderWidth: root.usesRootLayout ? (root.cardGradient ? 0 : 1) : Config.borderWidth
        }

        Loader {
            id: overlayLoader
            anchors.fill: parent
            anchors.margins: root.appearance.contentInset
            visible: Launcher.hasOverlay

            onLoaded: (item as Item)?.forceActiveFocus()
        }

        ActionPanelPopover {
            id: actionPanelPopover
            parent: root.usesRootLayout ? content : ((floatingStatusBar.item as LauncherStatusBar)?.popupAnchor ?? floatingStatusBar)
            y: root.usesRootLayout ? content.height - height - 6 : -height - 6
            controller: Launcher.actionPanel
            maxHeight: Math.round(root.expandedHeight * 0.55)
        }

        ActionPanelPopover {
            id: footerMenuPopover
            parent: root.usesRootLayout ? content : ((floatingStatusBar.item as LauncherStatusBar)?.popupAnchor ?? floatingStatusBar)
            y: root.usesRootLayout ? content.height - height - 6 : -height - 6
            controller: Launcher.footerPanel
            alignLeft: true
            maxHeight: Math.round(root.expandedHeight * 0.55)
        }

        MouseArea {
            id: modalScrim
            anchors.fill: parent
            z: 200
            enabled: Launcher.alertModel.visible && !root.panelAlert
            visible: dim.opacity > 0
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
            onClicked: alertDialog.close()
            onWheel: function (wheel) {
                wheel.accepted = true;
            }

            Rectangle {
                id: dim
                anchors.fill: parent
                radius: Config.borderRounding
                color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.5)
                opacity: modalScrim.enabled ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 150
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        AlertDialog {
            id: alertDialog
        }

        PanelAlertDialog {
            id: panelAlertDialog
            visible: root.panelAlert
        }

        MouseArea {
            anchors.fill: parent
            z: 300
            visible: Launcher.canPositionWindow
            acceptedButtons: Qt.LeftButton
            readonly property int topGrabHeight: 12
            onPressed: mouse => {
                if ((mouse.modifiers & Qt.ControlModifier) || mouse.y < topGrabHeight) {
                    Launcher.beginWindowDrag();
                } else {
                    mouse.accepted = false;
                }
            }
            onPositionChanged: Launcher.updateWindowDrag()
            onReleased: Launcher.endWindowDrag()
            onCanceled: Launcher.endWindowDrag()
        }
    }

    Window {
        id: anchorOverlay
        visible: Launcher.dragOverlayVisible
        x: Launcher.dragOverlayGeometry.x
        y: Launcher.dragOverlayGeometry.y
        width: Launcher.dragOverlayGeometry.width
        height: Launcher.dragOverlayGeometry.height
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus
        color: "transparent"

        Component.onCompleted: Launcher.registerDragOverlay(anchorOverlay)

        readonly property var activeAnchor: Launcher.dragActiveAnchor >= 0 ? Launcher.dragAnchors[Launcher.dragActiveAnchor] : null

        Repeater {
            model: Launcher.dragGuideXs

            GuideLine {
                required property var modelData
                x: modelData
                vertical: true
                active: anchorOverlay.activeAnchor !== null && anchorOverlay.activeAnchor.x === modelData
            }
        }

        Repeater {
            model: Launcher.dragGuideYs

            GuideLine {
                required property var modelData
                y: modelData
                active: anchorOverlay.activeAnchor !== null && anchorOverlay.activeAnchor.y === modelData
            }
        }
    }

    component GuideLine: Shape {
        id: guide
        property bool active: false
        property bool vertical: false

        ShapePath {
            strokeStyle: ShapePath.DashLine
            dashPattern: [3, 3]
            strokeWidth: 2
            strokeColor: guide.active ? Theme.accent : Config.withAlpha(Theme.foreground, 0.45)
            fillColor: "transparent"
            startX: 0
            startY: 0

            PathLine {
                x: guide.vertical ? 0 : anchorOverlay.width
                y: guide.vertical ? anchorOverlay.height : 0
            }
        }
    }

    Connections {
        target: Launcher.alertModel
        function onVisibleChanged() {
            if (Launcher.alertModel.visible) {
                if (root.isInstallScreen)
                    panelAlertDialog.forceActiveFocus();
                else
                    alertDialog.open();
            } else {
                if (alertDialog.visible)
                    alertDialog.close();
                searchBar.focusInput();
            }
        }
    }

    Component {
        id: pageComponent
        LauncherPage {
            headerInset: root.searchBarOverlap
        }
    }

    Connections {
        target: Launcher
        function onCommandViewPushed(componentUrl, properties) {
            commandStack.push(pageComponent, {
                viewUrl: componentUrl,
                viewProperties: properties
            }, StackView.Immediate);
        }
        function onCommandViewReplaced(componentUrl, properties) {
            commandStack.replace(commandStack.currentItem, pageComponent, {
                viewUrl: componentUrl,
                viewProperties: properties
            }, StackView.Immediate);
        }
        function onCommandViewPopped() {
            if (commandStack.depth > 1)
                commandStack.pop(StackView.Immediate);
        }
        function onOverlayChanged() {
            if (Launcher.hasOverlay) {
                overlayLoader.setSource(Launcher.overlayUrl, {
                    host: Launcher.overlayHost
                });
            } else {
                overlayLoader.source = "";
                searchBar.focusInput();
            }
        }
    }

    Connections {
        target: Launcher.nav
        function onWindowVisiblityChanged(visible) {
            if (visible) {
                root.aboutToShow();
                if (root.autoPlaceOnShow && !Launcher.restoreWindowPosition())
                    Launcher.positionOnCursorScreen();
                root.visible = true;
                root.raise();
                root.requestActivate();
                searchBar.focusInput();
                root.shown();
            } else {
                root.visible = false;
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: !Launcher.alertModel.visible && !Launcher.actionPanel.open && !Launcher.footerPanel.open && !Launcher.hasOverlay
        onActivated: Launcher.handleEscape()
    }

    Shortcut {
        sequence: "Shift+Escape"
        enabled: !Launcher.alertModel.visible
        onActivated: Launcher.popToRoot()
    }

    Shortcut {
        sequence: Keybinds.toggleActionPanelSequence
        enabled: !Launcher.alertModel.visible
        onActivated: {
            if (Launcher.compacted)
                Launcher.expand();
            Launcher.actionPanel.toggle();
        }
    }

    onWidthChanged: {
        if (Launcher.canPositionWindow && root.autoPlaceOnShow)
            root.x = Screen.virtualX + (Screen.width - root.width) / 2;
    }
    // platforms that shrink the window when compacted must keep the search bar in place
    onExpandedHeightChanged: {
        if (Launcher.canPositionWindow && root.autoPlaceOnShow)
            root.y = Screen.virtualY + (Screen.height - root.expandedHeight) / 3;
    }

    Component.onCompleted: {
        if (Launcher.canPositionWindow && root.autoPlaceOnShow) {
            root.x = Screen.virtualX + (Screen.width - root.width) / 2;
            root.y = Screen.virtualY + (Screen.height - root.expandedHeight) / 3;
            Launcher.positionOnCursorScreen();
        }
    }
}
