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

    TouchPage {
        id: page
        anchors.fill: parent
    }

    SignalSpy {
        id: passed
        target: page
        signalName: "passedTests"
    }

    TestCase {
        name: "TouchPage"
        when: windowShown

        function test_wholePageHasCells() {
            failOnWarning(/TypeError/)
            mousePress(page, 1, 1)
            for (let y = 1; y < page.height; y += 8) {
                for (let x = 1; x < page.width; x += 8) {
                    mouseMove(page, x, y, -1, Qt.LeftButton)
                }
            }
            // The last row and column of pixels
            mouseMove(page, page.width - 1, page.height - 1, -1, Qt.LeftButton)
            mouseRelease(page, page.width - 1, page.height - 1)
            compare(page.checkedElements, page.itemCount)
            compare(passed.count, 1)
            compare(main.pageStack.pops, 1)
        }
    }
}
