#ifndef QTDBACKGROUNDTYPEWALLPAPER_H
#define QTDBACKGROUNDTYPEWALLPAPER_H

#include "qtdbackgroundtype.h"

class QTdBackgroundTypeWallpaper : public QTdBackgroundType
{
    Q_OBJECT
    Q_PROPERTY(bool is_blurred READ is_blurred NOTIFY backgroundTypeWallpaperChanged)
    Q_PROPERTY(bool is_moving READ is_moving NOTIFY backgroundTypeWallpaperChanged)
public:
    QTdBackgroundTypeWallpaper(QObject *parent = nullptr);
    bool is_blurred() const;
    bool is_moving() const;
    void unmarshalJson(const QJsonObject &json) override;

signals:
    void backgroundTypeWallpaperChanged();

private:
    bool m_is_blurred;
    bool m_is_moving;
};

#endif // QTDBACKGROUNDTYPEWALLPAPER_H
