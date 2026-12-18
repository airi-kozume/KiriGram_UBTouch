#pragma once
#include <QJsonObject>
#include <QSet>
#include <QVariant>

// TDLib 1.8.11 sends updateUser and updateSupergroup before referring to
// those objects. Never infer a human peer from a missing bot flag.
class ChatScope {
    QSet<qint64> people, groups;
public:
    void user(const QJsonObject &peer) {
        const auto id = peer["id"].toVariant().toLongLong();
        const auto type = peer["type"].toObject()["@type"].toString();
        if (id > 0 && (type == "userTypeRegular" || type == "userTypeDeleted")) people.insert(id);
        else people.remove(id);
    }
    void group(const QJsonObject &group) {
        const auto id = group["id"].toVariant().toLongLong();
        if (id > 0 && !group["is_channel"].toBool(true)
            && !group["is_direct_messages_group"].toBool()
            && !group["is_administered_direct_messages_group"].toBool()) groups.insert(id);
        else groups.remove(id);
    }
    bool person(qint64 id) const { return people.contains(id); }
    static bool groupInvite(const QJsonObject &type) {
        return type["@type"] == QStringLiteral("chatTypeBasicGroup") ||
               (type["@type"] == QStringLiteral("chatTypeSupergroup") && !type["is_channel"].toBool(true));
    }
    bool accepts(const QJsonObject &chat) const {
        const auto type = chat["type"].toObject();
        const auto kind = type["@type"].toString();
        const auto id = chat["id"].toVariant().toLongLong();
        if (!id) return false;
        if (kind == "chatTypePrivate")
            return id == type["user_id"].toVariant().toLongLong() && person(id);
        if (kind == "chatTypeSupergroup")
            return groupInvite(type) && groups.contains(type["supergroup_id"].toVariant().toLongLong());
        return kind == "chatTypeBasicGroup" || kind == "chatTypeSecret";
    }
};
