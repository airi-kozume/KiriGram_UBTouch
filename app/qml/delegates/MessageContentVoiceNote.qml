import QtQuick 2.9
import QtQuick.Layouts 1.3
import QtQuick.Controls 2.2
import QtQuick.Controls.Suru 2.2
import Lomiri.Components 1.3 as UITK
import QtMultimedia 5.8
import QTelegram 1.0
import QuickFlux 1.1
import "../actions"
import "../components"

MessageContentBase {
    property QTdMessageVoiceNote voiceNote: message.content
    property QTdLocalFile voiceLocal: voiceNote.voiceNote.voice.local
    property url localFileSource: voiceNote && voiceLocal.path ? Qt.resolvedUrl("file://" + voiceLocal.path) : ""

    Item {
        id: voiceNoteContainer
        width: maximumAvailableContentWidth
        height:fileIcon.height
        Item {
            id: fileIcon
            width: units.gu(7)
            height: units.gu(7)
            anchors.rightMargin: Suru.units.gu(2)
            UITK.Icon {
                id: playIcon
                visible: voiceLocal.isDownloadingCompleted
                name: "media-playback-start"
                anchors.fill: parent
            }
            UITK.Icon {
                visible: !voiceLocal.isDownloadingCompleted && !voiceLocal.isDownloadingActive
                source: "qrc:/qml/icons/download.svg"
                anchors.fill: parent
            }
            BusyPercentageIndicator {
                visible: voiceLocal.isDownloadingActive
                anchors.fill: parent
                running: !voiceLocal.isDownloadingCompleted
                percentage: parseInt(voiceLocal.downloadedSize) / parseInt(voiceNote.voiceNote.voice.size) * 100
            }
        }

        ProgressBar {
            id: progressBar
            height: contentHeight
            width: parent.width - fileIcon.width
            anchors{
                left: fileIcon.right
                right: parent.right
                top: parent.top
                topMargin: Suru.units.gu(1)
                leftMargin: Suru.units.gu(2)
            }
            value: Math.max(audioPlayer.position/audioPlayer.duration, 0.0)
            visible: audioPlayer.isPlaying
        }

        TextEdit {
            id:infoLabel
            height: contentHeight
            width: parent.width - fileIcon.width
            wrapMode: TextEdit.WrapAtWordBoundaryOrAnywhere
            anchors{
                left: fileIcon.right
                right: parent.right
                top: progressBar.bottom
                topMargin: Suru.units.gu(1)
                leftMargin: Suru.units.gu(2)
            }
            text: i18n.tr("Voice note") + " " + voiceNote.voiceNote.qmlDuration
            color: Suru.foregroundColor
        }

        MediaPlayer {
            id: audioPlayer
            property bool isPlaying: playbackState === MediaPlayer.PlayingState
            autoLoad: false
            autoPlay: false
            source: localFileSource
            onStopped: playIcon.name = "media-playback-start"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (voiceLocal.canBeDownloaded && !voiceLocal.isDownloadingCompleted) {
                    voiceNote.voiceNote.voice.downloadFile();
                }
                if(voiceLocal.isDownloadingCompleted){
                    messageContentOpening()
                    if (audioPlayer.isPlaying) {
                        audioPlayer.pause()
                        playIcon.name = "media-playback-start"
                    } else {
                        audioPlayer.play();
                        playIcon.name = "media-playback-pause"
                    }
                }
            }
        }
    }

    FormattedText {
        anchors {
            top: voiceNoteContainer.bottom
            topMargin: message.isOutgoing ? Suru.units.dp(10) : Suru.units.dp(5)
        }

        formattedText: voiceNote.caption
        maximumWidth: maximumAvailableContentWidth
        isPreview: message.isCollapsed
        visible: voiceNote.caption
    }
}
