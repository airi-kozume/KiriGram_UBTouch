#include "qtdsupergroupmembersfilter.h"


QTdSupergroupMembersFilter::QTdSupergroupMembersFilter(QObject *parent)
    : QTdObject(parent)
{
}

void QTdSupergroupMembersFilter::setQuery(const QString &query) {
    m_query = query;
}

QJsonObject QTdSupergroupMembersFilter::marshalJson() {
    return QJsonObject{
            { "@type", m_type },
            { "query", m_query }
    };
}

QTdSupergroupMembersFilterAdministrators::QTdSupergroupMembersFilterAdministrators(QObject *parent)
    : QTdSupergroupMembersFilter(parent)
{
    m_type = "supergroupMembersFilterAdministrators";
}

QTdSupergroupMembersFilterBanned::QTdSupergroupMembersFilterBanned(QObject *parent)
    : QTdSupergroupMembersFilter(parent)
{
    m_type = "supergroupMembersFilterBanned";
}

QTdSupergroupMembersFilterBots::QTdSupergroupMembersFilterBots(QObject *parent)
    : QTdSupergroupMembersFilter(parent)
{
    m_type = "supergroupMembersFilterBots";
}

QTdSupergroupMembersFilterContacts::QTdSupergroupMembersFilterContacts(QObject *parent)
    : QTdSupergroupMembersFilter(parent)
{
    m_type = "supergroupMembersFilterContacts";
}

QTdSupergroupMembersFilterMention::QTdSupergroupMembersFilterMention(QObject *parent)
    : QTdSupergroupMembersFilter(parent)
{
    m_type = "supergroupMembersFilterMention";
}

QTdSupergroupMembersFilterSearch::QTdSupergroupMembersFilterSearch(QObject *parent)
    : QTdSupergroupMembersFilter(parent)
{
    m_type = "supergroupMembersFilterSearch";
}

QTdSupergroupMembersFilterRecents::QTdSupergroupMembersFilterRecents(QObject *parent)
    : QTdSupergroupMembersFilter(parent)
{
    m_type = "supergroupMembersFilterRecent";
}

QTdSupergroupMembersFilterRestricted::QTdSupergroupMembersFilterRestricted(QObject *parent)
    : QTdSupergroupMembersFilter(parent)
{
    m_type = "supergroupMembersFilterRestricted";
}
