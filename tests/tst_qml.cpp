#include <QApplication>
#include <QtQuickTest>

// Qt Charts draws with the Graphics View framework, which needs a QApplication, as in main.cpp
int main(int argc, char** argv)
{
    QApplication app(argc, argv);
    return quick_test_main(argc, argv, "glaciertesttool", QUICK_TEST_SOURCE_DIR);
}
