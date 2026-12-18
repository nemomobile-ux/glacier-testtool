import QtQuick
import Nemo
import Nemo.Controls

TestPage {
    id: displayPage

    readonly property list<color> testColors: ["white", "black", "red", "green", "blue"]
    readonly property int grayCount: 16
    // -1: not started, testColors.length: the shades of gray
    property int step: -1
    property bool finished: false

    signal passedTests(int num)

    function nextStep() {
        if (step < testColors.length) {
            step++
        } else {
            step = -1
            finished = true
        }
    }

    headerTools: HeaderToolsLayout {
        title: qsTr("Display")
        showBackButton: true
    }

    Column {
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            margins: Theme.itemSpacingLarge
        }
        spacing: Theme.itemSpacingLarge

        Label {
            width: parent.width
            wrapMode: Text.Wrap
            text: displayPage.finished
                  ? qsTr("Were all colors even, and could you tell the 16 shades of gray apart?")
                  : qsTr("Tap through five colors and 16 shades of gray. Look for dead pixels, spots, and stripes.")
        }

        Button {
            objectName: "startButton"
            width: parent.width
            text: displayPage.finished ? qsTr("Show again") : qsTr("Start")
            onClicked: displayPage.nextStep()
        }

        Button {
            objectName: "passButton"
            width: parent.width
            visible: displayPage.finished
            primary: true
            text: qsTr("Yes")
            onClicked: {
                displayPage.passedTests(1)
                main.pageStack.pop()
            }
        }

        Button {
            objectName: "failButton"
            width: parent.width
            visible: displayPage.finished
            text: qsTr("No")
            onClicked: {
                displayPage.passedTests(0)
                main.pageStack.pop()
            }
        }
    }

    // Child of the window, so that it covers the header too
    Rectangle {
        id: colorArea
        objectName: "colorArea"
        parent: displayPage.Window.contentItem
        anchors.fill: parent
        z: 1000
        visible: displayPage.step >= 0
        color: visible && displayPage.step < displayPage.testColors.length
               ? displayPage.testColors[displayPage.step] : "black"

        Column {
            anchors.fill: parent
            visible: displayPage.step === displayPage.testColors.length

            Repeater {
                model: displayPage.grayCount

                delegate: Rectangle {
                    required property int index

                    width: parent.width
                    height: parent.height / displayPage.grayCount
                    color: Qt.hsla(0, 0, index / (displayPage.grayCount - 1), 1)
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: displayPage.nextStep()
        }
    }
}
