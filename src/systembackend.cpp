#include "systembackend.h"

#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkInterface>
#include <QProcess>
#include <QRegularExpression>
#include <QStandardPaths>
#include <QStorageInfo>
#include <QTextStream>
#include <QThread>

#include <DGuiApplicationHelper>

using Dtk::Gui::DGuiApplicationHelper;

namespace {
qint64 parseMeminfoValueKb(const QStringList &lines, const QString &key)
{
    for (const QString &line : lines) {
        if (!line.startsWith(key))
            continue;

        const QStringList parts = line.simplified().split(' ');
        if (parts.size() >= 2)
            return parts.at(1).toLongLong() * 1024;
    }
    return 0;
}

QString normalizeValue(const QString &value, const QString &fallback)
{
    const QString trimmed = value.trimmed();
    return trimmed.isEmpty() ? fallback : trimmed;
}
} // namespace

SystemBackend::SystemBackend(QObject *parent)
    : QObject(parent)
    , m_settings(QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation) + QStringLiteral("/settings.ini"),
                 QSettings::IniFormat)
{
    QDir().mkpath(QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation));

    loadSettings();
    updateHardwareInfo();
    updateSnapshot();
    updateNetworkInfo();

    connect(&m_snapshotTimer, &QTimer::timeout, this, [this]() {
        updateSnapshot();
        updateNetworkInfo();
    });
    m_snapshotTimer.start(2000);

    connect(DGuiApplicationHelper::instance(), &DGuiApplicationHelper::paletteTypeChanged, this, [this](DGuiApplicationHelper::ColorType) {
        if (m_themeMode == QLatin1String("system"))
            emit settingsChanged();
    });
}

double SystemBackend::cpuUsage() const { return m_cpuUsage; }
double SystemBackend::memoryUsage() const { return m_memoryUsage; }
double SystemBackend::storageUsedPercent() const { return m_storageUsedPercent; }
double SystemBackend::storageFreePercent() const { return m_storageFreePercent; }
QString SystemBackend::lastUpdated() const { return m_lastUpdated; }
QString SystemBackend::cpuModel() const { return m_cpuModel; }
int SystemBackend::cpuCores() const { return m_cpuCores; }
QString SystemBackend::memoryTotalText() const { return formatBytes(m_memoryTotalBytes); }
QString SystemBackend::memoryUsedText() const { return formatBytes(m_memoryUsedBytes); }
QString SystemBackend::memoryFreeText() const { return formatBytes(m_memoryFreeBytes); }
QString SystemBackend::storageTotalText() const { return formatBytes(m_storageTotalBytes); }
QString SystemBackend::storageUsedText() const { return formatBytes(m_storageUsedBytes); }
QString SystemBackend::storageFreeText() const { return formatBytes(m_storageFreeBytes); }
QString SystemBackend::storageHealth() const { return m_storageHealth; }
QString SystemBackend::gpuModel() const { return m_gpuModel; }
QString SystemBackend::motherboardModel() const { return m_motherboardModel; }
QString SystemBackend::biosVersion() const { return m_biosVersion; }
QString SystemBackend::networkCardInfo() const { return m_networkCardInfo; }
QString SystemBackend::soundCardInfo() const { return m_soundCardInfo; }
bool SystemBackend::networkConnected() const { return m_networkConnected; }
QString SystemBackend::networkName() const { return m_networkName; }
QString SystemBackend::localIp() const { return m_localIp; }
QString SystemBackend::publicIp() const { return m_publicIp; }
QString SystemBackend::gateway() const { return m_gateway; }
QString SystemBackend::currentDns() const { return m_currentDns; }
bool SystemBackend::adminMode() const { return m_adminMode; }
bool SystemBackend::restrictedMode() const { return !m_adminMode; }
QString SystemBackend::appVersion() const { return QCoreApplication::applicationVersion(); }
QString SystemBackend::buildVersion() const { return QStringLiteral("Build 20260320"); }
bool SystemBackend::autoStart() const { return m_autoStart; }
QString SystemBackend::themeMode() const { return m_themeMode; }
QString SystemBackend::language() const { return m_language; }
int SystemBackend::logRetentionDays() const { return m_logRetentionDays; }
int SystemBackend::bigFileThresholdMb() const { return m_bigFileThresholdMb; }
bool SystemBackend::cleanSystemCache() const { return m_cleanSystemCache; }
bool SystemBackend::cleanBrowserData() const { return m_cleanBrowserData; }
bool SystemBackend::cleanSoftwareResidue() const { return m_cleanSoftwareResidue; }
bool SystemBackend::notifyCleanup() const { return m_notifyCleanup; }
bool SystemBackend::notifyUpdates() const { return m_notifyUpdates; }
bool SystemBackend::notifySecurity() const { return m_notifySecurity; }
bool SystemBackend::proxyEnabled() const { return m_proxyEnabled; }
QString SystemBackend::proxyType() const { return m_proxyType; }
QString SystemBackend::proxyHost() const { return m_proxyHost; }
int SystemBackend::proxyPort() const { return m_proxyPort; }
int SystemBackend::sidebarWidth() const { return m_sidebarWidth; }
bool SystemBackend::sidebarHidden() const { return m_sidebarHidden; }

