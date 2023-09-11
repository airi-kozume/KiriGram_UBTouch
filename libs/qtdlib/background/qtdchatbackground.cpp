#include "qtdchatbackground.h"


QTdChatBackground::QTdChatBackground(QObject *parent, qint64 id, QString name, QString url)
    : QTdRequest(parent)
    , m_id(id)
    , m_name(name)
    , m_url(url)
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

bool QTdChatBackground::isSelected() const
{
    return m_isDefault;
}

QString QTdChatBackground::name() const
{
    return m_name;
}

QString QTdChatBackground::url() const
{
    return m_url;
}
