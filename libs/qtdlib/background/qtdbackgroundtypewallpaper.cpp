#include "qtdbackgroundtypewallpaper.h"

QTdBackgroundTypeWallpaper::QTdBackgroundTypeWallpaper(QObject *parent)
    : QTdBackgroundType(parent)
    , m_is_moving(false)
    , m_is_blurred(false)
{
}

bool QTdBackgroundTypeWallpaper::is_blurred() const
{
    return m_is_blurred;
}

bool QTdBackgroundTypeWallpaper::is_moving() const
{
    return m_is_moving;
}

void QTdBackgroundTypeWallpaper::unmarshalJson(const QJsonObject &json)
{
    m_is_blurred = json["is_blurred"].toBool();
    m_is_moving = json["is_moving"].toBool();
}