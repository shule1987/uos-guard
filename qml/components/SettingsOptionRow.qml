import QtQuick
import org.deepin.dtk 1.0 as D
import ".."

SettingRow {
    id: root

    property url iconSource: ""
    property color iconColor: Theme.iconNormal
    property int iconSize: 24
    readonly property bool hasLeadingIcon: root.iconSource.toString().length > 0

    leadingWidth: hasLeadingIcon ? 32 : 0
    leading: hasLeadingIcon ? iconComponent : null

    Component {
        id: iconComponent

        SvgIcon {
            width: root.iconSize
            height: root.iconSize
            source: root.iconSource
            color: root.iconColor
        }
    }
}
