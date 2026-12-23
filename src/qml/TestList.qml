import QtCore
import QtQuick
import Nemo
import Nemo.Controls

// The main menu: all tests in groups, each with its last result. The results stay after a restart.
ListView {
    id: testListView

    property int revision: 0
    // The test page that is open beside or above the menu; its row is marked
    property string openPageUrl: ""

    signal testSelected(string pageUrl)

    // Number of passed parts, -1 for a test that did not run yet
    function result(pageUrl) {
        return Number(settings.value(pageUrl, -1))
    }

    function storeResult(pageUrl, passed) {
        settings.setValue(pageUrl, passed)
        revision++
    }

    function clearResults() {
        for (let i = 0; i < testModel.count; i++) {
            settings.setValue(testModel.get(i).pageUrl, -1)
        }
        revision++
    }

    Settings {
        id: settings
        category: "results"
    }

    model: ListModel {
        id: testModel

        ListElement {
            group: qsTr("Screen")
            name: qsTr("Display")
            total: 1
            pageUrl: "pages/DisplayPage.qml"
        }
        ListElement {
            group: qsTr("Screen")
            name: qsTr("Touch test")
            total: 1
            pageUrl: "pages/TouchPage.qml"
        }
        ListElement {
            group: qsTr("Screen")
            name: qsTr("Multi-touch")
            total: 1
            pageUrl: "pages/MultiTouchPage.qml"
        }
        ListElement {
            group: qsTr("Sensors")
            name: qsTr("Accelerometers")
            total: 5
            pageUrl: "pages/AccelerometerPage.qml"
        }
        ListElement {
            group: qsTr("Sensors")
            name: qsTr("Gyroscope")
            total: 1
            pageUrl: "pages/GyroscopePage.qml"
        }
        ListElement {
            group: qsTr("Sensors")
            name: qsTr("Orientation sensor")
            total: 6
            pageUrl: "pages/OrientationPage.qml"
        }
        ListElement {
            group: qsTr("Sensors")
            name: qsTr("Compass")
            total: 1
            pageUrl: "pages/CompassPage.qml"
        }
        ListElement {
            group: qsTr("Sensors")
            name: qsTr("Magnetometer")
            total: 1
            pageUrl: "pages/MagnetometerPage.qml"
        }
        ListElement {
            group: qsTr("Sensors")
            name: qsTr("Ambient Light")
            total: 1
            pageUrl: "pages/LightPage.qml"
        }
        ListElement {
            group: qsTr("Sensors")
            name: qsTr("Proximity")
            total: 2
            pageUrl: "pages/ProximityPage.qml"
        }
        ListElement {
            group: qsTr("Sound and vibration")
            name: qsTr("Audio")
            total: 1
            pageUrl: "pages/AudioPage.qml"
        }
        ListElement {
            group: qsTr("Sound and vibration")
            name: qsTr("Microphone")
            total: 1
            pageUrl: "pages/MicrophonePage.qml"
        }
        ListElement {
            group: qsTr("Sound and vibration")
            name: qsTr("Volume buttons")
            total: 4
            pageUrl: "pages/VolumePage.qml"
        }
        ListElement {
            group: qsTr("Sound and vibration")
            name: qsTr("Ringing")
            total: 4
            pageUrl: "pages/RingingPage.qml"
        }
        ListElement {
            group: qsTr("Sound and vibration")
            name: qsTr("Haptics")
            total: 1
            pageUrl: "pages/HapticsPage.qml"
        }
        ListElement {
            group: qsTr("Sound and vibration")
            name: qsTr("Non graphical feedback")
            total: 1
            pageUrl: "pages/NgfPage.qml"
        }
    }

    section.property: "group"

    delegate: ListViewItemWithActions {
        // The revision makes the binding run again after a change
        readonly property int passed: testListView.revision >= 0 ? testListView.result(pageUrl) : -1

        objectName: pageUrl
        icon: passed === total ? "image://theme/check"
                               : passed === -1 ? "image://theme/minus" : "image://theme/times"
        width: testListView.width
        label: name
        selected: pageUrl === testListView.openPageUrl
        description: passed === -1 ? qsTr("Not tested") : qsTr("passed %1 of %2").arg(passed).arg(total)
        onClicked: testListView.testSelected(pageUrl)
    }

    footer: Button {
        objectName: "clearButton"
        width: testListView.width
        text: qsTr("Clear results")
        onClicked: testListView.clearResults()
    }
}
