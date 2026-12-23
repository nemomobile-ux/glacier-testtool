import QtQuick

// A recorder that works: record() and stop() change the state at once. A test sets error and recorderState to fail.
Item {
    enum RecorderState { StoppedState, RecordingState, PausedState }
    enum Error { NoError, ResourceError, FormatError, OutOfSpaceError, LocationNotWriteable }

    property url outputLocation
    property url actualLocation
    property int recorderState: MediaRecorder.StoppedState
    property int error: MediaRecorder.NoError
    property string errorString

    signal errorOccurred(int error, string errorString)

    function record() {
        actualLocation = outputLocation + ".m4a"
        recorderState = MediaRecorder.RecordingState
    }
    function stop() {
        recorderState = MediaRecorder.StoppedState
    }
}
