
#include "avatarmaptable.h"
#include "auxdb.h"

#include <QtSql>

AvatarMapTable::AvatarMapTable(AuxDatabase *db, QObject *parent)
    : QObject(parent)
    , m_db(db)
{
}

QString AvatarMapTable::getAvatarPathbyId(qint64 id)
{
    QString path = "";
    if (!m_db->getDB()) {
        return path;
    }
    QSqlQuery query(*m_db->getDB());
    query.prepare("SELECT path FROM chatlist_map WHERE id = :id");
    query.bindValue(":id", id);
    if (!query.exec())
        m_db->logSqlError(query);
    if (query.next()) {
        path = query.value(0).toString();
    }
    return path;
}

void AvatarMapTable::setMapEntry(const qint64 id, const QString path)
{
    QSqlQuery query(*m_db->getDB());
    query.prepare("INSERT OR REPLACE INTO chatlist_map(id, path, unread_messages) VALUES(:id, :path, (select unread_messages from chatlist_map where id = :id))");
    query.bindValue(":id", id);
    query.bindValue(":path", path);
    if (!query.exec())
        m_db->logSqlError(query);
}

void AvatarMapTable::setUnreadMapEntry(const qint64 id, const qint32 unread_messages)
{
    QSqlQuery query(*m_db->getDB());
    query.prepare("INSERT OR REPLACE INTO chatlist_map(id, path, unread_messages) VALUES(:id, COALESCE((select path from chatlist_map where id = :id), \"\"), :unread_messages)");
    query.bindValue(":id", id);
    query.bindValue(":unread_messages", unread_messages);
    if (!query.exec())
        m_db->logSqlError(query);
}

void AvatarMapTable::removeMapEntry(const qint64 id)
{
    QSqlQuery query(*m_db->getDB());
    query.prepare("DELETE FROM chatlist_map where id = :id");
    query.bindValue(":id", id);
    if (!query.exec())
        m_db->logSqlError(query);
}

void AvatarMapTable::resetUnreadMap()
{
    QSqlQuery query(*m_db->getDB());
    query.prepare("UPDATE chatlist_map set unread_messages = 0");
    if (!query.exec())
        m_db->logSqlError(query);
}

qint32 AvatarMapTable::getTotalUnread()
{
    qint32 totalCount = 0;
    if (!m_db->getDB()) {
        return totalCount;
    }
    QSqlQuery query(*m_db->getDB());
    query.prepare("SELECT SUM(unread_messages) FROM chatlist_map");
    if (!query.exec())
        m_db->logSqlError(query);
    if (query.next()) {
        totalCount = query.value(0).toInt();
    }
    return totalCount;
}

void AvatarMapTable::allowPush(qint64 id, bool allowed)
{
    if (!m_db->getDB() || !id) return;
    QSqlQuery q(*m_db->getDB());
    q.prepare(allowed ? "INSERT OR IGNORE INTO push_scope(id) VALUES(?)" : "DELETE FROM push_scope WHERE id=?");
    q.addBindValue(id);
    if (!q.exec()) m_db->logSqlError(q);
    if (!allowed) removeMapEntry(id);
}

bool AvatarMapTable::allowsPush(qint64 id) const
{
    if (!id || !m_db->getDB()) return false;
    QSqlQuery q(*m_db->getDB());
    q.prepare("SELECT 1 FROM push_scope WHERE id=?");
    q.addBindValue(id);
    return q.exec() && q.next();
}

void AvatarMapTable::clearScope()
{
    if (!m_db->getDB()) return;
    QSqlQuery q(*m_db->getDB());
    q.exec("DELETE FROM push_scope");
    q.exec("DELETE FROM chatlist_map");
}
