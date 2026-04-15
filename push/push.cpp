#include <QCoreApplication>
#include <QStringList>
#include <QTimer>
#include <QLoggingCategory>

#include "pushhelper.h"

#include "../config.h"

int main(int argc, char *argv[])
{
    if (argc != 3) {
        qFatal("Usage: %s infile outfile", argv[0]); // no-i18n
    }

    QCoreApplication app(argc, argv);
    QStringList args = app.arguments();

#if TELEPORTS_APP_CLICK_MODE
    QCoreApplication::setApplicationName(QStringLiteral("push"));
#else  /* TELEPORTS_APP_CLICK_MODE */
    QCoreApplication::setApplicationName(QStringLiteral(SETTINGS_APP_NAME));
#endif /* TELEPORTS_APP_CLICK_MODE */
    QCoreApplication::setOrganizationName(QStringLiteral(SETTINGS_ORGANIZATION_NAME));
    QCoreApplication::setOrganizationDomain(QStringLiteral(SETTINGS_ORGANIZATION_DOMAIN));

    QLoggingCategory::setFilterRules("auxdb=false");
    PushHelper pushHelper(SETTINGS_APP_NAME + QStringLiteral("_teleports"), // no-i18n
                          QString(args.at(1)), QString(args.at(2)), &app);

    QObject::connect(&pushHelper, SIGNAL(done()), &app, SLOT(quit()));
    pushHelper.process();

    // TODO check why I need this and the connect above doesn't work.
    QTimer::singleShot(500, &app, SLOT(quit()));

    return app.exec();
}
