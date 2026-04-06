/*
 * Copyright (C) 2025 UBPorts Foundation
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; version 3.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.12
import QtQuick.Controls 2.2
import QtQuick.Controls.Suru 2.2
import Lomiri.Components 1.3

ScrollView {
    id: listContainer

    signal memberSelected(var username)
    property alias members: membersList.model

    ListView {
        id: membersList

        delegate: Rectangle {
            height: units.gu(6)
            width: parent.width
            color: Suru.backgroundColor

            Row {
                spacing: units.gu(0.5)
                GenericPhoto {
                    id: avatar

                    anchors {
                        verticalCenter: parent.verticalCenter
                    }
                    height: units.gu(5)
                    width: units.gu(5)
                    photoPath: modelData.smallPhotoPath
                    initials: modelData.initials
                    avatarColor: modelData.avatarColor
                    myself: false
                }
                Label {
                    id: nameLabel
                    anchors {
                        verticalCenter: parent.verticalCenter
                        leftMargin: units.gu(1)
                    }
                    color: Suru.foregroundColor
                    text: modelData.displayName
                    font.pixelSize: FontUtils.sizeToPixels("medium")
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (modelData.username !== "") {
                        listContainer.memberSelected(modelData.username);
                    } else {
                        listContainer.memberSelected(modelData.displayName);
                    }
                }
            }
        }
    }
}
