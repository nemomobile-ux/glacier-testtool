import QtQuick
import Nemo
import Nemo.Controls
import QtFeedback

TestPage {
    id: page

    property int passedNumber: hapticalCheckbox.checked ? 1 : 0

    signal passedTests(int num);
    onPassedNumberChanged: {
        passedTests(passedNumber)
        if (passedNumber == 1) {
            main.pageStack.pop();
        }
    }


    headerTools: HeaderToolsLayout {
        title: qsTr("Vibrations")
        showBackButton: true
    }

    Column {
        width: parent.width;
        anchors.margins: Theme.itemSpacingMedium
        spacing: Theme.itemSpacingSmall

        Button {
            text: qsTr("test")
            onClicked: {
                rumbleEffect.start();  // plays a rumble effect
            }
        }

        Label {
            id: nameLabel
            width: parent.width;
            wrapMode: Text.Wrap
        }

        Label {
            id: validLabel
            width: parent.width;
            wrapMode: Text.Wrap

        }

        Label {
            text: act.enabled ? qsTr("Enabled") : qsTr("Disabled")
            width: parent.width;
            wrapMode: Text.Wrap
        }


        Label {
            id: stateLabel
            width: parent.width;
            wrapMode: Text.Wrap

        }


        CheckBox {
            width: parent.width;

            id: hapticalCheckbox
            text: qsTr("Have you had some feedback?")
        }
    }


    HapticsEffect {
        id: rumbleEffect
        attackIntensity: 0.0
        attackTime: 50
        intensity: 1.0
        duration: 500
        fadeTime: 50
        fadeIntensity: 0.0

    }

    Actuator {
        id:act
    }

    // The actuator does not signal changes of these properties, so a binding would not work
    Timer {
        interval: 200
        running: page.visible && Qt.application.active
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            nameLabel.text = act.name
            validLabel.text = act.valid ? qsTr("Valid") : qsTr("Invalid")
            stateLabel.text = act.state === Actuator.Busy
                    ? qsTr("Busy")
                    : act.state === Actuator.Ready ? qsTr("Ready") : qsTr("Unknown")
        }
    }


}
