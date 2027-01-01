// SPDX-FileCopyrightText: 2027 Nemo Mobile contributors
// SPDX-License-Identifier: BSD-3-Clause
import QtQuick
import QtSensors
import Nemo
import Nemo.Controls

// Shown on a sensor test page when the device has no such sensor: the readings stay empty then
Label {
    property Sensor sensor

    objectName: "sensorMissingLabel"
    visible: sensor !== null && !sensor.connectedToBackend
    width: parent.width
    wrapMode: Text.Wrap
    color: Theme.accentColor
    text: qsTr("Sensor not found")
}
