import QtQuick

Item {
    property url source
    property var audioOutput
    property bool playing: false
    property string errorString
    objectName: "player"
    function play() { playing = true }
    function stop() { playing = false }
}
