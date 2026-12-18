import QtQuick 2.12
import QtQuick.Layouts 1.3
import QtQuick.Controls 2.5
import QtQuick.Controls.Suru 2.2
import Lomiri.Components 1.3 as UITK
import Lomiri.Components.Popups 1.3 as UITK_Popups
import Lomiri.Content 1.1 as ContentHub
import QuickFlux 1.1
import QTelegram 1.0
import QtFeedback 5.0
import Qt.labs.platform 1.1
import QtSystemInfo 5.0
import "../components"
import "../actions"
import "../delegates"
import "../stores"
import "pageutils.js" as PageUtils

Page {
    id: messageListPage
    property QTdChat currentChat: Telegram.chats.currentChat
    readonly property var forumModel: Telegram.chats.messageListController
    readonly property bool forumChat: !!(currentChat && currentChat.isSuperGroup && currentChat.isForum)
    readonly property bool browsingTopics: forumChat && !forumModel.topicName
    property string pendingMessage: ""
    property string wantedTopic: ""
    function routeNotification() {
        var target = Telegram.chats.notificationTarget
        if (!forumChat || !target || target.chat !== currentChat.id || !messageListPage.visible) return
        Telegram.chats.notificationTarget = null
        if (entry.text.length || d.chatState !== ChatState.Default || importInProgress) return
        wantedTopic = ""
        pendingMessage = Telegram.chats.features.requestFeature({"@type":"getMessage",
            chat_id:Number(target.chat), message_id:Number(target.message)})
    }
    function findTopic() {
        if (!wantedTopic || !browsingTopics || forumModel.fetchingTopics || forumModel.topicError) return
        for (var i = 0; i < forumModel.topics.length; ++i) {
            var t = forumModel.topics[i]
            if (t.thread === wantedTopic || (wantedTopic === "0" && t.general)) {
                wantedTopic = ""
                forumModel.selectTopic(i)
                return
            }
        }
        if (forumModel.moreTopics) forumModel.fetchTopics(true)
        else wantedTopic = ""
    }
    Connections {
        target: Telegram.chats
        onNotificationTargetChanged: Qt.callLater(messageListPage.routeNotification)
    }
    Connections {
        target: Telegram.chats.features
        onFeatureResult: {
            if (!pendingMessage || tag !== pendingMessage) return
            pendingMessage = ""
            if (!forumChat || result["@type"] !== "message" || String(result.chat_id) !== currentChat.id ||
                entry.text.length || d.chatState !== ChatState.Default || importInProgress) return
            wantedTopic = String(result.message_thread_id || 0)
            if (!browsingTopics) forumModel.fetchTopics(false)
            else findTopic()
        }
    }
    Component.onCompleted: Qt.callLater(routeNotification)
    onVisibleChanged: if (visible) Qt.callLater(routeNotification)
    onForumChatChanged: {
        if (forumChat) Qt.callLater(function() {
            routeNotification()
            if (browsingTopics && !forumModel.fetchingTopics && !forumModel.topics.length)
                forumModel.fetchTopics(false)
        })
    }
    property var draftReplyId: !forumChat && currentChat.draftMessage ? currentChat.draftMessage.replyToMessageId : 0
    property int currentMessageIndex: currentChat.currentMessageIndex
    property var locationWaitDialog: null
    property bool importInProgress: false
    property var importFileStatus: new Map()
    property int currentFoundMessageIndex: -1
    property string currentSearchText: ""
    property bool movingToNextSearchResult: false
    Suru.highlightType: Suru.PositiveHighlight
    StackView.onRemoved: AppActions.chat.closeCurrentChat()

    states: [
        State {
            name: "default"
            PropertyChanges {
                target: messageListPage
                header: userHeader
            }
            PropertyChanges {
                target: searchHeader
                visible: false
            }
            PropertyChanges {
                target: userHeader
                visible: true
            }
        },
        State {
            name: "search"
            PropertyChanges {
                target: messageListPage
                header: searchHeader
            }
            PropertyChanges {
                target: searchHeader
                visible: true
            }
            PropertyChanges {
                target: userHeader
                visible: false
            }
        }
    ]
    header: userHeader

    UITK.PageHeader {
        id: searchHeader
        visible: false

        function clearSearchResult(searchText) {
            currentChat.foundMessages = [];
            currentFoundMessageIndex = -1;
            currentSearchText = searchText;
            searchCounter.updateCounter();
        }

        leadingActionBar.actions: [
            UITK.Action {
                iconName: "back"
                text: i18n.tr("Back")
                shortcut: visible ? "Esc" : undefined
                onTriggered: {
                    searchField.text = "";
                    searchHeader.clearSearchResult("");
                    messageListPage.state = "default";
                }
            }
        ]
        trailingActionBar.actions: [
            UITK.Action {
                objectName: "previousFoundMessage"
                iconName: "up"
                text: i18n.tr("Up")
                enabled: !movingToNextSearchResult && currentChat.foundMessages && currentChat.foundMessages.length > 0
                    && (currentFoundMessageIndex + 1 < currentChat.foundMessages.length ||
                        (currentChat.nextFromMessageId && currentChat.nextFromMessageId !== "0"))
                onTriggered: {
                    movingToNextSearchResult = true;
                    if (currentChat.foundMessages.length === currentFoundMessageIndex + 1) {
                        AppActions.chat.searchChatMessages(currentChat.id, searchField.text, currentChat.nextFromMessageId);
                    } else {
                        currentFoundMessageIndex++;
                        searchCounter.updateCounter();
                        AppActions.chat.jumpToMessage(currentChat.foundMessages[currentFoundMessageIndex], true);
                    }
                }
            },
            UITK.Action {
                objectName: "nextFoundMessage"
                iconName: "down"
                text: i18n.tr("Down")
                enabled: !movingToNextSearchResult && currentChat.foundMessages &&
                    currentChat.foundMessages.length > 0 && currentFoundMessageIndex > 0
                onTriggered: {
                    movingToNextSearchResult = true;
                    currentFoundMessageIndex--;
                    searchCounter.updateCounter();
                    AppActions.chat.jumpToMessage(currentChat.foundMessages[currentFoundMessageIndex], true);
                }
            }
        ]
        title: ""
        contents: UITK.TextField {
            id: searchField
            objectName: "searchField"
            anchors {
                top: parent.top
                topMargin: units.gu(1)
                left: parent.left
                right: parent.right
                rightMargin: units.gu(1)
            }
            inputMethodHints: Qt.ImhNoPredictiveText
            placeholderText: i18n.tr("Search...")
            hasClearButton: true
            onAccepted: {
                if (text !== "" && text !== currentSearchText) {
                    searchHeader.clearSearchResult(text);
                    AppActions.chat.searchChatMessages(currentChat.id, text, "0");
                }
            }
            onTextChanged: {
                if (text === "") {
                    // Clear search results when clear button is pressed
                    searchHeader.clearSearchResult("");
                }
            }
            secondaryItem: [
                UITK.Label {
                    id: searchCounter
                    fontSizeMode: Text.VerticalFit
                    horizontalAlignment: Text.AlignHCenter

                    function updateCounter() {
                        if (currentFoundMessageIndex < 0 || currentChat.foundMessagesTotalCount < 1) {
                            searchCounter.text = "";
                        } else {
                            searchCounter.text = currentFoundMessageIndex + 1 + "/" + currentChat.foundMessagesTotalCount;
                        }
                    }
                }
            ]
        }

        Rectangle {
            // helper item to position the search counter label since trailing action bar width can't be used directly
            id: positionAnchor
            color: "transparent"
            width: (parent.width - (searchField.x + searchField.width))/2 + units.gu(2.4)
            anchors.right: parent.right
        }
    }

    UITK.PageHeader {
        id: userHeader
        title: forumModel.topicName || (currentChat ? currentChat.title : "")
        Suru.highlightType: Suru.PositiveHighlight
        subtitle: {
            if (Telegram.chats && currentChat) {
                if (currentChat.action != "")
                    return currentChat.action;
                if (currentChat.isGroup || currentChat.isChannel) {
                    var memberCountInfo = i18n.tr("%1 member", "%1 members", currentChat.memberCount).arg(currentChat.memberCount);
                    if (currentChat.onlineMemberCount > 0) {
                        memberCountInfo += i18n.tr(", %1 online", ", %1 online", currentChat.onlineMemberCount).arg(currentChat.onlineMemberCount);
                    }
                    return memberCountInfo;
                }
                return currentChat.chatType.user.statusString
            }
            return "";
        }
        leadingActionBar.actions: [
            BackAction {
                enableShortcut: pageStack.currentItem == messageListPage
                onTriggered: {
                    if (forumChat && !browsingTopics) {
                        if (entry.text.length || d.chatState !== ChatState.Default || importInProgress) {
                            AppActions.view.showError(i18n.tr("Topics"), i18n.tr("Finish or clear your message before switching topics."), "")
                            return
                        }
                        forumModel.fetchTopics(false)
                        return
                    }
                    if (!forumChat) entry.saveDraft()
                    AppActions.view.popFromStack()
                }
            }
        ]
        trailingActionBar.actions: [
            UITK.Action {
                objectName: "topicsAction"
                visible: browsingTopics
                iconName: "reload"
                text: i18n.tr("Refresh topics")
                onTriggered: forumModel.fetchTopics(false)
            },
            UITK.Action {
                objectName: "searchAction"
                visible: !browsingTopics
                iconName: "search"
                text: i18n.tr("Search")
                shortcut: "Ctrl+F"
                onTriggered: {
                    messageListPage.state = "search";
                    searchField.forceActiveFocus()
                }
            }
        ]
        contents: Item {
            anchors.fill: parent

            GenericPhoto {
                id: avatar

                anchors {
                    verticalCenter: parent.verticalCenter
                    leftMargin: units.dp(4)
                }
                height: units.gu(5)
                width: height
                photoPath: currentChat.smallPhotoPath
                initials: currentChat.initials
                avatarColor: currentChat.avatarColor(currentChat.rawId)
                myself: currentChat.isMyself
            }

            UITK.Icon {
                id: secret_chat_icon
                visible: Telegram.chats.currentChat.isSecret
                name: "network-secure"
                anchors {
                    top: parent.top
                    left: avatar.right
                    topMargin: units.dp(5)
                    bottomMargin: units.dp(5)
                    bottom: titleText.bottom
                }
                width: height
            }
            Label {
                id: titleText
                anchors {
                    top: parent.top
                    left: secret_chat_icon.visible ? secret_chat_icon.right : avatar.right
                    leftMargin: units.gu(1)
                    right: parent.right
                }
                verticalAlignment: Text.AlignVCenter

                font.pixelSize: FontUtils.sizeToPixels("large")
                elide: Text.ElideRight
                wrapMode: Text.WrapAnywhere
                maximumLineCount: 1
                text: header.title.length === 0 ? i18n.tr("Telegram") : header.title

                state: header.subtitle.length > 0 ? "subtitle" : "default"
                states: [
                    State {
                        name: "default"
                        AnchorChanges {
                            target: titleText
                            anchors.verticalCenter: titleText.parent.verticalCenter
                        }
                        PropertyChanges {
                            target: titleText
                            height: titleText.implicitHeight
                            anchors.topMargin: units.gu(0.7)
                        }
                    },
                    State {
                        name: "subtitle"
                        PropertyChanges {
                            target: titleText
                            height: titleText.parent.height / 2
                            anchors.topMargin: units.gu(0.35)
                        }
                    }
                ]

                transitions: [
                    Transition {
                        AnchorAnimation {
                            duration: UITK.LomiriAnimation.FastDuration
                        }
                    }
                ]
            }

            Label {
                id: subtitleText
                anchors {
                    left: avatar.right
                    leftMargin: units.gu(1)
                    bottom: parent.bottom
                    bottomMargin: units.gu(0.15)
                }
                verticalAlignment: Text.AlignVCenter
                height: parent.height / 2
                width: parent.width

                elide: Text.ElideRight
                wrapMode: Text.WordWrap
                maximumLineCount: 1
                text: header.subtitle
                color: header.isOnline ? theme.palette.normal.focus : theme.palette.normal.backgroundTertiaryText

                Connections {
                    target: header
                    onSubtitleChanged: {
                        subtitleText.opacity = 0;
                        subtitleText.text = "";
                        subtitleTextTimer.start();
                    }
                }

                Timer {
                    id: subtitleTextTimer
                    interval: UITK.LomiriAnimation.FastDuration
                    onTriggered: {
                        subtitleText.text = header.subtitle;
                        subtitleText.opacity = 1;
                    }
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: UITK.LomiriAnimation.FastDuration
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    mouse.accepted = true;
                    currentChat.isPrivate ? AppActions.user.showUserInfo(currentChat.chatType.user, currentChat) : AppActions.chat.viewGroupInfo(currentChat)
                }
            }
        }
        UITK.StyleHints {
            backgroundColor: dumb_color.color
        }
        Item {
            id: dumb_color
            Suru.highlightType: Suru.PositiveHighlight
            property color color: currentChat.isSecret ? Qt.tint(Suru.backgroundColor, Qt.rgba(Suru.highlightColor.r, Suru.highlightColor.g, Suru.highlightColor.b, 0.4)) : "transparent"
        }
    }

    WaitingBar {
        id: waitingBar
        connectionState: Telegram.connections.connectionState
        z: 10
    }

    FlyingButton {
        onClicked: AppActions.chat.jumpToLastWithCitationStack()
        iconName: "toolkit_chevron-down_3gu"
        anchors.bottom: infoBox.enabled ? infoBox.top : msgListLayout.bottom
        visibleState: (msgList.visibleArea.yPosition < 1.0 - msgList.visibleArea.heightRatio - 0.01 && !attach_panel_object.visible) || Telegram.chats.citationStack.length > 0
    }

    ColumnLayout {
        id: msgListLayout
        anchors {
            left: parent.left
            top: parent.top
            right: parent.right
            bottom: writableChatInfo.visible ? writableChatInfo.top : input.top
        }

        EmbeddedNotification {
            id: chatActionBar
            Layout.preferredHeight: implicitHeight
            Layout.fillWidth: true
            displayText: {
                if (!currentChat.chatActionBar || !currentChat.chatActionBar.type) {
                    return "";
                }
                switch(currentChat.chatActionBar.type) {
                    case QTdObject.CHAT_ACTIONBAR_ADDCONTACT:
                        return i18n.tr("Unknown contact");
                    case QTdObject.CHAT_ACTIONBAR_REPORTADDBLOCK:
                    case QTdObject.CHAT_ACTIONBAR_REPORTSPAM:
                        return i18n.tr("You were added to an unknown chat");
                    case QTdObject.CHAT_ACTIONBAR_REPORTUNRELATEDLOCATION:
                        return i18n.tr("You were added to a location based supergroup");
                    default:
                        return "";
                }
            }
            primaryActionText: {
                if (!currentChat.chatActionBar || !currentChat.chatActionBar.type) {
                    return "";
                }
                switch(currentChat.chatActionBar.type) {
                    case QTdObject.CHAT_ACTIONBAR_ADDCONTACT:
                        return i18n.tr("Add to contacts");
                    case QTdObject.CHAT_ACTIONBAR_REPORTADDBLOCK:
                        return i18n.tr("Report/block user");
                    case QTdObject.CHAT_ACTIONBAR_REPORTSPAM:
                        return i18n.tr("Report spam and leave");
                    case QTdObject.CHAT_ACTIONBAR_REPORTUNRELATEDLOCATION:
                        return i18n.tr("Report and leave");
                    default:
                        return "???";
                }
            }
            onPrimaryActionTriggered: {
                if (!currentChat.chatActionBar || !currentChat.chatActionBar.type) {
                    return;
                }
                let reason;
                switch(currentChat.chatActionBar.type) {
                    case QTdObject.CHAT_ACTIONBAR_ADDCONTACT:
                        AppActions.user.addContact("", currentChat.user.firstName, currentChat.user.lastName, currentChat.user.id)
                        return dismissed();
                    case QTdObject.CHAT_ACTIONBAR_REPORTADDBLOCK:
                        return UITK_Popups.PopupUtils.open("qrc:/components/BlockChatDialog.qml", chatActionBar, {chat: Telegram.chats.chat, callback: function() {dismissed();}})
                    case QTdObject.CHAT_ACTIONBAR_REPORTSPAM:
                        reason = QTdChatReportReason.ChatReportReasonSpam
                        break;
                    case QTdObject.CHAT_ACTIONBAR_REPORTUNRELATEDLOCATION:
                        reason = QTdChatReportReason.chatReportReasonUnrelatedLocation
                }
                AppActions.chat.reportChat(currentChat.id, reason, "")
                AppActions.view.popFromStack()
                AppActions.chat.leaveChat(currentChat.id)
            }
            negativeAction: {
                if (!currentChat.chatActionBar || !currentChat.chatActionBar.type) {
                    return false;
                }
                switch(currentChat.chatActionBar.type) {
                    case QTdObject.CHAT_ACTIONBAR_REPORTSPAM:
                    case QTdObject.CHAT_ACTIONBAR_REPORTADDBLOCK:
                    case QTdObject.CHAT_ACTIONBAR_REPORTUNRELATEDLOCATION:
                        return true;
                    default:
                        return false;
                }
            }
            secondaryActionText: {
                if (!currentChat.chatActionBar || !currentChat.chatActionBar.type) {
                    return "";
                }
                switch(currentChat.chatActionBar.type) {
                    case QTdObject.CHAT_ACTIONBAR_REPORTADDBLOCK:
                        return i18n.tr("Add to contacts");
                    default:
                        return "";
                }
            }
            onSecondaryActionTriggered: {
                if (!currentChat.chatActionBar || !currentChat.chatActionBar.type) {
                    return;
                }
                switch(currentChat.chatActionBar.type) {
                    case QTdObject.CHAT_ACTIONBAR_REPORTADDBLOCK:
                        AppActions.user.addContact("", currentChat.user.firstName, currentChat.user.lastName, currentChat.user.id)
                        return dismissed();
                }
            }
            closeable: true
            visible: currentChat.hasChatActionBar && currentChat.chatActionBar &&
                    currentChat.chatActionBar.type != QTdObject.CHAT_ACTIONBAR_INVITEMEMBERS &&
                    currentChat.chatActionBar.type != QTdObject.CHAT_ACTIONBAR_JOINREQUEST &&
                    currentChat.chatActionBar.type != QTdObject.CHAT_ACTIONBAR_SHAREPHONENUMBER
            onDismissed: AppActions.chat.removeChatActionBar()
        }

        ScrollView {
            Layout.fillHeight: true
            Layout.fillWidth: true
            ListView {
                id: msgList
                clip: true
                anchors {
                    fill: parent
                    bottomMargin: Suru.units.gu(1)
                }

                // WORKAROUND: Fix for wrong grid unit size
                Component.onCompleted: root.flickable_responsive_scroll_fix(msgList)

                //highlightRangeMode: ListView.StrictlyEnforceRange
                highlightRangeMode: ListView.ApplyRange

                model: Telegram.chats.messageList
                verticalLayoutDirection: ListView.BottomToTop
                delegate: Component {
                    Loader {
                        id: loader
                        width: msgList.width
                        height: childrenRect.height
                        Component.onCompleted: setSource(delegateMap.findComponent(modelData.content.type), {
                            message: modelData,
                            chat: Telegram.chats.chat,
                            indicatorsEnabled: Telegram.settingsStore.indicators
                        })
                        asynchronous: false
                    }
                }

                visibleArea.onYPositionChanged: {
                    if (visibleArea.yPosition < 0.05 && model.count > 10) {
                        AppActions.chat.loadOlderMessages()
                    }

                    if (visibleArea.yPosition > 1 - visibleArea.heightRatio - 0.05 && model.count > 10) {
                        AppActions.chat.loadNewerMessages()
                    }
                    //when reaching the bottom of messages list, clear the citation stack
                    if ((visibleArea.yPosition === 1.0 - msgList.visibleArea.heightRatio) && model.count > 0 && (currentChat.lastMessage.id === model.get(0).id)) {
                        AppActions.chat.clearCitationStack()
                    }
                }
            }
        }
    }

    InputInfoBox {
        id: infoBox
        // Convenience properties
        readonly property bool editingMessage: d.chatState === ChatState.EditingMessage
        readonly property bool replyingToMessage: d.chatState === ChatState.ReplyingToMessage

        anchors {
            left: parent.left
            right: parent.right
            bottom: writableChatInfo.visible ? writableChatInfo.top : input.top
        }
        enabled: editingMessage || replyingToMessage
        editing: editingMessage
        message: d.messageOfInterest
        onCloseRequested: {
            if (editingMessage) {
                entry.text = "";
            }
            d.chatState = ChatState.Default
            d.messageOfInterest = null
        }
    }

    UITK.Label {
        id: writableChatInfo
        anchors {
            left: parent.left
            right: parent.right
            bottom: showKeyboardLoader.top
        }
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        height: entry.height + Suru.units.gu(2)
        visible: !currentChat.isWritable
        text: {
            if (currentChat.isChannel) {
                return i18n.tr("You are not allowed to post in this channel");
            } else if (currentChat.isSecret) {
                if (currentChat.isPending) {
                    return i18n.tr("Waiting for other party to accept the secret chat...");
                } else if (currentChat.isClosed) {
                    return i18n.tr("Secret chat has been closed");
                }
            } else if (currentChat.isGroup) {
                switch (currentChat.status.type) {
                    case QTdObject.CHAT_MEMBER_STATUS_CREATOR:
                    // if you are the creator and isWritable == false is because you left the group
                    case QTdObject.CHAT_MEMBER_STATUS_LEFT:
                        return i18n.tr("You left this group")
                        break
                    case QTdObject.CHAT_MEMBER_STATUS_BANNED:
                        return i18n.tr("You have been banned")
                        break
                    default:
                        return i18n.tr("You are not allowed to post in this group")
                        break
                }
            }
            return i18n.tr("You can't write here. Reason unkown")
        }
    }

    Button {
        id: unblockChatButton
        anchors {
            fill: input
            margins: Suru.units.gu(1)
        }
        visible: currentChat.isBlocked
        text: i18n.tr("Unblock")
        onClicked: AppActions.chat.toggleMessageSenderIsBlocked(currentChat.user.id, false, currentChat.isPrivate ? QTdMessageSender.User : QTdMessageSender.Chat)
    }

    Button {
        id: joinChatButton
        anchors {
            fill: input
            margins: Suru.units.gu(1)
        }
        visible: {
            if (currentChat.isGroup || currentChat.isChannel) {
                switch (currentChat.status.type) {
                    case QTdObject.CHAT_MEMBER_STATUS_CREATOR:
                        return !currentChat.status.isMember
                    case QTdObject.CHAT_MEMBER_STATUS_LEFT:
                        return true
                    default:
                        return false
                }
            }
            return false
        }
        text: i18n.tr("Join")
        onClicked: AppActions.chat.joinChat(currentChat.id)
    }

    AttachPanel {
        id: attach_panel_object
        anchors {
            right: parent.right
            left: parent.left
            bottom: input.top
        }

        function requestMedia(mediaType) {
            Qt.inputMethod.hide();
            mediaImporter.contentType = mediaType;
            mediaImporter.requestMedia();
        }

        function requestLocation() {
            UITK_Popups.PopupUtils.open(sendLocationConfirmationDialog)
        }

        onPhotoRequested: requestMedia(ContentHub.ContentType.Pictures)
        onDocumentRequested: requestMedia(ContentHub.ContentType.Documents)
        onVideoRequested: requestMedia(ContentHub.ContentType.Videos)
        onAudioRequested: requestMedia(ContentHub.ContentType.Music)
        onContactRequested: requestMedia(ContentHub.ContentType.Contacts)
        onLocationRequested: requestLocation()
    }

    StickerPanel {
        id: sticker_panel_object

        anchors {
            right: parent.right
            left: parent.left
            bottom: input.top
        }

        onSendStickerRequested: {
            if (infoBox.replyingToMessage) {
                AppActions.chat.sendSticker(sticker, d.messageOfInterest.id);
                d.chatState = ChatState.Default;
            } else {
                AppActions.chat.sendSticker(sticker, 0);
            }
            sticker_panel_object.close();
        }
    }

    Rectangle {
        id: input
        anchors {
            left: parent.left
            right: parent.right
            bottom: showKeyboardLoader.top
        }
        height: entry.height + Suru.units.gu(2)
        color: Suru.backgroundColor
        visible: currentChat.isWritable && !currentChat.isBlocked && !forumModel.topicClosed
        Rectangle {
            anchors {
                top: parent.top
                right: parent.right
                left: parent.left
            }
            height: Suru.units.dp(1)
            color: Suru.neutralColor
        }

        MediaImport {
            id: mediaImporter

            onMediaReceived: {
                importInProgress = true;
                importFileStatus.clear();
                const fileNames = [];
                const replyId = d.messageOfInterest ? d.messageOfInterest.id : 0;
                for (let i = 0; i < importedFiles.length; i++) {
                    const fileName = contentType == ContentHub.ContentType.Contacts ? importedFiles[i].url : String(importedFiles[i].url).replace('file://', '')
                    importFileStatus.set(fileName, false);
                    fileNames[i] = fileName;
                }
                UITK_Popups.PopupUtils.open("qrc:/components/SendMediaDialog.qml", input, {
                    mediaType: contentType,
                    fileNames: fileNames,
                    incomingText: '',
                    replyId: replyId
                })
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Suru.units.gu(1)
            spacing: Suru.units.gu(1)

            UITK.StyledItem {
                height: entry.implicitHeight
                width: height

                UITK.Icon {
                    anchors.fill: parent
                    visible: !sticker_panel_object.visible
                    source: "qrc:/qml/icons/msg_panel_stickers.svg"
                    color: Suru.foregroundColor
                }

                UITK.Icon {
                    anchors.fill: parent
                    visible: sticker_panel_object.visible
                    name: "down"
                    color: Suru.foregroundColor
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (attach_panel_object.visible) {
                            attach_panel_object.visible = false;
                        }
                        sticker_panel_object.visible = !sticker_panel_object.visible;
                    }
                }
            }

            UITK.TextArea {
                id: entry
                activeFocusOnPress: true
                autoSize: true
                selectByMouse: true
                mouseSelectionMode: TextEdit.SelectWords
                wrapMode: TextEdit.WrapAtWordBoundaryOrAnywhere
                placeholderText: i18n.tr("Type a message...")
                text: forumChat ? "" : currentChat.draftMessage.inputMessageText.text
                Layout.fillHeight: true
                Layout.fillWidth: true

                function send(withOptions = false) {
                    Qt.inputMethod.commit();

                    if (d.chatState === ChatState.EditingMessage) {
                        switch (d.messageOfInterest.content.type) {
                            case QTdObject.MESSAGE_TEXT:
                                if (text.trim() == "")
                                    UITK_Popups.PopupUtils.open("qrc:/components/DeleteDialog.qml", entry, {
                                        message: d.messageOfInterest,
                                        chat: Telegram.chats.chat
                                    })
                                else
                                    AppActions.chat.sendEditMessageText(d.messageOfInterest.id, text.trim())
                                break;
                            case QTdObject.MESSAGE_ANIMATION:
                            case QTdObject.MESSAGE_AUDIO:
                            case QTdObject.MESSAGE_DOCUMENT:
                            case QTdObject.MESSAGE_PHOTO:
                            case QTdObject.MESSAGE_VIDEO:
                            case QTdObject.MESSAGE_VOICE_NOTE:
                                AppActions.chat.sendEditMessageCaption(d.messageOfInterest.id, text.trim())
                                break;
                            default:
                                console.warn("Unsupported edit message type");
                        }
                    } else if (d.chatState === ChatState.ReplyingToMessage) {
                        if (withOptions === true) {
                            AppActions.chat.showSendMessageWithOptions(text.trim(), d.messageOfInterest.id)
                        } else {
                            AppActions.chat.sendReplyToMessage(d.messageOfInterest.id, text.trim());
                        }
                    } else {
                        if (withOptions === true) {
                            AppActions.chat.showSendMessageWithOptions(text.trim(), "")
                        } else {
                            AppActions.chat.sendMessage(text.trim());
                        }
                    }

                    text = "";
                    AppActions.chat.clearReply();
                }

                function sendIfEnter(event) {
                    if (event.modifiers & Qt.ShiftModifier) {
                        send();
                        return;
                    }
                    event.accepted = false;
                }

                function saveDraft() {
                    if (forumChat) return
                    Qt.inputMethod.commit()
                    switch (d.chatState) {
                        case ChatState.Default:
                            if (currentChat && currentChat.draftMessage.inputMessageText.text != entry.text || draftReplyId != 0) {
                                AppActions.chat.setChatDraftMessage(entry.text, 0)
                            }
                            break
                        case ChatState.ReplyingToMessage:
                            var replyId = d.messageOfInterest ? d.messageOfInterest.id : 0
                            if (currentChat && currentChat.draftMessage.inputMessageText.text != entry.text || draftReplyId != replyId) {
                                AppActions.chat.setChatDraftMessage(entry.text, replyId)
                            }
                            break
                    }
                }

                Keys.onEnterPressed: sendIfEnter(event)
                Keys.onReturnPressed: sendIfEnter(event)

                // Keep the keyboard open while typing
                onFocusChanged: {
                    if (entry.text != "") {
                        entry.focus = true
                    }
                }

                onLengthChanged: {
                    if (!typing_timer.running) {
                        typing_timer.start()
                        AppActions.chat.sendChatAction();
                    }
                }

                Timer {
                    id: typing_timer
                    interval: 5000
                }
                Timer {
                    id: draft_timer
                    interval: 10000
                    onTriggered: entry.saveDraft()
                }

                Connections {
                    target: Qt.application
                    onStateChanged: if (Qt.application.state != Qt.ApplicationActive) {
                        entry.saveDraft()
                    }
                }
            }

            UITK.StyledItem {
                height: entry.implicitHeight
                width: height

                UITK.Icon {
                    anchors.fill: parent
                    name: attach_panel_object.visible ? "down" : "attachment"
                    color: Suru.foregroundColor
                    Suru.textStyle: Suru.SecondaryText

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (sticker_panel_object.visible) {
                                sticker_panel_object.visible = false;
                            }
                            attach_panel_object.visible = !attach_panel_object.visible;
                        }
                    }
                }
            }

            UITK.StyledItem {
                visible: showKeyboardLoader.active
                height: entry.implicitHeight
                width: height
                UITK.Icon {
                    anchors.fill: parent
                    name: showKeyboardLoader.active ? (showKeyboardLoader.item.anchors.bottomMargin < 0 ? "input-dialpad-symbolic" : "down") : ""
                    color: Suru.foregroundColor
                    Suru.textStyle: Suru.SecondaryText
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: false
                        onClicked: {
                            if (LomiriApplication.inputMethod.visible) {
                                LomiriApplication.inputMethod.hide()
                                showKeyboardLoader.item.hidden = false
                            } else {
                                showKeyboardLoader.item.hidden = !showKeyboardLoader.item.hidden
                            }
                        }
                    }
                }
            }

            ScreenSaver {
                id: screen_saver
                screenSaverEnabled: !voiceNoteItem.recording
            }

            UITK.StyledItem {
                id: voiceNoteItem
                property bool recording: false
                property var filename: ""
                height: entry.implicitHeight
                width: height
                visible: !sendIcon.visible
                UITK.Icon {
                    anchors.fill: parent
                    name: "audio-input-microphone-symbolic"
                    color: Suru.foregroundColor
                    Suru.textStyle: Suru.SecondaryText
                    MouseArea {
                        id: voiceNoteMouseArea
                        anchors.fill: parent
                        hoverEnabled: false
                        property var mouseXstart
                        onPressed: {
                            var now = new Date()
                            voiceNoteItem.filename = StandardPaths.writableLocation(StandardPaths.CacheLocation) + "/" + now.getTime() + ".ogg"
                            AppActions.chat.registerVoiceNote(voiceNoteItem.filename)
                            voiceNoteItem.recording = true
                            mouseXstart = mouse.x
                            pressEffect.start()
                        }
                        onReleased: {
                            if (voiceNoteItem.recording) {
                                AppActions.chat.stopVoiceNote()
                                voiceNoteItem.recording = false
                                pressEffect.start()
                                AppActions.chat.sendVoiceNote(voiceNoteItem.filename.replace('file://', ''), 0);
                            }
                        }
                        onCanceled: {
                            AppActions.chat.stopVoiceNote()
                            AppActions.chat.deleteVoiceNote(voiceNoteItem.filename)
                            voiceNoteItem.recording = false
                            pressEffect.start()
                        }
                        onPositionChanged: {
                            if (voiceNoteItem.recording)
                                if (Math.abs(mouse.x - mouseXstart) > input.width * 0.4)
                                    voiceNoteMouseArea.canceled()
                        }
                        HapticsEffect {
                            id: pressEffect
                            attackIntensity: 0.0
                            attackTime: 50
                            intensity: 1.0
                            duration: 10
                            fadeTime: 50
                            fadeIntensity: 0.0
                        }
                    }
                }
            }

            Image {
                id: sendIcon
                visible: entry.displayText.trim() !== "" || d.chatState == ChatState.EditingMessage
                sourceSize.height: height
                source: "qrc:/qml/icons/send.png"
                height: entry.implicitHeight
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        entry.send();
                    }
                    onPressAndHold: entry.send(true)

                }
            }
        }
        Rectangle {
            id: voiceNoteLabelRect
            anchors.fill: parent
            anchors.margins: Suru.units.gu(1)
            color: Suru.backgroundColor
            property var offset: width / 4
            visible: opacity > 0.0
            opacity: 0.0
            Behavior on opacity {
                NumberAnimation {
                    duration: UITK.LomiriAnimation.FastDuration
                }
            }
            Label {
                id: voiceNoteLabel
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignHCenter
                text: i18n.tr("<<< Swipe to cancel")
                x: (parent.width - width) / 2 + parent.offset
                Behavior on x {
                    NumberAnimation {
                        duration: UITK.LomiriAnimation.FastDuration
                    }
                }
            }
            Rectangle {
                id: blueCircle
                radius: width / 2
                anchors.centerIn: voiceNoteWhite
                width: 0
                height: width
                color: Suru.highlightColor
                visible: voiceNoteItem.recording
                Behavior on width {
                    NumberAnimation {
                        duration: UITK.LomiriAnimation.FastDuration
                    }
                }
            }
            UITK.Icon {
                id: voiceNoteWhite
                height: entry.implicitHeight
                width: height
                anchors.right: parent.right
                name: "audio-input-microphone-symbolic"
                color: Suru.backgroundColor
                Suru.textStyle: Suru.SecondaryText
            }
            Item {
                anchors {
                    top: parent.top
                    left: parent.left
                    bottom: parent.bottom
                    topMargin: Suru.units.dp(1) - Suru.units.gu(1)
                    margins: -Suru.units.gu(1)
                }
                width: 2 * recRow.width
                clip: true
                Rectangle {
                    rotation: 90
                    anchors.centerIn: parent
                    width: Math.max(parent.width, parent.height)
                    height: width
                    gradient: Gradient {
                        GradientStop {
                            position: 1.0; color: voiceNoteLabelRect.color
                        }
                        GradientStop {
                            position: 0.4; color: voiceNoteLabelRect.color
                        }
                        GradientStop {
                            position: 0.0; color: "transparent"
                        }
                    }
                }
            }
            Row {
                id: recRow
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: Suru.units.gu(1)
                Rectangle {
                    id: recDot
                    height: voiceNoteStopWatch.height * 2 / 3
                    width: height
                    radius: height / 2
                    anchors.verticalCenter: parent.verticalCenter
                    color: Suru.highlightColor
                    Suru.highlightType: Suru.NegativeHighlight
                    onVisibleChanged: visible ? recAnim.start() : recAnim.stop()
                    SequentialAnimation {
                        id: recAnim
                        loops: Animation.Infinite
                        PropertyAnimation {
                            to: 0.0; target: recDot; property: "opacity";
                            duration: 400
                        }
                        PropertyAnimation {
                            to: 1.0; target: recDot; property: "opacity";
                            duration: 400
                        }
                    }
                }
                Label {
                    id: voiceNoteStopWatch
                    text: elapsedTimer.minutes + ":" + (elapsedTimer.seconds < 10 ? "0" : "") + elapsedTimer.seconds
                    Suru.textLevel: Suru.HeadingTwo
                    Timer {
                        id: elapsedTimer
                        property date startTime: new Date()
                        property date snapshot: startTime
                        property int seconds: elapsed - 60 * minutes
                        property int minutes: elapsed / 60
                        property int elapsed: (snapshot - startTime) / 1000
                        interval: 500
                        repeat: true
                        running: voiceNoteStopWatch.visible
                        triggeredOnStart: true
                        onRunningChanged: startTime = new Date()
                        onTriggered: snapshot = new Date()
                    }
                }
            }
        }

        states: [
            State {
                name: "recording"
                when: voiceNoteItem.recording
                PropertyChanges {
                    target: voiceNoteLabelRect; opacity: 1.0
                }
                PropertyChanges {
                    target: voiceNoteLabelRect; offset: voiceNoteMouseArea.mouseX / 3; }
                PropertyChanges {
                    target: voiceNoteLabel; opacity: 1 + (voiceNoteMouseArea.mouseX / input.width)
                }
                PropertyChanges {
                    target: blueCircle; width: entry.implicitHeight * 2
                }
            },
            State {
                name: "default"
                when: !voiceNoteItem.recording
                PropertyChanges {
                    target: voiceNoteLabelRect; offset: voiceNoteLabelRect.width / 4
                }
                PropertyChanges {
                    target: voiceNoteLabelRect; opacity: 0.0
                }
                PropertyChanges {
                    target: blueCircle; width: 0
                }
            }
        ]
    }

    Component {
        id: sendLocationConfirmationDialog
        PopupDialog {
            text: i18n.tr("Do you want to share your location with %1?").arg(currentChat.title)
            confirmButtonColor: theme.palette.normal.positive
            confirmButtonText: i18n.tr("Send")
            onConfirmed: {
                messageListPage.locationWaitDialog = UITK_Popups.PopupUtils.open(locationWaitDialog)
                AppActions.chat.requestLocation();
            }
        }
    }

    Component {
        id: locationWaitDialog
        PopupWaitCancel {
            text: i18n.tr("Requesting location from OS...")
            onFinished: {
                AppActions.chat.sendLocation();
            }
            onCancelled: {
                AppActions.chat.cancelLocation();
            }
        }
    }

    AppListener {
        Filter {
            type: ChatKey.stopWaitLocation
            onDispatched: {
                UITK_Popups.PopupUtils.close(messageListPage.locationWaitDialog);
            }
        }
    }

    Loader {
        id: showKeyboardLoader
        active: Telegram.chats.currentChat.replyMarkupMessageId != 0 && Telegram.chats.currentChat.replyMarkupMessage.replyMarkup.type == QTdObject.REPLY_MARKUP_SHOW_KEYBOARD
        anchors.bottomMargin: active ? item.anchors.bottomMargin : 0
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }

        sourceComponent: ReplyMarkupShowKeyboard {
            replyMarkup: Telegram.chats.currentChat.replyMarkupMessage.replyMarkup
        }
    }

    QtObject {
        id: d

        property int chatState: draftReplyId == 0 ? ChatState.Default : ChatState.ReplyingToMessage
        property var messageOfInterest: draftReplyId != 0 ? Telegram.chats.messageList.get(draftReplyId) : null
    }

    AppListener {
        Filter {
            type: ChatKey.requestEditMessage
            onDispatched: {
                d.chatState = ChatState.EditingMessage;
                d.messageOfInterest = message.message;
                switch (message.message.content.type) {
                    case QTdObject.MESSAGE_TEXT:
                        entry.text = message.message.content.text.text;
                        break;
                    case QTdObject.MESSAGE_ANIMATION:
                    case QTdObject.MESSAGE_AUDIO:
                    case QTdObject.MESSAGE_DOCUMENT:
                    case QTdObject.MESSAGE_PHOTO:
                    case QTdObject.MESSAGE_VIDEO:
                    case QTdObject.MESSAGE_VOICE_NOTE:
                        entry.text = message.message.content.caption.text;
                        break;
                }
            }
        }

        Filter {
            type: ChatKey.requestReplyToMessage
            onDispatched: {
                entry.forceActiveFocus()
                d.chatState = ChatState.ReplyingToMessage
                d.messageOfInterest = message.message;
            }
        }

        Filter {
            type: ChatKey.clearReply
            onDispatched: {
                d.chatState = ChatState.Default;
                d.messageOfInterest = null;
            }
        }
    }

    Connections {
        target: Telegram.chats.messageListController
        onImportFileFinished: (fileName) => {
            if (importInProgress !== true) {
                return;
            }
            if (PageUtils.isFinishedTransferAfter(fileName, importFileStatus)) {
                mediaImporter.importFinished();
                importInProgress = false;
            }
        }
        onMessageLinkReceived: (link) => {
            const messageLink = UITK.Clipboard.newData();
            UITK.Clipboard.push(link);
            AppActions.view.showAutoCloseNotification(i18n.tr("Copied message link to clipboard!"));
        }
    }

    Connections {
        target: currentChat

        onCurrentMessageIndexChanged: {
            msgList.currentIndex = currentChat.currentMessageIndex
            msgList.positionViewAtIndex(currentChat.currentMessageIndex, ListView.Center);
            movingToNextSearchResult = false;
        }
        onFoundMessagesChanged: {
            if (!currentChat.foundMessages || currentChat.foundMessages.length === 0) {
                searchCounter.updateCounter();
                return;
            }
            currentFoundMessageIndex++;
            searchCounter.updateCounter();
            AppActions.chat.jumpToMessage(currentChat.foundMessages[currentFoundMessageIndex], true);
        }
    }

    Rectangle {
        id: topicPicker
        anchors.fill: parent
        z: 100
        color: Suru.backgroundColor
        visible: browsingTopics
        MouseArea { anchors.fill: parent }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: units.gu(1)
            RowLayout {
                Layout.fillWidth: true
                Label { text: i18n.tr("Topics"); font.bold: true; Layout.fillWidth: true }
                CheckBox {
                    text: i18n.tr("Show hidden")
                    checked: forumModel.showHiddenTopics
                    enabled: !forumModel.fetchingTopics
                    onClicked: {
                        forumModel.showHiddenTopics = checked
                        forumModel.fetchTopics(false)
                    }
                }
            }
            Label {
                visible: text.length > 0
                text: forumModel.topicError
                textFormat: Text.PlainText
                Layout.fillWidth: true
                wrapMode: Text.Wrap
            }
            BusyIndicator {
                running: forumModel.fetchingTopics
                visible: running
                Layout.alignment: Qt.AlignHCenter
            }
            Label {
                text: i18n.tr("No visible topics")
                visible: !forumModel.fetchingTopics && !forumModel.topicError && !forumModel.topics.length
            }
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: forumModel.topics
                delegate: ItemDelegate {
                    width: ListView.view.width
                    enabled: !forumModel.fetchingTopics
                    contentItem: Column {
                      Label {
                        width: parent.width
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        text: (modelData.pinned ? i18n.tr("Pinned") + " · " : "") + modelData.title
                              + (modelData.hidden ? " · " + i18n.tr("Hidden") : "") + (modelData.closed ? " · " + i18n.tr("Closed") : "")
                              + (modelData.unread ? "  (" + modelData.unread + ")" : "")
                        font.bold: modelData.unread > 0
                      }
                      Label {
                        width: parent.width
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        visible: !!text
                        text: modelData.preview
                        opacity: 0.75
                      }
                    }
                    onClicked: {
                        pendingMessage = ""
                        wantedTopic = ""
                        forumModel.selectTopic(index)

                    }
                }
            }
            Button {
                enabled: !forumModel.fetchingTopics
                visible: forumModel.moreTopics
                text: i18n.tr("More topics")
                onClicked: forumModel.fetchTopics(true)
            }
        }

    }
    Connections {
        target: forumModel
        onTopicsChanged: {
            if (wantedTopic) Qt.callLater(messageListPage.findTopic)
            if (forumModel.topicError && !topicPicker.visible)
                AppActions.view.showError(i18n.tr("Topics"), forumModel.topicError, "")
        }
    }
}
