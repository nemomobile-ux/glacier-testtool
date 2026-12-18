import QtQuick

Item {
    property string event
    property bool connected: true
    property bool playing: false
    objectName: "feedback"
    function play() { playing = true }
    function stop() { playing = false }
}
