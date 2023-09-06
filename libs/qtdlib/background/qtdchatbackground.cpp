#include "qtdchatbackground.h"

QString QTdChatBackground::qmlId() const
{
    return m_id.toQmlValue();
}

qint64 QTdChatBackground::id() const
{
    return m_id;
}

bool QTdChatBackground::isDefault() const
{
    return m_isDefault;
}

bool QTdChatBackground::isDark() const
{
    return m_isDark;
}

bool QTdChatBackground::isBlurred() const
{
    return m_isBlurred;
}

QString QTdChatBackground::name() const
{
    return m_name;
}

ChatBackgroundType QTdChatBackground::type() const
{
    return m_type;
}

QTdChatBackgroundDocument* QTdChatBackground::document() const
{
    return m_document;
}