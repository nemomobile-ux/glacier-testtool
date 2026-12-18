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
}
