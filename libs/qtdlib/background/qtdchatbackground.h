#ifndef QTDCHATBACKGROUND_H
#define QTDCHATBACKGROUND_H

#include <QObject>

enum ChatBackgroundType {Fill, Wallpaper};

class QTdChatBackgroundDocument : public QTdObject
{
    Q_OBJECT
public:
    explicit QTdChatBackgroundDocument(QObject *parent = nullptr);
    QString filename() const;
    QString mimeType() const;
    QFile file() const;

private:
    QString m_filename;
    QString m_mimeType;
    QFile m_file;
};

class QTdChatBackground : public QTdObject
{
    Q_OBJECT
    Q_PROPERTY(QString id READ qmlId NOTIFY chatBackgroundChanged)
    Q_PROPERTY(QTdChatBackgroundDocument *document READ document NOTIFY chatBackgroundChanged)
public:
    explicit QTdChatBackground(QObject *parent = nullptr);

    QString qmlId() const;
    qint64 id() const;
    bool isDefault() const;
    bool isDark() const;
    bool isBlurred() const;
    QString name() const;
    ChatBackgroundType type() const;
    QTdChatBackgroundDocument *document() const;

signals:
    void chatBackgroundChanged();

private:
    qint64 m_id;
    bool m_isDefault;
    bool m_isDark;
    bool m_isBlurred;
    QString m_name;
    ChatBackgroundType m_type;
    QPointer<QTdChatBackgroundDocument> m_document;
};
#endif //QTDCHATBACKGROUND_H
