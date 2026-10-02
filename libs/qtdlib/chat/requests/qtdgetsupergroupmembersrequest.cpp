#include "qtdgetsupergroupmembersrequest.h"
#include "client/qtdclient.h"

QTdGetSupergroupMembersRequest::QTdGetSupergroupMembersRequest(QObject *parent)
    : QTdOkRequest(parent)
{
}

void QTdGetSupergroupMembersRequest::setSupergroupId(const QString &id)
{
    m_id = id;
}

void QTdGetSupergroupMembersRequest::setFilter(QTdSupergroupMembersFilter *filter)
{
    m_filter = filter;
}

void QTdGetSupergroupMembersRequest::setOffset(const qint32 &offset)
{
    m_offset = offset;
}

void QTdGetSupergroupMembersRequest::setLimit(const qint32 &limit)
{
    m_limit = limit;
}

QJsonObject QTdGetSupergroupMembersRequest::marshalJson()
{
    return QJsonObject{
            { "@type", "getSupergroupMembers" },
            { "supergroup_id", m_id },
            { "filter", m_filter->marshalJson() },
            { "offset", m_offset },
            { "limit", m_limit }
    };
}
