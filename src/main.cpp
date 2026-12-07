#include <QFont>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

#include "camerabackend.h"

namespace {

// Segoe UI is not available on Linux; pick the closest sans family fontconfig provides.
void applyUiFont(QGuiApplication &app)
{
    const QStringList families = QFontDatabase::families();
    for (const QString &candidate : {QStringLiteral("Inter"), QStringLiteral("Noto Sans")}) {
        if (families.contains(candidate)) {
            QFont font(candidate);
            font.setPointSizeF(10.5);
            font.setHintingPreference(QFont::PreferNoHinting);
            app.setFont(font);
            return;
        }
    }
}

} // namespace

int main(int argc, char *argv[])
{
    // Hardware (VAAPI/VDPAU) H.264 encoders are frequently present but broken on
    // Linux desktops, which silently aborts recordings. Default to software
    // encoding; users can still opt in by setting the variable themselves.
    if (!qEnvironmentVariableIsSet("QT_FFMPEG_ENCODING_HW_DEVICE_TYPES"))
        qputenv("QT_FFMPEG_ENCODING_HW_DEVICE_TYPES", "");

    QGuiApplication app(argc, argv);
    QGuiApplication::setOrganizationName(QStringLiteral("camera-win"));
    QGuiApplication::setApplicationName(QStringLiteral("camera-win"));
        QGuiApplication::setApplicationVersion(QStringLiteral(APP_VERSION));
    QGuiApplication::setDesktopFileName(QStringLiteral("camera-win"));
    QGuiApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("camera-win"),
                                                    QIcon(QStringLiteral(":/qt/qml/CameraApp/icons/camera-win.svg"))));

    // A non-native style that we fully customise in QML
    QQuickStyle::setStyle(QStringLiteral("Basic"));
    applyUiFont(app);
    CameraBackend::installTranslators(CameraBackend::storedLanguage());

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine, &QQmlApplicationEngine::objectCreationFailed, &app,
        []() { QCoreApplication::exit(EXIT_FAILURE); }, Qt::QueuedConnection);
    engine.loadFromModule("CameraApp", "Main");

    return QGuiApplication::exec();
}
