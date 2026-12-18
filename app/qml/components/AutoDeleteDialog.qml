import QtQuick 2.9
import QtQuick.Controls 2.2
import "../stores"

PopupDialog {
    id: dialog
    property string chatId
    property string pending
    property int original: -1
    readonly property var times: [0, 86400, 604800, 2592000]
    title: i18n.tr("Auto-delete new messages")
    text: i18n.tr("This applies to everyone in the chat. Groups require permission to change chat info.")
    confirmButtonText: i18n.tr("Apply")
    Component.onCompleted: {
        setConfirmButtonEnabled(false)
        pending = Telegram.chats.features.requestFeature({"@type":"getChat", chat_id:Number(chatId)})
    }
    Connections {
        target: Telegram.chats.features
        onFeatureResult: {
            if (tag !== dialog.pending) return
            dialog.pending = ""
            if (result["@type"] !== "chat") return
            dialog.original = result.message_auto_delete_time || 0
            duration.currentIndex = dialog.times.indexOf(dialog.original)
        }
    }
    Label {
        visible: dialog.original > 0 && dialog.times.indexOf(dialog.original) < 0
        text: i18n.tr("Current setting in days") + " · " + dialog.original / 86400
    }
    ComboBox {
        id: duration
        width: parent.width
        enabled: dialog.original >= 0
        model: [i18n.tr("Off"), i18n.tr("1 day"), i18n.tr("1 week"), i18n.tr("30 days")]
        currentIndex: -1
        onActivated: dialog.setConfirmButtonEnabled(currentIndex >= 0 && dialog.times[currentIndex] !== dialog.original)
    }
    onConfirmed: {
        if (original >= 0 && duration.currentIndex >= 0)
            Telegram.chats.features.requestFeature({"@type":"setChatMessageAutoDeleteTime",
                chat_id:Number(chatId), message_auto_delete_time: times[duration.currentIndex]})
    }
}
