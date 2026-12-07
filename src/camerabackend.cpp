#include "camerabackend.h"

#include <QDateTime>
#include <QDesktopServices>
#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QLibraryInfo>
#include <QLocale>
#include <QQmlEngine>
#include <QStandardPaths>

#include <algorithm>
#include <cmath>
#include <numeric>

namespace {

constexpr auto kOutputFolderKey = "output/folder";
constexpr auto kLanguageKey = "ui/language";

// Languages shipped in i18n/; English is the source language.
struct LanguageInfo
{
    const char *code;
    const char *nativeName;
};
constexpr LanguageInfo kLanguages[] = {
    {"en", "English"},
    {"uk", "Українська"},
    {"de", "Deutsch"},
    {"pl", "Polski"},
    {"fr", "Français"},
    {"es", "Español"},
};

QTranslator *appTranslator()
{
    static QTranslator *translator = new QTranslator(qApp);
    return translator;
}

QTranslator *qtTranslator()
{
    static QTranslator *translator = new QTranslator(qApp);
    return translator;
}

bool isUncompressed(QVideoFrameFormat::PixelFormat format)
{
    return format != QVideoFrameFormat::Format_Jpeg && format != QVideoFrameFormat::Format_Invalid;
}

QString aspectLabel(const QSize &size)
{
    if (size.isEmpty())
        return {};
    const int divisor = std::gcd(size.width(), size.height());
    int w = size.width() / divisor;
    int h = size.height() / divisor;
    // Normalise a few well-known ratios to their familiar names
    if (w == 8 && h == 5)
        return QStringLiteral("16:10");
    if (w > 32 || h > 32) {
        const double ratio = double(size.width()) / size.height();
        if (std::abs(ratio - 16.0 / 9.0) < 0.02)
            return QStringLiteral("16:9");
        if (std::abs(ratio - 4.0 / 3.0) < 0.02)
            return QStringLiteral("4:3");
        return QString::number(ratio, 'f', 2) + QStringLiteral(":1");
    }
    return QStringLiteral("%1:%2").arg(w).arg(h);
}

} // namespace

CameraBackend::CameraBackend(QObject *parent)
    : QObject(parent)
{
    m_outputFolder = m_settings.value(QLatin1StringView(kOutputFolderKey), defaultOutputFolder()).toString();
    m_cameraId = m_settings.value("camera/id").toString();
    m_mode = std::clamp(m_settings.value("camera/mode", int(PhotoMode)).toInt(), 0, 1);
    m_gridMode = std::clamp(m_settings.value("view/gridMode", int(GridNone)).toInt(), 0, 3);
    m_selfTimer = m_settings.value("capture/selfTimer", 0).toInt();
    m_photoQuality = std::clamp(m_settings.value("photo/quality", 3).toInt(), 0, 4);
    m_photoResolution = m_settings.value("photo/resolution").toSize();
    m_videoResolution = m_settings.value("video/resolution").toSize();
    m_videoFrameRate = m_settings.value("video/frameRate", 0).toInt();
    m_cropPreview = m_settings.value("view/cropPreview", false).toBool();
    m_language = m_settings.value(QLatin1StringView(kLanguageKey)).toString();

    scanForLastCapture();
}

QString CameraBackend::defaultOutputFolder() const
{
    QString pictures = QStandardPaths::writableLocation(QStandardPaths::PicturesLocation);
    if (pictures.isEmpty())
        pictures = QDir::homePath() + QStringLiteral("/Pictures");
    return QDir(pictures).filePath(QStringLiteral("Camera Roll"));
}

void CameraBackend::setOutputFolder(const QString &folder)
{
    const QString cleaned = folder.isEmpty() ? defaultOutputFolder() : QDir::cleanPath(folder);
    if (cleaned == m_outputFolder)
        return;
    m_outputFolder = cleaned;
    m_settings.setValue(QLatin1StringView(kOutputFolderKey), m_outputFolder);
    emit outputFolderChanged();
    scanForLastCapture();
}

QUrl CameraBackend::outputFolderUrl() const
{
    return QUrl::fromLocalFile(m_outputFolder);
}

void CameraBackend::setOutputFolderUrl(const QUrl &url)
{
    if (url.isLocalFile())
        setOutputFolder(url.toLocalFile());
}

void CameraBackend::resetOutputFolder()
{
    setOutputFolder(defaultOutputFolder());
}

QUrl CameraBackend::lastCaptureUrl() const
{
    return m_lastCapture.isEmpty() ? QUrl() : QUrl::fromLocalFile(m_lastCapture);
}

bool CameraBackend::lastCaptureIsVideo() const
{
    static const QStringList videoSuffixes = {QStringLiteral("mp4"), QStringLiteral("mkv"),
                                              QStringLiteral("webm"), QStringLiteral("mov")};
    return videoSuffixes.contains(QFileInfo(m_lastCapture).suffix().toLower());
}

