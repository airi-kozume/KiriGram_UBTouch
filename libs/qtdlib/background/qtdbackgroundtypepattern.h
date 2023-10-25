#ifndef QTDBACKGROUNDTYPEPATTERN_H
#define QTDBACKGROUNDTYPEPATTERN_H

#include "qtdbackgroundtype.h"
#include "qtdbackgroundfill.h"

class QTdBackgroundTypePattern : public QTdBackgroundType
{
    Q_OBJECT
    Q_PROPERTY(QTdBackgroundFill *fill READ fill NOTIFY backgroundTypePatternChanged)
    Q_PROPERTY(int intensity READ intensity NOTIFY backgroundTypePatternChanged)
    Q_PROPERTY(bool is_inverted READ is_inverted NOTIFY backgroundTypePatternChanged)
    Q_PROPERTY(bool is_moving READ is_moving NOTIFY backgroundTypePatternChanged)
public:
    QTdBackgroundTypePattern(QObject *parent = nullptr);
    QTdBackgroundFill *fill() const;
    int intensity() const;
    bool is_inverted() const;
    bool is_moving() const;
    void unmarshalJson(const QJsonObject &json) override;
signals:
    void backgroundTypePatternChanged();

private:
    QTdBackgroundFill* m_fill;
    int m_intensity;
    bool m_is_inverted;
    bool m_is_moving;
};

#endif // QTDBACKGROUNDTYPEPATTERN_H
