import QtQuick 2.12
import QtQuick.Layouts 1.3
import QtQuick.Controls 2.2
import QtQuick.Controls.Suru 2.2
import Lomiri.Components 1.3 as UITK
import QtMultimedia 5.12
import QTelegram 1.0
import QuickFlux 1.1
import "../actions"
import "../components"

MessageContentBase {
    property int index: -1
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
            width: parent.width - fileIcon.width
            anchors{
                left: fileIcon.right
                right: parent.right
                top: parent.top
                topMargin: Suru.units.gu(1)
                leftMargin: Suru.units.gu(2)
            }
            value: audioPlayer.position / audioPlayer.duration
            visible: false
        }

        TextEdit {
            id:infoLabel
            height: contentHeight
            width: parent.width - fileIcon.width
            wrapMode: TextEdit.WrapAtWordBoundaryOrAnywhere
            anchors {
                left: fileIcon.right
                right: parent.right
                top: progressBar.bottom
                topMargin: Suru.units.gu(1)
                leftMargin: Suru.units.gu(2)
            }
            text: i18n.tr("Voice note") + " " + voiceNote.voiceNote.qmlDuration
            color: Suru.foregroundColor
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                 playTimer.restart()
            }
        }

        Timer {
            id: playTimer
            interval: 500
            triggeredOnStart: true
            onTriggered: {
                if (voiceLocal.isDownloadingCompleted) {
                    playTimer.stop()
                    messageContentOpening()
                    audioPlayer.playAudio({
                        "localFileSource": localFileSource,
                        "id": message.rawId,
                        "index": index
                    })
                }
            }
        }

        Component.onCompleted: {
            if (voiceLocal.canBeDownloaded && !voiceLocal.isDownloadingCompleted) {
                voiceNote.voiceNote.voice.downloadFile();
            } else {
                audioPlayer.enqueue({
                    "localFileSource": localFileSource,
                    "id": message.rawId,
                    "index": index
                })
            }
        }

        Connections {
            target: voiceNote.voiceNote.voice
            onFileChanged: {
                if (localFileSource === "") {
                    return;
                }
                audioPlayer.enqueue({
                    "localFileSource": localFileSource,
                    "id": message.rawId,
                    "index": index
                })
            }
        }

        Connections {
            target: audioPlayer
            onPlayedAudio: {
                if (audio === message.rawId) {
                    playIcon.name = "media-playback-pause"
                    progressBar.visible = true
                }
            }
            onPausedAudio: {
                if (audio === message.rawId) {
                    playIcon.name = "media-playback-start"
                }
            }
            onStoppedAudio: {
                if (audio === message.rawId) {
                    playIcon.name = "media-playback-start"
                    progressBar.visible = false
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
