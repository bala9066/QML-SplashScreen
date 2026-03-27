import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "MIL-STD BOOT SEQUENCE"
    property string status: "VERIFYING CRYPTO MODULES..."

    Rectangle {
        anchors.fill: parent
        color: "#000000"

        // Terminal Log
        Column {
            anchors.fill: parent
            anchors.margins: 30
            spacing: 2
            
            Repeater {
                model: 20
                Text {
                    id: logText
                    property var messages: [
                        "[ OK ] Initializing Kernel...",
                        "[ OK ] Mounting /dev/mil-bus-0",
                        "[ OK ] Loading RSA-4096 Keys...",
                        "[ OK ] Authenticating BIOS Signature...",
                        "[ OK ] Stabilizing Power Subsystem...",
                        "[ OK ] Starting Telemetry Daemon...",
                        "[ OK ] Syncing Link-16 Buffer...",
                        "[WARN] Non-Standard I/O Detected",
                        "[ OK ] Patching Microcode...",
                        "[ OK ] Secure Boot Active"
                    ]
                    text: messages[index % messages.length]
                    color: index === 19 ? "#ffffff" : "#00ff00"
                    font.family: "Consolas"
                    font.pixelSize: 12
                    opacity: 0
                    
                    SequentialAnimation on opacity {
                        PauseAnimation { duration: index * 150 }
                        NumberAnimation { from:0; to:1; duration:50 }
                    }
                }
            }
            
            Text {
                text: "> _"
                color: "#00ff00"
                font.family: "Consolas"
                font.pixelSize: 12
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { from:0; to:1; duration:100 }
                    PauseAnimation { duration: 400 }
                    NumberAnimation { from:1; to:0; duration:100 }
                    PauseAnimation { duration: 400 }
                }
            }
        }

        // Progress Bar
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 4
            color: "#1a1a1a"
            
            Rectangle {
                height: parent.height
                color: "#00ff00"
                width: 0
                NumberAnimation on width {
                    from: 0; to: root.width; duration: 4000; easing.type: Easing.InOutQuad
                }
            }
        }

        // UI Overlay (Title only)
        Text {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 20
            text: root.title
            color: "#00ff00"
            font.pixelSize: 22
            font.bold: true
            font.family: "Courier New"
        }
    }
}
