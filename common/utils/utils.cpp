#include <csignal>
#include <fcntl.h>
#include <unistd.h>

#include <QDebug>
#include <QDir>
#include <QStandardPaths>

#include "utils.h"

#include "../../config.h"

// In clicks this (another instance running) can only happen if
// the app was running during an update. Lomiri won't let us
// activate and the other instance is invisible so just terminate
// it instead.
#if TELEPORTS_APP_CLICK_MODE
#define OTHER_INSTANCE_SIGNAL SIGKILL
#else
#define OTHER_INSTANCE_SIGNAL SIGUSR1
#endif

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

bool checkAndRaiseExistingInstance()
{
    struct flock lock_info = {
        .l_type = F_WRLCK,
        .l_whence = SEEK_SET,
        .l_start = 0,
        .l_len = 0,
        .l_pid = -1,
    };

    QString lockPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation)
        .append("/database")
        .append("/td.binlog");
    std::string path = lockPath.toStdString();
    int fd = open(path.c_str(), O_RDWR);
    if (fd == -1) {
        return false;
    }

    fcntl(fd, F_GETLK, &lock_info);
    close(fd);

    // Greater than 0 not -1 because running this in a container
    // (clickable) won't give us the real PID inside another container
    if (lock_info.l_pid > 0) {
        kill(lock_info.l_pid, OTHER_INSTANCE_SIGNAL);
        return true;
    }

    return false;
}
