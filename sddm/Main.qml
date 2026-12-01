import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: config.BackgroundColor || "#141518"

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string errorText: ""

    Connections {
        target: sddm
        function onLoginFailed() {
            root.errorText = "Authentication failed"
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }
        function onLoginSucceeded() {
            root.errorText = ""
        }
    }

    function attemptLogin() {
        var user = userModel.data(userModel.index(root.userIndex, 0), Qt.UserRole + 1)
        if (!user || user === "")
            user = userModel.lastUser
        sddm.login(user, passwordField.text, root.sessionIndex)
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            clockText.text = Qt.formatDateTime(new Date(), "HH:mm")
            dateText.text = Qt.formatDateTime(new Date(), "ddd, dd MMM")
        }
    }

    ColumnLayout {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.topMargin: 28
        anchors.leftMargin: 32
        spacing: 2

        Text {
            id: clockText
            text: Qt.formatDateTime(new Date(), "HH:mm")
            color: config.TextColor || "#eceef2"
            font.family: config.Font || "JetBrainsMono Nerd Font"
            font.pixelSize: 42
            font.weight: Font.Bold
        }

        Text {
            id: dateText
            text: Qt.formatDateTime(new Date(), "ddd, dd MMM")
            color: config.MutedColor || "#a6abb8"
            font.family: config.Font || "JetBrainsMono Nerd Font"
            font.pixelSize: 13
        }
    }

    Text {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 32
        anchors.rightMargin: 32
        text: "GRANITE"
        color: config.MutedColor || "#a6abb8"
        opacity: 0.35
        font.family: config.Font || "JetBrainsMono Nerd Font"
        font.pixelSize: 11
        font.letterSpacing: 5
    }

    Rectangle {
        anchors.centerIn: parent
        width: centerCol.implicitWidth + 72
        height: centerCol.implicitHeight + 64
        radius: 24
        color: "#181a1e"
        border.color: "#25282e"
        border.width: 1

        ColumnLayout {
            id: centerCol
            anchors.centerIn: parent
            spacing: 20

        Row {
            id: userRow
            Layout.alignment: Qt.AlignHCenter
            spacing: 18

            Repeater {
                model: userModel

                delegate: Column {
                    spacing: 8
                    opacity: index === root.userIndex ? 1.0 : 0.45
                    Behavior on opacity { NumberAnimation { duration: 180 } }

                    Rectangle {
                        width: index === root.userIndex ? 64 : 52
                        height: width
                        radius: width / 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: index === root.userIndex ? "#25282e" : (config.SurfaceColor || "#1c1e22")
                        border.color: index === root.userIndex ? (config.TextColor || "#eceef2") : (config.BorderColor || "#343840")
                        border.width: index === root.userIndex ? 2 : 1
                        Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        Behavior on border.color { ColorAnimation { duration: 180 } }

                        Text {
                            anchors.centerIn: parent
                            text: (model.name || "?").charAt(0).toUpperCase()
                            color: config.TextColor || "#eceef2"
                            font.family: config.Font || "JetBrainsMono Nerd Font"
                            font.pixelSize: index === root.userIndex ? 24 : 19
                            font.weight: Font.Bold
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.userIndex = index
                                passwordField.forceActiveFocus()
                            }
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: model.name
                        color: index === root.userIndex ? (config.TextColor || "#eceef2") : (config.MutedColor || "#a6abb8")
                        font.family: config.Font || "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                    }
                }
            }
        }

        QQC2.TextField {
            id: passwordField
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 280
            Layout.preferredHeight: 46
            property bool showPassword: false
            echoMode: showPassword ? TextInput.Normal : TextInput.Password
            placeholderText: "Password..."
            placeholderTextColor: config.MutedColor || "#a6abb8"
            color: config.TextColor || "#eceef2"
            horizontalAlignment: TextInput.AlignHCenter
            leftPadding: 38
            rightPadding: 38
            font.family: config.Font || "JetBrainsMono Nerd Font"
            font.pixelSize: 14
            font.letterSpacing: passwordField.text.length > 0 && !showPassword ? 6 : 0
            focus: true

            background: Rectangle {
                color: config.SurfaceColor || "#1c1e22"
                border.color: passwordField.activeFocus ? (config.TextColor || "#eceef2") : (config.BorderColor || "#343840")
                border.width: 1
                radius: 14
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: 14
                text: passwordField.showPassword ? "󰈉" : "󰈈"
                color: eyeArea.containsMouse ? (config.TextColor || "#eceef2") : (config.MutedColor || "#a6abb8")
                font.family: config.Font || "JetBrainsMono Nerd Font"
                font.pixelSize: 15

                MouseArea {
                    id: eyeArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: passwordField.showPassword = !passwordField.showPassword
                }
            }

            Keys.onReturnPressed: root.attemptLogin()
            Keys.onEnterPressed: root.attemptLogin()
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: "Caps Lock is on"
            visible: keyboard.capsLock
            color: "#ebd2a0"
            font.family: config.Font || "JetBrainsMono Nerd Font"
            font.pixelSize: 11
        }

        QQC2.Button {
            id: loginBtn
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 140
            Layout.preferredHeight: 40
            text: "Login"
            onClicked: root.attemptLogin()

            background: Rectangle {
                color: loginBtn.hovered ? "#2c3038" : "#25282e"
                border.color: config.BorderColor || "#343840"
                border.width: 1
                radius: 12
            }

            contentItem: Text {
                text: loginBtn.text
                color: config.TextColor || "#eceef2"
                font.family: config.Font || "JetBrainsMono Nerd Font"
                font.pixelSize: 13
                font.weight: Font.Medium
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.errorText
            visible: root.errorText !== ""
            color: "#e6a3a9"
            font.family: config.Font || "JetBrainsMono Nerd Font"
            font.pixelSize: 12
        }
        }
    }

    QQC2.ComboBox {
        id: sessionBox
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 32
        anchors.bottomMargin: 28
        width: 180
        height: 34
        model: sessionModel
        textRole: "name"
        currentIndex: root.sessionIndex
        onCurrentIndexChanged: root.sessionIndex = currentIndex

        background: Rectangle {
            color: config.SurfaceColor || "#1c1e22"
            border.color: config.BorderColor || "#343840"
            border.width: 1
            radius: 10
        }

        contentItem: Text {
            leftPadding: 10
            rightPadding: 24
            text: sessionBox.displayText
            color: config.MutedColor || "#a6abb8"
            font.family: config.Font || "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }
    }

    RowLayout {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 32
        anchors.bottomMargin: 28
        spacing: 10

        Repeater {
            model: [
                { label: "Sleep",    action: function() { sddm.suspend() },  enabled: sddm.canSuspend },
                { label: "Reboot",   action: function() { sddm.reboot() },   enabled: sddm.canReboot },
                { label: "Shutdown", action: function() { sddm.powerOff() }, enabled: sddm.canPowerOff }
            ]

            delegate: QQC2.Button {
                text: modelData.label
                onClicked: modelData.action()
                implicitWidth: 88
                implicitHeight: 34

                background: Rectangle {
                    color: parent.hovered ? "#25282e" : (config.SurfaceColor || "#1c1e22")
                    border.color: config.BorderColor || "#343840"
                    border.width: 1
                    radius: 10
                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                contentItem: Text {
                    text: parent.text
                    color: config.MutedColor || "#a6abb8"
                    font.family: config.Font || "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    Component.onCompleted: passwordField.forceActiveFocus()
}
