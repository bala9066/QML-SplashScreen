QT += core gui widgets quick quickwidgets quickcontrols2

CONFIG += c++11

SOURCES += \
    main.cpp \
    splashwindow.cpp \
    mainwindow.cpp

HEADERS += \
    splashwindow.h \
    mainwindow.h

FORMS += \
    splashwindow.ui \
    mainwindow.ui

RESOURCES += testapp_qml.qrc

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target
