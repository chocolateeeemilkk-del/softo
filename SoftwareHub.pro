QT += widgets network

TEMPLATE = app
TARGET = SoftwareHub

CONFIG += c++17 release
CONFIG -= debug_and_release debug_and_release_target

SOURCES += \
    src/main.cpp

# Keep the executable and its deployed Qt runtime files together.
DESTDIR = $$OUT_PWD
OBJECTS_DIR = $$OUT_PWD/.obj
MOC_DIR = $$OUT_PWD/.moc
RCC_DIR = $$OUT_PWD/.rcc
UI_DIR = $$OUT_PWD/.ui

win32 {
    CONFIG += windows
    QMAKE_CXXFLAGS += /utf-8
}
