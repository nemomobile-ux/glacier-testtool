import QtQuick
import QtTest
import Nemo.Controls
import "../src/qml"
import "../src/qml/pages"

// Run: QT_QPA_PLATFORM=offscreen qmltestrunner -input tests/tst_displaytests.qml
Item {
    id: main
    width: 400
    height: 800

    property var pageStack: QtObject {
        property int pops: 0
        function pop() { pops++ }
    }

    Component {
        id: displayComponent
        DisplayPage { anchors.fill: parent }
    }
    Component {
        id: multiTouchComponent
        MultiTouchPage { anchors.fill: parent }
    }
    Component {
        id: listComponent
        TestList { anchors.fill: parent }
    }
    Component {
        id: spyComponent
        SignalSpy {}
    }

    TestCase {
        name: "DisplayTests"
        when: windowShown

        function initTestCase() {
            // Own file for the stored results
            Qt.application.organization = "NemoMobile"
            Qt.application.name = "glacier-testtool-tests"
        }

        function init() {
            failOnWarning(/TypeError/)
            main.pageStack.pops = 0
        }

        function test_colors_data() {
            return [
                {tag: "pass", button: "passButton", result: 1},
                {tag: "fail", button: "failButton", result: 0}
            ]
        }

        function test_colors(data) {
            const page = createTemporaryObject(displayComponent, main)
            const spy = createTemporaryObject(spyComponent, main, {target: page, signalName: "passedTests"})
            const area = findChild(page.Window.contentItem, "colorArea")
            verify(!area.visible)
            mouseClick(findChild(page, "startButton"))
            verify(area.visible)
            compare(area.width, page.Window.width)
            compare(area.height, page.Window.height)
            for (let i = 0; i < page.testColors.length; i++) {
                compare(area.color, page.testColors[i])
                mouseClick(area)
            }
            verify(area.visible)
            mouseClick(area)
            verify(!area.visible)
            compare(spy.count, 0)
            const button = findChild(page, data.button)
            waitForItemPolished(button.parent)
            mouseClick(button)
            compare(spy.count, 1)
            compare(spy.signalArguments[0][0], data.result)
            compare(main.pageStack.pops, 1)
        }

        function test_multiTouch() {
            const page = createTemporaryObject(multiTouchComponent, main)
            const spy = createTemporaryObject(spyComponent, main, {target: page, signalName: "passedTests"})
            const touch = touchEvent(page)
            touch.press(1, page, 100, 100).commit()
            compare(page.mostFingers, 1)
            compare(spy.count, 0)
            touch.stationary(1).press(2, page, 300, 500).commit()
            compare(page.mostFingers, 2)
            compare(spy.count, 1)
            touch.move(1, page, 150, 120).stationary(2).press(3, page, 200, 700).commit()
            compare(page.mostFingers, 3)
            compare(spy.count, 1)
            // The content of a test page is in the fullscreen area of the window
            const finger = findChild(page.Window.contentItem, "finger0")
            compare(finger.x + finger.width / 2, 150)
            compare(finger.y + finger.height / 2, 120)
            touch.release(1).release(2).release(3).commit()
            compare(page.mostFingers, 3)
            tryVerify(function() { return findChild(page.Window.contentItem, "finger0") === null })
        }

        function test_resultsStay() {
            const url = "pages/DisplayPage.qml"
            let list = createTemporaryObject(listComponent, main)
            list.clearResults()
            tryVerify(function() { return findChild(list, url) !== null })
            compare(findChild(list, url).passed, -1)
            list.storeResult(url, 1)
            compare(findChild(list, url).passed, 1)
            list.destroy()
            wait(0)

            list = createTemporaryObject(listComponent, main)
            tryVerify(function() { return findChild(list, url) !== null })
            compare(findChild(list, url).passed, 1)
            list.clearResults()
            compare(findChild(list, url).passed, -1)
        }
    }
}
