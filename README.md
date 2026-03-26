# QML Animated Splash Screen Library

A **reusable QML splash screen library** for Qt 5.14.2 C++ applications, featuring **10 stunning RF/Hardware/Communication-themed** animated splash screens. Drop it into any Qt Widgets app with just 4 lines of code.

![Qt 5.14.2](https://img.shields.io/badge/Qt-5.14.2-green) ![QML](https://img.shields.io/badge/QML-2.14-blue) ![License](https://img.shields.io/badge/License-MIT-orange)

---

## 🎬 Available Splash Screens

| # | Name | Description |
|---|------|-------------|
| 1 | **Spectrum Analyzer** | Live frequency bars with peak hold, dBm grid, RBW/VBW labels |
| 2 | **16-QAM Constellation** | Constellation diagram with noise scatter, EVM circles, SNR readout |
| 3 | **Radar PPI** | Rotating sweep beam with target tracking, range rings, compass labels |
| 4 | **Oscilloscope** | Dual-channel scope (sine + square), trigger line, time/div labels |
| 5 | **PCB Circuit Trace** | Signal traces lighting up a board with IC chips (CPU, FPGA, ADC, DAC) |
| 6 | **RF Propagation** | Antenna tower with emanating RF waves, receiver with RSSI bars |
| 7 | **Satellite Link** | Earth curve, LEO satellite with solar panels, uplink/downlink data packets |
| 8 | **Waveform Generator** | 4 waveforms (sine, square, triangle, sawtooth) with frequency labels |
| 9 | **Waterfall FFT** | Color-mapped scrolling spectrum with live line plot overlay |
| 10 | **Network Topology** | Nodes (Router, Switches, SG, SA, VNA) with animated data packets |

Each splash screen displays:
- **Custom application title** (e.g. "RF APPLICATION")
- **Sequential status messages** (e.g. "SG Initializing...", "SA Initialized")
- **Animated progress bar**

---

## 📁 Project Structure

```
qml_splashscreen/
├── qml/                          # Reusable QML splash screens
│   ├── splashes/
│   │   ├── SplashBase.qml        # Base template (title, status, progress bar)
│   │   ├── Splash1_Spectrum.qml
│   │   ├── Splash2_Constellation.qml
│   │   ├── Splash3_Radar.qml
│   │   ├── Splash4_Oscilloscope.qml
│   │   ├── Splash5_CircuitTrace.qml
│   │   ├── Splash6_RFPropagation.qml
│   │   ├── Splash7_Satellite.qml
│   │   ├── Splash8_Waveform.qml
│   │   ├── Splash9_Waterfall.qml
│   │   └── Splash10_Network.qml
│   ├── GalleryScreen.qml         # Interactive gallery to browse all splashes
│   ├── components/
│   │   └── SplashCard.qml
│   └── main.qml
├── qml_splashscreen.pro          # Standalone gallery app
├── main.cpp
├── qml.qrc
└── testapp/                      # Example: Qt Widgets integration
    ├── testapp.pro
    ├── main.cpp
    ├── splashwindow.h / .cpp     # Reusable C++ splash wrapper
    ├── splashwindow.ui           # UI file (promoted QQuickWidget)
    ├── mainwindow.h / .cpp
    ├── mainwindow.ui
    ├── SplashLoader.qml
    └── testapp_qml.qrc
```

---

## 🚀 Quick Start

### Prerequisites
- **Qt 5.14.2** with MinGW 32/64-bit
- Modules: `quick`, `quickwidgets`, `quickcontrols2`

### Option 1: Run the Gallery App (browse all 10 splashes)

```bash
cd qml_splashscreen
qmake qml_splashscreen.pro
mingw32-make
release/qml_splashscreen.exe
```

### Option 2: Run the Test App (splash → main window flow)

```bash
cd qml_splashscreen/testapp
qmake testapp.pro
mingw32-make
release/testapp.exe
```

---

## 🔧 How to Use in Your Own Application

### Step 1: Copy Files

Copy these into your project:
- `qml/splashes/` folder (all QML splash files)
- `testapp/SplashLoader.qml`
- `testapp/splashwindow.h`, `splashwindow.cpp`, `splashwindow.ui`

### Step 2: Add to your `.pro` file

```qmake
QT += quick quickwidgets quickcontrols2

SOURCES += splashwindow.cpp
HEADERS += splashwindow.h
FORMS   += splashwindow.ui
RESOURCES += your_qml.qrc
```

### Step 3: Create a `.qrc` file referencing the QML files

```xml
<RCC>
  <qresource prefix="/">
    <file alias="qml/splashes/SplashBase.qml">path/to/SplashBase.qml</file>
    <file alias="qml/splashes/Splash3_Radar.qml">path/to/Splash3_Radar.qml</file>
    <!-- Add whichever splashes you need -->
    <file alias="qml/SplashLoader.qml">path/to/SplashLoader.qml</file>
  </qresource>
</RCC>
```

### Step 4: Use in your `main.cpp`

```cpp
#include "splashwindow.h"
#include "mainwindow.h"
#include <QApplication>

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);

    MainWindow mainWindow;

    // Create splash screen
    SplashWindow splash;
    splash.setTitle("MY APPLICATION");
    splash.setStatusMessages({
        "Module A Initializing...",
        "Module A Ready",
        "Module B Initializing...",
        "System Ready"
    });
    splash.setSplashType("Splash3_Radar");  // Choose any of the 10

    // When splash finishes → show main window
    QObject::connect(&splash, &SplashWindow::splashFinished, [&]() {
        mainWindow.show();
    });

    splash.start();
    return app.exec();
}
```

### Available Splash Types

Pass any of these strings to `setSplashType()`:

| String | Animation |
|--------|-----------|
| `Splash1_Spectrum` | Spectrum Analyzer |
| `Splash2_Constellation` | QAM Constellation |
| `Splash3_Radar` | Radar PPI |
| `Splash4_Oscilloscope` | Oscilloscope |
| `Splash5_CircuitTrace` | PCB Circuit Trace |
| `Splash6_RFPropagation` | RF Propagation |
| `Splash7_Satellite` | Satellite Link |
| `Splash8_Waveform` | Waveform Generator |
| `Splash9_Waterfall` | Waterfall FFT |
| `Splash10_Network` | Network Topology |

---

## 🎨 Customization

### Change Title & Status Messages
```cpp
splash.setTitle("YOUR APP NAME");
splash.setStatusMessages({"Step 1...", "Step 2...", "Done"});
```

### Change Splash Duration
Edit the `Timer` interval in `SplashLoader.qml`:
```qml
Timer {
    interval: root.statusMessages.length * 1500 + 2000  // Adjust timing here
}
```

### Create Your Own Splash
1. Create a new QML file inheriting `SplashBase`:
```qml
import QtQuick 2.14
SplashBase {
    // Your custom animation here
    Canvas {
        anchors.fill: parent
        z: 10
        // Draw your animation
    }
}
```
2. Add it to the `.qrc` file
3. Use it: `splash.setSplashType("YourCustomSplash");`

---

## 📋 Architecture Notes

- **No dynamic widget creation** — `QQuickWidget` is promoted in `.ui` (Qt Designer)
- **SplashBase.qml** — shared template providing title display, status ticker, progress bar, and back button
- **SplashLoader.qml** — bridge between C++ context properties and QML's `globalSettings`
- **splashwindow.h/cpp** — clean C++ wrapper; only 4 public methods

---

## 🛠 Built With

- Qt 5.14.2
- QML / Qt Quick 2.14
- Qt Quick Controls 2
- Qt Graphical Effects
- MinGW 64-bit
