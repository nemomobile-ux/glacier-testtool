import QtQuick
import Nemo
import Nemo.Controls

// Like the hardware test of Sailfish OS: a finger traced along all edges of the screen passes the test
Page {
    id: touchTestPage

    property int columnsCount: 10
    readonly property int rowsCount: Math.max(3, Math.round(checkGrid.height / itemWidth))
    // Not rounded, so that the cells fill the whole page
    readonly property real itemWidth: Math.max(1, checkGrid.width / columnsCount)
    readonly property real itemHeight: checkGrid.height / rowsCount
    // Only the cells along the edges are tested
    readonly property int itemCount: 2 * columnsCount + 2 * (rowsCount - 2)

    property int checkedElements: 0

    signal passedTests(int num);

    function checkAt(x, y) {
        if (x < 0 || x >= checkGrid.width || y < 0 || y >= checkGrid.height) {
            return
        }
        const column = Math.floor(x / itemWidth)
        const row = Math.floor(y / itemHeight)
        const item = repeater.itemAt(row * columnsCount + column)
        if (item && item.onEdge && !item.checked) {
            item.checked = true
            checkedElements++
        }
    }

    // The page edges are the screen edges only without the header; a double tap shows it, with the back button
    headerShown: false
    headerTools: HeaderToolsLayout {
        title: qsTr("Touch test")
        showBackButton: true
    }

    Label {
        anchors.centerIn: parent
        width: parent.width - 2 * touchTestPage.itemWidth - 2 * Theme.itemSpacingLarge
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: qsTr("Trace all edges of the screen with a finger until every square is green.")
              + "\n\n" + qsTr("Double tap to show or hide the header.")
    }

    Grid{
        id: checkGrid
        anchors.fill: parent
        columns: columnsCount

        Repeater{
            id: repeater;
            model: columnsCount * rowsCount
            delegate: Rectangle{
                id: touchItem
                required property int index
                readonly property int column: index % touchTestPage.columnsCount
                readonly property int row: Math.floor(index / touchTestPage.columnsCount)
                readonly property bool onEdge: row === 0 || row === touchTestPage.rowsCount - 1
                                               || column === 0 || column === touchTestPage.columnsCount - 1
                property bool checked: false
                width: itemWidth
                height: itemHeight
                color: !onEdge ? "transparent" : checked ? "green" : "red"
                border.color: onEdge ? Theme.backgroundColor : "transparent"
                // Rotation changes the number of cells
                Component.onDestruction: if (checked) checkedElements--
            }
        }

    }

    MouseArea{
        anchors.fill: checkGrid
        // A finger along an edge from the left corner must not start the back gesture of the window
        preventStealing: true
        onPressed: function(mouse) {
            touchTestPage.checkAt(mouse.x, mouse.y)
        }
        onPositionChanged: function(mouse) {
            touchTestPage.checkAt(mouse.x, mouse.y)
        }
        onDoubleClicked: touchTestPage.headerShown = !touchTestPage.headerShown
    }


    onCheckedElementsChanged: {
        if(checkedElements == itemCount) {
            passedTests(1)
            main.pageStack.pop();
        }
    }
}
