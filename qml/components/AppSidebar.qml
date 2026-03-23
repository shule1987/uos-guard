import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import ".."

Item {
    id: root

    property string currentPage: AppStore.currentPage
    property var windowControl: null
    property int headerHeight: 50

    signal pageSelected(string key)
    signal collapseRequested()

    implicitWidth: 236

    D.StyledBehindWindowBlur {
        anchors.fill: parent
        control: root.windowControl
        blendColor: valid ? Theme.sidebarBlurBlend : Theme.sidebarBlurFallback
    }

    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 1
        color: Theme.divider
        z: 2
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacingM
        anchors.rightMargin: Theme.spacingM
        anchors.topMargin: 0
        anchors.bottomMargin: Theme.spacingM
        spacing: Theme.spacingS

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.headerHeight
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            D.ScrollView {
                id: navigationScroll

                anchors.fill: parent
                clip: true
                contentWidth: availableWidth

                Item {
                    width: navigationScroll.availableWidth
                    implicitHeight: navigationGroupsColumn.implicitHeight

                    Column {
                        id: navigationGroupsColumn

                        width: parent.width
                        spacing: AppStore.navigationGroups.length > 1 ? Theme.spacingL : 0

                        Repeater {
                            model: AppStore.navigationGroups

                            Column {
                                required property var modelData

                                width: parent.width
                                spacing: Theme.spacingS

                                D.Label {
                                    visible: AppStore.navigationGroups.length > 1 && modelData.title.length > 0
                                    width: parent.width
                                    text: modelData.title
                                    color: Theme.textSecondary
                                    font.pixelSize: Theme.captionSize + 1
                                }

                                ListView {
                                    id: navigationView

                                    width: parent.width
                                    height: contentHeight
                                    clip: true
                                    interactive: false
                                    spacing: Theme.spacingS
                                    model: modelData.items
                                    focus: true
                                    currentIndex: {
                                        for (let i = 0; i < modelData.items.length; ++i) {
                                            if (modelData.items[i].key === root.currentPage)
                                                return i
                                        }
                                        return 0
                                    }

                                    Keys.onUpPressed: currentIndex = Math.max(0, currentIndex - 1)
                                    Keys.onDownPressed: currentIndex = Math.min(count - 1, currentIndex + 1)
                                    Keys.onEnterPressed: {
                                        if (currentIndex >= 0 && currentIndex < modelData.items.length)
                                            root.pageSelected(modelData.items[currentIndex].key)
                                    }
                                    Keys.onReturnPressed: {
                                        if (currentIndex >= 0 && currentIndex < modelData.items.length)
                                            root.pageSelected(modelData.items[currentIndex].key)
                                    }

                                    delegate: Rectangle {
                                        id: navItem

                                        required property var modelData
                                        required property int index

                                        readonly property bool selected: root.currentPage === modelData.key

                                        width: navigationView.width
                                        height: 46
                                        radius: Theme.radiusMd
                                        color: selected ? Theme.navItemSelectedBg
                                                        : (hoverArea.containsMouse ? Theme.navItemHoverBg : "transparent")

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 14
                                            anchors.rightMargin: 10
                                            spacing: Theme.spacingM

                                            Item {
                                                Layout.preferredWidth: 16
                                                Layout.preferredHeight: 16

                                                SvgIcon {
                                                    anchors.centerIn: parent
                                                    width: 16
                                                    height: 16
                                                    source: modelData.iconSource
                                                    color: navItem.selected ? Theme.navItemSelectedFg : Theme.iconNormal
                                                }
                                            }

                                            D.Label {
                                                Layout.fillWidth: true
                                                text: modelData.title
                                                color: navItem.selected ? Theme.navItemSelectedFg : Theme.textPrimary
                                                font.pixelSize: Theme.labelSize
                                                font.weight: navItem.selected ? Font.Medium : Font.Normal
                                                Accessible.name: modelData.title
                                            }
                                        }

                                        MouseArea {
                                            id: hoverArea

                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: root.pageSelected(modelData.key)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Column {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignBottom
            spacing: Theme.spacingM

            Repeater {
                model: AppStore.sidebarOperationCards

                SidebarMessageCard {
                    required property var modelData

                    width: parent.width
                    iconSource: modelData.iconSource
                    iconTint: modelData.iconTint
                    title: modelData.title
                    description: modelData.description
                    actionText: modelData.actionText
                    onActionTriggered: AppStore.handleSidebarOperationCard(modelData.key)
                }
            }
        }
    }
}
