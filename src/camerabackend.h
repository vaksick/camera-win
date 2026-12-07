#pragma once

#include <QCameraDevice>
#include <QCameraFormat>
#include <QObject>
#include <QSettings>
#include <QSize>
#include <QTranslator>
#include <QUrl>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

// Thin backend exposed to QML as a singleton. It handles the things QML is not
// good at: output folder management, file naming, desktop integration,
// persistent settings and camera format selection.
class CameraBackend : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    // Output location
    Q_PROPERTY(QString outputFolder READ outputFolder WRITE setOutputFolder NOTIFY outputFolderChanged)
    Q_PROPERTY(QUrl outputFolderUrl READ outputFolderUrl NOTIFY outputFolderChanged)
    Q_PROPERTY(QString defaultOutputFolder READ defaultOutputFolder CONSTANT)

    // Last captured file (drives the thumbnail button)
    Q_PROPERTY(QUrl lastCaptureUrl READ lastCaptureUrl NOTIFY lastCaptureChanged)
    Q_PROPERTY(bool lastCaptureIsVideo READ lastCaptureIsVideo NOTIFY lastCaptureChanged)
    Q_PROPERTY(bool hasLastCapture READ hasLastCapture NOTIFY lastCaptureChanged)

    // Persistent user settings
    Q_PROPERTY(QString cameraId READ cameraId WRITE setCameraId NOTIFY cameraIdChanged)
    Q_PROPERTY(int mode READ mode WRITE setMode NOTIFY modeChanged)
    Q_PROPERTY(int gridMode READ gridMode WRITE setGridMode NOTIFY gridModeChanged)
    Q_PROPERTY(int selfTimer READ selfTimer WRITE setSelfTimer NOTIFY selfTimerChanged)
    Q_PROPERTY(int photoQuality READ photoQuality WRITE setPhotoQuality NOTIFY photoQualityChanged)
    Q_PROPERTY(QSize photoResolution READ photoResolution WRITE setPhotoResolution NOTIFY photoResolutionChanged)
    Q_PROPERTY(QSize videoResolution READ videoResolution WRITE setVideoResolution NOTIFY videoResolutionChanged)
    Q_PROPERTY(int videoFrameRate READ videoFrameRate WRITE setVideoFrameRate NOTIFY videoFrameRateChanged)
    Q_PROPERTY(bool cropPreview READ cropPreview WRITE setCropPreview NOTIFY cropPreviewChanged)

    Q_PROPERTY(QString appVersion READ appVersion CONSTANT)

    // UI language: empty string follows the system locale
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY languageChanged)
    Q_PROPERTY(QVariantList availableLanguages READ availableLanguages NOTIFY languageChanged)

public:
    enum Mode { PhotoMode = 0, VideoMode = 1 };
    Q_ENUM(Mode)

    enum GridMode { GridNone = 0, GridRuleOfThirds = 1, GridSquare = 2, GridCrosshair = 3 };
    Q_ENUM(GridMode)

    explicit CameraBackend(QObject *parent = nullptr);

    QString outputFolder() const { return m_outputFolder; }
    void setOutputFolder(const QString &folder);
    QUrl outputFolderUrl() const;
    QString defaultOutputFolder() const;

    QUrl lastCaptureUrl() const;
    bool lastCaptureIsVideo() const;
    bool hasLastCapture() const { return !m_lastCapture.isEmpty(); }

    QString cameraId() const { return m_cameraId; }
    void setCameraId(const QString &id);
    int mode() const { return m_mode; }
    void setMode(int mode);
    int gridMode() const { return m_gridMode; }
    void setGridMode(int mode);
    int selfTimer() const { return m_selfTimer; }
    void setSelfTimer(int seconds);
    int photoQuality() const { return m_photoQuality; }
    void setPhotoQuality(int quality);
    QSize photoResolution() const { return m_photoResolution; }
    void setPhotoResolution(const QSize &size);
    QSize videoResolution() const { return m_videoResolution; }
    void setVideoResolution(const QSize &size);
    int videoFrameRate() const { return m_videoFrameRate; }
    void setVideoFrameRate(int fps);
    bool cropPreview() const { return m_cropPreview; }
    void setCropPreview(bool crop);

    QString appVersion() const;

    QString language() const { return m_language; }
    void setLanguage(const QString &language);
    QVariantList availableLanguages() const;

    // Installs the app and Qt translators for the stored (or system) language.
    // Called from main() before the QML engine loads, and again on every change.
    static void installTranslators(const QString &language);
    static QString storedLanguage();

    // File naming: WIN_YYYYMMDD_HH_MM_SS_Pro.jpg / .mp4 inside the output folder
    Q_INVOKABLE QString newPhotoPath();
    Q_INVOKABLE QUrl newVideoUrl();

    Q_INVOKABLE void setLastCapture(const QString &pathOrUrl);
    Q_INVOKABLE void setOutputFolderUrl(const QUrl &url);
    Q_INVOKABLE void resetOutputFolder();
    Q_INVOKABLE bool openOutputFolder();
    Q_INVOKABLE bool openLastCapture();

    // Camera device / format helpers
    Q_INVOKABLE QString deviceId(const QCameraDevice &device) const;
    Q_INVOKABLE QVariantList resolutions(const QCameraDevice &device) const;
    Q_INVOKABLE QVariantList frameRates(const QCameraDevice &device, const QSize &resolution) const;
    Q_INVOKABLE QCameraFormat bestFormat(const QCameraDevice &device, const QSize &resolution,
                                         int frameRate) const;
    Q_INVOKABLE QString formatDuration(qint64 milliseconds) const;

signals:
    void outputFolderChanged();
    void lastCaptureChanged();
    void cameraIdChanged();
    void modeChanged();
    void gridModeChanged();
    void selfTimerChanged();
    void photoQualityChanged();
    void photoResolutionChanged();
    void videoResolutionChanged();
    void videoFrameRateChanged();
    void cropPreviewChanged();
    void languageChanged();

private:
    QString uniqueFileName(const QString &suffix) const;
    bool ensureOutputFolder() const;
    void scanForLastCapture();

    template<typename T>
    void store(T &member, const T &value, const char *key, void (CameraBackend::*signal)())
    {
        if (member == value)
            return;
        member = value;
        m_settings.setValue(QLatin1StringView(key), QVariant::fromValue(value));
        emit(this->*signal)();
    }

    QSettings m_settings;
    QString m_outputFolder;
    QString m_lastCapture;
    QString m_cameraId;
    int m_mode = PhotoMode;
    int m_gridMode = GridNone;
    int m_selfTimer = 0;
    int m_photoQuality = 3;
    QSize m_photoResolution;
    QSize m_videoResolution;
    int m_videoFrameRate = 0;
    bool m_cropPreview = false;
    QString m_language;
};
