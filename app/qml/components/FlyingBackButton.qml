import QtQuick 2.9
import QtQuick.Layouts 1.3
import QtQuick.Controls 2.2
import QtQuick.Controls.Suru 2.2
import Lomiri.Components 1.3 as UITK

UITK.LomiriShape {

    id: flyingBackButtonItem
    signal clicked()
    property var bgColor: Suru.color(Suru.Blue)

    anchors.right: parent.right
    anchors.margins: width / 2
    anchors.verticalCenter: parent.verticalCenter

    width: units.gu(4)
    height: width * 1.5
    backgroundColor: bgColor
    aspect: UITK.LomiriShape.DropShadow
    // radius: "small"
    relativeRadius: 1
    opacity: 0.9

    z: 14
    MouseArea {
        id: mouseArea
        property int startPos: 0
        property int diffPos: 0

        anchors.fill: parent
        enabled: parent.visible

        onPressed: {
            parent.backgroundColor = Qt.darker(bgColor, 1.3)
            startPos = mouse.x //register x position when tapped/clicked
        }
        onReleased: parent.backgroundColor = bgColor
        onClicked: parent.clicked()
        onPositionChanged: {
            diffPos = Math.abs(mouse.x - startPos)
            //if moved more than the set distance of the header area to the right or left, trigger the action
            if (diffPos > units.gu(0.4)) {
                flyingBackButtonItem.visible = false
            }
        }
    }
    UITK.Icon {
        name: "toolkit_chevron-rtl_3gu"
        width: units.gu(3.5)
        height: width
        anchors.topMargin: height / 2
        anchors.centerIn: parent
        color: theme.palette.normal.baseText
    }
}
