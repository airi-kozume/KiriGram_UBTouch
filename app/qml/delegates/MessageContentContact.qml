import QtQuick 2.9
import QtQuick.Layouts 1.3
import QtQuick.Controls 2.2
import QtQuick.Controls.Suru 2.2
import QTelegram 1.0
import "../components"

MessageContentBase {
    id: item

    property QTdContact contact: message.content.contact
    property QTdUser user: contact.user

    width: Math.max(maximumAvailableContentWidth / 2, renderedContact.width)

    RowLayout {
        id: renderedContact

        GenericPhoto {
            id: avatar
            height: units.gu(8)
            width: height
            photoPath: user ? user.smallPhotoPath : ""
            avatarColor: user ? user.avatarColor(user.id) : "#65aadd"
            initials: user ? user.initials : contact.initials
            myself: false
        }        
        ColumnLayout {
            anchors {
                top: parent.top
                topMargin: message.isOutgoing ? Suru.units.dp(10) : Suru.units.dp(5)
            }
            Label {
                text: "<b>%1 %2</b>".arg(contact.firstName).arg(contact.lastName)
                color: Suru.foregroundColor
                color: Suru.foregroundColor
            }
            Label {
                text: contact.phoneNumber
                color: Suru.foregroundColor
                color: Suru.foregroundColor
            }
            Label {
                text: user && user.username !== "" ? "@" + user.username : ""
                color: Suru.foregroundColor
                color: Suru.foregroundColor
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            //TODO: If this is a Telegram user, open a chat with them
        }
    }
}

