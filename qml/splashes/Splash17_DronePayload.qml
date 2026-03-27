import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "UAV PAYLOAD FEED"
    property string status: "LOITERING AT WAYPOINT 4..."

    Rectangle {
        anchors.fill: parent
        color: "#1c2621" // Night-vision very dark green

        // Add a harsh vignette for camera lens feel
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#aa000000" }
                GradientStop { position: 0.2; color: "transparent" }
                GradientStop { position: 0.8; color: "transparent" }
                GradientStop { position: 1.0; color: "#aa000000" }
            }
        }
        
        // Scan lines (CRT effect)
        Repeater {
            model: root.height / 4
            Rectangle {
                width: parent.width; height: 1
                color: "#000000"
                opacity: 0.2
                y: index * 4
            }
        }

        // Targeting brackets
        Item {
            anchors.centerIn: parent
            width: 120; height: 120
            
            // Animated panning
            SequentialAnimation on x {
                loops: Animation.Infinite
                NumberAnimation { from: parent.width/2 - 60; to: parent.width/2 - 20; duration: 4000; easing.type: Easing.InOutSine }
                NumberAnimation { from: parent.width/2 - 20; to: parent.width/2 - 100; duration: 6000; easing.type: Easing.InOutSine }
                NumberAnimation { from: parent.width/2 - 100; to: parent.width/2 - 60; duration: 4000; easing.type: Easing.InOutSine }
            }

            // Top-left
            Rectangle { width: 30; height: 3; color: "#00ff66" }
            Rectangle { width: 3; height: 30; color: "#00ff66" }
            
            // Top-right
            Rectangle { anchors.right: parent.right; width: 30; height: 3; color: "#00ff66" }
            Rectangle { anchors.right: parent.right; width: 3; height: 30; color: "#00ff66" }

            // Bottom-left
            Rectangle { anchors.bottom: parent.bottom; width: 30; height: 3; color: "#00ff66" }
            Rectangle { anchors.bottom: parent.bottom; width: 3; height: 30; color: "#00ff66" }

            // Bottom-right
            Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 30; height: 3; color: "#00ff66" }
            Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 3; height: 30; color: "#00ff66" }
            
            // Center cross
            Rectangle { width: 10; height: 2; color: "#00ff66"; anchors.centerIn: parent }
            Rectangle { width: 2; height: 10; color: "#00ff66"; anchors.centerIn: parent }
            
            // Blinking Box
            Rectangle {
                width: 40; height: 40
                anchors.centerIn: parent
                color: "transparent"
                border.color: "#00ff66"
                border.width: 1
                opacity: 0
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { from:0; to:1; duration:100 }
                    PauseAnimation { duration: 400 }
                    NumberAnimation { from:1; to:0; duration:100 }
                    PauseAnimation { duration: 400 }
                }
            }
        }

        // Camera Info
        Column {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.margins: 20
            
            Text { text: "FLIR: WHOT"; color: "#00ff66"; font.pixelSize: 14; font.family: "Courier New" }
            Text { text: "CAM: 14.5 X"; color: "#00ff66"; font.pixelSize: 14; font.family: "Courier New" }
            Text { text: "BAT: 84%"; color: "#00ff66"; font.pixelSize: 14; font.family: "Courier New" }
        }

        // Location Info
        Column {
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.margins: 20
            
            Text { text: "LAT: 34.0522 N"; color: "#00ff66"; font.pixelSize: 14; font.family: "Courier New" }
            Text { text: "LON: 118.2437 W"; color: "#00ff66"; font.pixelSize: 14; font.family: "Courier New" }
        }

        // UI Overlay
        Column {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            spacing: 5
            
            Text {
                text: root.title
                color: "#00ff66"
                font.pixelSize: 22
                font.bold: true
                font.family: "Courier New"
            }
            Text {
                text: root.status
                color: "#00aa44"
                font.pixelSize: 14
                font.family: "Courier New"
            }
        }
    }
}
