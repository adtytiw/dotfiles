// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C L O C K                                                              │
// │   the date, then the time on one line                                    │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

import QtQuick
import QtQuick.Effects

import "."

// The lock screen's inline clock, to the same numbers: the date above, then
// the time on one line, the two overlapping by their empty leading. "stacked"
// is the lock's other plain form, hours over minutes with the minutes softer.
Item {
    id: root

    property date now: new Date()

    // "inline" or "stacked", as the lock's setting; "format" is its clock format.
    property string style: "inline"
    property string format: "hh:mm AP"

    readonly property bool stacked: root.style === "stacked"

    readonly property int dateSize: Theme.fontSizeDate
    readonly property int inlineSize: 180
    readonly property int stackedSize: 256
    readonly property int stackedGap: 18

    readonly property string time: Qt.formatDateTime(root.now, root.format)
    readonly property var parts: root.time.split(":")

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    Column {
        id: column

        anchors.horizontalCenter: parent.horizontalCenter
        spacing: root.stacked ? root.stackedGap : -Math.round(root.inlineSize * 0.07)

        // A soft shadow under the date and the time, as on the lock screen.
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowBlur: 0.8
            shadowOpacity: 0.7
            shadowVerticalOffset: 4
            shadowColor: "black"
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(root.now, "dddd, d MMMM")
            font.family: Theme.fontDisplay
            font.pixelSize: root.dateSize
            font.weight: Font.DemiBold
            color: Theme.text
            opacity: 0.92
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !root.stacked
            text: root.time
            font.family: Theme.fontDisplay
            font.pixelSize: root.inlineSize
            font.weight: Font.DemiBold
            font.letterSpacing: -Math.round(root.inlineSize * 0.033)
            font.features: { "tnum": 1 }
            color: Theme.text
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.stacked
            spacing: -Math.round(root.stackedSize * 0.48) + root.stackedGap
            topPadding: -Math.round(root.stackedSize * 0.24)

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.parts[0] ?? ""
                font.family: Theme.fontDisplay
                font.pixelSize: root.stackedSize
                font.weight: Font.Bold
                font.letterSpacing: -Math.round(root.stackedSize * 0.04)
                font.features: { "tnum": 1 }
                color: Theme.text
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.parts.slice(1).join(":")
                font.family: Theme.fontDisplay
                font.pixelSize: root.stackedSize
                font.weight: Font.Bold
                font.letterSpacing: -Math.round(root.stackedSize * 0.04)
                font.features: { "tnum": 1 }
                color: Theme.text
                opacity: 0.55
            }
        }
    }
}
