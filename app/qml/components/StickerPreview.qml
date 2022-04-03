import QtQuick 2.0
import QTelegram 1.0
import QLottieFrameProvider 1.0

Item {
    id: stickerPreview

    property QTdFile thumbnailFile
    property QTdFile stickerFile
    property bool isAnimated: false
    property double topMargin
    property double bottomMargin
    property double leftMargin
    property double rightMargin

    signal clicked()

    property QTdLocalFile localFile: thumbnailFile && thumbnailFile.local
    property QTdLocalFile localStickerFile: stickerFile && stickerFile.local

    property bool hasLocalFile: localFile && localFile.path !== ""
    property bool hasLocalStickerFile: localStickerFile && localStickerFile.path !== ""

    property bool isThumbnailAnimated: isAnimated || (hasLocalStickerFile && localStickerFile.path.endsWith('.tgs'))

    property string localFileSource: (hasLocalStickerFile || hasLocalFile)
        ? isThumbnailAnimated 
            ? `file://${hasLocalStickerFile && localStickerFile.path || localFile.path}`
            : "image://photo/" + localFile.path
        : ""

    anchors.fill: parent

    Connections {
        target: thumbnailFile
        onFileChanged: {
            thumbnailLoader.item.reload();
        }
    }

    Connections {
        target: stickerFile
        onFileChanged: {
            thumbnailLoader.item.reload();
        }
    }

    Component.onCompleted: {
        if (localFile.canBeDownloaded && !localFile.isDownloadingCompleted) {
            thumbnailFile.downloadFile();
        }
        if (localStickerFile && localStickerFile.canBeDownloaded && !localStickerFile.isDownloadingCompleted) {
            stickerFile.downloadFile();
        }
    }

    Image {
        source: hasLocalFile && isAnimated ? localFileSource : ""
        sourceSize.width: stickerPreview.width
        sourceSize.height: stickerPreview.height
        asynchronous: true
        anchors.fill: parent
    }

    Loader {
        id: thumbnailLoader
        sourceComponent: isThumbnailAnimated ? thumbnailAnimated : thumbnailStatic
        anchors {
            fill: parent
            topMargin: stickerPreview.topMargin
            bottomMargin: stickerPreview.bottomMargin
            leftMargin: stickerPreview.leftMargin
            rightMargin: stickerPreview.rightMargin
        }
    }

    Component {
        id: thumbnailAnimated
        LottieAnimation {
            source: isThumbnailAnimated ? localFileSource : ""
            anchors.fill: parent
            play: true

            function reload() {
                source = "";
                source = localFileSource;
                play = true
            }
        }
    }

    Component {
        id: thumbnailStatic

        Image {
            source: !isThumbnailAnimated ? localFileSource : ""
            sourceSize.width: stickerPreview.width
            sourceSize.height: stickerPreview.height
            asynchronous: true
            anchors.fill: parent

            function reload() {
                source = "";
                source = localFileSource;
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            stickerPreview.clicked();
        }
    }
}