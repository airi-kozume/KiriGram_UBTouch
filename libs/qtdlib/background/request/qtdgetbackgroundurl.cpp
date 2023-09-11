#include "qtdgetbackgroundurl.h"
#include "client/qtdclient.h"

QTdGetBackgroundUrl::QTdGetBackgroundUrl(QObject *parent)
    : QTdRequest(parent)
    , m_name("")
    , m_type()
{
}

void QTdGetBackgroundUrl::setName(const QString &name)
{
    m_name = name;
}

void QTdGetBackgroundUrl::setType(const QJsonObject &type)
{
    m_type = type;
}

QJsonObject QTdGetBackgroundUrl::marshalJson()
{
    return QJsonObject{
        { "@type", "getBackgroundUrl" },
        { "name", m_name },
        { "type", m_type },
    };
}

QFuture<QTdResponse> QTdGetBackgroundUrl::sendAsync()
{
    return QTdClient::instance()->sendAsync(this, &QTdClient::background);
}
