// SplashLoader.qml — Thin loader that the QQuickWidget loads.
// It creates the chosen splash QML component and provides the
// globalSettings context that SplashBase expects.
import QtQuick 2.14
import QtQuick.Controls 2.14

Item {
    id: root
    width: 900
    height: 560

    // These are set from C++ via QQmlContext
    property string splashTitle: "RF APPLICATION"
    property var statusMessages: ["Initializing..."]
    property string splashSource: "qrc:/qml/splashes/Splash3_Radar.qml"

    // Provide globalSettings that SplashBase.qml reads
    QtObject {
        id: globalSettings
        property string splashTitle: root.splashTitle
        property var statusMessages: root.statusMessages
    }

    // StackView (SplashBase references this for the back button)
    // In splash-only mode, we just ignore the back button
    QtObject {
        id: stackView
        function pop() {
            // Signal to C++ that splash is done
            root.backRequested();
        }
    }

    signal backRequested()
    signal splashComplete()

    Loader {
        id: splashLoader
        anchors.fill: parent
        source: root.splashSource
    }

    // Auto-complete timer: wait for all status messages + buffer
    Timer {
        id: autoCompleteTimer
        // 1.5s per message + 2s buffer
        interval: root.statusMessages.length * 1500 + 2000
        running: true
        onTriggered: root.splashComplete()
    }
}
