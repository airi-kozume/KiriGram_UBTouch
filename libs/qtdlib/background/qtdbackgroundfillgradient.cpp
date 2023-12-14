#include "qtdbackgroundfillgradient.h"

QTdBackgroundFillGradient::QTdBackgroundFillGradient(QObject *parent)
    : QTdBackgroundFill(parent)
    , m_top_color(0)
    , m_bottom_color(0)
    , m_rotation_angle(0)
{
}

int QTdBackgroundFillGradient::top_color() const
{
    return m_top_color;
}

int QTdBackgroundFillGradient::bottom_color() const
{
    return m_bottom_color;
}

int QTdBackgroundFillGradient::rotation_angle() const
{
    return m_rotation_angle;
}

void QTdBackgroundFillGradient::unmarshalJson(const QJsonObject &json)
{
    m_top_color = json["top_color"].toInt();
    m_bottom_color = json["bottom_color"].toInt();
    m_rotation_angle = json["rotation_angle"].toInt();
}