void CameraBackend::setCameraId(const QString &id)
{
    store(m_cameraId, id, "camera/id", &CameraBackend::cameraIdChanged);
}

void CameraBackend::setMode(int mode)
{
    store(m_mode, std::clamp(mode, 0, 1), "camera/mode", &CameraBackend::modeChanged);
}

void CameraBackend::setGridMode(int mode)
{
    store(m_gridMode, std::clamp(mode, 0, 3), "view/gridMode", &CameraBackend::gridModeChanged);
}

void CameraBackend::setSelfTimer(int seconds)
{
    store(m_selfTimer, std::max(0, seconds), "capture/selfTimer", &CameraBackend::selfTimerChanged);
}

void CameraBackend::setPhotoQuality(int quality)
{
    store(m_photoQuality, std::clamp(quality, 0, 4), "photo/quality", &CameraBackend::photoQualityChanged);
}

void CameraBackend::setPhotoResolution(const QSize &size)
{
    store(m_photoResolution, size, "photo/resolution", &CameraBackend::photoResolutionChanged);
}

void CameraBackend::setVideoResolution(const QSize &size)
{
    store(m_videoResolution, size, "video/resolution", &CameraBackend::videoResolutionChanged);
}

void CameraBackend::setVideoFrameRate(int fps)
{
    store(m_videoFrameRate, std::max(0, fps), "video/frameRate", &CameraBackend::videoFrameRateChanged);
}

void CameraBackend::setCropPreview(bool crop)
{
    store(m_cropPreview, crop, "view/cropPreview", &CameraBackend::cropPreviewChanged);
}

QString CameraBackend::appVersion() const
{
    return QStringLiteral(APP_VERSION);
}

bool CameraBackend::ensureOutputFolder() const
{
    return QDir().mkpath(m_outputFolder);
}

QString CameraBackend::uniqueFileName(const QString &suffix) const
{
    ensureOutputFolder();
    const QDir dir(m_outputFolder);
    const QString base = QStringLiteral("WIN_%1_Pro")
                             .arg(QDateTime::currentDateTime().toString(QStringLiteral("yyyyMMdd_HH_mm_ss")));
    QString candidate = dir.filePath(base + u'.' + suffix);
    // Same-second captures get a " (2)", " (3)" ... suffix, like the Windows app
    for (int n = 2; QFileInfo::exists(candidate); ++n)
        candidate = dir.filePath(QStringLiteral("%1 (%2).%3").arg(base).arg(n).arg(suffix));
    return candidate;
}

QString CameraBackend::newPhotoPath()
{
    return uniqueFileName(QStringLiteral("jpg"));
}

QUrl CameraBackend::newVideoUrl()
{
    return QUrl::fromLocalFile(uniqueFileName(QStringLiteral("mp4")));
}

void CameraBackend::setLastCapture(const QString &pathOrUrl)
{
    const QUrl url(pathOrUrl);
    const QString path = url.isLocalFile() ? url.toLocalFile() : pathOrUrl;
    if (path.isEmpty() || path == m_lastCapture)
        return;
    m_lastCapture = path;
    emit lastCaptureChanged();
}

void CameraBackend::scanForLastCapture()
{
    const QDir dir(m_outputFolder);
    const QFileInfoList files =
        dir.entryInfoList({QStringLiteral("*.jpg"), QStringLiteral("*.jpeg"), QStringLiteral("*.mp4")},
                          QDir::Files | QDir::Readable, QDir::Time);
    const QString newest = files.isEmpty() ? QString() : files.first().absoluteFilePath();
    if (newest != m_lastCapture) {
        m_lastCapture = newest;
        emit lastCaptureChanged();
    }
}

bool CameraBackend::openOutputFolder()
{
    ensureOutputFolder();
    return QDesktopServices::openUrl(outputFolderUrl());
}

bool CameraBackend::openLastCapture()
{
    if (m_lastCapture.isEmpty() || !QFileInfo::exists(m_lastCapture))
        return openOutputFolder();
    return QDesktopServices::openUrl(lastCaptureUrl());
}

QString CameraBackend::deviceId(const QCameraDevice &device) const
{
    return QString::fromUtf8(device.id());
}

QVariantList CameraBackend::resolutions(const QCameraDevice &device) const
{
    QList<QSize> sizes;
    for (const QCameraFormat &format : device.videoFormats()) {
        const QSize size = format.resolution();
        if (!size.isEmpty() && !sizes.contains(size))
            sizes.append(size);
    }
    std::sort(sizes.begin(), sizes.end(), [](const QSize &a, const QSize &b) {
        const qint64 areaA = qint64(a.width()) * a.height();
        const qint64 areaB = qint64(b.width()) * b.height();
        return areaA != areaB ? areaA > areaB : a.width() > b.width();
    });

    QVariantList result;
    for (const QSize &size : std::as_const(sizes)) {
        const double megapixels = double(size.width()) * size.height() / 1'000'000.0;
        result.append(QVariantMap{
            {QStringLiteral("width"), size.width()},
            {QStringLiteral("height"), size.height()},
            {QStringLiteral("size"), size},
            {QStringLiteral("label"), tr("%1 × %2  (%3, %4 MP)", "resolution label: width, height, aspect ratio, megapixels")
                                          .arg(size.width())
                                          .arg(size.height())
                                          .arg(aspectLabel(size))
                                          .arg(megapixels, 0, 'f', 1)},
        });
    }
    return result;
}

