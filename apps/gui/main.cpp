
#include "forge/core/Forge.h"

#include <QApplication>
#include <QLabel>
#include <QMainWindow>
#include <QString>

int main(int argc, char* argv[])
{
    QApplication application(argc, argv);

    QMainWindow window;

    const auto version = forge::version();

    const QString versionText = QString::fromLatin1(
        version.data(),
        static_cast<qsizetype>(version.size())
    );

    window.setWindowTitle(
        QStringLiteral("Forge %1").arg(versionText)
    );

    auto* label = new QLabel(
        QStringLiteral("Forge development environment")
    );

    label->setAlignment(Qt::AlignCenter);

    window.setCentralWidget(label);
    window.resize(1000, 650);
    window.show();

    return application.exec();
}
