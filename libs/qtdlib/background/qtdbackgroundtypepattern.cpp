#include "qtdbackgroundtypepattern.h"
#include "qtdbackgroundfillsolid.h"
#include "qtdbackgroundfillgradient.h"
#include "qtdbackgroundfillfreeformgradient.h"

QTdBackgroundTypePattern::QTdBackgroundTypePattern(QObject *parent)
    : QTdBackgroundType(parent)
    , m_fill(nullptr)
    , m_intensity(0)
    , m_is_inverted(false)
    , m_is_moving(false)
{
}

QTdBackgroundFill *QTdBackgroundTypePattern::fill() const
{
    return m_fill;
}

int QTdBackgroundTypePattern::intensity() const
{
    return m_intensity;
}

bool QTdBackgroundTypePattern::is_inverted() const
{
    return m_is_inverted;
}

bool QTdBackgroundTypePattern::is_moving() const
{
    return m_is_moving;
}

void QTdBackgroundTypePattern::unmarshalJson(const QJsonObject &json) {
    if (json["fill"]["@type"].toString() == QString("backgroundFillFreeformGradient")) {
        m_fill = new QTdBackgroundFillFreeformGradient;
    } else if (json["fill"]["@type"].toString() == QString("backgroundFillGradient")) {
        m_fill = new QTdBackgroundFillGradient;
    } else if (json["fill"]["@type"].toString() == QString("backgroundFillSolid")) {
        m_fill = new QTdBackgroundFillSolid;
    }
    if (m_fill) {
        m_fill->unmarshalJson(json["fill"].toObject());
    }
    m_intensity = json["intensity"].toInt();
    m_is_moving = json["is_moving"].toBool();
    m_is_inverted = json["is_inverted"].toBool();
}