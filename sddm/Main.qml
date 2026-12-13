/*
    Windows XP "Welcome screen" login theme for SDDM (Qt 6).
    Artwork: logonui.exe / msgina.dll bitmaps from the user's own Windows XP disc.
    Same look as the XP lock screen (~/.local/share/xp-luna-saved/lockscreen).
*/
import QtQuick

Rectangle {
    id: root
    width: 1024
    height: 768
    color: "#5a7edc"

    readonly property real s: Math.max(1, Math.min(width / 1024, height / 768))
    FontLoader { id: tahoma; source: "fonts/tahoma.ttf" }
    FontLoader { id: tahomaBold; source: "fonts/tahomabd.ttf" }
    FontLoader { id: franklin; source: "fonts/framd.ttf" }
    readonly property string uiFont: tahoma.name
    readonly property string titleFont: franklin.name

    property int selectedUser: userModel.count === 1 ? 0 : -1
    property bool failed: false
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0

    function login() {
        if (selectedUser < 0) return;
        root.failed = false;
        sddm.login(userList.currentItem.userName, passwordInput.text, root.sessionIndex);
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.failed = true;
            passwordInput.text = "";
            passwordInput.forceActiveFocus();
            shake.start();
        }
    }

    // ================================================================ background
    Image {
        source: "images/glow.png"
        x: 0; y: topBar.height
        width: 219 * s * 1.6; height: 207 * s * 1.6
        smooth: true
    }

    Rectangle {
        id: topBar
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: 78 * s
        color: "#00309c"
        Image {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 2 * s
            source: "images/topline.png"
            fillMode: Image.Stretch
        }
    }

    Rectangle {
        id: bottomBar
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 94 * s
        color: "#00309c"
        Image {
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 3 * s
            source: "images/bottomline.png"
            fillMode: Image.Stretch
        }

        Row {
            id: turnOffRow
            anchors { left: parent.left; leftMargin: 26 * s; verticalCenter: parent.verticalCenter }
            spacing: 8 * s
            Image {
                width: 26 * s; height: 26 * s
                anchors.verticalCenter: parent.verticalCenter
                source: turnOffArea.containsMouse ? "images/turnoff-hot.png" : "images/turnoff.png"
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Turn off computer"
                color: "white"
                font { family: root.uiFont; pixelSize: 14 * s; underline: turnOffArea.containsMouse }
            }
        }
        MouseArea {
            id: turnOffArea
            x: turnOffRow.x; y: turnOffRow.y
            width: turnOffRow.width; height: turnOffRow.height
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: turnOffDialog.visible = true
        }

        Text {
            anchors { right: parent.right; rightMargin: 26 * s; verticalCenter: parent.verticalCenter }
            color: "white"
            text: "After you log on, you can add or change accounts.\nJust go to Control Panel and click User Accounts."
            font { family: root.uiFont; pixelSize: 11 * s }
            lineHeight: 1.15
        }
    }

    // ================================================================ middle
    Item {
        id: middle
        anchors { left: parent.left; right: parent.right; top: topBar.bottom; bottom: bottomBar.top }

        Image {
            id: divider
            source: "images/divider.png"
            x: Math.round(parent.width / 2)
            width: Math.max(1, Math.round(s))
            height: 340 * s
            anchors.verticalCenter: parent.verticalCenter
        }

        Column {
            anchors { right: divider.left; rightMargin: 28 * s; verticalCenter: parent.verticalCenter; verticalCenterOffset: -20 * s }
            spacing: 18 * s
            Image {
                anchors.right: parent.right
                source: "images/xplogo.png"
                width: 137 * s * 1.15; height: 86 * s * 1.15
                smooth: true
            }
            Text {
                anchors.right: parent.right
                text: "To begin, click your user name"
                color: "white"
                font { family: root.uiFont; pixelSize: 15 * s }
            }
        }

        // ---- user tiles
        ListView {
            id: userList
            x: divider.x + 14 * s
            width: 330 * s
            height: Math.min(contentHeight, parent.height - 20 * s)
            anchors.verticalCenter: parent.verticalCenter
            model: userModel
            currentIndex: root.selectedUser
            interactive: contentHeight > height
            spacing: 6 * s
            clip: true

            delegate: Item {
                id: tile
                required property int index
                required property string name
                required property string realName
                required property string icon
                readonly property string userName: name
                readonly property bool selected: ListView.isCurrentItem
                property Item pwAnchor: pwPlaceholder
                width: 308 * s
                height: 72 * s

                Image {   // highlight of the selected user
                    anchors.fill: parent
                    source: "images/usersel.png"
                    visible: tile.selected
                    smooth: true
                }

                Image {
                    id: frame
                    x: 7 * s; y: 7 * s
                    width: 58 * s; height: 58 * s
                    source: tile.selected || tileArea.containsMouse ? "images/userframe-sel.png" : "images/userframe.png"
                    smooth: true
                    opacity: tile.selected || tileArea.containsMouse ? 1 : 0.75
                    Image {
                        id: avatar
                        anchors.centerIn: parent
                        width: 48 * s; height: 48 * s
                        // SDDM's generic default face -> XP's chess picture (same as the lock screen)
                        source: (tile.icon !== "" && tile.icon.indexOf("/sddm/faces/.face.icon") < 0) ? tile.icon : "images/chess.png"
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        onStatusChanged: if (status === Image.Error) source = "images/chess.png"
                    }
                }

                MouseArea {
                    id: tileArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedUser = tile.index;
                        root.failed = false;
                        passwordInput.text = "";
                        passwordInput.forceActiveFocus();
                    }
                }

                Column {
                    x: frame.x + frame.width + 10 * s
                    y: tile.selected ? 6 * s : (tile.height - nameText.height) / 2
                    spacing: 3 * s
                    Text {
                        id: nameText
                        text: tile.realName !== "" ? tile.realName : tile.name
                        color: "white"
                        font { family: root.titleFont; pixelSize: 19 * s }
                    }
                    Text {
                        visible: tile.selected
                        text: "Type your password"
                        color: "white"
                        font { family: root.uiFont; pixelSize: 11 * s }
                    }
                    Item {   // placeholder row: the real password row floats above (single TextInput)
                        id: pwPlaceholder
                        visible: tile.selected
                        width: 1; height: 26 * s
                    }
                }
            }
        }

        // single password row, placed on the selected tile
        Row {
            id: pwRow
            visible: root.selectedUser >= 0 && userList.currentItem !== null
            readonly property point anchorPos: {
                userList.contentY; userList.y; userList.x; root.width; root.height;   // re-evaluate on these
                const c = userList.currentItem;
                return c ? c.pwAnchor.mapToItem(middle, 0, 0) : Qt.point(0, 0);
            }
            x: anchorPos.x + shakeOffset
            y: anchorPos.y
            spacing: 6 * s
            property real shakeOffset: 0

            Item {
                width: 171 * s * 0.95; height: 24 * s
                Image { anchors.fill: parent; source: "images/password.png"; smooth: true }
                TextInput {
                    id: passwordInput
                    anchors { fill: parent; leftMargin: 6 * s; rightMargin: 6 * s }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    font { family: root.uiFont; pixelSize: 13 * s }
                    color: "black"
                    selectionColor: "#316ac5"
                    focus: true
                    clip: true
                    onAccepted: root.login()
                    onTextChanged: if (text.length > 0) root.failed = false
                    Keys.onEscapePressed: { text = ""; root.failed = false; turnOffDialog.visible = false }
                }
            }
            Image {
                width: 26 * s; height: 26 * s
                anchors.verticalCenter: parent.verticalCenter
                source: goArea.containsMouse ? "images/go-hot.png" : "images/go.png"
                MouseArea { id: goArea; anchors.fill: parent; hoverEnabled: true; onClicked: root.login() }
            }
            Image {
                width: 26 * s; height: 26 * s
                anchors.verticalCenter: parent.verticalCenter
                source: helpArea.containsMouse ? "images/help-hot.png" : "images/help.png"
                MouseArea { id: helpArea; anchors.fill: parent; hoverEnabled: true; onClicked: root.failed = !root.failed }
            }

            SequentialAnimation {
                id: shake
                NumberAnimation { target: pwRow; property: "shakeOffset"; to: -8 * s; duration: 40 }
                NumberAnimation { target: pwRow; property: "shakeOffset"; to: 8 * s; duration: 60 }
                NumberAnimation { target: pwRow; property: "shakeOffset"; to: -4 * s; duration: 50 }
                NumberAnimation { target: pwRow; property: "shakeOffset"; to: 0; duration: 40 }
            }
        }

        // ---- yellow balloon (wrong password / Caps Lock)
        Item {
            id: balloon
            readonly property bool caps: keyboard.capsLock && !root.failed && pwRow.visible
            visible: (root.failed && pwRow.visible) || caps
            x: pwRow.x + 8 * s
            y: pwRow.y + 30 * s
            width: balloonText.implicitWidth + 24 * s
            height: balloonText.implicitHeight + 30 * s

            Canvas {
                x: 26 * s; y: 0
                width: 18 * s; height: 11 * s
                onPaint: {
                    const c = getContext("2d");
                    c.reset();
                    c.fillStyle = "#ffffe1"; c.strokeStyle = "#000000"; c.lineWidth = 1;
                    c.beginPath(); c.moveTo(0, height); c.lineTo(2, 0); c.lineTo(width, height); c.closePath();
                    c.fill(); c.stroke();
                }
            }
            Rectangle {
                y: 10 * s
                width: parent.width; height: parent.height - 10 * s
                radius: 7 * s
                color: "#ffffe1"
                border.color: "black"
                Text {
                    id: balloonText
                    x: 12 * s; y: 10 * s
                    textFormat: Text.StyledText
                    color: "black"
                    font { family: root.uiFont; pixelSize: 11 * s }
                    lineHeight: 1.1
                    text: balloon.caps
                        ? "<b>Caps Lock is On</b><br><br>Having Caps Lock on may cause you to enter your password<br>incorrectly.<br><br>You should press Caps Lock to turn it off before entering<br>your password."
                        : "<b>Did you forget your password?</b><br><br>Please type your password again.<br>Be sure to use the correct uppercase and lowercase letters."
                }
            }
            Rectangle { x: 27 * s; y: 10 * s; width: 16 * s; height: 2; color: "#ffffe1" }
        }
    }

    // ================================================================ Turn Off Computer dialog
    MouseArea {
        anchors.fill: parent
        visible: turnOffDialog.visible
        onClicked: turnOffDialog.visible = false
        Rectangle { anchors.fill: parent; color: "black"; opacity: 0.45 }
    }

    Item {
        id: turnOffDialog
        visible: false
        anchors.centerIn: parent
        width: 313 * s; height: 198 * s
        onVisibleChanged: if (!visible) passwordInput.forceActiveFocus()

        MouseArea { anchors.fill: parent }
        Image { anchors.fill: parent; source: "images/turnoff-bg.png"; smooth: true }
        Text {
            x: 12 * s; y: 12 * s
            text: "Turn off computer"
            color: "white"
            font { family: root.titleFont; pixelSize: 19 * s }
        }
        Image {
            anchors { right: parent.right; rightMargin: 10 * s; top: parent.top; topMargin: 4 * s }
            width: 48 * s; height: 40 * s
            source: "images/turnoff-flag.png"
            smooth: true
        }
        Row {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 74 * s }
            spacing: 52 * s
            Repeater {
                model: [
                    { key: "standby", label: "Stand By", ok: sddm.canSuspend },
                    { key: "off",     label: "Turn Off", ok: sddm.canPowerOff },
                    { key: "restart", label: "Restart",  ok: sddm.canReboot }
                ]
                delegate: Column {
                    required property var modelData
                    spacing: 6 * s
                    opacity: modelData.ok ? 1 : 0.4
                    Image {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 32 * s; height: 32 * s
                        source: "images/to-" + modelData.key + "-" + (btnArea.pressed ? 2 : btnArea.containsMouse ? 1 : 0) + ".png"
                        MouseArea {
                            id: btnArea
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: modelData.ok
                            onClicked: {
                                turnOffDialog.visible = false;
                                if (modelData.key === "standby") sddm.suspend();
                                else if (modelData.key === "off") sddm.powerOff();
                                else sddm.reboot();
                            }
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData.label
                        color: "white"
                        font { family: root.uiFont; pixelSize: 11 * s; bold: true }
                    }
                }
            }
        }
        Image {
            anchors { right: parent.right; rightMargin: 12 * s; bottom: parent.bottom; bottomMargin: 12 * s }
            width: 66 * s; height: 21 * s
            source: "images/cancel-" + (cancelArea.pressed ? 2 : cancelArea.containsMouse ? 1 : 0) + ".png"
            Text { anchors.centerIn: parent; text: "Cancel"; color: "black"; font { family: root.uiFont; pixelSize: 11 * s } }
            MouseArea { id: cancelArea; anchors.fill: parent; hoverEnabled: true; onClicked: turnOffDialog.visible = false }
        }
    }

    Component.onCompleted: passwordInput.forceActiveFocus()
}
