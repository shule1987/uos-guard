import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import QtQuick.Window
import org.deepin.dtk 1.0 as D
import org.deepin.dtk.style 1.0 as DS
import "."
import "components"
import "dialogs"
import "pages"

D.ApplicationWindow {
    id: window

    readonly property int chromeHeight: 50
    readonly property int chromeLeftInset: Theme.spacingM
    readonly property int logoSlotWidth: 108
    readonly property var currentItem: AppStore.navigationItems[Math.max(0, AppStore.navigationIndexFor(AppStore.currentPage))]
    readonly property string dialogIconSource: "qrc:/qml/assets/icons/shield-check.svg"
    visible: true
    width: 1200
    height: 800
    minimumWidth: 980
    minimumHeight: 680
    title: ""
    color: "transparent"
    palette: window.active ? D.DTK.palette : D.DTK.inactivePalette
    flags: Qt.Window | Qt.WindowTitleHint | Qt.WindowMinimizeButtonHint | Qt.WindowMaximizeButtonHint | Qt.WindowCloseButtonHint
    D.DWindow.enabled: true

    Component {
        id: aboutDialogComponent

        D.AboutDialog {
            productIcon: "computer"
            productName: "电脑管家"
            version: SystemBackend.appVersion
            websiteName: "Deepin"
            websiteLink: "https://www.deepin.org"
            description: "专为 Deepin V25 与 UOS 桌面环境打造的系统优化工具。"
            modality: Qt.WindowModal
        }
    }

    property var aboutDialogInstance: null

    function openAboutDialog() {
        if (!aboutDialogInstance)
            aboutDialogInstance = aboutDialogComponent.createObject(window)
        if (aboutDialogInstance)
            aboutDialogInstance.show()
    }

    function setThemeMode(mode) {
        SystemBackend.themeMode = mode
    }

    Item {
        id: splitShell
        anchors.fill: parent

        Item {
            id: sidebarPanel
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            x: AppStore.sidebarHidden ? -width : 0
            width: AppStore.sidebarWidth
            clip: true

            Behavior on x {
                NumberAnimation {
                    duration: Theme.animNormal
                    easing.type: Easing.OutCubic
                }
            }

            AppSidebar {
                anchors.fill: parent
                currentPage: AppStore.currentPage
                windowControl: window
                headerHeight: window.chromeHeight
                onPageSelected: AppStore.navigate(key)
                onCollapseRequested: AppStore.toggleSidebar()
            }
        }

        Item {
            id: sidebarResizeHandle

            property real pressSceneX: 0
            property int startWidth: 0

            anchors.left: sidebarPanel.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            x: -4
            width: AppStore.sidebarHidden ? 0 : 8
            visible: !AppStore.sidebarHidden
            z: 2

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.SizeHorCursor

                onPressed: function(mouse) {
                    sidebarResizeHandle.pressSceneX = sidebarResizeHandle.mapToItem(null, mouse.x, mouse.y).x
                    sidebarResizeHandle.startWidth = AppStore.sidebarWidth
                }

                onPositionChanged: function(mouse) {
                    if (!pressed)
                        return

                    const scenePoint = sidebarResizeHandle.mapToItem(null, mouse.x, mouse.y)
                    AppStore.setSidebarWidth(sidebarResizeHandle.startWidth + scenePoint.x - sidebarResizeHandle.pressSceneX)
                }
            }
        }

        Rectangle {
            id: contentPanel
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.left: sidebarPanel.right
            color: Theme.panelBg

            StackLayout {
                id: pageHost
                anchors.fill: parent
                anchors.topMargin: window.chromeHeight
                currentIndex: AppStore.navigationIndexFor(AppStore.currentPage)

                DashboardPage {}
                JunkCleanerPage {}
                SpeedupPage {}
                SecurityPage {}
                SoftwarePage {}
                HardwarePage {}
                NetworkToolsPage {}
            }
        }
    }

    D.TitleBar {
        id: contentTitleBar
        x: Math.max(0, sidebarPanel.x + sidebarPanel.width)
        y: 0
        width: Math.max(0, window.width - x)
        height: window.chromeHeight
        z: 2
        icon.name: ""
        embedMode: false
        autoHideOnFullscreen: true
        focus: true
        menu: D.Menu {
            D.MenuItem {
                text: "设置"
                onTriggered: AppStore.settingsVisible = true
            }

            D.MenuSeparator {}

            D.MenuItem {
                text: "跟随系统主题"
                checkable: true
                checked: SystemBackend.themeMode === "system"
                onTriggered: window.setThemeMode("system")
            }

            D.MenuItem {
                text: "浅色模式"
                checkable: true
                checked: SystemBackend.themeMode === "light"
                onTriggered: window.setThemeMode("light")
            }

            D.MenuItem {
                text: "深色模式"
                checkable: true
                checked: SystemBackend.themeMode === "dark"
                onTriggered: window.setThemeMode("dark")
            }

            D.MenuSeparator {}

            D.MenuItem {
                text: "关于"
                onTriggered: window.openAboutDialog()
            }
        }
    }

    Rectangle {
        id: contentTitleBarSurface
        x: contentTitleBar.x
        y: 0
        width: contentTitleBar.width
        height: window.chromeHeight
        z: 1
        color: Theme.titlebarBg
    }

    Item {
        id: chromeLeadingCluster
        z: 3
        anchors.top: parent.top
        anchors.left: parent.left
        width: window.logoSlotWidth
        height: window.chromeHeight

        Row {
            anchors.left: parent.left
            anchors.leftMargin: window.chromeLeftInset
            anchors.verticalCenter: parent.verticalCenter
            spacing: 20

            AppLogo {
                width: 30
                height: 30
                iconSize: 16
            }

            D.ToolButton {
                width: 32
                height: 32
                text: AppStore.sidebarHidden ? "展开侧边栏" : "隐藏侧边栏"
                display: QQC.AbstractButton.IconOnly
                icon.source: "qrc:/qml/assets/icons/layout-sidebar-left.svg"
                icon.width: 16
                icon.height: 16
                Accessible.name: text
                onClicked: AppStore.toggleSidebar()
            }
        }
    }

    AppSettingsDialog {
        id: settingsDialog
        openAboutDialog: window.openAboutDialog

        onVisibleChanged: {
            if (AppStore.settingsVisible !== visible)
                AppStore.settingsVisible = visible
        }
    }

    Connections {
        target: AppStore

        function onSettingsVisibleChanged() {
            if (AppStore.settingsVisible === settingsDialog.visible)
                return

            if (AppStore.settingsVisible)
                settingsDialog.show()
            else
                settingsDialog.close()
        }
    }

    D.DialogWindow {
        id: authDialog

        property string hintMessage: ""

        modality: Qt.ApplicationModal
        title: "管理员身份验证"
        icon: window.dialogIconSource
        minimumWidth: authLayout.implicitWidth + DS.Style.dialogWindow.contentHMargin * 2
        minimumHeight: authLayout.implicitHeight + DS.Style.dialogWindow.titleBarHeight
        maximumWidth: minimumWidth
        maximumHeight: minimumHeight

        ColumnLayout {
            id: authLayout

            spacing: Theme.spacingXS

            D.Label {
                Layout.preferredWidth: 380
                Layout.fillWidth: true
                Layout.margins: 10
                text: authDialog.hintMessage
                wrapMode: Text.WordWrap
            }

            D.PasswordEdit {
                id: passwordEdit
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.topMargin: 10
                placeholderText: "请输入管理员密码"
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 20
                Layout.bottomMargin: 10
                spacing: 10

                D.Button {
                    Layout.fillWidth: true
                    Layout.maximumWidth: 200
                    text: "取消"
                    onClicked: authDialog.close()
                }

                D.Button {
                    Layout.fillWidth: true
                    Layout.maximumWidth: 200
                    text: "验证"

                    onClicked: {
                        if (passwordEdit.text.length === 0) {
                            D.DTK.sendMessage(window, "验证失败，请输入密码", "dialog-error", 4000)
                            passwordEdit.forceActiveFocus()
                            return
                        }

                        if (AppStore.completeAdminGrant())
                            authDialog.close()
                        else
                            passwordEdit.forceActiveFocus()
                    }
                }
            }
        }

        onVisibleChanged: {
            if (visible) {
                Qt.callLater(function() {
                    passwordEdit.forceActiveFocus()
                })
                return
            }

            passwordEdit.text = ""
            AppStore.cancelAdminGrant()
        }
    }

    Connections {
        target: AppStore

        function onToastRequested(content, iconName, duration) {
            D.DTK.sendMessage(window, content, iconName, duration)
        }

        function onAdminDialogRequested(title, message) {
            authDialog.title = title
            authDialog.hintMessage = message
            authDialog.show()
        }
    }
}
