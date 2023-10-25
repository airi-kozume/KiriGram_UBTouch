#include "qtdbackgroundfillfreeformgradient.h"
#include <QJsonArray>

QTdBackgroundFillFreeformGradient::QTdBackgroundFillFreeformGradient(QObject *parent)
    : QTdBackgroundFill(parent)
{
}

QList<int> QTdBackgroundFillFreeformGradient::colors() const
{
    return m_colors;
}

void QTdBackgroundFillFreeformGradient::unmarshalJson(const QJsonObject &json)
{
    QJsonArray colors = json["colors"].toArray();
    foreach (QJsonValue color, colors) {
        m_colors.append(color.toInt());
    }
}
