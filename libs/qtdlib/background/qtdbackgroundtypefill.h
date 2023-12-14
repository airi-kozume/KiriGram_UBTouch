#ifndef QTDBACKGROUNDTYPEFILL_H
#define QTDBACKGROUNDTYPEFILL_H

#include "qtdbackgroundtype.h"
#include "qtdbackgroundfill.h"

class QTdBackgroundTypeFill : public QTdBackgroundType
{
    Q_OBJECT
    Q_PROPERTY(QTdBackgroundFill* fill READ fill NOTIFY backgroundTypeFillChanged)
public:
    QTdBackgroundTypeFill(QObject *parent = nullptr);
    QTdBackgroundFill *fill() const;
    void unmarshalJson(const QJsonObject &json) override;
signals:
    void backgroundTypeFillChanged();

private:
    QTdBackgroundFill* m_fill;
};

#endif // QTDBACKGROUNDTYPEFILL_H
