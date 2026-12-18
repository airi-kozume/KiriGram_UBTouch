import QtQuick 2.9
import QtQuick.Controls 2.2
import Lomiri.Components 1.3 as UITK
import Lomiri.Components.Popups 1.3 as Popups
import "../actions"
import "../components"
import "../stores"
import "../components/ChatFeatures.js" as Features

Page {
    id: page
    property bool devices: false
    property var sessions: []
    property string pending: ""
    property string operation
    property string notice
    property var policy: null
    property var peers: []
    property var selectedPeer: null
    readonly property double peerId: selectedPeer ? Number(selectedPeer.id) : 0
    readonly property bool changedPeer: !!peerId && exception.currentIndex >= 0 &&
        exception.currentIndex !== Features.exceptionMode(policy,peerId)
    function choosePeer(peer) {
        selectedPeer = peer
        exception.currentIndex = Features.exceptionMode(policy,peerId)
    }
    readonly property var settings: ["ShowStatus", "ShowProfilePhoto", "ShowPhoneNumber",
                                    "ShowLinkInForwardedMessages", "AllowChatInvites", "AllowCalls"]
    readonly property var labels: [i18n.tr("Everybody"), i18n.tr("My contacts"), i18n.tr("Nobody")]
    readonly property var setting: ({"@type": "userPrivacySetting" + settings[category.currentIndex]})
    function request(op, data) {
        operation = op
        notice = ""
        pending = Telegram.chats.features.requestFeature(data)
    }
    function reload() {
        policy = null
        choosePeer(null)
        if (devices) request("devices", {"@type": "getActiveSessions"})
        else request("privacy", {"@type": "getUserPrivacySettingRules", setting: setting})
    }
    Component.onCompleted: reload()
    Connections {
        target: Telegram.chats.features
        onFeatureResult: {
            if (tag !== page.pending) return
            page.pending = ""
            if (result["@type"] === "error") {
                page.notice = result.message
            } else if (page.operation === "devices") {
                page.sessions = result.sessions || []
            } else if (page.operation === "saved") {
                page.reload()
            } else {
                var fresh = Features.privacy(result.rules || [])
                if (!fresh) {
                    page.policy = null
                    page.notice = i18n.tr("Custom rules cannot be edited here.")
                } else if (page.operation === "verify" && JSON.stringify(fresh) === JSON.stringify(page.policy)) {
                    page.request("saved", {"@type": "setUserPrivacySettingRules", setting: page.setting,
                                           rules: Features.policyRules(Features.changeException(fresh,page.peerId,exception.currentIndex), audience.currentIndex)})
                } else {
                    if (page.operation === "verify") page.notice = i18n.tr("Rules changed. Review them again.")
                    page.policy = fresh
                    page.peers = Telegram.chats.features.privacyPeers()
                    page.choosePeer(null)
                    audience.currentIndex = fresh.base
                }
            }
        }
    }
    header: UITK.PageHeader {
        title: page.devices ? i18n.tr("Devices") : i18n.tr("Privacy")
        leadingActionBar.actions: [BackAction {
            enableShortcut: pageStack.currentItem === page
            onTriggered: AppActions.view.popFromStack()
        }]
    }
    Component {
        id: confirm
        PopupDialog {
            property string sessionId: ""
            title: !page.devices ? i18n.tr("Change privacy setting?") :
                   sessionId ? i18n.tr("Sign out this device?") : i18n.tr("Sign out all other devices?")
            text: page.devices ? i18n.tr("This phone will stay signed in.") :
                  category.currentText + " — " + audience.currentText +
                  (page.changedPeer ? "\n" + page.selectedPeer.name.replace(/[<>]/g,"") + " — " + exception.currentText : "")
            confirmButtonText: page.devices ? i18n.tr("Sign out") : i18n.tr("Apply")
            onConfirmed: {
                if (!page.devices) page.request("verify", {"@type":"getUserPrivacySettingRules", setting: page.setting})
                else if (sessionId) page.request("saved", {"@type":"terminateSession", session_id: sessionId})
                else page.request("saved", {"@type":"terminateAllOtherSessions"})
            }
        }
    }
    Flickable {
        anchors.fill: parent
        anchors.margins: units.gu(2)
        contentHeight: body.height
        clip: true
        Column {
            id: body
            width: parent.width
            spacing: units.gu(2)
            enabled: !page.pending
            BusyIndicator { running: !!page.pending; visible: running }
            Label { width: parent.width; visible: !!text; text: page.notice; textFormat: Text.PlainText; wrapMode: Text.Wrap }
            Column {
                width: parent.width
                visible: !page.devices
                spacing: units.gu(1)
                ComboBox {
                    id: category
                    width: parent.width
                    model: [i18n.tr("Last seen"), i18n.tr("Profile photo"), i18n.tr("Phone number"),
                            i18n.tr("Link in forwards"), i18n.tr("Group invites"), i18n.tr("Calls")]
                    onActivated: page.reload()
                }
                Label { text: i18n.tr("Default audience") }
                ComboBox {
                    id: audience
                    width: parent.width
                    enabled: !!page.policy
                    model: page.labels
                    currentIndex: -1
                }
                Label {
                    width: parent.width
                    visible: page.policy && page.policy.exceptions.length > 0
                    text: i18n.tr("Existing exceptions are kept unless you change them.")
                    wrapMode: Text.Wrap
                }
                Label { text: i18n.tr("Exceptions for a person or group"); visible: !!page.policy }
                TextField {
                    id: search
                    width: parent.width
                    visible: !!page.policy
                    placeholderText: i18n.tr("Filter loaded chats")
                    onTextChanged: page.choosePeer(null)
                }
                ComboBox {
                    id: peer
                    visible: !!page.policy
                    width: parent.width
                    textRole: "name"
                    model: page.peers.filter(function(p) {
                        return p.name.toLowerCase().indexOf(search.text.toLowerCase()) >= 0
                    })
                    currentIndex: -1
                    displayText: page.selectedPeer ? page.selectedPeer.name : i18n.tr("Choose a chat")
                    onActivated: page.choosePeer(model[currentIndex])
                }
                ComboBox {
                    id: exception
                    visible: !!page.selectedPeer
                    width: parent.width
                    model: [i18n.tr("No exception"),i18n.tr("Always allow"),i18n.tr("Never allow")]
                }
                Label {
                    width: parent.width
                    wrapMode: Text.Wrap
                    visible: page.peerId < 0
                    text: i18n.tr("This exception applies to every member of the group.")
                }
                Button {
                    text: i18n.tr("Apply")
                    enabled: !!page.policy && audience.currentIndex >= 0 && (audience.currentIndex !== page.policy.base || page.changedPeer)
                    onClicked: Popups.PopupUtils.open(confirm, page)
                }
            }
            Repeater {
                model: page.sessions
                delegate: Column {
                    width: body.width
                    Label {
                        width: parent.width
                        textFormat: Text.PlainText
                        font.bold: true
                        wrapMode: Text.Wrap
                        text: modelData.application_name + " · " + modelData.device_model
                    }
                    Label {
                        width: parent.width
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        text: modelData.is_current ? i18n.tr("This device") :
                              modelData.country + " · " + Qt.formatDateTime(new Date(modelData.last_active_date * 1000))
                    }
                    Button {
                        visible: !modelData.is_current && !!modelData.id
                        text: i18n.tr("Sign out")
                        onClicked: Popups.PopupUtils.open(confirm, page, {sessionId: String(modelData.id)})
                    }
                }
            }
            Button {
                visible: page.devices && page.sessions.length > 1
                text: i18n.tr("Sign out all other devices")
                onClicked: Popups.PopupUtils.open(confirm, page)
            }
            Button { text: i18n.tr("Refresh"); onClicked: page.reload() }
        }
    }
}
