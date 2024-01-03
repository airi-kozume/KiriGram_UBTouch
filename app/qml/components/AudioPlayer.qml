import QtQuick 2.12
import QtMultimedia 5.12

MediaPlayer {
    id: audioPlayer

    property bool isPlaying: playbackState === MediaPlayer.PlayingState
    property bool isPaused: playbackState === MediaPlayer.PausedState
    property var queue: []
    property var currentPlaying
    property var stoppedHandlerCode: function () {};

    signal stoppedAudio(var audio)
    signal pausedAudio(var audio)
    signal playedAudio(var audio)

    onStopped: stoppedHandlerCode()

    function enqueue(audio) {
        if (queue.some(a => a.index === audio.index)) {
          return
        }
        queue.push(audio)
        queue.sort(function(a, b) {
            return a.index - b.index
        })
    }

    function playAudio(audio) {
        if (isPlaying && currentPlaying != -1) {
            if (currentPlaying == audio.index) {
                audioPlayer.pause()
                pausedAudio(currentPlaying)
                return
            } else {
                audioPlayer.stoppedHandlerCode = function() {}
                audioPlayer.stop()
                stoppedAudio(currentPlaying)
            }
        }
        if (isPaused) {
            if (currentPlaying == audio.index) {
                audioPlayer.play()
                playedAudio(currentPlaying)
                return
            } else {
                audioPlayer.stoppedHandlerCode = function() {}
                audioPlayer.stop()
                stoppedAudio(currentPlaying)
            }
        }
        for (let i = 0; i < queue.length; i++) {
            if (audio.index == queue[i].index ) {
                audioPlayer.source = audio.localFileSource
                currentPlaying = audio.index
                audioPlayer.play()
                playedAudio(currentPlaying)
                const next = (i < queue.length - 1) ? queue[i+1] : null
                audioPlayer.stoppedHandlerCode = function() {
                    stoppedAudio(currentPlaying)
                    currentPlaying = -1
                    if (next) {
                        playAudio(next)
                    }
                }
                break
            }
        }
    }
}
