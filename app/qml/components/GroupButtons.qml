import QtQuick 2.9
import QtQuick.Controls 2.2
import Lomiri.Components.Popups 1.3 as Popups
import "../stores"
Column {
    id: panel
    property var sourceMessage
    property string pending
    property string answer
    function web(link) { return !!link && /^https?:\/\/[^\s/]+(\/[^\s]*)?$/i.test(link) }
    function ask(link) {
        if (web(link)) Popups.PopupUtils.open(confirmLink, panel, {url:link})
    }
    Component {
        id: confirmLink
        PopupDialog {
            property string url
            title: i18n.tr("Open website?")
            Label { width: parent.width; textFormat: Text.PlainText; wrapMode: Text.WrapAnywhere; text: url }
            onConfirmed: Qt.openUrlExternally(url)
        }
    }
    Connections {
        target: Telegram.chats.features
        onFeatureResult: {
            if (tag !== panel.pending || !panel.sourceMessage) return
            panel.pending = ""
            if (result["@type"] !== "callbackQueryAnswer") return
            panel.answer = result.text || ""
            panel.ask(result.url)
        }
    }
    Repeater {
        model: panel.sourceMessage ? panel.sourceMessage.buttonRows : []
        delegate: Row {
            width: panel.width
            property var buttons: modelData
            Repeater {
                model: parent.buttons
                delegate: Button {
                    width: panel.width / parent.buttons.length
                    text: modelData.label
                    enabled: !panel.pending && (modelData.payload !== undefined || panel.web(modelData.link))
                    onClicked: {
                        if (modelData.link) panel.ask(modelData.link)
                        else panel.pending = Telegram.chats.features.requestFeature({
                            "@type":"getCallbackQueryAnswer", chat_id:Number(panel.sourceMessage.chatId),
                            message_id:Number(panel.sourceMessage.id),
                            payload:{"@type":"callbackQueryPayloadData",data:modelData.payload}
                        })
                    }
                }
            }
        }
    }
    Label { text: panel.answer; visible: !!text; textFormat: Text.PlainText; width: parent.width; wrapMode: Text.Wrap }
}
