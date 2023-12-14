#include "qtdgetbackgrounds.h"
#include "client/qtdclient.h"

QTdGetBackgrounds::QTdGetBackgrounds(QObject *parent)
        : QTdRequest(parent)
        , m_forDarkTheme(false)
{
}

void QTdGetBackgrounds::setForDarkTheme(const bool &forDarkTheme)
{
    m_forDarkTheme = forDarkTheme;
}

QJsonObject QTdGetBackgrounds::marshalJson()
{
    return QJsonObject{
            { "@type", "getBackgrounds" },
            { "forDarkTheme", m_forDarkTheme },
    };
}

QFuture<QTdResponse> QTdGetBackgrounds::sendAsync()
{
    return QTdClient::instance()->sendAsync(this, &QTdClient::backgrounds);
}
