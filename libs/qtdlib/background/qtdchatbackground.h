#ifndef QTDCHATBACKGROUND_H
#define QTDCHATBACKGROUND_H

#include <QObject>
#include <QString>
#include <QScopedPointer>
#include "common/qabstracttdobject.h"
#include "common/qtdint.h"
#include "files/qtddocument.h"
#include "qtdbackgroundtype.h"

class QTdChatBackground : public QTdObject
{
    Q_OBJECT
    Q_PROPERTY(QString id READ qmlId NOTIFY chatBackgroundChanged)
    Q_PROPERTY(QString name READ name NOTIFY chatBackgroundChanged)
    Q_PROPERTY(QTdDocument *document READ document NOTIFY chatBackgroundChanged)
    Q_PROPERTY(QTdBackgroundType *type READ type NOTIFY chatBackgroundChanged)
public:
    explicit QTdChatBackground(QObject *parent = nullptr);

    QString qmlId() const;
    qint64 id() const;
    QString name() const;
    QTdDocument *document() const;
    QTdBackgroundType *type() const;
    void unmarshalJson(const QJsonObject &json) override;

signals:
    void chatBackgroundChanged();

private:
    QTdInt32 m_id;
    QString m_name;
    QScopedPointer<QTdDocument> m_document;
    QScopedPointer<QTdBackgroundType> m_type;
};
#endif //QTDCHATBACKGROUND_H
