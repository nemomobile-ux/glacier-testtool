import QtQuick
import QtMultimedia
import Nemo
import Nemo.Controls
import Nemo.Ngf

import ".."

TestPage {
    id: ringingPage

    // Results by sound: the speaker first, then the events that the phone uses
    property var results: ({})
    // The sound that plays now or played last
    property string current
    readonly property int passedNumber: Object.keys(results).filter(sound => results[sound] === 1).length
    readonly property bool eventFailed: results["ringtone"] === 0 || results["sms_exists"] === 0 || results["clock"] === 0

    signal passedTests(int num)

    function stop() {
        player.stop()
        feedback.stop()
    }

    function play(sound) {
        stop()
        current = sound
        if (sound === "speaker") {
            player.play()
        } else {
            feedback.event = sound
            feedback.play()
        }
    }

    function setResult(sound, passed) {
        stop()
        current = ""
        results = Object.assign({}, results, {[sound]: passed ? 1 : 0})
        passedTests(passedNumber)
    }

    Component.onDestruction: stop()

    headerTools: HeaderToolsLayout {
        title: qsTr("Ringing")
        showBackButton: true
    }

    MediaPlayer {
        id: player
        source: "file:///usr/share/sounds/glacier/stereo/ring-1.ogg"
        audioOutput: AudioOutput {}
    }

    NonGraphicalFeedback {
        id: feedback
    }

    ListModel {
        id: layerModel
        ListElement {
            sound: "speaker"
            title: qsTr("Speaker")
            details: qsTr("Plays a file, without the feedback service")
        }
        ListElement {
            sound: "ringtone"
            title: qsTr("Incoming call")
            details: qsTr("The same event as for a real call")
        }
        ListElement {
            sound: "sms_exists"
            title: qsTr("New message")
            details: qsTr("The tone chosen in Settings")
        }
        ListElement {
            sound: "clock"
            title: qsTr("Alarm")
            details: qsTr("Starts quietly and gets louder for 20 seconds")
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

            Repeater {
                model: layerModel

                delegate: LayerRow {
                    id: layerRow
                    required title
                    required property string sound
                    required property string details

                    objectName: sound
                    width: layers.width
                    description: asking ? qsTr("Do you hear it?") : details
                    result: ringingPage.results[sound] ?? -1
                    asking: ringingPage.current === sound
                    actionText: asking ? qsTr("Play again") : qsTr("Play")
                    onStarted: ringingPage.play(sound)
                    onAnswered: passed => ringingPage.setResult(sound, passed)
                }
            }

            Label {
                objectName: "hint"
                width: parent.width
                wrapMode: Text.Wrap
                visible: text !== ""
                text: ringingPage.results["speaker"] === 0
                      ? qsTr("Look at the speaker and at PulseAudio first.")
                      : !feedback.connected
                        ? qsTr("No connection to the feedback service ngfd.")
                        : ringingPage.eventFailed && ringingPage.results["speaker"] === 1
                          ? qsTr("The speaker works. Look at ngfd, and check that the phone is not set to silent.") : ""
            }
        }
    }
}
