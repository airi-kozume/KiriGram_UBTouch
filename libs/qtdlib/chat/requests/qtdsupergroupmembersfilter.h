#ifndef QTDSUPERGROUPMEMBERSFILTER_H
#define QTDSUPERGROUPMEMBERSFILTER_H

#include <QObject>
#include "common/qabstracttdobject.h"

class QTdSupergroupMembersFilter : public QTdObject
{
    Q_OBJECT
    Q_DISABLE_COPY(QTdSupergroupMembersFilter)

public:
    explicit QTdSupergroupMembersFilter(QObject *parent = nullptr);
    void setQuery(const QString &query);

    enum SupergroupMembersFilterType {
        SupergroupMembersFilterAdministrators,
        SupergroupMembersFilterBanned,
        SupergroupMembersFilterBots,
        SupergroupMembersFilterContacts,
        SupergroupMembersFilterMention,
        SupergroupMembersFilterRecents,
        SupergroupMembersFilterRestricted,
        SupergroupMembersFilterSearch
    };
    Q_ENUM(SupergroupMembersFilterType)

    QJsonObject marshalJson();

protected:
    QString m_type;
    QString m_query;
};

class QTdSupergroupMembersFilterAdministrators : public QTdSupergroupMembersFilter
{
    Q_OBJECT
    Q_DISABLE_COPY(QTdSupergroupMembersFilterAdministrators)

public:
    explicit QTdSupergroupMembersFilterAdministrators(QObject *parent = nullptr);
};

class QTdSupergroupMembersFilterBanned : public QTdSupergroupMembersFilter
{
    Q_OBJECT
    Q_DISABLE_COPY(QTdSupergroupMembersFilterBanned)

public:
    explicit QTdSupergroupMembersFilterBanned(QObject *parent = nullptr);
};

class QTdSupergroupMembersFilterBots : public QTdSupergroupMembersFilter
{
    Q_OBJECT
    Q_DISABLE_COPY(QTdSupergroupMembersFilterBots)

public:
    explicit QTdSupergroupMembersFilterBots(QObject *parent = nullptr);
};

class QTdSupergroupMembersFilterContacts : public QTdSupergroupMembersFilter
{
    Q_OBJECT
    Q_DISABLE_COPY(QTdSupergroupMembersFilterContacts)

public:
    explicit QTdSupergroupMembersFilterContacts(QObject *parent = nullptr);
};

class QTdSupergroupMembersFilterMention : public QTdSupergroupMembersFilter
{
    Q_OBJECT
    Q_DISABLE_COPY(QTdSupergroupMembersFilterMention)

public:
    explicit QTdSupergroupMembersFilterMention(QObject *parent = nullptr);
};

class QTdSupergroupMembersFilterRecents : public QTdSupergroupMembersFilter
{
    Q_OBJECT
    Q_DISABLE_COPY(QTdSupergroupMembersFilterRecents)

public:
    explicit QTdSupergroupMembersFilterRecents(QObject *parent = nullptr);
};

class QTdSupergroupMembersFilterRestricted : public QTdSupergroupMembersFilter
{
    Q_OBJECT
    Q_DISABLE_COPY(QTdSupergroupMembersFilterRestricted)

public:
    explicit QTdSupergroupMembersFilterRestricted(QObject *parent = nullptr);
};

class QTdSupergroupMembersFilterSearch : public QTdSupergroupMembersFilter
{
    Q_OBJECT
    Q_DISABLE_COPY(QTdSupergroupMembersFilterSearch)

public:
    explicit QTdSupergroupMembersFilterSearch(QObject *parent = nullptr);
};
#endif //QTDSUPERGROUPMEMBERSFILTER_H