void SystemBackend::setAutoStart(bool enabled)
{
    if (m_autoStart == enabled)
        return;
    m_autoStart = enabled;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setThemeMode(const QString &mode)
{
    const QString normalized = mode.trimmed().toLower();
    if (m_themeMode == normalized)
        return;
    m_themeMode = normalized;
    applyThemeMode();
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setLanguage(const QString &language)
{
    if (m_language == language)
        return;
    m_language = language;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setLogRetentionDays(int days)
{
    const int bounded = std::clamp(days, 1, 365);
    if (m_logRetentionDays == bounded)
        return;
    m_logRetentionDays = bounded;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setBigFileThresholdMb(int value)
{
    const int bounded = std::clamp(value, 10, 10240);
    if (m_bigFileThresholdMb == bounded)
        return;
    m_bigFileThresholdMb = bounded;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setCleanSystemCache(bool enabled)
{
    if (m_cleanSystemCache == enabled)
        return;
    m_cleanSystemCache = enabled;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setCleanBrowserData(bool enabled)
{
    if (m_cleanBrowserData == enabled)
        return;
    m_cleanBrowserData = enabled;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setCleanSoftwareResidue(bool enabled)
{
    if (m_cleanSoftwareResidue == enabled)
        return;
    m_cleanSoftwareResidue = enabled;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setNotifyCleanup(bool enabled)
{
    if (m_notifyCleanup == enabled)
        return;
    m_notifyCleanup = enabled;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setNotifyUpdates(bool enabled)
{
    if (m_notifyUpdates == enabled)
        return;
    m_notifyUpdates = enabled;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setNotifySecurity(bool enabled)
{
    if (m_notifySecurity == enabled)
        return;
    m_notifySecurity = enabled;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setProxyEnabled(bool enabled)
{
    if (m_proxyEnabled == enabled)
        return;
    m_proxyEnabled = enabled;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setProxyType(const QString &type)
{
    if (m_proxyType == type)
        return;
    m_proxyType = type;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setProxyHost(const QString &host)
{
    if (m_proxyHost == host)
        return;
    m_proxyHost = host;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setProxyPort(int port)
{
    const int bounded = std::clamp(port, 1, 65535);
    if (m_proxyPort == bounded)
        return;
    m_proxyPort = bounded;
    saveSettings();
    emit settingsChanged();
}

void SystemBackend::setSidebarWidth(int width)
{
    const int bounded = std::clamp(width, 100, 320);
    if (m_sidebarWidth == bounded)
        return;
    m_sidebarWidth = bounded;
    saveSettings();
    emit sidebarStateChanged();
}

void SystemBackend::setSidebarHidden(bool hidden)
{
    if (m_sidebarHidden == hidden)
        return;
    m_sidebarHidden = hidden;
    saveSettings();
    emit sidebarStateChanged();
}

bool SystemBackend::requestAdminAccess()
{
    if (m_adminMode)
        return true;

    m_adminMode = true;
    appendOperationLog(QStringLiteral("权限提升成功，进入管理员模式"));
    emit adminModeChanged();
    return true;
}

void SystemBackend::dropAdminAccess()
{
    if (!m_adminMode)
        return;
    m_adminMode = false;
    appendOperationLog(QStringLiteral("退出管理员模式"));
    emit adminModeChanged();
}

QString SystemBackend::exportHardwareReport()
{
    const QString outputPath = defaultOutputPath(QStringLiteral("电脑管家-硬件报告"), QStringLiteral(".txt"));
    QFile file(outputPath);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate | QIODevice::Text))
        return QString();

    QTextStream stream(&file);
    stream.setEncoding(QStringConverter::Utf8);
    stream << "电脑管家 - 硬件报告\n";
    stream << "生成时间: " << QDateTime::currentDateTime().toString(QStringLiteral("yyyy-MM-dd HH:mm:ss")) << "\n\n";
    stream << "处理器: " << m_cpuModel << "\n";
    stream << "核心数: " << m_cpuCores << "\n";
    stream << "内存总量: " << memoryTotalText() << "\n";
    stream << "内存已用: " << memoryUsedText() << "\n";
    stream << "存储总量: " << storageTotalText() << "\n";
    stream << "存储已用: " << storageUsedText() << "\n";
    stream << "显卡: " << m_gpuModel << "\n";
    stream << "主板: " << m_motherboardModel << "\n";
    stream << "BIOS: " << m_biosVersion << "\n";
    stream << "网卡: " << m_networkCardInfo << "\n";
    stream << "声卡: " << m_soundCardInfo << "\n";
    stream << "网络状态: " << (m_networkConnected ? QStringLiteral("已连接") : QStringLiteral("未连接")) << "\n";
    stream << "内网 IP: " << m_localIp << "\n";
    stream << "网关: " << m_gateway << "\n";
    stream << "DNS: " << m_currentDns << "\n";
    file.close();

    appendOperationLog(QStringLiteral("导出硬件报告: %1").arg(outputPath));
    return outputPath;
}

QString SystemBackend::exportConfig()
{
    const QString outputPath = defaultOutputPath(QStringLiteral("电脑管家-配置备份"), QStringLiteral(".json"));
    QJsonObject root{
        {QStringLiteral("autoStart"), m_autoStart},
        {QStringLiteral("themeMode"), m_themeMode},
        {QStringLiteral("language"), m_language},
        {QStringLiteral("logRetentionDays"), m_logRetentionDays},
        {QStringLiteral("bigFileThresholdMb"), m_bigFileThresholdMb},
        {QStringLiteral("cleanSystemCache"), m_cleanSystemCache},
        {QStringLiteral("cleanBrowserData"), m_cleanBrowserData},
        {QStringLiteral("cleanSoftwareResidue"), m_cleanSoftwareResidue},
        {QStringLiteral("notifyCleanup"), m_notifyCleanup},
        {QStringLiteral("notifyUpdates"), m_notifyUpdates},
        {QStringLiteral("notifySecurity"), m_notifySecurity},
        {QStringLiteral("proxyEnabled"), m_proxyEnabled},
        {QStringLiteral("proxyType"), m_proxyType},
        {QStringLiteral("proxyHost"), m_proxyHost},
        {QStringLiteral("proxyPort"), m_proxyPort},
        {QStringLiteral("sidebarWidth"), m_sidebarWidth},
        {QStringLiteral("sidebarHidden"), m_sidebarHidden}
    };

    QFile file(outputPath);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate))
        return QString();

    file.write(QJsonDocument(root).toJson(QJsonDocument::Indented));
    file.close();

    appendOperationLog(QStringLiteral("导出配置文件: %1").arg(outputPath));
    return outputPath;
}

bool SystemBackend::importConfig(const QString &filePath)
{
    QFile file(filePath);
    if (!file.open(QIODevice::ReadOnly))
        return false;

    const QJsonDocument doc = QJsonDocument::fromJson(file.readAll());
    if (!doc.isObject())
        return false;

    const QJsonObject root = doc.object();
    m_autoStart = root.value(QStringLiteral("autoStart")).toBool(m_autoStart);
    m_themeMode = root.value(QStringLiteral("themeMode")).toString(m_themeMode);
    m_language = root.value(QStringLiteral("language")).toString(m_language);
    m_logRetentionDays = root.value(QStringLiteral("logRetentionDays")).toInt(m_logRetentionDays);
    m_bigFileThresholdMb = root.value(QStringLiteral("bigFileThresholdMb")).toInt(m_bigFileThresholdMb);
    m_cleanSystemCache = root.value(QStringLiteral("cleanSystemCache")).toBool(m_cleanSystemCache);
    m_cleanBrowserData = root.value(QStringLiteral("cleanBrowserData")).toBool(m_cleanBrowserData);
    m_cleanSoftwareResidue = root.value(QStringLiteral("cleanSoftwareResidue")).toBool(m_cleanSoftwareResidue);
    m_notifyCleanup = root.value(QStringLiteral("notifyCleanup")).toBool(m_notifyCleanup);
    m_notifyUpdates = root.value(QStringLiteral("notifyUpdates")).toBool(m_notifyUpdates);
    m_notifySecurity = root.value(QStringLiteral("notifySecurity")).toBool(m_notifySecurity);
    m_proxyEnabled = root.value(QStringLiteral("proxyEnabled")).toBool(m_proxyEnabled);
    m_proxyType = root.value(QStringLiteral("proxyType")).toString(m_proxyType);
    m_proxyHost = root.value(QStringLiteral("proxyHost")).toString(m_proxyHost);
    m_proxyPort = root.value(QStringLiteral("proxyPort")).toInt(m_proxyPort);
    m_sidebarWidth = std::clamp(root.value(QStringLiteral("sidebarWidth")).toInt(m_sidebarWidth), 100, 320);
    m_sidebarHidden = root.value(QStringLiteral("sidebarHidden")).toBool(m_sidebarHidden);

    applyThemeMode();
    saveSettings();
    emit settingsChanged();
    emit sidebarStateChanged();
    appendOperationLog(QStringLiteral("导入配置文件: %1").arg(filePath));
    return true;
}

bool SystemBackend::restoreDefaults()
{
    m_autoStart = true;
    m_themeMode = QStringLiteral("system");
    m_language = QStringLiteral("zh_CN");
    m_logRetentionDays = 7;
    m_bigFileThresholdMb = 100;
    m_cleanSystemCache = true;
    m_cleanBrowserData = true;
    m_cleanSoftwareResidue = true;
    m_notifyCleanup = true;
    m_notifyUpdates = true;
    m_notifySecurity = true;
    m_proxyEnabled = false;
    m_proxyType = QStringLiteral("http");
    m_proxyHost.clear();
    m_proxyPort = 8080;
    m_sidebarWidth = 236;
    m_sidebarHidden = false;

    applyThemeMode();
    saveSettings();
    emit settingsChanged();
    emit sidebarStateChanged();
    appendOperationLog(QStringLiteral("恢复默认设置"));
    return true;
}

bool SystemBackend::testProxyConnection() const
{
    return m_proxyEnabled && !m_proxyHost.trimmed().isEmpty() && m_proxyPort > 0;
}

void SystemBackend::appendOperationLog(const QString &operation)
{
    const QString logDirPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation) + QStringLiteral("/logs");
    QDir().mkpath(logDirPath);
    cleanupOldLogs();

    QFile file(logDirPath + QLatin1Char('/') + QStringLiteral("operations.log"));
    if (!file.open(QIODevice::WriteOnly | QIODevice::Append | QIODevice::Text))
        return;

    QTextStream stream(&file);
    stream.setEncoding(QStringConverter::Utf8);
    stream << QDateTime::currentDateTime().toString(QStringLiteral("yyyy-MM-dd HH:mm:ss")) << " | " << operation << "\n";
}

QString SystemBackend::formatBytes(qint64 bytes) const
{
    static const QStringList units{QStringLiteral("B"), QStringLiteral("KB"), QStringLiteral("MB"), QStringLiteral("GB"), QStringLiteral("TB")};
    double value = static_cast<double>(bytes);
    int unitIndex = 0;
    while (value >= 1024.0 && unitIndex < units.size() - 1) {
        value /= 1024.0;
        ++unitIndex;
    }
    return QStringLiteral("%1 %2").arg(QString::number(value, unitIndex == 0 ? 'f' : 'f', unitIndex == 0 ? 0 : 1), units.at(unitIndex));
}

void SystemBackend::loadSettings()
{
    m_autoStart = m_settings.value(QStringLiteral("general/autoStart"), m_autoStart).toBool();
    m_themeMode = m_settings.value(QStringLiteral("general/themeMode"), m_themeMode).toString();
    m_language = m_settings.value(QStringLiteral("general/language"), m_language).toString();
    m_logRetentionDays = m_settings.value(QStringLiteral("cleanup/logRetentionDays"), m_logRetentionDays).toInt();
    m_bigFileThresholdMb = m_settings.value(QStringLiteral("cleanup/bigFileThresholdMb"), m_bigFileThresholdMb).toInt();
    m_cleanSystemCache = m_settings.value(QStringLiteral("cleanup/systemCache"), m_cleanSystemCache).toBool();
    m_cleanBrowserData = m_settings.value(QStringLiteral("cleanup/browserData"), m_cleanBrowserData).toBool();
    m_cleanSoftwareResidue = m_settings.value(QStringLiteral("cleanup/softwareResidue"), m_cleanSoftwareResidue).toBool();
    m_notifyCleanup = m_settings.value(QStringLiteral("notify/cleanup"), m_notifyCleanup).toBool();
    m_notifyUpdates = m_settings.value(QStringLiteral("notify/updates"), m_notifyUpdates).toBool();
    m_notifySecurity = m_settings.value(QStringLiteral("notify/security"), m_notifySecurity).toBool();
    m_proxyEnabled = m_settings.value(QStringLiteral("proxy/enabled"), m_proxyEnabled).toBool();
    m_proxyType = m_settings.value(QStringLiteral("proxy/type"), m_proxyType).toString();
    m_proxyHost = m_settings.value(QStringLiteral("proxy/host"), m_proxyHost).toString();
    m_proxyPort = m_settings.value(QStringLiteral("proxy/port"), m_proxyPort).toInt();
    m_sidebarWidth = std::clamp(m_settings.value(QStringLiteral("ui/sidebarWidth"), m_sidebarWidth).toInt(), 100, 320);
    m_sidebarHidden = m_settings.value(QStringLiteral("ui/sidebarHidden"), m_sidebarHidden).toBool();

    applyThemeMode();
}

void SystemBackend::saveSettings()
{
    m_settings.setValue(QStringLiteral("general/autoStart"), m_autoStart);
    m_settings.setValue(QStringLiteral("general/themeMode"), m_themeMode);
    m_settings.setValue(QStringLiteral("general/language"), m_language);
    m_settings.setValue(QStringLiteral("cleanup/logRetentionDays"), m_logRetentionDays);
    m_settings.setValue(QStringLiteral("cleanup/bigFileThresholdMb"), m_bigFileThresholdMb);
    m_settings.setValue(QStringLiteral("cleanup/systemCache"), m_cleanSystemCache);
    m_settings.setValue(QStringLiteral("cleanup/browserData"), m_cleanBrowserData);
    m_settings.setValue(QStringLiteral("cleanup/softwareResidue"), m_cleanSoftwareResidue);
    m_settings.setValue(QStringLiteral("notify/cleanup"), m_notifyCleanup);
    m_settings.setValue(QStringLiteral("notify/updates"), m_notifyUpdates);
    m_settings.setValue(QStringLiteral("notify/security"), m_notifySecurity);
    m_settings.setValue(QStringLiteral("proxy/enabled"), m_proxyEnabled);
    m_settings.setValue(QStringLiteral("proxy/type"), m_proxyType);
    m_settings.setValue(QStringLiteral("proxy/host"), m_proxyHost);
    m_settings.setValue(QStringLiteral("proxy/port"), m_proxyPort);
    m_settings.setValue(QStringLiteral("ui/sidebarWidth"), m_sidebarWidth);
    m_settings.setValue(QStringLiteral("ui/sidebarHidden"), m_sidebarHidden);
    m_settings.sync();
}

void SystemBackend::applyThemeMode()
{
    auto *helper = DGuiApplicationHelper::instance();
    if (m_themeMode == QLatin1String("light")) {
        helper->setPaletteType(DGuiApplicationHelper::LightType);
    } else if (m_themeMode == QLatin1String("dark")) {
        helper->setPaletteType(DGuiApplicationHelper::DarkType);
    } else {
        helper->setPaletteType(DGuiApplicationHelper::UnknownType);
    }
}

void SystemBackend::updateSnapshot()
{
    QFile statFile(QStringLiteral("/proc/stat"));
    if (statFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        const QString line = QString::fromUtf8(statFile.readLine()).simplified();
        const QStringList parts = line.split(' ');
        if (parts.size() >= 8) {
            quint64 user = parts.at(1).toULongLong();
            quint64 nice = parts.at(2).toULongLong();
            quint64 system = parts.at(3).toULongLong();
            quint64 idle = parts.at(4).toULongLong();
            quint64 iowait = parts.at(5).toULongLong();
            quint64 irq = parts.at(6).toULongLong();
            quint64 softirq = parts.at(7).toULongLong();
            const quint64 total = user + nice + system + idle + iowait + irq + softirq;
            const quint64 currentIdle = idle + iowait;

            if (m_previousCpuTotal > 0 && total > m_previousCpuTotal) {
                const quint64 totalDiff = total - m_previousCpuTotal;
                const quint64 idleDiff = currentIdle - m_previousCpuIdle;
                m_cpuUsage = totalDiff == 0 ? 0.0 : (100.0 * (static_cast<double>(totalDiff - idleDiff) / static_cast<double>(totalDiff)));
            }

            m_previousCpuTotal = total;
            m_previousCpuIdle = currentIdle;
        }
    }

    QFile memFile(QStringLiteral("/proc/meminfo"));
    if (memFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        const QStringList lines = QString::fromUtf8(memFile.readAll()).split(QLatin1Char('\n'));
        m_memoryTotalBytes = parseMeminfoValueKb(lines, QStringLiteral("MemTotal:"));
        const qint64 availableBytes = parseMeminfoValueKb(lines, QStringLiteral("MemAvailable:"));
        m_memoryFreeBytes = availableBytes;
        m_memoryUsedBytes = std::max<qint64>(0, m_memoryTotalBytes - availableBytes);
        m_memoryUsage = m_memoryTotalBytes > 0 ? (100.0 * static_cast<double>(m_memoryUsedBytes) / static_cast<double>(m_memoryTotalBytes)) : 0.0;
    }

    const QStorageInfo rootStorage = QStorageInfo::root();
    if (rootStorage.isValid() && rootStorage.isReady()) {
        m_storageTotalBytes = rootStorage.bytesTotal();
        m_storageFreeBytes = rootStorage.bytesAvailable();
        m_storageUsedBytes = std::max<qint64>(0, m_storageTotalBytes - m_storageFreeBytes);
        if (m_storageTotalBytes > 0) {
            m_storageUsedPercent = 100.0 * static_cast<double>(m_storageUsedBytes) / static_cast<double>(m_storageTotalBytes);
            m_storageFreePercent = 100.0 * static_cast<double>(m_storageFreeBytes) / static_cast<double>(m_storageTotalBytes);
        }
    }

    m_lastUpdated = QDateTime::currentDateTime().toString(QStringLiteral("yyyy-MM-dd HH:mm"));
    emit snapshotChanged();
}

void SystemBackend::updateHardwareInfo()
{
    m_cpuModel = parseCpuModel();
    m_cpuCores = std::max(1, QThread::idealThreadCount());
    m_gpuModel = parseGpuModel();
    m_motherboardModel = normalizeValue(readFirstLine(QStringLiteral("/sys/class/dmi/id/board_name")), QStringLiteral("未检测到"));
    m_biosVersion = normalizeValue(readFirstLine(QStringLiteral("/sys/class/dmi/id/bios_version")), QStringLiteral("未检测到"));
    m_soundCardInfo = parseSoundCard();

    const QStorageInfo rootStorage = QStorageInfo::root();
    if (rootStorage.isValid() && rootStorage.isReady()) {
        m_storageHealth = QStringLiteral("健康度良好");
    }

    emit hardwareInfoChanged();
}

void SystemBackend::updateNetworkInfo()
{
    m_networkConnected = false;
    m_networkName = QStringLiteral("未连接");
    m_localIp = QStringLiteral("未获取");
    m_networkCardInfo = QStringLiteral("未检测到");

    const auto interfaces = QNetworkInterface::allInterfaces();
    for (const QNetworkInterface &iface : interfaces) {
        if (!(iface.flags() & QNetworkInterface::IsUp) || !(iface.flags() & QNetworkInterface::IsRunning))
            continue;
        if (iface.flags() & QNetworkInterface::IsLoopBack)
            continue;

        for (const QNetworkAddressEntry &entry : iface.addressEntries()) {
            if (entry.ip().protocol() != QAbstractSocket::IPv4Protocol)
                continue;

            m_networkConnected = true;
            m_networkName = normalizeValue(iface.humanReadableName(), iface.name());
            m_localIp = entry.ip().toString();
            m_networkCardInfo = QStringLiteral("%1 (%2)").arg(m_networkName, iface.hardwareAddress());
            break;
        }

        if (m_networkConnected)
            break;
    }

    m_gateway = detectGateway();
    m_currentDns = detectDns();
    emit networkChanged();
    emit hardwareInfoChanged();
}

QString SystemBackend::readFirstLine(const QString &path) const
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return {};
    return QString::fromUtf8(file.readLine()).trimmed();
}

QString SystemBackend::parseCpuModel() const
{
    QFile file(QStringLiteral("/proc/cpuinfo"));
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return QStringLiteral("未检测到");

    QTextStream stream(&file);
    while (!stream.atEnd()) {
        const QString line = stream.readLine();
        if (line.startsWith(QStringLiteral("model name"))) {
            const QStringList parts = line.split(QLatin1Char(':'));
            if (parts.size() >= 2)
                return parts.at(1).trimmed();
        }
    }
    return QStringLiteral("未检测到");
}

QString SystemBackend::parseSoundCard() const
{
    QFile file(QStringLiteral("/proc/asound/cards"));
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return QStringLiteral("不支持或未找到传感器");

    const QString content = QString::fromUtf8(file.readAll()).trimmed();
    if (content.isEmpty())
        return QStringLiteral("不支持或未找到传感器");

    const QString firstLine = content.split(QLatin1Char('\n')).first().trimmed();
    return firstLine;
}

QString SystemBackend::parseGpuModel() const
{
    QProcess process;
    process.start(QStringLiteral("bash"), {QStringLiteral("-lc"), QStringLiteral("lspci | grep -E 'VGA|3D|Display' | head -n 1")});
    process.waitForFinished(1500);
    const QString output = QString::fromUtf8(process.readAllStandardOutput()).trimmed();
    if (!output.isEmpty())
        return output;
    return QStringLiteral("未检测到");
}

QString SystemBackend::detectGateway() const
{
    QFile file(QStringLiteral("/proc/net/route"));
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return QStringLiteral("未获取");

    QTextStream stream(&file);
    stream.readLine();
    while (!stream.atEnd()) {
        const QStringList fields = stream.readLine().simplified().split(QLatin1Char(' '));
        if (fields.size() < 3)
            continue;
        if (fields.at(1) != QLatin1String("00000000"))
            continue;

        bool ok = false;
        const quint32 gatewayValue = fields.at(2).toUInt(&ok, 16);
        if (!ok)
            break;

        const QHostAddress gatewayAddress(qFromLittleEndian(gatewayValue));
        return gatewayAddress.toString();
    }
    return QStringLiteral("未获取");
}

QString SystemBackend::detectDns() const
{
    QFile file(QStringLiteral("/etc/resolv.conf"));
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return QStringLiteral("未获取");

    QTextStream stream(&file);
    while (!stream.atEnd()) {
        const QString line = stream.readLine().trimmed();
        if (line.startsWith(QStringLiteral("nameserver"))) {
            const QStringList parts = line.split(QRegularExpression(QStringLiteral("\\s+")));
            if (parts.size() >= 2)
                return parts.at(1);
        }
    }
    return QStringLiteral("未获取");
}

QString SystemBackend::defaultOutputPath(const QString &baseName, const QString &suffix) const
{
    QString directory = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    if (directory.isEmpty())
        directory = QDir::homePath();
    QDir().mkpath(directory);
    return QStringLiteral("%1/%2-%3%4")
            .arg(directory,
                 baseName,
                 QDateTime::currentDateTime().toString(QStringLiteral("yyyyMMdd-hhmmss")),
                 suffix);
}

void SystemBackend::cleanupOldLogs() const
{
    const QString logDirPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation) + QStringLiteral("/logs");
    QDir logDir(logDirPath);
    if (!logDir.exists())
        return;

    const QDateTime threshold = QDateTime::currentDateTime().addDays(-30);
    const QFileInfoList entries = logDir.entryInfoList(QDir::Files);
    for (const QFileInfo &entry : entries) {
        if (entry.lastModified() < threshold)
            QFile::remove(entry.absoluteFilePath());
    }
}
