import QtQuick
import QtTest
import "../src/qml/pages"

// Run: QT_QPA_PLATFORM=offscreen qmltestrunner -input tests/tst_testpage.qml
Item {
    id: main
    width: 400
    height: 800

    Component {
        id: pageComponent

        // The top margin stands for the header
        TestPage {
            id: page

            property int clicks: 0

            anchors.fill: parent
            anchors.topMargin: 100

            MouseArea {
                objectName: "contentArea"
                anchors.fill: parent
                onClicked: page.clicks++
            }
        }
    }

    TestCase {
        name: "TestPage"
        when: windowShown

        function init() {
            failOnWarning(/TypeError/)
        }

        function areaOf(page) {
            return findChild(page.Window.contentItem, "fullscreenArea")
        }

        function test_fullscreen() {
            const page = createTemporaryObject(pageComponent, main)
            const area = areaOf(page)
            const hint = findChild(area, "headerHint")
            verify(!page.headerShown)
            compare(area.mapToItem(null, 0, 0), Qt.point(0, 0))
            compare(area.width, page.Window.width)
            compare(area.height, page.Window.height)
            verify(hint.visible)

            mouseDoubleClickSequence(area, 200, 400)
            verify(page.headerShown)
            compare(area.mapToItem(null, 0, 0), Qt.point(0, 100))
            compare(area.height, page.height)
            verify(!hint.visible)

            mouseDoubleClickSequence(area, 200, 400)
            verify(!page.headerShown)
            compare(area.height, page.Window.height)
            verify(hint.visible)
            // The hint goes away by itself
            tryVerify(function() { return !hint.visible }, 6000)
        }

        function test_contentGetsTaps() {
            const page = createTemporaryObject(pageComponent, main)
            const area = areaOf(page)
            mouseClick(area, 200, 50)
            compare(page.clicks, 1)
            verify(!page.headerShown)
            wait(Qt.styleHints.mouseDoubleClickInterval)
            mouseDoubleClickSequence(area, 200, 50)
            compare(page.clicks, 3)
            verify(page.headerShown)
        }

        function test_dragIsNoTap() {
            const page = createTemporaryObject(pageComponent, main)
            const area = areaOf(page)
            mouseDrag(area, 200, 400, 0, 100)
            mouseDrag(area, 200, 400, 0, 100)
            verify(!page.headerShown)
        }

        function test_hiddenPage() {
            const page = createTemporaryObject(pageComponent, main)
            const area = areaOf(page)
            verify(area.visible)
            page.visible = false
            verify(!area.visible)
        }
    }
}
