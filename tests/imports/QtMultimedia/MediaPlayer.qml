import QtQuick

Item {
    property url source
    property var audioOutput
    property bool playing: false
    objectName: "player"
    function play() { playing = true }
    function stop() { playing = false }
}
