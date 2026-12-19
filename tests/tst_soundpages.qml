import QtQuick
import QtTest
import "../src/qml/pages"

Item {
    id: main
    width: 400
    height: 800

    Component {
        id: volumeComponent
        VolumePage { anchors.fill: parent }
    }
    Component {
        id: ringingComponent
        RingingPage { anchors.fill: parent }
    }
    Component {
        id: spyComponent
        SignalSpy { signalName: "passedTests" }
    }

    TestCase {
        name: "SoundPages"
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

        function test_volumeWorks() {
            const page = createTemporaryObject(volumeComponent, main)
            const spy = createTemporaryObject(spyComponent, main, {target: page})
            const keys = findChild(page, "volumeKeys")
            const volume = findChild(page, "systemVolume")
            const windowRow = findChild(page, "windowRow")
            volume.volume = 50
            compare(findChild(page, "volumeRow").result, -1)
            keys.upPressed()
            verify(!windowRow.asking)
            volume.volume = 51
            keys.downPressed()
            compare(page.passedNumber, 3)
            click(windowRow, "yesButton")
            compare(spy.signalArguments[spy.count - 1][0], 4)
            compare(findChild(page, "hint").text, "")
        }

        // The fault of the missing grant in resourced: the kernel reports the buttons, the volume stays
        function test_volumeStays() {
            const page = createTemporaryObject(volumeComponent, main)
            const keys = findChild(page, "volumeKeys")
            findChild(page, "systemVolume").volume = 50
            keys.upPressed()
            keys.downPressed()
            tryCompare(findChild(page, "volumeRow"), "result", 0)
            verify(findChild(page, "hint").text.includes("resourced"))
            compare(page.passedNumber, 2)
        }

        function test_noButtons() {
            const page = createTemporaryObject(volumeComponent, main)
            findChild(page, "volumeKeys").available = false
            verify(findChild(page, "hint").visible)
        }

        function test_ringing() {
            const page = createTemporaryObject(ringingComponent, main)
            const spy = createTemporaryObject(spyComponent, main, {target: page})
            const player = findChild(page, "player")
            const feedback = findChild(page, "feedback")
            // The content of a test page is in the fullscreen area of the window
            const speaker = findChild(page.Window.contentItem, "speaker")
            const ringtone = findChild(page.Window.contentItem, "ringtone")

            verify(speaker.title !== "")
            click(speaker, "startButton")
            verify(player.playing)
            click(ringtone, "startButton")
            verify(!player.playing)
            verify(!speaker.asking)
            verify(feedback.playing)
            compare(feedback.event, "ringtone")
            click(ringtone, "noButton")
            verify(!feedback.playing)
            compare(ringtone.result, 0)
            compare(spy.signalArguments[0][0], 0)

            click(speaker, "startButton")
            click(speaker, "yesButton")
            compare(speaker.result, 1)
            compare(spy.signalArguments[1][0], 1)
            verify(findChild(page, "hint").text.includes("ngfd"))
        }
    }
}
