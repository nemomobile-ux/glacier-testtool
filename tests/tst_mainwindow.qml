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
        verify(!findChild(menu, "pages/HapticsPage.qml").selected)

        window.pageStack.pop()
        tryCompare(window.pageStack, "depth", 1)
        verify(!row.selected)
    }
}
