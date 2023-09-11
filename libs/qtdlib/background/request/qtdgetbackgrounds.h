#ifndef QTDGETBACKGROUNDS_H
#define QTDGETBACKGROUNDS_H

#include <QObject>
#include <QtConcurrent>
#include "common/qtdrequest.h"
#include "common/qtdresponse.h"

class QTdGetBackgrounds : public QTdRequest
{
    Q_OBJECT
public:
    explicit QTdGetBackgrounds(QObject *parent = nullptr);

    void setForDarkTheme(const bool &forDarkTheme);

    QJsonObject marshalJson();
    QFuture<QTdResponse> sendAsync();

private:
    Q_DISABLE_COPY(QTdGetBackgrounds)
    bool m_forDarkTheme;
};

#endif //QTDGETBACKGROUNDS_H
