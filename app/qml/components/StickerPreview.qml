import QtQuick 2.0
import QtQuick.Shapes 1.12
import QTelegram 1.0
import QLottieFrameProvider 1.0
import QtQuick.Controls.Suru 2.2

Item {
    id: stickerPreview

    layer.enabled: true
    layer.samples: 4

    property QTdFile thumbnailFile
    property QTdFile stickerFile
    property string outlinePath
    property double originalWidth
    property double originalHeight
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
            thumbnailLoader.item && thumbnailLoader.item.reload();
            outline.opacity = 0;
        }
    }

    Connections {
        target: stickerFile
        onFileChanged: {
            thumbnailLoader.item && thumbnailLoader.item.reload();
            outline.opacity = 0;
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
            sourceSize.width: originalWidth
            sourceSize.height: originalHeight
            asynchronous: true
            anchors.centerIn: parent

            function reload() {
                source = "";
                source = localFileSource;
            }
        }
    }

    Shape {
        id: outline
        opacity: outlinePath !== "" && (!hasLocalFile || !hasLocalStickerFile) ? 1 : 0
        Behavior on opacity {
            NumberAnimation  { duration: 300; easing.type: Easing.InOutBounce }
        }
        anchors {
            centerIn: parent
            topMargin: stickerPreview.topMargin
            bottomMargin: stickerPreview.bottomMargin
            leftMargin: stickerPreview.leftMargin
            rightMargin: stickerPreview.rightMargin
        }

        width: originalWidth || 1
        height: originalHeight || 1
        scale: (parent.width - stickerPreview.leftMargin - stickerPreview.rightMargin) / (originalWidth || 1)

        ShapePath {
            strokeColor: "#3B3B3B"
            strokeWidth: 1 / parent.scale * 20
            fillColor: "#888888"
            capStyle: ShapePath.RoundCap

            PathSvg {
                path: outlinePath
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