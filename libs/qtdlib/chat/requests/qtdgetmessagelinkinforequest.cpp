#include "qtdgetmessagelinkinforequest.h"
#include "client/qtdclient.h"

QTdGetMessageLinkInfoRequest::QTdGetMessageLinkInfoRequest(QObject *parent)
    : QTdRequest(parent)
    , m_linkInfo("")
{
}

void QTdGetMessageLinkInfoRequest::getLinkInfo(const QString &linkInfo)
{
      m_linkInfo = linkInfo;
}

QJsonObject QTdGetMessageLinkInfoRequest::marshalJson()
{
    return QJsonObject {
        { "@type", "getMessageLinkInfoRequest" },
        { "link_info", m_linkInfo }
    };
}

QFuture<QTdResponse> QTdGetMessageLinkInfoRequest::sendAsync()
{
    return QTdClient::instance()->sendAsync(this, &QTdClient::chatInviteLinkInfo);
}
