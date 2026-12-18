import QtQuick 2.9
import QtQuick.Controls 2.2
import Lomiri.Components 1.3 as UITK
Page {
    id: page
    property var manager
    property bool code
    property bool pending: false
    header: UITK.PageHeader { title: i18n.tr("Telegram sign-in") }
    Connections {
        target: page.manager
        onEmailError: { page.pending = false; errorText.text = detail }
    }
    Column {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: units.gu(4)
        width: Math.min(parent.width - units.gu(4), units.gu(46))
        spacing: units.gu(2)
        Label {
            width: parent.width
            wrapMode: Text.Wrap
            text: page.code ? i18n.tr("Enter the code Telegram sent to your email.") :
                              i18n.tr("Enter your email address to continue signing in.")
        }
        TextField {
            id: input
            width: parent.width
            enabled: !page.pending
            echoMode: page.code ? TextInput.Password : TextInput.Normal
            inputMethodHints: page.code ? Qt.ImhSensitiveData | Qt.ImhNoPredictiveText : Qt.ImhEmailCharactersOnly
            onAccepted: if (submit.enabled) submit.clicked()
        }
        Button {
            id: submit
            text: i18n.tr("Continue")
            enabled: !page.pending && !!input.text.trim() && !!page.manager
            onClicked: { page.pending = true; errorText.text = ""; page.manager.submitEmail(input.text) }
        }
        Label { id: errorText; width: parent.width; wrapMode: Text.Wrap; textFormat: Text.PlainText }
    }
}
