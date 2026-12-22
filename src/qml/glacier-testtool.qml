import QtQuick
import QtQuick.Window
import Nemo
import Nemo.Controls

ApplicationWindow {
    id: main
    // No test runs at start: in landscape this page is beside the test list
    initialPage: Page {
        headerTools: HeaderToolsLayout {
            title: qsTr("Hardware test")
        }

        Label {
            anchors.centerIn: parent
            width: parent.width - Theme.itemSpacingLarge * 2
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: qsTr("Select a test")
        }
    }

    mainMenu: TestList {
        id: testList
        objectName: "testList"

        onTestSelected: function(pageUrl) {
            // Beside an open test (landscape) the menu switches the test instead of stacking pages
            var itemPage
            if (main.pageStack.depth > 1) {
                itemPage = main.pageStack.replace(Qt.resolvedUrl(pageUrl))
            } else {
                itemPage = main.pageStack.push(Qt.resolvedUrl(pageUrl))
            }
            itemPage.passedTests.connect(function(num) {
                testList.storeResult(pageUrl, num)
            })
            testList.openPageUrl = pageUrl
        }

        Connections {
            target: main.pageStack
            function onDepthChanged() {
                // Back on the first page: no test is open
                if (main.pageStack.depth === 1) {
                    testList.openPageUrl = ""
                }
            }
        }
    }
}
