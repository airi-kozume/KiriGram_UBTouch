#include <QDebug>

#include "utils.h"

#include "../../config.h"

bool utilsClickModeEnabled()
{
    return (QString::number(TELEPORTS_APP_CLICK_MODE) == "1");
}

QString utilsFullDataPath(const QString &appPath, const QString &fileName)
{
    QString result;
    if (qEnvironmentVariableIsSet(SNAP_PATH)) {
        result = qgetenv(SNAP_PATH) + QStringLiteral("/usr/share/") + SETTINGS_APP_NAME + QStringLiteral("/") + fileName;
    } else if (appPath.startsWith(TELEPORTS_APP_DEV_BINDIR)) {
        result = QString(TELEPORTS_APP_DEV_DATADIR) + QStringLiteral("/") + fileName;
    } else if (utilsClickModeEnabled()) {
        if (appPath.endsWith("/push")) {
            result = appPath + QStringLiteral("/../share/") + SETTINGS_APP_NAME + QStringLiteral("/") + fileName;
        }
        else {
            result = appPath + QStringLiteral("/share/") + SETTINGS_APP_NAME + QStringLiteral("/") + fileName;
        }
    } else {
        result = QString(TELEPORTS_APP_INSTALL_DATADIR) + QStringLiteral("/") + fileName;
    }
    return result;
}
