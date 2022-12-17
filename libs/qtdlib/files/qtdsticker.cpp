#include <QJsonArray>
#include <QtAlgorithms>
#include "qtdsticker.h"
#include "models/QmlObjectListModel.h"

QTdSticker::QTdSticker(QObject *parent)
    : QTdObject(parent)
    , m_setId(0)
    , m_width(0)
    , m_height(0)
    , m_isMask(false)
    , m_thumbnail(new QTdThumbnail)
    , m_sticker(new QTdFile)
{
    setType(STICKER);
}

QString QTdSticker::qmlSetId() const
{
    return m_setId.toQmlValue();
}

qint64 QTdSticker::setId() const
{
    return m_setId.value();
}

qint32 QTdSticker::width() const
{
    return m_width;
}

qint32 QTdSticker::height() const
{
    return m_height;
}

QString QTdSticker::emoji() const
{
    return m_emoji;
}

QTdFile *QTdSticker::sticker() const
{
    return m_sticker.data();
}

QVariantList QTdSticker::outline() const
{
    return qListToVariant(m_outline);
}

QString QTdSticker::outlineSvg() const
{
    if (m_outline.isEmpty()) {
        return "";
    }

    QStringList ret;
    for (auto path : m_outline) {
        ret << path->svg();
    }
    return ret.join(" ");
}

void QTdSticker::unmarshalJson(const QJsonObject &json)
{
    m_setId = json["set_id"];
    m_width = qint32(json["width"].toInt());
    m_height = qint32(json["height"].toInt());
    m_emoji = json["emoji"].toString();
    m_isAnimated = json["is_animated"].toBool();
    m_isMask = json["is_mask"].toBool();
    if (json.contains("thumbnail")) {
        m_thumbnail->unmarshalJson(json["thumbnail"].toObject());
    }
    m_sticker->unmarshalJson(json["sticker"].toObject());

    qDeleteAll(m_outline);
    m_outline.clear();
    auto outlinePaths = json["outline"].toArray();
    for (const QJsonValue &outlinePath : outlinePaths) {
        QScopedPointer<QTdClosedVectorPath> outline(new QTdClosedVectorPath(this));
        outline->unmarshalJson(outlinePath.toObject());
        m_outline.append(outline.take());
    }

    emit stickerChanged();
}

QTdThumbnail *QTdSticker::thumbnail() const
{
    return m_thumbnail.data();
}

bool QTdSticker::isMask() const
{
    return m_isMask;
}

bool QTdSticker::isAnimated() const
{
    return m_isAnimated;
}
