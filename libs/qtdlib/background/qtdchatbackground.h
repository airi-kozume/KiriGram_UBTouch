#ifndef QTDCHATBACKGROUND_H
#define QTDCHATBACKGROUND_H

#include <QObject>
#include <QString>
#include "common/qabstracttdobject.h"
#include "common/qtdint.h"

class QTdChatBackground : public QTdObject
{
    Q_OBJECT
    Q_PROPERTY(QString id READ qmlId NOTIFY chatBackgroundChanged)
public:
    explicit QTdChatBackground(QObject *parent = nullptr);

    QString qmlId() const;
    qint64 id() const;
    bool isSelected() const;
    QString name() const;
    QString url() const;

signals:
    void chatBackgroundChanged();

private:
    QTdInt32 m_id;
    bool m_isSelected;
    QString m_name;
    QString m_url;
};
#endif //QTDCHATBACKGROUND_H
