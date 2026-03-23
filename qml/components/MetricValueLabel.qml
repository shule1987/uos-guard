import QtQuick
import ".."

Item {
    id: root

    property string valueText: ""
    property string numberText: ""
    property string unitText: ""
    property color textColor: Theme.textStrong
    property int valueSize: 28
    property int unitSize: Math.max(10, Math.round(valueSize / 2))
    property int fontWeight: Font.DemiBold
    property int spacing: effectiveUnitText.length > 0 ? Math.max(2, Math.round(valueSize / 12)) : 0

    readonly property var parsedValue: splitValue(root.valueText)
    readonly property string effectiveNumberText: root.numberText.length > 0 ? root.numberText : parsedValue.number
    readonly property string effectiveUnitText: root.unitText.length > 0 ? root.unitText : parsedValue.unit

    implicitWidth: numberLabel.implicitWidth + (unitLabel.visible ? root.spacing + unitLabel.implicitWidth : 0)
    implicitHeight: Math.max(numberLabel.implicitHeight, unitLabel.implicitHeight)

    function splitValue(text) {
        var raw = (text || "").trim()
        if (!raw.length)
            return { number: "", unit: "" }

        var match = raw.match(/^([+\-]?(?:\d+(?:\.\d+)?|--))\s*(.*)$/)
        if (!match)
            return { number: raw, unit: "" }

        return {
            number: match[1],
            unit: (match[2] || "").trim()
        }
    }

    Text {
        id: numberLabel

        anchors.left: parent.left
        anchors.bottom: parent.bottom
        text: root.effectiveNumberText.length > 0 ? root.effectiveNumberText : root.valueText
        color: root.textColor
        font.pixelSize: root.valueSize
        font.weight: root.fontWeight
    }

    Text {
        id: unitLabel

        visible: root.effectiveUnitText.length > 0
        anchors.left: numberLabel.right
        anchors.leftMargin: root.spacing
        anchors.baseline: numberLabel.baseline
        text: root.effectiveUnitText
        color: root.textColor
        font.pixelSize: root.unitSize
        font.weight: root.fontWeight
    }
}
