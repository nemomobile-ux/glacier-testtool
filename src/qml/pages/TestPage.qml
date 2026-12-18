import QtQuick
import QtQuick.Controls
import Nemo
import Nemo.Controls

// A test runs fullscreen: its content covers the header and the main menu. A double tap shows or hides the header.
Page {
    id: testPage

    // The children of a test page go into the fullscreen area
    default property alias testContent: content.data
    property bool headerShown: false

    onHeaderShownChanged: {
        if (!headerShown) {
            hintTimer.restart()
        }
    }

    Item {
        id: fullscreenArea
        objectName: "fullscreenArea"
        // The parent of the page stack is the window content, which rotates with the screen
        parent: testPage.headerShown ? testPage
                                     : testPage.StackView.view ? testPage.StackView.view.parent
                                                               : testPage.Window.contentItem
        anchors.fill: parent
        z: 1000
        // Only the current page covers the window
        visible: testPage.visible

        Rectangle {
            anchors.fill: parent
            color: Theme.backgroundColor
        }

        Item {
            id: content
            anchors.fill: parent
        }

        // Above the content. A TapHandler would take the mouse press from the content, a PointHandler only watches.
        Item {
            anchors.fill: parent

            PointHandler {
                property real lastTapTime: 0

                onActiveChanged: {
                    const dragDistance = Qt.styleHints.startDragDistance
                    if (active || Math.abs(point.position.x - point.pressPosition.x) > dragDistance
                            || Math.abs(point.position.y - point.pressPosition.y) > dragDistance) {
                        return
                    }
                    const now = Date.now()
                    if (now - lastTapTime < Qt.styleHints.mouseDoubleClickInterval) {
                        testPage.headerShown = !testPage.headerShown
                        lastTapTime = 0
                    } else {
                        lastTapTime = now
                    }
                }
            }
        }

        Rectangle {
            objectName: "headerHint"
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
                bottomMargin: Theme.itemHeightExtraLarge
            }
            width: hintLabel.width + 2 * Theme.itemSpacingLarge
            height: hintLabel.implicitHeight + 2 * Theme.itemSpacingMedium
            radius: height / 2
            color: Theme.backgroundColor
            border.color: Theme.accentColor
            border.width: Theme.itemSpacingExtraSmall / 2
            visible: !testPage.headerShown && hintTimer.running

            Label {
                id: hintLabel
                anchors.centerIn: parent
                width: Math.min(implicitWidth, fullscreenArea.width - 4 * Theme.itemSpacingLarge)
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: qsTr("Double tap to show the header")
            }
        }

        Timer {
            id: hintTimer
            interval: 4000
            running: true
        }
    }
}
