#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "systembackend.h"

int main(int argc, char *argv[])
{
    QGuiApplication::setHighDpiScaleFactorRoundingPolicy(
        Qt::HighDpiScaleFactorRoundingPolicy::PassThrough);
    QGuiApplication app(argc, argv);
    QCoreApplication::setOrganizationName(QStringLiteral("safe"));
    QCoreApplication::setApplicationName(QStringLiteral("电脑管家"));
    QCoreApplication::setApplicationVersion(QStringLiteral("1.0.0"));
    QGuiApplication::setApplicationDisplayName(QStringLiteral("电脑管家"));

    SystemBackend systemBackend;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("SystemBackend"), &systemBackend);
    engine.addImportPath(QStringLiteral("qrc:/qml"));
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreated,
        &app,
        [&app](QObject *obj, const QUrl &objUrl) {
            if (!obj)
                QCoreApplication::exit(-1);
            Q_UNUSED(objUrl);
        },
        Qt::QueuedConnection);

    engine.load(QUrl(QStringLiteral("qrc:/qml/Main.qml")));

    return app.exec();
}
