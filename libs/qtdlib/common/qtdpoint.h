#ifndef QTDPOINT_H
#define QTDPOINT_H

#include <QObject>
#include "common/qabstracttdobject.h"

/**
 * @brief The QTdPoint class
 *
 * https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1point.html
 */
class QTdPoint : public QTdObject
{
    Q_OBJECT

    Q_PROPERTY(double x READ x NOTIFY pointChanged)
    Q_PROPERTY(double y READ y NOTIFY pointChanged)
public:
    explicit QTdPoint(QObject *parent = nullptr);

    double x() const;
    double y() const;

    void unmarshalJson(const QJsonObject &json);

signals:
    void pointChanged();

private:
    Q_DISABLE_COPY(QTdPoint)

    double m_x;
    double m_y;
};

#endif // QTDPOINT_H
