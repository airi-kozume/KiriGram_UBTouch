#include "qtdmessageinteractioninfo.h"
#include <QJsonArray>

QTdMessageInteractionInfo::QTdMessageInteractionInfo(QObject *parent)
    : QTdObject(parent)
    , m_viewCount(0)
    , m_forwardCount(0)
{
    setType(MESSAGE_INTERACTION_INFO);
}

qint32 QTdMessageInteractionInfo::viewCount() const
{
    return m_viewCount.value();
}

QString QTdMessageInteractionInfo::qmlViewCount() const
{
    return m_viewCount.toQmlValue();
}

qint32 QTdMessageInteractionInfo::forwardCount() const
{
    return m_forwardCount.value();
}

QString QTdMessageInteractionInfo::qmlForwardCount() const
{
    return m_forwardCount.toQmlValue();
}

void QTdMessageInteractionInfo::unmarshalJson(const QJsonObject &json)
{
    QTdObject::unmarshalJson(json);
    m_viewCount = json["view_count"].toInt();
    m_forwardCount = json["forward_count"].toInt();
    m_reactions.clear();
    for (auto value : json["reactions"].toArray()) {
        const auto r = value.toObject();
        const auto emoji = r["type"].toObject()["emoji"].toString();
        if (!emoji.isEmpty())
            m_reactions.append(QVariantMap{{"emoji", emoji}, {"count", r["total_count"].toInt()},
                                           {"chosen", r["is_chosen"].toBool()}});
    }
    emit interactionInfoChanged();
}
