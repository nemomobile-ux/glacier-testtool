import QtQuick
import Nemo
import Nemo.Controls

TestPage {
    id: multiTouchPage

    property int mostFingers: 0

    signal passedTests(int num)

    headerTools: HeaderToolsLayout {
        title: qsTr("Multi-touch")
        showBackButton: true
    }

    Label {
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            margins: Theme.itemSpacingLarge
        }
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: qsTr("Touch the screen with two or more fingers. A circle follows each finger.")
              + "\n\n" + qsTr("Fingers now: %1, most at once: %2").arg(touchArea.points.length).arg(multiTouchPage.mostFingers)
    }

    MultiPointTouchArea {
        id: touchArea

        // Positions of the fingers that touch the screen now
        property var points: []

        anchors.fill: parent
        minimumTouchPoints: 1
        maximumTouchPoints: 10

        onTouchUpdated: function(touchPoints) {
            const positions = []
            for (let i = 0; i < touchPoints.length; i++) {
                positions.push(Qt.point(touchPoints[i].x, touchPoints[i].y))
            }
            points = positions
            if (positions.length > multiTouchPage.mostFingers) {
                multiTouchPage.mostFingers = positions.length
                if (positions.length === 2) {
                    multiTouchPage.passedTests(1)
                }
            }
        }
    }

    Repeater {
        model: touchArea.points.length

        delegate: Rectangle {
            required property int index

            objectName: "finger" + index
            width: Theme.itemHeightExtraLarge * 1.5
            height: width
            radius: width / 2
            color: "transparent"
            border.color: Theme.accentColor
            border.width: Theme.itemSpacingExtraSmall
            x: index < touchArea.points.length ? touchArea.points[index].x - width / 2 : 0
            y: index < touchArea.points.length ? touchArea.points[index].y - height / 2 : 0
        }
    }
}
