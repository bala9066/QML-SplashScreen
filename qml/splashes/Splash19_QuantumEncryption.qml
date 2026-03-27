import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "QUANTUM ENCRYPTION"
    property string status: "GENERATING CRYPTOGRAPHIC KEY..."

    Rectangle {
        anchors.fill: parent
        color: "#010409"

        // Hex stream background
        Grid {
            id: hexGrid
            anchors.centerIn: parent
            columns: 12
            spacing: 15
            opacity: 0.1
            
            Repeater {
                model: 120
                Text {
                    id: hexChar
                    text: "0123456789ABCDEF".charAt(Math.floor(Math.random() * 16))
                    color: "#58a6ff"
                    font.family: "Courier New"
                    font.pixelSize: 20
                    
                    Timer {
                        running: true; repeat: true; interval: 100 + Math.random() * 500
                        onTriggered: hexChar.text = "0123456789ABCDEF".charAt(Math.floor(Math.random() * 16))
                    }
                }
            }
        }

        // Central Shield / Lock
        Item {
            anchors.centerIn: parent
            width: 200; height: 200
            
            Rectangle {
                anchors.fill: parent
                radius: width/2
                color: "transparent"
                border.color: "#58a6ff"
                border.width: 2
                
                RotationAnimation on rotation {
                    from: 0; to: 360; duration: 10000; loops: Animation.Infinite
                }
                
                // Dash segments
                Canvas {
                    anchors.fill: parent
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.strokeStyle = "#58a6ff";
                        ctx.lineWidth = 10;
                        for(var i=0; i<8; i++) {
                            ctx.beginPath();
                            ctx.arc(100, 100, 90, i*Math.PI/4, i*Math.PI/4 + 0.5);
                            ctx.stroke();
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                text: "SECURED"
                color: "#58a6ff"
                font.pixelSize: 26
                font.bold: true
                font.family: "Courier New"
                
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.2; to: 1.0; duration: 1000; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 1.0; to: 0.2; duration: 1000; easing.type: Easing.InOutSine }
                }
            }
        }

        // UI Overlay
        Column {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            spacing: 5
            
            Text {
                text: root.title
                color: "#58a6ff"
                font.pixelSize: 22
                font.bold: true
                font.family: "Courier New"
            }
            Text {
                text: root.status
                color: "#8b949e"
                font.pixelSize: 14
                font.family: "Consolas"
            }
        }
    }
}
