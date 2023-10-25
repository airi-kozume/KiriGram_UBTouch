#ifndef QTDBACKGROUNDFILLGRADIENT_H
#define QTDBACKGROUNDFILLGRADIENT_H

#include "qtdbackgroundfill.h"

class QTdBackgroundFillGradient : public QTdBackgroundFill
{
    Q_OBJECT
    Q_PROPERTY(int top_color READ top_color NOTIFY backgroundFillGradientChanged)
    Q_PROPERTY(int bottom_color READ bottom_color NOTIFY backgroundFillGradientChanged)
    Q_PROPERTY(int rotation_angle READ rotation_angle NOTIFY backgroundFillGradientChanged)

public:
    QTdBackgroundFillGradient(QObject *parent = nullptr);
    int top_color() const;
    int bottom_color() const;
    int rotation_angle() const;
    void unmarshalJson(const QJsonObject &json) override;
signals:
    void backgroundFillGradientChanged();

private:
    int m_top_color;
    int m_bottom_color;
    int m_rotation_angle;
};

#endif // QTDBACKGROUNDFILLGRADIENT_H
