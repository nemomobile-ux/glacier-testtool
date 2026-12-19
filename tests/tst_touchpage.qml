import QtQuick
import QtTest
import Nemo.Controls
import "../src/qml/pages"

// Run: QT_QPA_PLATFORM=offscreen qmltestrunner -input tests/tst_touchpage.qml
Item {
    id: main
    width: 397
    height: 803

    property var pageStack: QtObject {
        property int pops: 0
        function pop() { pops++ }
    }

    Component {
        id: pageComponent
        TouchPage { anchors.fill: parent }
    }

    Component {
        id: spyComponent
        SignalSpy { signalName: "passedTests" }
    }

    TestCase {
        name: "TouchPage"
        when: windowShown

        function init() {
            failOnWarning(/TypeError/)
            main.pageStack.pops = 0
        }

        // Moves the pressed mouse from (x1, y1) to (x2, y2) in small steps
        function trace(page, x1, y1, x2, y2) {
            const steps = 50
            for (let i = 0; i <= steps; i++) {
                mouseMove(page, x1 + (x2 - x1) * i / steps, y1 + (y2 - y1) * i / steps, -1, Qt.LeftButton)
            }
        }

        function test_edgesPass() {
            const page = createTemporaryObject(pageComponent, main)
            const spy = createTemporaryObject(spyComponent, main, {target: page})
            const right = page.width - 1
            const bottom = page.height - 1
            // The middle of the page is not tested
            mousePress(page, page.width / 2, page.height / 2)
            trace(page, page.width / 2, page.height / 2, page.width / 3, page.height / 3)
            mouseRelease(page, page.width / 3, page.height / 3)
            compare(page.checkedElements, 0)

            // The top left cell is left out until the end
            mousePress(page, page.itemWidth + 1, 1)
            trace(page, page.itemWidth + 1, 1, right, 1)
            trace(page, right, 1, right, bottom)
            trace(page, right, bottom, 1, bottom)
            compare(spy.count, 0)
            trace(page, 1, bottom, 1, page.itemHeight + 1)
            compare(page.checkedElements, page.itemCount - 1)
            compare(spy.count, 0)
            mouseMove(page, 1, 1, -1, Qt.LeftButton)
            mouseRelease(page, 1, 1)
            compare(page.checkedElements, page.itemCount)
            compare(spy.count, 1)
            compare(main.pageStack.pops, 1)
        }

        function test_tapChecksCell() {
            const page = createTemporaryObject(pageComponent, main)
            mouseClick(page, page.width - 1, page.height / 2)
            compare(page.checkedElements, 1)
        }
    }
}
