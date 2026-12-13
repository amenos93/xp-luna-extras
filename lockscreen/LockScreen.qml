/*
    Windows XP "Welcome screen" style lock screen for KDE Plasma 6 (kscreenlocker).
    Artwork: logonui.exe / msgina.dll bitmaps from the user's own Windows XP disc.
    Authentication flow mirrors Plasma's own LockScreenUi.qml (org.kde.plasma.desktop shell).
*/
import QtQuick
import org.kde.plasma.private.sessions
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator

Item {
    id: root

    // ---- properties/signals kscreenlocker looks for -------------------------------
    property bool debug: false
    property string notification
    signal clearPassword()
    signal notificationRepeated()
    property bool viewVisible: false

    implicitWidth: 800
    implicitHeight: 600

    // ---- metrics: XP was laid out for 800x600; scale up gently on big screens ----
    readonly property real s: Math.max(1, Math.min(width / 1024, height / 768))
    readonly property string uiFont: "Tahoma"
    readonly property string titleFont: "Franklin Gothic Medium"
    readonly property string userName: (typeof kscreenlocker_userName !== "undefined" && kscreenlocker_userName) ? kscreenlocker_userName : "User"
    readonly property string userImage: (typeof kscreenlocker_userImage !== "undefined" && kscreenlocker_userImage !== "")
        ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/") : ""

    property string pendingPassword: ""
    property bool failed: false

    // ---- authentication (same contract as Plasma's LockScreenUi) ------------------
    function submit() {
        const pw = passwordInput.text;
        root.failed = false;
        if (authenticator.pamTimeout) {
            root.pendingPassword = pw;
            passwordInput.enabled = false;
        } else {
            authenticator.respond(pw);
        }
    }

    Connections {
        target: authenticator
        ignoreUnknownSignals: true   // pamTimeout signal only exists in some kscreenlocker versions
        function onFailed(kind) {
            if (kind != 0) return;              // ignore non-interactive authenticators (fingerprint...)
            root.failed = true;
            passwordInput.text = "";
            passwordInput.enabled = true;
            passwordInput.forceActiveFocus();
            authenticator.startAuthenticating();
            shake.start();
        }
        function onSucceeded() {
            authenticator.stopAuthenticating();
            Qt.quit();
        }
        function onPamTimeoutChanged() {
            if (!authenticator.pamTimeout && root.pendingPassword.length > 0) {
                authenticator.respond(root.pendingPassword);
                root.pendingPassword = "";
                passwordInput.enabled = true;
            }
        }
        function onPromptForSecretChanged() {
            passwordInput.forceActiveFocus();
        }
    }

    Connections {
        target: root
        function onClearPassword() {
            passwordInput.text = "";
            passwordInput.forceActiveFocus();
        }
    }

    SessionManagement { id: sessionManagement }
    Connections {
        target: sessionManagement
        function onAboutToSuspend() { root.clearPassword(); }
    }

    KeyboardIndicator.KeyState { id: capsLockState; key: Qt.Key_CapsLock }

    Timer {   // heart beat: keep the PAM conversation alive while locked
        interval: 1000
        running: !authenticator.unlocked
        repeat: true
        triggeredOnStart: true
        onTriggered: authenticator.startAuthenticating()
    }

    Component.onCompleted: passwordInput.forceActiveFocus()

    // ================================================================ visuals
    Rectangle { anchors.fill: parent; color: "#5a7edc" }

    // soft light in the top-left of the blue area, as on the XP Welcome screen
    Image {
        source: "images/glow.png"
        x: 0; y: topBar.height
        width: 219 * s * 1.6; height: 207 * s * 1.6
        smooth: true
    }

    // ---- top bar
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

    // ---- bottom bar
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

        // Turn off computer
        Row {
            id: turnOffRow
            anchors { left: parent.left; leftMargin: 26 * s; verticalCenter: parent.verticalCenter }
            spacing: 8 * s
            Image {
                id: turnOffIcon
                width: 26 * s; height: 26 * s
                source: turnOffArea.containsMouse ? "images/turnoff-hot.png" : "images/turnoff.png"
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: "Turn off computer"
                color: "white"
                font { family: root.uiFont; pixelSize: 14 * s }
                font.underline: turnOffArea.containsMouse
                anchors.verticalCenter: parent.verticalCenter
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
            horizontalAlignment: Text.AlignLeft
            color: "white"
            text: "After you log on, you can add or change accounts.\nJust go to Control Panel and click User Accounts."
            font { family: root.uiFont; pixelSize: 11 * s }
            lineHeight: 1.15
        }
    }

    // ---- middle area
    Item {
        id: middle
        anchors { left: parent.left; right: parent.right; top: topBar.bottom; bottom: bottomBar.top }

        // vertical divider (fades out at both ends)
        Image {
            id: divider
            source: "images/divider.png"
            x: Math.round(parent.width / 2)
            width: Math.max(1, Math.round(s))
            height: 340 * s
            anchors.verticalCenter: parent.verticalCenter
        }

        // ---- left: logo + caption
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

        // ---- right: the (selected) user tile with password box
        Item {
            id: tile
            x: divider.x + 14 * s
            anchors.verticalCenter: parent.verticalCenter
            width: 308 * s; height: 72 * s

            Image {   // selected-user highlight
                anchors.fill: parent
                source: "images/usersel.png"
                smooth: true
            }

            // picture in its frame
            Image {
                id: frame
                x: 7 * s; y: 7 * s
                width: 58 * s; height: 58 * s
                source: "images/userframe-sel.png"
                smooth: true
                Image {
                    anchors.centerIn: parent
                    width: 48 * s; height: 48 * s
                    source: root.userImage !== "" ? root.userImage : "images/chess.png"
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                }
            }

            Column {
                x: frame.x + frame.width + 10 * s
                y: 6 * s
                spacing: 3 * s
                Text {
                    text: root.userName
                    color: "white"
                    font { family: root.titleFont; pixelSize: 19 * s }
                }
                Text {
                    text: "Type your password"
                    color: "white"
                    font { family: root.uiFont; pixelSize: 11 * s }
                }
                Row {
                    id: pwRow
                    spacing: 6 * s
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
                            onAccepted: root.submit()
                            onTextChanged: if (text.length > 0) root.failed = false
                            Keys.onEscapePressed: { text = ""; root.failed = false; turnOffDialog.visible = false }
                        }
                    }
                    Image {
                        width: 26 * s; height: 26 * s
                        anchors.verticalCenter: parent.verticalCenter
                        source: goArea.containsMouse ? "images/go-hot.png" : "images/go.png"
                        MouseArea { id: goArea; anchors.fill: parent; hoverEnabled: true; onClicked: root.submit() }
                    }
                    Image {
                        width: 26 * s; height: 26 * s
                        anchors.verticalCenter: parent.verticalCenter
                        source: helpArea.containsMouse ? "images/help-hot.png" : "images/help.png"
                        MouseArea { id: helpArea; anchors.fill: parent; hoverEnabled: true; onClicked: root.failed = !root.failed }
                    }
                }
            }

            SequentialAnimation {
                id: shake
                property real base: divider.x + 14 * s
                NumberAnimation { target: tile; property: "x"; to: shake.base - 8 * s; duration: 40 }
                NumberAnimation { target: tile; property: "x"; to: shake.base + 8 * s; duration: 60 }
                NumberAnimation { target: tile; property: "x"; to: shake.base - 4 * s; duration: 50 }
                NumberAnimation { target: tile; property: "x"; to: shake.base; duration: 40 }
            }
        }

        // ---- XP yellow balloon tooltip (wrong password / Caps Lock)
        Item {
            id: balloon
            readonly property bool caps: capsLockState.locked && !root.failed
            visible: root.failed || caps
            x: tile.x + 82 * s
            y: tile.y + tile.height + 4 * s
            width: balloonText.implicitWidth + 24 * s
            height: balloonText.implicitHeight + 20 * s + 10 * s

            Canvas {   // tail pointing up at the password box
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
            // cover the balloon border under the tail
            Rectangle { x: 27 * s; y: 10 * s; width: 16 * s; height: 2; color: "#ffffe1" }
        }
    }

    // ================================================================ Turn Off Computer dialog
    MouseArea {   // dim + swallow clicks while the dialog is open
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

        MouseArea { anchors.fill: parent }   // keep clicks inside the dialog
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
                    { key: "standby", label: "Stand By", ok: sessionManagement.canSuspend,  act: function() { sessionManagement.suspend() } },
                    { key: "off",     label: "Turn Off", ok: sessionManagement.canShutdown, act: function() { sessionManagement.requestShutdown(0) } },
                    { key: "restart", label: "Restart",  ok: sessionManagement.canReboot,   act: function() { sessionManagement.requestReboot(0) } }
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
                            onClicked: { turnOffDialog.visible = false; modelData.act() }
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
}
