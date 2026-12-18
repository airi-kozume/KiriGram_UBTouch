import QtQuick 2.9
import QtQuick.Controls 2.2
import "../stores"

Column {
    id: root
    property var destination
    property string pending
    property var cursor: null
    property var choices: []
    property string selected: ""
    function load() {
        if (!destination || pending) return
        pending = Telegram.chats.features.requestFeature({
            "@type":"getForumTopics", chat_id:Number(destination.id), query:"", limit:50,
            offset_date:cursor ? cursor.next_offset_date : 0,
            offset_message_id:cursor ? cursor.next_offset_message_id : 0,
            offset_message_thread_id:cursor ? cursor.next_offset_message_thread_id : 0
        })
    }
    Component.onCompleted: load()
    Connections {
        target: Telegram.chats.features
        onFeatureResult: {
            if (tag !== root.pending || !root.destination) return
            root.pending = ""
            if (result["@type"] !== "forumTopics") return
            var rows = root.choices.slice()
            ;(result.topics || []).forEach(function(row) {
                var info = row.info
                if (!info || !info.message_thread_id || info.is_hidden ||
                    (info.is_closed && !info.is_outgoing && !root.destination.canManageTopics)) return
                var thread = String(info.message_thread_id)
                if (!rows.some(function(t) { return t.thread === thread }))
                    rows.push({name:info.name, thread:thread})
            })
            root.choices = rows
            root.cursor = result.next_offset_message_thread_id &&
                (!root.cursor || root.cursor.next_offset_message_thread_id !== result.next_offset_message_thread_id)
                ? result : null
            picker.currentIndex = -1
            root.selected = ""
        }
    }
    Label { text: i18n.tr("Select a destination topic") }
    ComboBox {
        id: picker
        width: parent.width
        textRole: "name"
        model: root.choices
        currentIndex: -1
        enabled: !root.pending
        onActivated: root.selected = root.choices[currentIndex].thread
    }
    BusyIndicator { running: !!root.pending; visible: running }
    Button {
        visible: !root.pending && (!!root.cursor || !root.choices.length)
        text: root.cursor ? i18n.tr("More topics") : i18n.tr("Retry")
        onClicked: root.load()
    }
}
