#include "qtdpoint.h"

QTdPoint::QTdPoint(QObject *parent)
    : QTdObject(parent)
    , m_x(0.0)
    , m_y(0.0)
{
}

double QTdPoint::x() const
{
    return m_x;
}

double QTdPoint::y() const
{
    return m_y;
}

void QTdPoint::unmarshalJson(const QJsonObject &json)
{
    m_x = json["x"].toDouble();
    m_y = json["y"].toDouble();

    QTdObject::unmarshalJson(json);
    emit pointChanged();
}
