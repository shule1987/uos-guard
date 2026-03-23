import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import org.deepin.dtk.style 1.0 as DS
import ".."
import "../components"

Item {
    id: root

    readonly property var visibleItems: AppStore.filteredSoftwareItems()
    readonly property string dialogIconSource: "qrc:/qml/assets/icons/shield-check.svg"

    function softwareMetaText(item, availableWidth) {
        var parts = [item.packageName, "版本 " + item.version]
        if (availableWidth >= 760)
            parts.push(item.sizeText)
        if (availableWidth >= 960)
            parts.push(item.installDate)
        return parts.join("  ·  ")
    }

    function visibleNonSystemIds() {
        var ids = []
        for (var i = 0; i < visibleItems.length; ++i) {
            if (!visibleItems[i].system)
                ids.push(visibleItems[i].id)
        }
        return ids
    }

    function allVisibleSelected() {
        var ids = visibleNonSystemIds()
        if (!ids.length)
            return false

        for (var i = 0; i < ids.length; ++i) {
            var matched = false
            for (var j = 0; j < visibleItems.length; ++j) {
                if (visibleItems[j].id === ids[i] && visibleItems[j].selected)
                    matched = true
            }
            if (!matched)
                return false
        }

        return true
    }

    function selectedIds() {
        var ids = []
        for (var i = 0; i < AppStore.softwareItems.length; ++i) {
            if (AppStore.softwareItems[i].selected)
                ids.push(AppStore.softwareItems[i].id)
        }
        return ids
    }

    ContentPage {
        anchors.fill: parent
        maxContentWidth: 1180

        PageHeader {
            width: parent.width
            title: "软件管理"
            subtitle: "管理已安装的软件，支持批量卸载"
        }

        SectionCard {
            width: parent.width

            GridLayout {
                width: parent.width
                columns: width >= 980 ? 6 : (width >= 700 ? 4 : 1)
                columnSpacing: Theme.spacingM
                rowSpacing: Theme.spacingM

                D.SearchEdit {
                    Layout.fillWidth: true
                    Layout.columnSpan: parent.width >= 980 ? 4 : (parent.width >= 700 ? 3 : 1)
                    placeholderText: activeFocus ? "搜索软件名称..." : ""
                    text: AppStore.softwareSearchText
                    onTextChanged: AppStore.softwareSearchText = text
                }

                D.ComboBox {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 180
                    Layout.maximumWidth: 200
                    model: [
                        { text: "全部应用", value: "all" },
                        { text: "用户应用", value: "user" },
                        { text: "系统应用", value: "system" }
                    ]
                    textRole: "text"
                    currentIndex: AppStore.softwareFilter === "all" ? 0 : AppStore.softwareFilter === "user" ? 1 : 2
                    onActivated: AppStore.softwareFilter = model[currentIndex].value
                }

                D.Label {
                    Layout.fillWidth: true
                    Layout.columnSpan: parent.width >= 980 ? 1 : (parent.width >= 700 ? 4 : 1)
                    horizontalAlignment: parent.width >= 980 ? Text.AlignRight : Text.AlignLeft
                    text: "当前共 " + visibleItems.length + " 个应用"
                    color: Theme.textSecondary
                    font.pixelSize: Theme.labelSize
                }
            }
        }

        Loader {
            width: parent.width
            active: true
            sourceComponent: visibleItems.length > 0 ? softwareList : emptyState
        }
    }

    Rectangle {
        visible: AppStore.selectedSoftwareCount > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.spacingXL
        width: 360
        height: 60
        radius: Theme.radiusPill
        color: Theme.surface
        border.color: Theme.borderStrong

        Row {
            anchors.fill: parent
            anchors.leftMargin: Theme.spacingL
            anchors.rightMargin: Theme.spacingL
            spacing: Theme.spacingM

            D.Label {
                anchors.verticalCenter: parent.verticalCenter
                text: "已选择 " + AppStore.selectedSoftwareCount + " 项应用"
                color: Theme.textPrimary
                font.pixelSize: Theme.labelSize
            }

            Item {
                width: 1
                height: 1
            }

            D.WarningButton {
                anchors.verticalCenter: parent.verticalCenter
                text: "批量卸载"
                onClicked: AppStore.beginUninstall(root.selectedIds())
            }
        }
    }

    Component {
        id: softwareList

        Column {
            width: parent.width
            spacing: Theme.spacingM

            SectionCard {
                width: parent.width

                RowLayout {
                    width: parent.width
                    spacing: Theme.spacingM

                    D.CheckBox {
                        checked: root.allVisibleSelected()
                        enabled: root.visibleNonSystemIds().length > 0
                        onClicked: AppStore.toggleSelectAllVisible()
                    }

                    D.Label {
                        Layout.fillWidth: true
                        text: "批量选择当前筛选结果中的可卸载应用"
                        color: Theme.textSecondary
                        font.pixelSize: Theme.labelSize
                    }
                }
            }

            SectionCard {
                width: parent.width
                padding: 10
                spacing: 0

                Column {
                    width: parent.width
                    spacing: 0

                    Repeater {
                        model: root.visibleItems

                        Rectangle {
                            id: listRow
                            required property int index
                            required property var modelData

                            width: parent.width
                            radius: Theme.radiusSm
                            color: modelData.selected ? Theme.navItemSelectedBg : "transparent"
                            implicitHeight: softwareRow.implicitHeight + Theme.spacingM * 2

                            RowLayout {
                                id: softwareRow

                                anchors.fill: parent
                                anchors.margins: Theme.spacingM
                                spacing: Theme.spacingM

                                Item {
                                    Layout.alignment: Qt.AlignVCenter
                                    Layout.preferredWidth: 24
                                    implicitHeight: 24

                                    D.CheckBox {
                                        visible: !modelData.system
                                        anchors.centerIn: parent
                                        checked: modelData.selected
                                        onClicked: AppStore.toggleSoftwareSelection(modelData.id)
                                    }
                                }

                                AppItemIcon {
                                    Layout.alignment: Qt.AlignVCenter
                                    source: modelData.iconSource
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    spacing: Theme.spacingXS

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: Theme.spacingS

                                        D.Label {
                                            Layout.fillWidth: true
                                            text: modelData.name
                                            color: Theme.textStrong
                                            font.pixelSize: Theme.labelSize
                                            font.weight: Font.Medium
                                            elide: Text.ElideRight
                                        }

                                        StatusBadge {
                                            visible: modelData.system
                                            text: "系统应用"
                                            fillColor: Theme.surface
                                            textColor: Theme.textSecondary
                                        }
                                    }

                                    D.Label {
                                        Layout.fillWidth: true
                                        text: root.softwareMetaText(modelData, softwareRow.width)
                                        color: Theme.textSecondary
                                        font.pixelSize: Theme.captionSize + 1
                                        elide: Text.ElideRight
                                    }
                                }

                                Item {
                                    id: actionSlot

                                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                                    implicitWidth: actionButton.implicitWidth
                                    implicitHeight: actionButton.implicitHeight

                                    D.Button {
                                        id: actionButton

                                        anchors.centerIn: parent
                                        text: modelData.system ? "系统内置" : "卸载"
                                        enabled: !modelData.system
                                        onClicked: AppStore.beginUninstall([modelData.id])
                                    }
                                }
                            }

                            Rectangle {
                                visible: listRow.index < root.visibleItems.length - 1
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 1
                                color: Theme.divider
                            }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: emptyState

        SectionCard {
            width: parent.width
            implicitHeight: 220

            Item {
                width: parent.width
                implicitHeight: 180

                Column {
                    anchors.centerIn: parent
                    width: parent.width
                    spacing: Theme.spacingS

                    D.Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: "没有找到符合条件的应用"
                        font.pixelSize: Theme.sectionTitleSize
                        font.weight: Font.Normal
                        color: Theme.textStrong
                    }

                    Item {
                        width: parent.width
                        implicitHeight: 36

                        D.Button {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "清除筛选"
                            onClicked: {
                                AppStore.softwareSearchText = ""
                                AppStore.softwareFilter = "all"
                            }
                        }
                    }
                }
            }
        }
    }

    D.DialogWindow {
        id: uninstallConfirmDialog

        modality: Qt.ApplicationModal
        title: "确认卸载"
        icon: root.dialogIconSource
        minimumWidth: uninstallConfirmLayout.implicitWidth + DS.Style.dialogWindow.contentHMargin * 2
        minimumHeight: uninstallConfirmLayout.implicitHeight + DS.Style.dialogWindow.titleBarHeight
        maximumWidth: minimumWidth
        maximumHeight: minimumHeight

        ColumnLayout {
            id: uninstallConfirmLayout

            spacing: Theme.spacingXS

            D.Label {
                Layout.preferredWidth: 380
                Layout.fillWidth: true
                Layout.margins: 10
                text: "您即将卸载选中的 " + AppStore.pendingUninstallIds.length + " 个应用。"
                wrapMode: Text.WordWrap
            }

            D.CheckBox {
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                text: "同时删除配置文件和残留日志"
                checked: AppStore.deleteConfigOnUninstall
                onClicked: AppStore.deleteConfigOnUninstall = !AppStore.deleteConfigOnUninstall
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
                    onClicked: AppStore.cancelUninstall()
                }

                D.WarningButton {
                    Layout.fillWidth: true
                    Layout.maximumWidth: 200
                    text: "卸载"
                    onClicked: AppStore.confirmUninstall()
                }
            }
        }

        onVisibleChanged: {
            if (!visible && AppStore.uninstallConfirmVisible)
                AppStore.cancelUninstall()
        }
    }

    D.DialogWindow {
        id: uninstallProgressDialog

        modality: Qt.ApplicationModal
        title: "卸载进度"
        icon: root.dialogIconSource
        minimumWidth: uninstallProgressLayout.implicitWidth + DS.Style.dialogWindow.contentHMargin * 2
        minimumHeight: uninstallProgressLayout.implicitHeight + DS.Style.dialogWindow.titleBarHeight
        maximumWidth: minimumWidth
        maximumHeight: minimumHeight

        ColumnLayout {
            id: uninstallProgressLayout

            spacing: Theme.spacingXS

            D.Label {
                Layout.preferredWidth: 360
                Layout.fillWidth: true
                Layout.margins: 10
                text: "正在卸载应用，请稍候。"
                wrapMode: Text.WordWrap
            }

            D.ProgressBar {
                Layout.preferredWidth: 360
                Layout.fillWidth: true
                Layout.preferredHeight: 12
                Layout.maximumHeight: 12
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.topMargin: 10
                value: AppStore.uninstallProgress / 100
            }

            D.Label {
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.topMargin: 10
                text: "已完成 " + AppStore.uninstallProgress + "%"
            }
        }

        onVisibleChanged: {
            if (!visible && AppStore.uninstallProgressVisible)
                AppStore.uninstallProgressVisible = false
        }
    }

    Connections {
        target: AppStore

        function onUninstallConfirmVisibleChanged() {
            if (AppStore.uninstallConfirmVisible)
                uninstallConfirmDialog.show()
            else
                uninstallConfirmDialog.close()
        }

        function onUninstallProgressVisibleChanged() {
            if (AppStore.uninstallProgressVisible)
                uninstallProgressDialog.show()
            else
                uninstallProgressDialog.close()
        }
    }
}
