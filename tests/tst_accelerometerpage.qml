import QtQuick
import QtTest
import Nemo
import "../src/qml/pages"

// Run: QT_QPA_PLATFORM=offscreen tst_qml -input tests/tst_accelerometerpage.qml (Qt Charts needs the QApplication)
Item {
    id: main
    width: 400
    height: 800

    Component {
        id: accelerometerComponent
        AccelerometerPage { anchors.fill: parent }
    }

    TestCase {
        name: "AccelerometerPage"
        when: windowShown

        // The readings and the results keep a margin from the edges of the page, as on the other test pages
        function test_margins() {
            const page = createTemporaryObject(accelerometerComponent, main)
            waitForRendering(page)
            const label = findChild(page, "readingLabel")
            const row = findChild(page, "xAxisRow")
            const labelPosition = label.mapToItem(page, 0, 0)
            verify(labelPosition.x >= Theme.itemSpacingSmall, "left margin " + labelPosition.x)
            verify(labelPosition.y >= Theme.itemSpacingSmall, "top margin " + labelPosition.y)
            verify(page.width - labelPosition.x - label.width >= Theme.itemSpacingSmall, "right margin")
            compare(row.mapToItem(page, 0, 0).x, labelPosition.x)
        }

        // The chart has the colors of the theme, not the white of the default chart theme
        function test_chartColors() {
            const page = createTemporaryObject(accelerometerComponent, main)
            const chart = findChild(page, "chart")
            const axis = chart.axisX(chart.series(0))
            verify(Qt.colorEqual(chart.backgroundColor, Theme.backgroundColor), String(chart.backgroundColor))
            verify(Qt.colorEqual(chart.titleColor, Theme.textColor), String(chart.titleColor))
            verify(Qt.colorEqual(chart.legend.labelColor, Theme.textColor), String(chart.legend.labelColor))
            verify(Qt.colorEqual(axis.labelsColor, Theme.textColor), String(axis.labelsColor))
            verify(Qt.colorEqual(axis.gridLineColor, Theme.fillColor), String(axis.gridLineColor))
        }
    }
}
