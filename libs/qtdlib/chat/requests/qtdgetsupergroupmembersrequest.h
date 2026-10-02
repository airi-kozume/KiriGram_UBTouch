#ifndef QTDGETSUPERGROUPMEMBERSREQUEST_H
#define QTDGETSUPERGROUPMEMBERSREQUEST_H

#include <QObject>
#include "common/qtdrequest.h"
#include "qtdsupergroupmembersfilter.h"

class QTdGetSupergroupMembersRequest : public QTdOkRequest
{
    Q_OBJECT

public:
    explicit QTdGetSupergroupMembersRequest(QObject *parent = nullptr);

    void setSupergroupId(const QString &id);
    void setFilter(QTdSupergroupMembersFilter *filter);
    void setOffset(const qint32 &offset);
    void setLimit(const qint32 &limit);
    QJsonObject marshalJson();

private:
    QString m_id;
    QTdSupergroupMembersFilter *m_filter;
    qint32 m_offset;
    qint32 m_limit;
};


#endif //QTDGETSUPERGROUPMEMBERSREQUEST_H