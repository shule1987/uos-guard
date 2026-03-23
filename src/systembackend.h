#pragma once

#include <QObject>
#include <QSettings>
#include <QTimer>

class SystemBackend : public QObject
{
    Q_OBJECT
    Q_PROPERTY(double cpuUsage READ cpuUsage NOTIFY snapshotChanged)
    Q_PROPERTY(double memoryUsage READ memoryUsage NOTIFY snapshotChanged)
    Q_PROPERTY(double storageUsedPercent READ storageUsedPercent NOTIFY snapshotChanged)
    Q_PROPERTY(double storageFreePercent READ storageFreePercent NOTIFY snapshotChanged)
    Q_PROPERTY(QString lastUpdated READ lastUpdated NOTIFY snapshotChanged)
    Q_PROPERTY(QString cpuModel READ cpuModel NOTIFY hardwareInfoChanged)
    Q_PROPERTY(int cpuCores READ cpuCores NOTIFY hardwareInfoChanged)
    Q_PROPERTY(QString memoryTotalText READ memoryTotalText NOTIFY hardwareInfoChanged)
    Q_PROPERTY(QString memoryUsedText READ memoryUsedText NOTIFY snapshotChanged)
    Q_PROPERTY(QString memoryFreeText READ memoryFreeText NOTIFY snapshotChanged)
    Q_PROPERTY(QString storageTotalText READ storageTotalText NOTIFY hardwareInfoChanged)
    Q_PROPERTY(QString storageUsedText READ storageUsedText NOTIFY snapshotChanged)
    Q_PROPERTY(QString storageFreeText READ storageFreeText NOTIFY snapshotChanged)
    Q_PROPERTY(QString storageHealth READ storageHealth NOTIFY hardwareInfoChanged)
    Q_PROPERTY(QString gpuModel READ gpuModel NOTIFY hardwareInfoChanged)
    Q_PROPERTY(QString motherboardModel READ motherboardModel NOTIFY hardwareInfoChanged)
    Q_PROPERTY(QString biosVersion READ biosVersion NOTIFY hardwareInfoChanged)
    Q_PROPERTY(QString networkCardInfo READ networkCardInfo NOTIFY hardwareInfoChanged)
    Q_PROPERTY(QString soundCardInfo READ soundCardInfo NOTIFY hardwareInfoChanged)
    Q_PROPERTY(bool networkConnected READ networkConnected NOTIFY networkChanged)
    Q_PROPERTY(QString networkName READ networkName NOTIFY networkChanged)
    Q_PROPERTY(QString localIp READ localIp NOTIFY networkChanged)
    Q_PROPERTY(QString publicIp READ publicIp NOTIFY networkChanged)
    Q_PROPERTY(QString gateway READ gateway NOTIFY networkChanged)
    Q_PROPERTY(QString currentDns READ currentDns NOTIFY networkChanged)
    Q_PROPERTY(bool adminMode READ adminMode NOTIFY adminModeChanged)
    Q_PROPERTY(bool restrictedMode READ restrictedMode NOTIFY adminModeChanged)
    Q_PROPERTY(QString appVersion READ appVersion CONSTANT)
    Q_PROPERTY(QString buildVersion READ buildVersion CONSTANT)
    Q_PROPERTY(bool autoStart READ autoStart WRITE setAutoStart NOTIFY settingsChanged)
    Q_PROPERTY(QString themeMode READ themeMode WRITE setThemeMode NOTIFY settingsChanged)
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY settingsChanged)
    Q_PROPERTY(int logRetentionDays READ logRetentionDays WRITE setLogRetentionDays NOTIFY settingsChanged)
    Q_PROPERTY(int bigFileThresholdMb READ bigFileThresholdMb WRITE setBigFileThresholdMb NOTIFY settingsChanged)
    Q_PROPERTY(bool cleanSystemCache READ cleanSystemCache WRITE setCleanSystemCache NOTIFY settingsChanged)
    Q_PROPERTY(bool cleanBrowserData READ cleanBrowserData WRITE setCleanBrowserData NOTIFY settingsChanged)
    Q_PROPERTY(bool cleanSoftwareResidue READ cleanSoftwareResidue WRITE setCleanSoftwareResidue NOTIFY settingsChanged)
    Q_PROPERTY(bool notifyCleanup READ notifyCleanup WRITE setNotifyCleanup NOTIFY settingsChanged)
    Q_PROPERTY(bool notifyUpdates READ notifyUpdates WRITE setNotifyUpdates NOTIFY settingsChanged)
    Q_PROPERTY(bool notifySecurity READ notifySecurity WRITE setNotifySecurity NOTIFY settingsChanged)
    Q_PROPERTY(bool proxyEnabled READ proxyEnabled WRITE setProxyEnabled NOTIFY settingsChanged)
    Q_PROPERTY(QString proxyType READ proxyType WRITE setProxyType NOTIFY settingsChanged)
    Q_PROPERTY(QString proxyHost READ proxyHost WRITE setProxyHost NOTIFY settingsChanged)
    Q_PROPERTY(int proxyPort READ proxyPort WRITE setProxyPort NOTIFY settingsChanged)
    Q_PROPERTY(int sidebarWidth READ sidebarWidth WRITE setSidebarWidth NOTIFY sidebarStateChanged)
    Q_PROPERTY(bool sidebarHidden READ sidebarHidden WRITE setSidebarHidden NOTIFY sidebarStateChanged)

