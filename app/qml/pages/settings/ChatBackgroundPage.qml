import QtQuick 2.9
import QtQuick.Controls 2.9
import Lomiri.Components 1.3 as UITK
import QtQuick.Layouts 1.3
import QtQuick.Controls.Suru 2.2
import QTelegram 1.0
import "../../actions"

Page {
    id: chatBackgroundPage

    anchors.fill: parent

    BackgroundList {
        id: backgroundList
    }

    header: UITK.PageHeader {
        id: header
        UITK.StyleHints {
            foregroundColor: Suru.foregroundColor
            backgroundColor: Suru.backgroundColor
            dividerColor: Suru.neutralColor
        }

        leadingActionBar.actions: [
            BackAction {
                onTriggered: {
                    AppActions.view.popFromStack()
                }
            }
        ]
    }

    Component.onCompleted: {
        console.log('***_DAJE_***')
        backgroundList.loadBackgrounds()
        console.log('***_SUPER_***')
    }
}