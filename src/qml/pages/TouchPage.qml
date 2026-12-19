import QtQuick
import Nemo
import Nemo.Controls

TestPage {
    id: touchTestPage

    property int columnsCount: 20
    readonly property int rowsCount: Math.max(1, Math.round(checkGrid.height / itemWidth))
    // Not rounded, so that the cells fill the whole page
    readonly property real itemWidth: Math.max(1, checkGrid.width / columnsCount)
    readonly property real itemHeight: checkGrid.height / rowsCount
    readonly property int itemCount: columnsCount * rowsCount

    property int checkedElements: 0

    signal passedTests(int num);

    headerTools: HeaderToolsLayout {
        title: qsTr("Touch test")
        showBackButton: true
    }

    Grid{
        id: checkGrid
        anchors.fill: parent
        columns: columnsCount

        Repeater{
            id: repeater;
            model: itemCount
            delegate: Rectangle{
                id: touchItem
                property bool checked: false
                width: itemWidth
                height: itemHeight
                color: checked ? "green" : "red"
                // Rotation changes the number of cells
                Component.onDestruction: if (checked) checkedElements--
            }
        }

    }

    MouseArea{
        anchors.fill: checkGrid
        onPositionChanged: function(mouse) {

            if ((mouse.x >= width) || (mouse.x < 0)) {
                return;
            }
            if ((mouse.y >= height) || (mouse.y < 0)) {
                return;
            }

            var coordX = parseInt(mouse.x / itemWidth)
            var coordY = parseInt(mouse.y / itemHeight)

            var item = repeater.itemAt(coordY * columnsCount + coordX)
            if (item && !item.checked) {
                item.checked = true;
                checkedElements++
            }
        }
    }


    onCheckedElementsChanged: {
        if(checkedElements == itemCount) {
            passedTests(1)
            main.pageStack.pop();
        }
    }
}