public:
    explicit SystemBackend(QObject *parent = nullptr);

    double cpuUsage() const;
    double memoryUsage() const;
    double storageUsedPercent() const;
    double storageFreePercent() const;
    QString lastUpdated() const;

    QString cpuModel() const;
    int cpuCores() const;
    QString memoryTotalText() const;
    QString memoryUsedText() const;
    QString memoryFreeText() const;
    QString storageTotalText() const;
    QString storageUsedText() const;
    QString storageFreeText() const;
    QString storageHealth() const;
    QString gpuModel() const;
    QString motherboardModel() const;
    QString biosVersion() const;
    QString networkCardInfo() const;
    QString soundCardInfo() const;

    bool networkConnected() const;
    QString networkName() const;
    QString localIp() const;
    QString publicIp() const;
    QString gateway() const;
    QString currentDns() const;

    bool adminMode() const;
    bool restrictedMode() const;
    QString appVersion() const;
    QString buildVersion() const;

    bool autoStart() const;
    QString themeMode() const;
    QString language() const;
    int logRetentionDays() const;
    int bigFileThresholdMb() const;
    bool cleanSystemCache() const;
    bool cleanBrowserData() const;
    bool cleanSoftwareResidue() const;
    bool notifyCleanup() const;
    bool notifyUpdates() const;
    bool notifySecurity() const;
    bool proxyEnabled() const;
    QString proxyType() const;
    QString proxyHost() const;
    int proxyPort() const;
    int sidebarWidth() const;
    bool sidebarHidden() const;

    void setAutoStart(bool enabled);
    void setThemeMode(const QString &mode);
    void setLanguage(const QString &language);
    void setLogRetentionDays(int days);
    void setBigFileThresholdMb(int value);
    void setCleanSystemCache(bool enabled);
    void setCleanBrowserData(bool enabled);
    void setCleanSoftwareResidue(bool enabled);
    void setNotifyCleanup(bool enabled);
    void setNotifyUpdates(bool enabled);
    void setNotifySecurity(bool enabled);
    void setProxyEnabled(bool enabled);
    void setProxyType(const QString &type);
    void setProxyHost(const QString &host);
    void setProxyPort(int port);
    void setSidebarWidth(int width);
    void setSidebarHidden(bool hidden);

    Q_INVOKABLE bool requestAdminAccess();
    Q_INVOKABLE void dropAdminAccess();
    Q_INVOKABLE QString exportHardwareReport();
    Q_INVOKABLE QString exportConfig();
    Q_INVOKABLE bool importConfig(const QString &filePath);
    Q_INVOKABLE bool restoreDefaults();
    Q_INVOKABLE bool testProxyConnection() const;
    Q_INVOKABLE void appendOperationLog(const QString &operation);
    Q_INVOKABLE QString formatBytes(qint64 bytes) const;

signals:
    void snapshotChanged();
    void hardwareInfoChanged();
    void networkChanged();
    void adminModeChanged();
    void settingsChanged();
    void sidebarStateChanged();

private:
    void loadSettings();
    void saveSettings();
    void applyThemeMode();
    void updateSnapshot();
    void updateHardwareInfo();
    void updateNetworkInfo();
    QString readFirstLine(const QString &path) const;
    QString parseCpuModel() const;
    QString parseSoundCard() const;
    QString parseGpuModel() const;
    QString detectGateway() const;
    QString detectDns() const;
    QString defaultOutputPath(const QString &baseName, const QString &suffix) const;
    void cleanupOldLogs() const;

    QTimer m_snapshotTimer;
    QSettings m_settings;
    bool m_adminMode = false;

    double m_cpuUsage = 0.0;
    double m_memoryUsage = 0.0;
    double m_storageUsedPercent = 0.0;
    double m_storageFreePercent = 100.0;
    qint64 m_memoryTotalBytes = 0;
    qint64 m_memoryUsedBytes = 0;
    qint64 m_memoryFreeBytes = 0;
    qint64 m_storageTotalBytes = 0;
    qint64 m_storageUsedBytes = 0;
    qint64 m_storageFreeBytes = 0;
    quint64 m_previousCpuTotal = 0;
    quint64 m_previousCpuIdle = 0;
    QString m_lastUpdated;

    QString m_cpuModel;
    int m_cpuCores = 0;
    QString m_gpuModel;
    QString m_motherboardModel;
    QString m_biosVersion;
    QString m_networkCardInfo;
    QString m_soundCardInfo;
    QString m_storageHealth = QStringLiteral("良好");

    bool m_networkConnected = false;
    QString m_networkName;
    QString m_localIp;
    QString m_publicIp = QStringLiteral("未获取");
    QString m_gateway = QStringLiteral("未获取");
    QString m_currentDns = QStringLiteral("未获取");

    bool m_autoStart = true;
    QString m_themeMode = QStringLiteral("system");
    QString m_language = QStringLiteral("zh_CN");
    int m_logRetentionDays = 7;
    int m_bigFileThresholdMb = 100;
    bool m_cleanSystemCache = true;
    bool m_cleanBrowserData = true;
    bool m_cleanSoftwareResidue = true;
    bool m_notifyCleanup = true;
    bool m_notifyUpdates = true;
    bool m_notifySecurity = true;
    bool m_proxyEnabled = false;
    QString m_proxyType = QStringLiteral("http");
    QString m_proxyHost;
    int m_proxyPort = 8080;
    int m_sidebarWidth = 236;
    bool m_sidebarHidden = false;
};
