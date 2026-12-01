import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    width: 1280
    height: 720

    readonly property bool compact: height < 600

    property date currentTime: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    property color accent: "#91a9ff"
    property color foreground: "#f1f3f8"

    Component.onCompleted: {
        if (username.text.length === 0)
            username.forceActiveFocus()
        else
            password.forceActiveFocus()
    }

    Image {
        anchors.fill: parent
        source: "wallpaper.svg"
        fillMode: Image.PreserveAspectCrop
    }

    Rectangle {
        anchors.fill: parent
        color: "#101217"
        opacity: 0.65
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 30
        visible: !root.compact
        spacing: 8

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.currentTime, "hh:mm")
            color: root.foreground
            font.pixelSize: 44
            font.weight: Font.Light
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(root.currentTime, "dddd, MMMM d")
            color: "#aab1c3"
            font.pixelSize: 15
        }
    }

    Rectangle {
        width: Math.min(340, parent.width - 32)
        height: root.compact ? 300 : 360
        radius: 16
        color: "#e6101217"
        border.color: "#394154"
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.compact ? -24 : 0

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.compact ? 14 : 25
            spacing: root.compact ? 7 : 12

            Image {
                source: "logo.svg"
                sourceSize.width: 75
                sourceSize.height: 75
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredHeight: root.compact ? 48 : 75
                Layout.preferredWidth: Layout.preferredHeight
            }

            Text {
                text: "ViNux OS"
                color: root.foreground
                font.pixelSize: 23
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
            }

            TextField {
                id: username
                color: "#f1f3f8"
                placeholderTextColor: "#aab1c3"
                Layout.preferredHeight: 42
                background: Rectangle {
                    color: "#191d29"
                    radius: 6
                    border.color: username.activeFocus ? "#91a9ff" : "#394154"
                }
                Layout.fillWidth: true
                placeholderText: "Username"
                text: userModel.lastUser
                onAccepted: password.forceActiveFocus()
            }

            TextField {
                id: password
                color: "#f1f3f8"
                placeholderTextColor: "#aab1c3"
                Layout.preferredHeight: 42
                background: Rectangle {
                    color: "#191d29"
                    radius: 6
                    border.color: password.activeFocus ? "#91a9ff" : "#394154"
                }
                Layout.fillWidth: true
                placeholderText: "Password"
                echoMode: TextInput.Password
                onAccepted: loginButton.clicked()
            }

            Button {
                id: loginButton
                Layout.preferredHeight: 42

                background: Rectangle {
                    radius: 6
                    color: loginButton.down ? "#748bdf" : "#91a9ff"
                }

                contentItem: Text {
                    text: loginButton.text
                    color: "#101217"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                text: "Log in"
                Layout.fillWidth: true

                onClicked: {
                    sddm.login(
                        username.text,
                        password.text,
                        sessionSelector.currentIndex
                    )
                }
            }

            Text {
                id: statusMessage
                text: ""
                color: "#ff8080"
                Layout.alignment: Qt.AlignHCenter
            }

            Connections {
                target: sddm

                function onLoginFailed() {
                    statusMessage.text = "Incorrect username or password"
                    password.text = ""
                    password.forceActiveFocus()
                }
            }
        }
    }

    ComboBox {
        id: sessionSelector
        anchors.right: powerControls.left
        anchors.rightMargin: 12
        anchors.verticalCenter: powerControls.verticalCenter
        width: Math.min(220, root.width / 3)
        palette.base: "#191d29"
        palette.button: "#252b38"
        palette.buttonText: root.foreground
        palette.text: root.foreground
        model: sessionModel
        textRole: "name"
        currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    }

    component PowerButton: Button {
        id: control
        palette.button: "#252b38"
        palette.buttonText: root.foreground
        background: Rectangle {
            radius: 6
            color: control.down ? "#394154" : "#252b38"
            border.color: control.hovered || control.activeFocus ? root.accent : "#394154"
        }
    }

    Row {
        id: powerControls
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: root.compact ? 12 : 25
        spacing: 8

        PowerButton {
            text: "Restart"
            enabled: sddm.canReboot
            onClicked: sddm.reboot()
        }

        PowerButton {
            text: "Shut down"
            enabled: sddm.canPowerOff
            onClicked: sddm.powerOff()
        }
    }
}
