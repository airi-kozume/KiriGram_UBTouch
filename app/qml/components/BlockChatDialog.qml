import QtQuick 2.9
import QtQuick.Controls 2.2
import QtQuick.Controls.Suru 2.2
import Lomiri.Components 1.3 as UITK
import "../actions"

PopupDialog {
    title: i18n.tr("Handle Chat")
    confirmButtonColor: theme.palette.normal.negative
    property QTdChat chat

    Column{
        spacing: units.gu(1)
        Row {
            spacing: 8
            bottomPadding: 24

            UITK.CheckBox {
                id: blockChatCheckBox
                checked: true
            }
            UITK.Label {
                id: label
                text: i18n.tr("Block chat")
                MouseArea {
                    anchors.fill: parent
                    onClicked: blockChatCheckBox.checked = !blockChatCheckBox.checked
                }
            }
        }
        Row {
            spacing: 8
            bottomPadding: 24

            UITK.CheckBox {
                id: reportChatCheckBox
            }
            UITK.Label {
                id: label
                text: i18n.tr("Report chat")
                MouseArea {
                    anchors.fill: parent
                    onClicked: reportChatCheckBox.checked = !reportChatCheckBox.checked
                }
            }
        }
        Row {
            spacing: 8
            bottomPadding: 24

            UITK.CheckBox {
                id: deleteChatCheckBox
            }
            UITK.Label {
                id: label
                text: i18n.tr("Delete chat")
                MouseArea {
                    anchors.fill: parent
                    onClicked: deleteChatCheckBox.checked = !deleteChatCheckBox.checked
                }
            }
        }
    }

    onConfirmed: AppActions.chat.reportBlockDeleteChat(chat.id, chat.user.id, blockChatCheckBox.checked, reportChatCheckBox.checked, deleteChatCheckBox.checked)
}
