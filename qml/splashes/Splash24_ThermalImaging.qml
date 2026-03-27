import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "THERMAL IMAGING"
    property string status: "CALIBRATING IR SENSOR ARRAY..."

    Rectangle {
        anchors.fill: parent
        
        // Heatmap background (animated gradients)
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                id: heatGradient
                GradientStop { position: 0.0; color: "#000033" }
                GradientStop { position: 0.4; color: "#440066" }
                GradientStop { position: 0.7; color: "#ff3300" }
                GradientStop { position: 1.0; color: "#ffffcc" }
            }
            
            // Pulse the gradient colors slightly
            ColorAnimation on color { from: "#ffffcc"; to: "#ffaa00"; duration: 2000; loops: Animation.Infinite }
        }

        // Blurred heat blobs
        Repeater {
            model: 8
            Rectangle {
                width: 100 + Math.random() * 200
                height: width
                radius: width/2
                color: "#ffaa00"
                opacity: 0.3
                x: Math.random() * root.width - 100
                y: Math.random() * root.height - 100
                
                SequentialAnimation on x {
                    loops: Animation.Infinite
                    NumberAnimation { from: parent.x; to: parent.x + 100; duration: 4000; easing.type: Easing.InOutSine }
                    NumberAnimation { from: parent.x + 100; to: parent.x; duration: 4000; easing.type: Easing.InOutSine }
                }
            }
        }

        // Crosshairs
        Rectangle { width: 2; height: 40; color: "#ffffff"; anchors.centerIn: parent }
        Rectangle { width: 40; height: 2; color: "#ffffff"; anchors.centerIn: parent }

        // UI Overlay
        Column {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            spacing: 5
            
            Text {
                text: root.title
                color: "#ffffff"
                font.pixelSize: 22
                font.bold: true
                font.family: "Arial"
            }
            Text {
                text: root.status
                color: "#ffccaa"
                font.pixelSize: 14
                font.family: "Consolas"
            }
        }
    }
}
