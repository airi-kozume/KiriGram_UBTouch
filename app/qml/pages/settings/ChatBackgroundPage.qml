import QtQuick 2.9
import QtQuick.Controls 2.9
import Lomiri.Components 1.3 as UITK
import QtQuick.Layouts 1.3
import QtQuick.Controls.Suru 2.2
import QTelegram 1.0
import QtGraphicalEffects 1.12
import "../../actions"

Page {
    id: chatBackgroundPage

    BackgroundList {
        id: backgroundList
    }

    header: UITK.PageHeader {
        id: header
        title: i18n.tr("Chat Background")
        /*UITK.StyleHints {
            foregroundColor: Suru.foregroundColor
            backgroundColor: Suru.backgroundColor
            dividerColor: Suru.neutralColor
        }*/

        leadingActionBar.actions: [
            BackAction {
                onTriggered: {
                    AppActions.view.popFromStack()
                }
            }
        ]
    }

    Column {
        id: col
        anchors.fill: parent
        spacing: units.gu(1)

        ListView {
            id:chatPreview
            anchors.top: col.top
            anchors.bottom: blurRow.top
            width: parent.width
            spacing: units.gu(1)
            verticalLayoutDirection: ListView.BottomToTop

            model: ListModel {
                ListElement {
                   name: "yumi"
                   message: "Yeah! Ubuntu Touch is great"
                   hour: "22:10"
                }
                ListElement {
                   name: "me"
                   message: "It also has chat's background"
                   hour: "22:01"
                }
                ListElement {
                   name: "me"
                   message: "Teleports! It's so cool"
                   hour: "22:01"
                }
                ListElement {
                   name: "yumi"
                   message: "What's your favorite telegram client?"
                   hour: "22:00"
                }
            }
            delegate: Rectangle {
              id: contentCol
              height: units.gu(5)
              width: units.gu(30)
              radius: Suru.units.dp(4)
              anchors.left: {
                if (name == "yumi") {
                    parent.left
                }
              }
              anchors.right: {
                if (name == "me") {
                    parent.right
                }
              }
              color: {
                if (name == "me") {
                    var readcolor = Suru.theme == Suru.Dark ? Suru.lightPositive : Suru.darkPositive
                    return Qt.tint(Suru.backgroundColor, Qt.rgba(readcolor.r, readcolor.g, readcolor.b, 0.5))
                }
                return Suru.secondaryBackgroundColor
              }
              Label {
                id: messageLabel
                text: "  " + message
              }
              Label {
                text: hour
                anchors.top: messageLabel.bottom
                anchors.right: contentCol.right
                anchors.rightMargin: units.gu(1)
              }
            }
            Image {
                id: backgroundImg
                anchors.fill: parent
                source: "/images/sky.jpg"
                z: -100
            }
            FastBlur {
                anchors.fill: parent
                source: backgroundImg
                radius: 16
                visible: blurCheckBox.checked
                z: -99
            }
        }

        Row {
            id: blurRow
            topPadding: units.gu(1)
            bottomPadding: units.gu(1)
            spacing: 8
            anchors.horizontalCenter: col.horizontalCenter
            anchors.bottom: backgroundListView.top
            UITK.CheckBox {
                id: blurCheckBox
            }
            UITK.Label {
                id: label
                text: i18n.tr("blur")
                MouseArea {
                    anchors.fill: parent
                    onClicked: blurCheckBox.checked = !blurCheckBox.checked
                }
            }
        }

        ListView {
            id: backgroundListView
            orientation: Qt.Horizontal
            height: units.gu(12)
            width: col.width
            anchors.bottom: col.bottom
            spacing: units.gu(1)
            property var selectedBg

            model: backgroundList.model
            delegate: Item {
                height: units.gu(12)
                width: units.gu(12)
                Rectangle{
                    id: imageBorder
                    height: units.gu(12)
                    width: units.gu(12)
                    border.color : "yellow"

                    Image {
                        id: thumbnail
                        readonly property QTdChatBackground background: modelData
                        source: "image://photo/%1".arg(background.document.thumbnail.file.local.path)
                        height: units.gu(12)
                        width: units.gu(12)
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                backgroundImg.source = "image://photo/%1".arg(parent.background.document.document.local.path)
                                blurCheckBox.checked = parent.background.type.is_blurred
                                if (backgroundListView.selectedBg) {
                                    backgroundListView.selectedBg.border.width = 0
                                }
                                imageBorder.border.width = units.gu(0.5)
                                backgroundListView.selectedBg = imageBorder
                                //AppActions.background.setBackground(parent.background);
                            }
                        }
                    }
                }
            }
        }
    }
    Component.onCompleted : {
       //AppActions.background.loadBackgrounds();
       backgroundList.loadBackgrounds()
    }
}