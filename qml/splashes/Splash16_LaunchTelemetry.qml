import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "LAUNCH TELEMETRY"
    property string status: "VEHICLE ASCENT PROFILE..."

    Rectangle {
        anchors.fill: parent
        color: "#181818" 

        // Central Rocket Graphic
        Item {
            anchors.centerIn: parent
            width: 40; height: 180

            Rectangle {
                width: 30; height: 150
                anchors.centerIn: parent
                color: "transparent"
                border.color: "#ffaa00"
                border.width: 2
            }
            
            // Stages
            Rectangle { width: 34; height: 2; color: "#ffaa00"; y: 50; anchors.horizontalCenter: parent.horizontalCenter }
            Rectangle { width: 34; height: 2; color: "#ffaa00"; y: 110; anchors.horizontalCenter: parent.horizontalCenter }

            // Nose cone
            Canvas {
                width: 30; height: 30
                anchors.bottom: parent.top
                anchors.bottomMargin: -15
                anchors.horizontalCenter: parent.horizontalCenter
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.strokeStyle = "#ffaa00";
                    ctx.lineWidth = 2;
                    ctx.beginPath();
                    ctx.moveTo(0, 30);
                    ctx.lineTo(15, 0);
                    ctx.lineTo(30, 30);
                    ctx.stroke();
                }
            }

            // Engine Flame
            Rectangle {
                width: 20
                anchors.top: parent.bottom
                anchors.topMargin: -15
                anchors.horizontalCenter: parent.horizontalCenter
                color: "#ff3300"
                
                SequentialAnimation on height {
                    loops: Animation.Infinite
                    NumberAnimation { from: 10; to: 40; duration: 50 }
                    NumberAnimation { from: 40; to: 20; duration: 50 }
                }
            }
        }

        // Altimeter / Velocity Graphs
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.margins: 40
            spacing: 20

            // Altitude Bar
            Column {
                spacing: 5
                Text { text: "ALT"; color: "#ffaa00"; font.pixelSize: 12; font.family: "Courier New" }
                Rectangle {
                    width: 20; height: 250
                    color: "transparent"
                    border.color: "#553300"
                    
                    Rectangle {
                        width: 20; height: 50
                        color: "#ffaa00"
                        anchors.bottom: parent.bottom
                        
                        NumberAnimation on height {
                            from: 0; to: 240; duration: 15000; loops: Animation.Infinite
                        }
                    }
                }
            }

            // Velocity Bar
            Column {
                spacing: 5
                Text { text: "VEL"; color: "#ffaa00"; font.pixelSize: 12; font.family: "Courier New" }
                Rectangle {
                    width: 20; height: 250
                    color: "transparent"
                    border.color: "#553300"
                    
                    Rectangle {
                        width: 20; height: 50
                        color: "#ff7700"
                        anchors.bottom: parent.bottom
                        
                        NumberAnimation on height {
                            from: 0; to: 200; duration: 15000; easing.type: Easing.InQuad; loops: Animation.Infinite
                        }
                    }
                }
            }
        }

        // T-Minus Clock
        Text {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.margins: 20
            text: "T+ 00:01:45"
            color: "#ffaa00"
            font.pixelSize: 32
            font.bold: true
            font.family: "Courier New"
        }

        // UI Overlay
        Column {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            spacing: 5
            
            Text {
                text: root.title
                color: "#ffaa00"
                font.pixelSize: 22
                font.bold: true
                font.family: "Courier New"
            }
            Text {
                text: root.status
                color: "#aa7700"
                font.pixelSize: 14
                font.family: "Courier New"
            }
        }
    }
}
