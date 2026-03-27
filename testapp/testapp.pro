QT += core gui widgets quick quickwidgets quickcontrols2 printsupport

CONFIG += c++11

SOURCES += \
    main.cpp \
    splashwindow.cpp \
    mainwindow.cpp \
    qcustomplot/qcustomplot.cpp

HEADERS += \
    splashwindow.h \
    mainwindow.h \
    qcustomplot/qcustomplot.h

# --- NI-VISA Hardware Integration ---
# Make sure NI-VISA x64 is installed. Adjust paths if necessary.
# Uncomment the following line to compile with LIVE hardware connections!
# DEFINES += USE_VISA

win32:contains(DEFINES, USE_VISA) {
    INCLUDEPATH += "C:/Program Files/IVI Foundation/VISA/Win64/Include"
    LIBS += -L"C:/Program Files/IVI Foundation/VISA/Win64/Lib_x64/msc" -lvisa64
}

FORMS += \
    splashwindow.ui \
    mainwindow.ui

RESOURCES += testapp_qml.qrc

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target
