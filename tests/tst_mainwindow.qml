import QtQuick
import QtTest

// Run: QT_QPA_PLATFORM=offscreen qmltestrunner -input tests/tst_mainwindow.qml
TestCase {
    name: "MainWindow"
    when: windowShown

    function createWindow(width, height) {
        const component = Qt.createComponent("../src/qml/glacier-testtool.qml")
        compare(component.status, Component.Ready, component.errorString())
        const window = createTemporaryObject(component, null, {width: width, height: height, visible: true})
        verify(window)
        waitForRendering(window.contentItem)
        return window
    }

    function test_startsWithoutTest() {
        const window = createWindow(400, 800)
        // No test page is open, so no test runs beside the test list
        compare(window.pageStack.depth, 1)
        verify(!window.pageStack.currentItem.hasOwnProperty("passedTests"))
    }

    function test_testIsFullscreen_data() {
        // In landscape the test list is beside the page, the test covers it too
        return [
            {tag: "portrait", width: 400, height: 800},
            {tag: "landscape", width: 800, height: 400}
        ]
    }

    function test_testIsFullscreen(data) {
        const window = createWindow(data.width, data.height)
        window.pageStack.push(Qt.resolvedUrl("../src/qml/pages/TouchPage.qml"))
        tryCompare(window.pageStack, "busy", false)
        const page = window.pageStack.currentItem
        verify(page.hasOwnProperty("passedTests"))
        const area = findChild(window.contentItem, "fullscreenArea")
        compare(area.width, data.width)
        compare(area.height, data.height)
        compare(area.mapToItem(null, 0, 0), Qt.point(0, 0))

        mouseDoubleClickSequence(area, data.width / 2, data.height / 2)
        verify(page.headerShown)
        verify(area.width * area.height < data.width * data.height)
    }
}
