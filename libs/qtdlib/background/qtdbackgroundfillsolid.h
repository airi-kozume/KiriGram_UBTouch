#ifndef QTDBACKGROUNDFILLSOLID_H
#define QTDBACKGROUNDFILLSOLID_H

#include "qtdbackgroundfill.h"

class QTdBackgroundFillSolid : public QTdBackgroundFill
{
    Q_OBJECT
    Q_PROPERTY(int color READ color NOTIFY backgroundFillSolidChanged)
public:
    QTdBackgroundFillSolid(QObject *parent = nullptr);
    int color() const;
    void unmarshalJson(const QJsonObject &json) override;
signals:
    void backgroundFillSolidChanged();

private:
    int m_color;
};

#endif // QTDBACKGROUNDFILLSOLID_H
