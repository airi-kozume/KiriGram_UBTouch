#ifndef QTDGETBACKGROUNDURL_H
#define QTDGETBACKGROUNDURL_H

#include <QObject>
#include <QtConcurrent>
#include "common/qtdrequest.h"
#include "common/qtdresponse.h"

class QTdGetBackgroundUrl : public QTdRequest
{
    Q_OBJECT
public:
    explicit QTdGetBackgroundUrl(QObject *parent = nullptr);

    void setName(const QString &name);
    void setType(const QJsonObject &type);

    QJsonObject marshalJson();
    QFuture<QTdResponse> sendAsync();

private:
    Q_DISABLE_COPY(QTdGetBackgroundUrl)
    QString m_name;
    QJsonObject m_type;
};

#endif // QTDGETBACKGROUNDURL_H
