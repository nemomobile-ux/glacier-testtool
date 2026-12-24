import QtQuick
import QtTest

// Run: QT_QPA_PLATFORM=offscreen qmltestrunner -input tests/tst_mainwindow.qml
TestCase {
    name: "MainWindow"

    function test_startsWithoutTest() {
        const component = Qt.createComponent("../src/qml/glacier-testtool.qml")
        compare(component.status, Component.Ready, component.errorString())
        const window = createTemporaryObject(component, null)
        verify(window)
        // No test page is open, so no test runs beside the test list
        compare(window.pageStack.depth, 1)
        verify(!window.pageStack.currentItem.hasOwnProperty("passedTests"))
    }

    function test_edgeTraceKeepsTest_data() {
        return [
            {tag: "portrait", width: 400, height: 800},
            {tag: "landscape", width: 800, height: 400}
        ]
    }

    // A finger along the bottom edge from the left corner checks the cells; the back gesture of the window does not
    // take the drag and leave the touch test
    function test_edgeTraceKeepsTest(data) {
        const component = Qt.createComponent("../src/qml/glacier-testtool.qml")
        compare(component.status, Component.Ready, component.errorString())
        const window = createTemporaryObject(component, null, {width: data.width, height: data.height, visible: true})
        verify(window)
        const menu = findChild(window, "testList")
        tryVerify(function() { return findChild(menu, "pages/TouchPage.qml") !== null })
        menu.testSelected("pages/TouchPage.qml")
        tryCompare(window.pageStack, "depth", 2)
        tryCompare(window.pageStack, "busy", false)
        const page = window.pageStack.currentItem

        const bottom = page.height - 2
        mousePress(page, 2, bottom)
        const steps = 50
        for (let i = 0; i <= steps; i++) {
            mouseMove(page, 2 + (page.width - 4) * i / steps, bottom, 10, Qt.LeftButton)
        }
        mouseRelease(page, page.width - 2, bottom)
        // The back gesture would move the page away and pop it after the release
        wait(1000)
        compare(window.pageStack.depth, 2)
        compare(page.x, 0)
        compare(page.checkedElements, page.columnsCount)
    }

    // The menu marks the row of the open test and clears the mark on the way back to the first page
    function test_menuMarksOpenTest() {
        const component = Qt.createComponent("../src/qml/glacier-testtool.qml")
        compare(component.status, Component.Ready, component.errorString())
        const window = createTemporaryObject(component, null, {width: 1280, height: 800, visible: true})
        verify(window)
        const menu = findChild(window, "testList")
        verify(menu)
        tryVerify(function() { return findChild(menu, "pages/VolumePage.qml") !== null })
        const row = findChild(menu, "pages/VolumePage.qml")
        verify(!row.selected)

        menu.testSelected("pages/VolumePage.qml")
        tryCompare(window.pageStack, "depth", 2)
        verify(row.selected)
        verify(!findChild(menu, "pages/AudioPage.qml").selected)

        window.pageStack.pop()
        tryCompare(window.pageStack, "depth", 1)
        verify(!row.selected)
    }

    function test_touchTestIsFullscreen_data() {
        // In landscape the test list is beside the page, the test covers it too
        return [
            {tag: "portrait", width: 400, height: 800},
            {tag: "landscape", width: 800, height: 400}
        ]
    }

    // The touch test checks the edges of the screen, so its page covers the whole window
    function test_touchTestIsFullscreen(data) {
        const component = Qt.createComponent("../src/qml/glacier-testtool.qml")
        compare(component.status, Component.Ready, component.errorString())
        const window = createTemporaryObject(component, null, {width: data.width, height: data.height, visible: true})
        verify(window)
        const menu = findChild(window, "testList")
        tryVerify(function() { return findChild(menu, "pages/TouchPage.qml") !== null })

        menu.testSelected("pages/TouchPage.qml")
        tryCompare(window.pageStack, "depth", 2)
        tryCompare(window.pageStack, "busy", false)
        const page = window.pageStack.currentItem
        verify(page.hasOwnProperty("checkedElements"))
        compare(page.mapToItem(null, 0, 0), Qt.point(0, 0))
        compare(page.width, data.width)
        compare(page.height, data.height)

        // A double tap in the middle shows the header with the back button, another one hides it
        mouseDoubleClickSequence(page, page.width / 2, page.height / 2)
        tryVerify(function() { return page.width * page.height < data.width * data.height })
        mouseDoubleClickSequence(page, page.width / 2, page.height / 2)
        tryCompare(page, "height", data.height)
        compare(page.checkedElements, 0)

        // Other tests keep the header
        menu.testSelected("pages/AudioPage.qml")
        tryCompare(window.pageStack, "busy", false)
        const other = window.pageStack.currentItem
        verify(!other.hasOwnProperty("checkedElements"))
        verify(other.width * other.height < data.width * data.height)
    }
}
