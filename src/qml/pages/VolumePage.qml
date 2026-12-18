import QtQuick
import Nemo
import Nemo.Controls
import Glacier.TestTool

import ".."

TestPage {
    id: volumePage

    readonly property bool buttonsWork: upRow.result === 1 && downRow.result === 1
    readonly property int passedNumber: [upRow, downRow, volumeRow, windowRow].filter(row => row.result === 1).length

    signal passedTests(int num)

    // Both buttons, because the volume can't go over its limit
    function checkVolume() {
        if (buttonsWork && volumeRow.result === -1) {
            volumeTimer.restart()
        }
    }

    onPassedNumberChanged: passedTests(passedNumber)

    headerTools: HeaderToolsLayout {
        title: qsTr("Volume buttons")
        showBackButton: true
    }

    VolumeKeys {
        id: volumeKeys
        onUpPressed: {
            upRow.result = 1
            volumePage.checkVolume()
        }
        onDownPressed: {
            downRow.result = 1
            volumePage.checkVolume()
        }
    }

    SystemVolume {
        id: systemVolume
        property int lastVolume: -1
        onVolumeChanged: {
            // The first value is not a change
            if (lastVolume >= 0 && volume >= 0 && (upRow.result === 1 || downRow.result === 1)) {
                volumeRow.result = 1
            }
            lastVolume = volume
        }
        Component.onCompleted: lastVolume = volume
    }

    Timer {
        id: volumeTimer
        interval: 1500
        onTriggered: {
            if (volumeRow.result === -1) {
                volumeRow.result = 0
            }
        }
    }

    Flickable {
        anchors {
            fill: parent
            margins: Theme.itemSpacingLarge
        }
        contentHeight: layers.height
        clip: true

        Column {
            id: layers
            width: parent.width
            spacing: Theme.itemSpacingLarge

            LayerRow {
                id: upRow
                objectName: "upRow"
                width: parent.width
                title: qsTr("Button: louder")
                description: result === 1 ? qsTr("The kernel reported the button") : qsTr("Press the button")
            }

            LayerRow {
                id: downRow
                objectName: "downRow"
                width: parent.width
                title: qsTr("Button: quieter")
                description: result === 1 ? qsTr("The kernel reported the button") : qsTr("Press the button")
            }

            LayerRow {
                id: volumeRow
                objectName: "volumeRow"
                width: parent.width
                title: qsTr("System volume")
                description: systemVolume.volume < 0 ? qsTr("No connection to PulseAudio")
                                                     : qsTr("Now %1 %").arg(systemVolume.volume)
            }

            LayerRow {
                id: windowRow
                objectName: "windowRow"
                width: parent.width
                title: qsTr("Volume window")
                description: qsTr("Did a window with the volume appear?")
                asking: volumePage.buttonsWork
                onAnswered: passed => result = passed ? 1 : 0
            }

            Label {
                objectName: "hint"
                width: parent.width
                wrapMode: Text.Wrap
                visible: text !== ""
                text: !volumeKeys.available
                      ? qsTr("No input device with volume buttons found, or it can't be read.")
                      : volumeRow.result === 0
                        ? qsTr("The buttons work, but the volume stays the same. Look at lipstick and resourced.")
                        : windowRow.result === 0 && volumeRow.result === 1
                          ? qsTr("The volume changes without a window. Look at glacier-home.") : ""
            }
        }
    }
}