QVariantList CameraBackend::frameRates(const QCameraDevice &device, const QSize &resolution) const
{
    QList<int> rates;
    for (const QCameraFormat &format : device.videoFormats()) {
        if (resolution.isValid() && format.resolution() != resolution)
            continue;
        const int fps = qRound(format.maxFrameRate());
        if (fps > 0 && !rates.contains(fps))
            rates.append(fps);
    }
    std::sort(rates.begin(), rates.end(), std::greater<>());

    QVariantList result;
    for (int fps : std::as_const(rates))
        result.append(fps);
    return result;
}

QCameraFormat CameraBackend::bestFormat(const QCameraDevice &device, const QSize &resolution,
                                        int frameRate) const
{
    const QList<QCameraFormat> formats = device.videoFormats();
    if (formats.isEmpty())
        return {};

    // Fall back to the largest resolution when none (or an unsupported one) is requested
    QSize target = resolution;
    const bool supported = std::any_of(formats.cbegin(), formats.cend(), [&](const QCameraFormat &f) {
        return f.resolution() == target;
    });
    if (!target.isValid() || !supported) {
        target = {};
        for (const QCameraFormat &f : formats) {
            const QSize s = f.resolution();
            if (qint64(s.width()) * s.height() > qint64(target.width()) * target.height())
                target = s;
        }
    }

    QCameraFormat best;
    auto score = [frameRate](const QCameraFormat &f) {
        const double fps = f.maxFrameRate();
        // Prefer an exact frame-rate match, otherwise the fastest format
        double s = frameRate > 0 ? -std::abs(fps - frameRate) * 10.0 : fps;
        if (isUncompressed(f.pixelFormat()))
            s += 0.5; // small tie-breaker: avoid MJPEG decoding at equal frame rate
        return s;
    };
    for (const QCameraFormat &f : formats) {
        if (f.resolution() != target)
            continue;
        if (best.isNull() || score(f) > score(best))
            best = f;
    }
    return best;
}

QString CameraBackend::formatDuration(qint64 milliseconds) const
{
    const qint64 totalSeconds = std::max<qint64>(0, milliseconds / 1000);
    const qint64 hours = totalSeconds / 3600;
    const qint64 minutes = (totalSeconds / 60) % 60;
    const qint64 seconds = totalSeconds % 60;
    if (hours > 0)
        return QStringLiteral("%1:%2:%3")
            .arg(hours)
            .arg(minutes, 2, 10, QLatin1Char('0'))
            .arg(seconds, 2, 10, QLatin1Char('0'));
    return QStringLiteral("%1:%2").arg(minutes, 2, 10, QLatin1Char('0')).arg(seconds, 2, 10, QLatin1Char('0'));
}

QString CameraBackend::storedLanguage()
{
    return QSettings().value(QLatin1StringView(kLanguageKey)).toString();
}

void CameraBackend::installTranslators(const QString &language)
{
    QTranslator *app = appTranslator();
    QTranslator *qt = qtTranslator();
    QCoreApplication::removeTranslator(app);
    QCoreApplication::removeTranslator(qt);

    const QLocale locale = language.isEmpty() ? QLocale::system() : QLocale(language);
    QLocale::setDefault(locale);

    // English is the source language: an empty translator is the correct result
    if (app->load(locale, QStringLiteral("camera-win"), QStringLiteral("_"), QStringLiteral(":/i18n")))
        QCoreApplication::installTranslator(app);
    // Qt's own strings (e.g. the native folder dialog fallback)
    if (qt->load(locale, QStringLiteral("qt"), QStringLiteral("_"),
                 QLibraryInfo::path(QLibraryInfo::TranslationsPath)))
        QCoreApplication::installTranslator(qt);
}

void CameraBackend::setLanguage(const QString &language)
{
    if (language == m_language)
        return;
    m_language = language;
    m_settings.setValue(QLatin1StringView(kLanguageKey), m_language);
    installTranslators(m_language);
    if (QQmlEngine *engine = qmlEngine(this))
        engine->retranslate();
    emit languageChanged();
}

QVariantList CameraBackend::availableLanguages() const
{
    QVariantList result;
    result.append(QVariantMap{{QStringLiteral("code"), QString()},
                              {QStringLiteral("text"), tr("System default")}});
    for (const LanguageInfo &info : kLanguages) {
        result.append(QVariantMap{{QStringLiteral("code"), QString::fromLatin1(info.code)},
                                  {QStringLiteral("text"), QString::fromUtf8(info.nativeName)}});
    }
    return result;
}
