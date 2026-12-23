import QtCore
import QtQuick
import QtMultimedia
import Nemo
import Nemo.Controls

import ".."

// Records a few seconds from the microphone and plays them back; the user says whether the recording is heard
Page {
    id: microphonePage

    // Length of the recording in milliseconds
    property int recordingTime: 3000
    // -1: not tested, 0: failed, 1: passed
    property int result: -1
    // The recording has stopped and plays; the user answers
    property bool asking: false
    // record() was called, and the file plays when the recorder has finished it
    property bool waitingForFile: false
    readonly property bool recording: recorder.recorderState === MediaRecorder.RecordingState

    signal passedTests(int num)

    function stop() {
        stopTimer.stop()
        waitingForFile = false
        recorder.stop()
        player.stop()
    }

    function record() {
        player.stop()
        asking = false
        waitingForFile = true
        recorder.record()
        stopTimer.restart()
    }

    function play() {
        // The same file name again: clear the source so that the player loads the new recording
        player.source = ""
        player.source = recorder.actualLocation
        player.play()
        asking = true
    }

    function setResult(passed) {
        stop()
        asking = false
        result = passed ? 1 : 0
        passedTests(result)
    }

    Component.onDestruction: stop()

    headerTools: HeaderToolsLayout {
        title: qsTr("Microphone")
        showBackButton: true
    }

    MediaDevices {
        id: devices
        objectName: "devices"
    }

    CaptureSession {
        objectName: "session"
        audioInput: AudioInput {}
        recorder: MediaRecorder {
            id: recorder
            objectName: "recorder"
            // Without an extension the recorder adds the one of its format
            outputLocation: StandardPaths.writableLocation(StandardPaths.TempLocation) + "/glacier-testtool-microphone"
            onRecorderStateChanged: {
                if (recorderState === MediaRecorder.StoppedState && microphonePage.waitingForFile) {
                    microphonePage.waitingForFile = false
                    if (error === MediaRecorder.NoError) {
                        microphonePage.play()
                    }
                }
            }
            onErrorOccurred: {
                stopTimer.stop()
                microphonePage.waitingForFile = false
            }
        }
    }

    Timer {
        id: stopTimer
        interval: microphonePage.recordingTime
        onTriggered: recorder.stop()
    }

    MediaPlayer {
        id: player
        objectName: "player"
        audioOutput: AudioOutput {}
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
                id: microphoneRow
                objectName: "microphone"
                width: parent.width
                title: qsTr("Microphone")
                description: microphonePage.recording
                             ? qsTr("Recording, speak now")
                             : microphonePage.asking ? qsTr("Do you hear your recording?")
                                                     : qsTr("Records %1 seconds and plays them back")
                                                       .arg(microphonePage.recordingTime / 1000)
                result: microphonePage.result
                asking: microphonePage.asking
                actionText: microphonePage.recording || microphonePage.waitingForFile
                            ? "" : microphonePage.asking ? qsTr("Record again") : qsTr("Record")
                onStarted: microphonePage.record()
                onAnswered: passed => microphonePage.setResult(passed)
            }

            Label {
                objectName: "hint"
                width: parent.width
                wrapMode: Text.Wrap
                visible: text !== ""
                text: devices.audioInputs.length === 0
                      ? qsTr("No microphone found. Look at PulseAudio first.")
                      : recorder.errorString !== "" ? recorder.errorString
                                                    : player.errorString !== "" ? player.errorString
                                                                                : ""
            }
        }
    }
}
