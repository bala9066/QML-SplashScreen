#include <QApplication>
#include <QQuickStyle>
#include "splashwindow.h"
#include "mainwindow.h"

int main(int argc, char *argv[])
{
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QApplication app(argc, argv);

    app.setOrganizationName("RFCorp");
    app.setApplicationName("RF Application");
    app.setFont(QFont("Segoe UI", 10));

    QQuickStyle::setStyle("Material");

    // ── Create the main window (hidden for now) ──
    MainWindow mainWindow;

    // ── Create and configure the splash screen ──
    SplashWindow splash;
    splash.setTitle("RF APPLICATION");
    splash.setStatusMessages({
        "SG Initializing...",
        "SG Initialized",
        "SA Initializing...",
        "SA Initialized",
        "VNA Calibrating...",
        "VNA Ready",
        "System Ready"
    });

    // Choose your splash animation:
    // Splash1_Spectrum, Splash2_Constellation, Splash3_Radar,
    // Splash4_Oscilloscope, Splash5_CircuitTrace, Splash6_RFPropagation,
    // Splash7_Satellite, Splash8_Waveform, Splash9_Waterfall, Splash10_Network
    splash.setSplashType("Splash3_Radar");

    // When splash finishes → show main window
    QObject::connect(&splash, &SplashWindow::splashFinished, [&]() {
        mainWindow.show();
    });

    // Start the splash
    splash.start();

    return app.exec();
}
