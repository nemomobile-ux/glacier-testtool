import QtQuick
import QtTest
import "../src/qml/pages"

// Run: QT_QPA_PLATFORM=offscreen tst_qml -input tests/tst_sensorpages.qml (Qt Charts needs the QApplication)
// The test machine has no sensors, so every sensor page must say that its sensor is missing.
Item {
    id: main
    width: 400
    height: 800

    Component { id: accelerometerPage; AccelerometerPage { anchors.fill: parent } }
    Component { id: compassPage; CompassPage { anchors.fill: parent } }
    Component { id: gyroscopePage; GyroscopePage { anchors.fill: parent } }
    Component { id: lightPage; LightPage { anchors.fill: parent } }
    Component { id: magnetometerPage; MagnetometerPage { anchors.fill: parent } }
    Component { id: orientationPage; OrientationPage { anchors.fill: parent } }
    Component { id: proximityPage; ProximityPage { anchors.fill: parent } }

    TestCase {
        name: "SensorPages"
        when: windowShown

        function test_missingSensor_data() {
            return [
                { tag: "accelerometer", page: accelerometerPage },
                { tag: "compass", page: compassPage },
                { tag: "gyroscope", page: gyroscopePage },
                { tag: "light", page: lightPage },
                { tag: "magnetometer", page: magnetometerPage },
                { tag: "orientation", page: orientationPage },
                { tag: "proximity", page: proximityPage }
            ]
        }

        function test_missingSensor(data) {
            const page = createTemporaryObject(data.page, main)
            const label = findChild(page, "sensorMissingLabel")
            verify(label !== null, "no sensorMissingLabel")
            tryVerify(function() { return label.visible && label.height > 0 })
        }
    }
}
