import QtQuick
import Nemo
import Nemo.Controls

// One layer of a test, such as the hardware or a service, with its own result
Column {
    id: layerRow

    property string title
    property string description
    // -1: not tested, 0: failed, 1: passed
    property int result: -1
    // Text of the button that starts the test, empty for a layer that is tested without it
    property string actionText
    // The user decides: shows the buttons for the answer
    property bool asking: false

    signal started()
    signal answered(bool passed)

    spacing: Theme.itemSpacingSmall

    Row {
        width: parent.width
        spacing: Theme.itemSpacingLarge

        NemoIcon {
            id: resultIcon
            width: Theme.itemHeightSmall
            height: width
            source: layerRow.result === 1 ? "image://theme/check"
                                          : layerRow.result === 0 ? "image://theme/times" : "image://theme/minus"
        }

        Column {
            width: parent.width - resultIcon.width - parent.spacing

            Label {
                width: parent.width
                wrapMode: Text.Wrap
                text: layerRow.title
            }

            Label {
                width: parent.width
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                visible: text !== ""
                text: layerRow.description
            }
        }
    }

    Button {
        objectName: "startButton"
        width: parent.width
        visible: layerRow.actionText !== ""
        text: layerRow.actionText
        onClicked: layerRow.started()
    }

    Row {
        width: parent.width
        visible: layerRow.asking

        Button {
            objectName: "noButton"
            width: parent.width / 2
            text: qsTr("No")
            onClicked: layerRow.answered(false)
        }

        Button {
            objectName: "yesButton"
            width: parent.width / 2
            primary: true
            text: qsTr("Yes")
            onClicked: layerRow.answered(true)
        }
    }
}
