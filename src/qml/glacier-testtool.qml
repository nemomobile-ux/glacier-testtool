import QtQuick
import QtQuick.Window
import Nemo.Controls

import "pages"

ApplicationWindow {
    id: main
    initialPage: AccelerometerPage{}

    mainMenu: TestList {
        id: testList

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
        }
    }
}
