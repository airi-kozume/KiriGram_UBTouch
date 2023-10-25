#include "qtdbackgroundfillsolid.h"

QTdBackgroundFillSolid::QTdBackgroundFillSolid(QObject *parent)
    : QTdBackgroundFill(parent)
    , m_color(0)
{
}

int QTdBackgroundFillSolid::color() const
{
    return m_color;
}

void QTdBackgroundFillSolid::unmarshalJson(const QJsonObject &json)
{
    m_color = json["color"].toInt();
}