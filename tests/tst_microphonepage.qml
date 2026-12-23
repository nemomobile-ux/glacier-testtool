import QtQuick
import QtTest
import QtMultimedia
import "../src/qml/pages"

// Run: QT_QPA_PLATFORM=offscreen qmltestrunner -import tests/imports -input tests/tst_microphonepage.qml
Item {
    id: main
    width: 400
    height: 800

    Component {
        id: microphoneComponent
        MicrophonePage {
            anchors.fill: parent
            recordingTime: 100
        }
    }
    Component {
        id: spyComponent
        SignalSpy { signalName: "passedTests" }
    }

    TestCase {
        name: "MicrophonePage"
        when: windowShown

        function init() {
            failOnWarning(/TypeError|binding loop/i)
        }

        function click(parent, name) {
            const button = findChild(parent, name)
            verify(button.visible)
            // The columns place their children before the next frame
            waitForRendering(main)
            mouseClick(button)
        }

        // Record, stop after the recording time, play the file and let the user answer
        function test_recordAndPlay() {
            const page = createTemporaryObject(microphoneComponent, main)
            const spy = createTemporaryObject(spyComponent, main, {target: page})
            const row = findChild(page, "microphone")
            const recorder = findChild(page, "session").recorder
            const player = findChild(page, "player")

            click(row, "startButton")
            compare(recorder.recorderState, MediaRecorder.RecordingState)
            verify(!findChild(row, "startButton").visible)
            tryCompare(player, "playing", true)
            compare(recorder.recorderState, MediaRecorder.StoppedState)
            compare(player.source, recorder.actualLocation)
            verify(String(recorder.outputLocation).startsWith("file:///"))
            verify(row.asking)
            compare(spy.count, 0)

            click(row, "yesButton")
            verify(!player.playing)
            verify(!row.asking)
            compare(row.result, 1)
            compare(spy.signalArguments[0][0], 1)
            compare(findChild(page, "hint").text, "")
        }

        function test_notHeard() {
            const page = createTemporaryObject(microphoneComponent, main)
            const spy = createTemporaryObject(spyComponent, main, {target: page})
            const row = findChild(page, "microphone")
            click(row, "startButton")
            tryVerify(function() { return row.asking })
            click(row, "noButton")
            compare(row.result, 0)
            compare(spy.signalArguments[0][0], 0)
        }

        // A failed recording does not play and shows the error of the recorder
        function test_recordingFails() {
            const page = createTemporaryObject(microphoneComponent, main)
            const row = findChild(page, "microphone")
            const recorder = findChild(page, "session").recorder
            click(row, "startButton")
            recorder.error = MediaRecorder.ResourceError
            recorder.errorString = "No audio input"
            recorder.errorOccurred(recorder.error, recorder.errorString)
            recorder.recorderState = MediaRecorder.StoppedState
            wait(200)
            verify(!findChild(page, "player").playing)
            verify(!row.asking)
            compare(findChild(page, "hint").text, "No audio input")
            verify(findChild(row, "startButton").visible)
        }

        function test_noMicrophone() {
            const page = createTemporaryObject(microphoneComponent, main)
            findChild(page, "devices").audioInputs = []
            verify(findChild(page, "hint").text.includes("No microphone"))
        }
    }
}
