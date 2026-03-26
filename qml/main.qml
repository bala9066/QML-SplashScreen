import QtQuick 2.14
import QtQuick.Controls 2.14
import QtQuick.Controls.Material 2.14
import QtQuick.Window 2.14

ApplicationWindow {
    id: mainWindow
    width: 900
    height: 560
    visible: true
    title: qsTr("Splash Screen Gallery")
    color: "#0d1117"

    Material.theme: Material.Dark
    Material.accent: "#58a6ff"

    // Global settings
    QtObject {
        id: globalSettings
        property string splashTitle: "RF APPLICATION"
        property var statusMessages: [
            "SG Initializing...",
            "SG Initialized",
            "SA Initializing...",
            "SA Initialized",
            "System Ready"
        ]
    }

    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: galleryCmp

        pushEnter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 350; easing.type: Easing.OutQuart }
                NumberAnimation { property: "scale"; from: 0.92; to: 1; duration: 350; easing.type: Easing.OutQuart }
            }
        }
        pushExit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 250 }
        }
        popEnter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 350 }
        }
        popExit: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 250 }
                NumberAnimation { property: "scale"; from: 1; to: 0.92; duration: 250 }
            }
        }
    }

    Component {
        id: galleryCmp
        GalleryScreen {}
    }
}
