import QtQuick 2.9
import QtQuick.Controls 2.9
import Lomiri.Components 1.3 as UITK
import QtQuick.Layouts 1.3
import QtQuick.Controls.Suru 2.2
import "../../actions"

Page {
    id: chatBackgroundPage

    anchors.fill: parent
    header: UITK.PageHeader {
        id: header
        title: 18n.tr("Chat Background")
        UITK.StyleHints {
            foregroundColor: Suru.foregroundColor
            backgroundColor: Suru.backgroundColor
            dividerColor: Suru.neutralColor
        }

        leadingActionBar.actions: [
            BackAction {
                enableShortcut: pageStack.currentItem == addOrEditProxyPage
                onTriggered: {
                    AppActions.view.popFromStack()
                }
            }
        ]
    }

    ScrollView {
        id: scrollWrapper
        anchors.top: header.bottom
        anchors.topMargin: units.gu(2)
        anchors.bottom: parent.bottom
        width: parent.width
        contentItem: backgroundsGrid
    }

    GridView {
        id: backgroundsGrid
        anchors.fill: parent

        anchors.leftMargin: units.gu(1)
        anchors.rightMargin: units.gu(1)

        cellWidth: backgroundsGrid.gridSize + spacing
        cellHeight: backgroundsGrid.gridSize + spacing

        model: photosOverview.model
        selection: d.selection
    }
}