import QtQuick 2.9
import QtQuick.Controls 2.2
import Lomiri.Components.Popups 1.3 as Popups
import "../stores"
import "ChatFeatures.js" as Features

Popups.Dialog {
    id: picker
    property string chatId
    property string messageId
    property var info
    property string pending
    property var available: ({})
    readonly property var choices: Features.reactions(info ? info.reactions : [], available)
    title: i18n.tr("React")
    Component.onCompleted: pending = Telegram.chats.features.requestFeature({
        "@type": "getMessageAvailableReactions", chat_id: Number(chatId),
        message_id: Number(messageId), row_size: 5
    })
    Connections {
        target: Telegram.chats.features
        onFeatureResult: {
            if (tag === picker.pending) {
                picker.pending = ""
                picker.available = result
            }
        }
    }
    BusyIndicator { running: !!picker.pending; visible: running }
    Label {
        visible: !picker.pending && !picker.choices.length
        text: i18n.tr("No emoji reactions available")
        wrapMode: Text.Wrap
    }
    GridView {
        id: grid
        clip: true
        model: picker.choices
        height: Math.min(4, Math.ceil(count / 5)) * cellHeight
        cellWidth: width / 5
        cellHeight: units.gu(5)
        delegate: Button {
            width: grid.cellWidth
            height: grid.cellHeight
            text: modelData.emoji
            font.pixelSize: units.gu(2.5)
            highlighted: modelData.chosen
            onClicked: {
                Telegram.chats.features.requestFeature(Features.reactionRequest(
                    picker.chatId, picker.messageId, modelData))
                Popups.PopupUtils.close(picker)
            }
        }
    }
    Button {
        text: i18n.tr("Cancel")
        onClicked: Popups.PopupUtils.close(picker)
    }
}
