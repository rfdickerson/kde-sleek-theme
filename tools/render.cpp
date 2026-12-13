// Render a Qt Quick scene using the same Qt and KDE modules as the desktop.
#include <QApplication>
#include <QQuickView>
#include <QQmlEngine>
#include <QTimer>
#include <QFileInfo>
#include <QFont>

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    if (argc != 3) return 2;
    app.setFont(QFont("IBM Plex Sans", 10));
    // On Qt 6.12 the Aurorae preview owns a process-wide QML engine.
    // Initialize Qt's shared compilation cache before loading that plugin
    // so the cache outlives the plugin's engine at shutdown.
    if (QFileInfo(argv[1]).fileName() == "Windows.qml") {
        QQmlEngine bootstrap;
        bootstrap.evaluate(QStringLiteral("0"));
    }
    QQuickView view;
    view.setSource(QUrl::fromLocalFile(QFileInfo(argv[1]).absoluteFilePath()));
    if (view.status() != QQuickView::Ready) return 1;
    view.show();
    QTimer::singleShot(1100, [&] {
        app.exit(view.grabWindow().save(argv[2]) ? 0 : 1);
    });
    return app.exec();
}
