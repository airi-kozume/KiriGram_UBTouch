#ifndef QTDBACKGROUNDFILLFREEFORMGRADIENT_H
#define QTDBACKGROUNDFILLFREEFORMGRADIENT_H

#include "qtdbackgroundfill.h"
#include <QList>

class QTdBackgroundFillFreeformGradient : public QTdBackgroundFill
{
    Q_OBJECT
    Q_PROPERTY(QList<int> colors READ colors NOTIFY backgroundFillFreeformGradientChanged)
public:
    QTdBackgroundFillFreeformGradient(QObject *parent = nullptr);
    QList<int> colors() const;
    void unmarshalJson(const QJsonObject &json) override;
signals:
    void backgroundFillFreeformGradientChanged();

private:
    QList<int> m_colors;
};

#endif // QTDBACKGROUNDFILLFREEFORMGRADIENT_H
