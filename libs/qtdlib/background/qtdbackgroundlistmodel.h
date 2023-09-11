#ifndef QTDBACKGROUNDLISTMODEL_H
#define QTDBACKGROUNDLISTMODEL_H

#include "qtdchatbackground.h"
#include "models/QmlObjectListModel.h"

class QTdBackgroundListModel : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QObject *model READ model NOTIFY modelChanged)
public:
    explicit QTdBackgroundListModel(QObject *parent = nullptr);
    QQmlObjectListModel<QTdChatBackground> *model() const;

public slots:
    void loadBackgrounds();

signals:
    void modelChanged(QObject *model);

private:
    QPointer<QQmlObjectListModel<QTdChatBackground>> m_model;

private slots:
    void handleUpdateSelectedBackground(const QJsonObject &json);
    void handleUpdateChatBackground(const QJsonObject &json);
    void handleBackgrounds(const QJsonObject &data);
    void handleBackground(const QJsonObject &data);
};

#endif // QTDBACKGROUNDLISTMODEL_H
