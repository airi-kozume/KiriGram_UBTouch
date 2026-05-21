#include "../config.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QJsonObject>
#include <QDebug>
#include <QQmlContext>
#if TELEPORTS_APP_CLICK_MODE
#include <QuickFlux>
#define QUICK_FLUX_DISABLE_AUTO_QML_REGISTER
#endif /* TELEPORTS_APP_CLICK_MODE */
#include <quick/plugin.h>
#include <QtQuickControls2/QQuickStyle>
#include "config.h"
#include "signalnotifier.h"
#include "messagedelegatemap.h"
#include "messagecontentdelegatemap.h"
#include <libintl.h>
#include <locale.h>
#include <ui-tools/offloadingimageprovider.h>
#include <QQuickView>

#include "../common/utils/utils.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    qSetMessagePattern("%{time} %{type} %{if-category}%{category}: %{endif}(%{function}) %{message}");
    QQuickStyle::setStyle("Suru");

    QCoreApplication::setApplicationName(QStringLiteral(SETTINGS_APP_NAME));
    QCoreApplication::setOrganizationName(QStringLiteral(SETTINGS_ORGANIZATION_NAME));
    QCoreApplication::setOrganizationDomain(QStringLiteral(SETTINGS_ORGANIZATION_DOMAIN));
    QGuiApplication::setApplicationDisplayName(QStringLiteral(SETTINGS_APP_PRETTYNAME));

    if (checkAndRaiseExistingInstance()) {
#if TELEPORTS_APP_CLICK_MODE
        qDebug() << "attempted to terminate another instance";
#else
        qDebug() << "another instance already running, activating instead";
        return 0;
#endif
    }

#if TELEPORTS_APP_CLICK_MODE
    registerQuickFluxQmlTypes();
#endif /* TELEPORTS_APP_CLICK_MODE */
    QTdLib::registerQmlTypes();

    setlocale(LC_ALL, "");
    bindtextdomain(TELEPORTS_APP_GETTEXT_DOMAIN, I18nDirectory().toStdString().c_str());
    bind_textdomain_codeset(TELEPORTS_APP_GETTEXT_DOMAIN, "UTF-8");
    textdomain(TELEPORTS_APP_GETTEXT_DOMAIN);

    MessageDelegateMap delegateMap;
    MessageContentDelegateMap contentDelegateMap;

    QQuickView *view = new QQuickView();

    new SignalNotifier(view);
    SignalNotifier::watch();

    view->rootContext()->setContextProperty("appName", SETTINGS_APP_NAME);
    view->rootContext()->setContextProperty("applicationDirPath", QGuiApplication::applicationDirPath());
    view->rootContext()->setContextProperty(QStringLiteral("delegateMap"), &delegateMap);
    view->rootContext()->setContextProperty(QStringLiteral("contentDelegateMap"), &contentDelegateMap);
    view->rootContext()->setContextProperty(QStringLiteral("i18nDirectory"), I18nDirectory());

    //Inject versioning strings from CI
    QCoreApplication::setApplicationVersion(QStringLiteral(BUILD_VERSION));
    view->rootContext()->setContextProperty(QStringLiteral("devBuildHash"), QStringLiteral(GIT_HASH));
    QQmlEngine *engine = view->engine();
    engine->addImageProvider(QLatin1String("photo"), new OffloadingImageProvider());
    view->setSource(QUrl(QStringLiteral("qrc:/Main.qml")));
    view->setResizeMode(QQuickView::SizeRootObjectToView);
    view->show();

    int exitCode;
    try
    {
        exitCode = app.exec();
    }
    catch(std::exception& e)
    {
        qWarning() << e.what();
        return -99;
    }
    return exitCode;
}
