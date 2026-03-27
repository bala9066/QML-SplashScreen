import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "C4ISR NETWORK NODES"
    property string status: "SYNCHRONIZING TACTICAL DATA LINKS..."

    Rectangle {
        anchors.fill: parent
        color: "#050a15"

        // Node System
        Item {
            id: world
            anchors.fill: parent
            
            Repeater {
                id: nodes
                model: 12
                Rectangle {
                    width: 10; height: 10; radius: 5
                    color: "#00ffcc"
                    x: Math.random() * (root.width - 20) + 10
                    y: Math.random() * (root.height - 100) + 50
                    
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.3; to: 1.0; duration: 1000 + Math.random() * 2000 }
                        NumberAnimation { from: 1.0; to: 0.3; duration: 1000 + Math.random() * 2000 }
                    }
                }
            }

            // Connecting Lines
            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = "#00ffcc";
                    ctx.lineWidth = 1;
                    ctx.globalAlpha = 0.2;
                    
                    var nodeObjects = [];
                    for(var i=0; i<nodes.count; i++) {
                        nodeObjects.push(nodes.itemAt(i));
                    }
                    
                    for(var i=0; i<nodeObjects.length; i++) {
                        for(var j=i+1; j<nodeObjects.length; j++) {
                            var d = Math.sqrt(Math.pow(nodeObjects[i].x - nodeObjects[j].x, 2) + Math.pow(nodeObjects[i].y - nodeObjects[j].y, 2));
                            if(d < 150) {
                                ctx.beginPath();
                                ctx.moveTo(nodeObjects[i].x + 5, nodeObjects[i].y + 5);
                                ctx.lineTo(nodeObjects[j].x + 5, nodeObjects[j].y + 5);
                                ctx.stroke();
                            }
                        }
                    }
                }
                
                Timer { running: true; repeat: true; interval: 100; onTriggered: parent.requestPaint() }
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
                color: "#00ffcc"
                font.pixelSize: 22
                font.bold: true
                font.family: "Tahoma"
            }
            Text {
                text: root.status
                color: "#008877"
                font.pixelSize: 14
                font.family: "Consolas"
            }
        }
        
        Text {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.margins: 20
            text: "ENCRYPTED - AES256 - LINK-16"
            color: "#008877"
            font.pixelSize: 12
            font.family: "Consolas"
        }
    }
}
