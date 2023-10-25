#include "qtdchatbackground.h"
#include "qtdbackgroundtypefill.h"
#include "qtdbackgroundtypepattern.h"
#include "qtdbackgroundtypewallpaper.h"

QTdChatBackground::QTdChatBackground(QObject *parent)
    : QTdObject(parent)
    , m_id(0)
    , m_name("")
    , m_document(new QTdDocument)
    , m_type(new QTdBackgroundType)
{
}

QString QTdChatBackground::qmlId() const
{
    return m_id.toQmlValue();
}

qint64 QTdChatBackground::id() const
{
    return m_id.value();
}

QString QTdChatBackground::name() const
{
    return m_name;
}

QTdDocument *QTdChatBackground::document() const
{
    return m_document.data();
}

QTdBackgroundType *QTdChatBackground::type() const
{
    return m_type.data();
}

void QTdChatBackground::unmarshalJson(const QJsonObject &json)
{
    QTdObject::unmarshalJson(json);
    m_id = json["id"].toString().toLong();
    m_name = json["name"].toString();
    m_document->unmarshalJson(json["document"].toObject());
    if (QString("backgroundTypePattern") == json["type"]["@type"].toString()) {
        m_type.reset(new QTdBackgroundTypePattern());
    } else if (QString("backgroundTypeWallpaper") == json["type"]["@type"].toString()) {
        m_type.reset(new QTdBackgroundTypeWallpaper());
    } else if (QString("backgroundTypeFill") == json["type"]["@type"].toString()) {
        m_type.reset(new QTdBackgroundTypeFill());
    }
    m_type->unmarshalJson(json["type"].toObject());
    emit chatBackgroundChanged();
}
