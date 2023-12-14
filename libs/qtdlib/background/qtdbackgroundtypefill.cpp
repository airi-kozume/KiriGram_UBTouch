#include "qtdbackgroundtypefill.h"
#include "qtdbackgroundfillfreeformgradient.h"
#include "qtdbackgroundfillgradient.h"
#include "qtdbackgroundfillsolid.h"

QTdBackgroundTypeFill::QTdBackgroundTypeFill(QObject *parent)
    : QTdBackgroundType(parent)
    , m_fill(nullptr)
{
}

QTdBackgroundFill *QTdBackgroundTypeFill::fill() const
{
    return m_fill;
}

void QTdBackgroundTypeFill::unmarshalJson(const QJsonObject &json)
{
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
}
