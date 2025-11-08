#include <QDebug>
#include <QDir>

#include "utils.h"

#include "../../config.h"

static const QString SNAP = qgetenv ("SNAP");
static const QString APP_DIR = qgetenv ("APP_DIR");

bool utilsClickModeEnabled(void)
{
    return (QString::number(TELEPORTS_APP_CLICK_MODE) == "1");
}

QString utilsFullDataPath(void)
{
    if (!SNAP.isEmpty())
    {
        return QDir::cleanPath (SNAP + QStringLiteral ("/") + TELEPORTS_APP_INSTALL_DATADIR);
    }
    else if (utilsClickModeEnabled() && !APP_DIR.isEmpty())
    {
        return QDir::cleanPath (APP_DIR + QStringLiteral ("/") + TELEPORTS_APP_INSTALL_DATADIR);
    }
    else
    {
        return QDir::cleanPath (TELEPORTS_APP_INSTALL_DATADIR);
    }
}

QString utilsFullLocalePath(void)
{
    if (!SNAP.isEmpty())
    {
        return QDir::cleanPath (SNAP + QStringLiteral ("/") + TELEPORTS_APP_INSTALL_LOCALEDIR);
    }
    else if (utilsClickModeEnabled() && !APP_DIR.isEmpty())
    {
        return QDir::cleanPath (APP_DIR + QStringLiteral ("/") + TELEPORTS_APP_INSTALL_LOCALEDIR);
    }
    else
    {
        return QDir::cleanPath (TELEPORTS_APP_INSTALL_LOCALEDIR);
    }
}
