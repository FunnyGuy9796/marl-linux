import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SddmComponents 2.0

Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: "#000000"

    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
    }

    Rectangle {
        anchors.centerIn: parent
        width: 340
        height: 320
        radius: 8
        color: "#111111"

        Column {
            anchors.centerIn: parent
            spacing: 16
            width: parent.width - 60

            Text {
                text: Qt.formatDateTime(new Date(), "h:mm AP")
                color: "white"
                font.pixelSize: 32
                font.family: "JetBrainsMono Nerd Font"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            TextField {
                id: userField
                width: parent.width
                placeholderText: "Username"
                text: userModel.lastUser
                color: "white"
                background: Rectangle { color: "#333333"; radius: 4 }
            }

            TextField {
                id: passwordField
                width: parent.width
                placeholderText: "Password"
                echoMode: TextInput.Password
                color: "white"
                background: Rectangle { color: "#333333"; radius: 4 }

                Keys.onReturnPressed: {
                    sddm.login(userField.text, passwordField.text, sessionModel.lastIndex)
                }
            }

            Rectangle {
                width: parent.width
                height: 34
                radius: 4
                color: "#3b4261"

                Text {
                    anchors.centerIn: parent
                    text: "Log In"
                    color: "white"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: sddm.login(userField.text, passwordField.text, sessionModel.lastIndex)
                }
            }

            Row {
                spacing: 32
                anchors.horizontalCenter: parent.horizontalCenter

		Text {
		    text: "󰤄"
		    color: "white"
		    font.pixelSize: 24
		    enabled: sddm.canSuspend
		    MouseArea { anchors.fill: parent; onClicked: sddm.suspend() }
		}

                Text {
                    text: "⏻"
                    color: "white"
                    font.pixelSize: 24
                    MouseArea { anchors.fill: parent; onClicked: sddm.powerOff() }
                }

                Text {
                    text: ""
                    color: "white"
                    font.pixelSize: 24
                    MouseArea { anchors.fill: parent; onClicked: sddm.reboot() }
                }
            }
        }
    }
}
