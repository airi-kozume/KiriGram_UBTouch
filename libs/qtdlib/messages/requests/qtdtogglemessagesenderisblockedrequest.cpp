#include "qtdtogglemessagesenderisblockedrequest.h"
#include "client/qtdclient.h"

QTdToggleMessageSenderIsBlockedRequest::QTdToggleMessageSenderIsBlockedRequest(QObject *parent)
    : QTdRequest(parent)
    , m_senderId(Q_NULLPTR)
    , m_isBlocked(false)
{
}

void QTdToggleMessageSenderIsBlockedRequest::setSenderId(QTdMessageSender *senderId)
{
    m_senderId.reset(senderId);
}

void QTdToggleMessageSenderIsBlockedRequest::setIsBlocked(const bool isBlocked)
{
    m_isBlocked = isBlocked;
}

QJsonObject QTdToggleMessageSenderIsBlockedRequest::marshalJson()
{
    return QJsonObject{
        { "@type", "toggleMessageSenderIsBlocked" },
        { "is_blocked", m_isBlocked },
        { "sender_id", m_senderId.data()->marshalJson() }
    };
}

QFuture<QTdResponse> QTdToggleMessageSenderIsBlockedRequest::sendAsync()
{
    return QTdClient::instance()->sendAsync(this, &QTdClient::toggleMessageSenderIsBlocked);
}
