import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "PASSIVE SONAR MATRIX"
    property string status: "LISTENING ON ALL ARRAYS..."

    Rectangle {
        anchors.fill: parent
        color: "#020a1a" // Deep navy abyss

        // Center crosshair
        Rectangle {
            anchors.centerIn: parent
            width: 2; height: 20
            color: "#0077ff"
            opacity: 0.5
        }
        Rectangle {
            anchors.centerIn: parent
            width: 20; height: 2
            color: "#0077ff"
            opacity: 0.5
        }

        Repeater {
            model: 3
            Rectangle {
                anchors.centerIn: parent
                width: 0; height: 0; radius: width/2
                color: "transparent"
                border.color: "#0077ff"
                border.width: 2
                opacity: 0

                SequentialAnimation {
                    loops: Animation.Infinite
                    PauseAnimation { duration: index * 1000 }
                    ParallelAnimation {
                        NumberAnimation { target: parent; property: "width"; from: 0; to: Math.min(root.width, root.height) - 50; duration: 3000; easing.type: Easing.OutCubic }
                        NumberAnimation { target: parent; property: "height"; from: 0; to: Math.min(root.width, root.height) - 50; duration: 3000; easing.type: Easing.OutCubic }
                        NumberAnimation { target: parent; property: "opacity"; from: 1; to: 0; duration: 3000; easing.type: Easing.InQuint }
                    }
                }
            }
        }

        // Waterfall acoustic plot at bottom
        Row {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: 20
            spacing: 2
            Repeater {
                model: 50
                Rectangle {
                    width: 6
                    height: 10 + Math.random() * 30 * (1.0 + Math.sin(index * 0.2 + timeProp.v))
                    color: "#0044aa"
                    anchors.bottom: parent.bottom
                }
            }
        }

        Item {
            id: timeProp
            property real v: 0
            NumberAnimation on v { from: 0; to: 1000; duration: 200000; loops: Animation.Infinite }
        }

        // UI Overlay
        Column {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            spacing: 5
            
            Text {
                text: root.title
                color: "#00aaff"
                font.pixelSize: 22
                font.bold: true
                font.family: "Courier New"
            }
            Text {
                text: root.status
                color: "#0077cc"
                font.pixelSize: 14
                font.family: "Courier New"
            }
        }
    }
}
