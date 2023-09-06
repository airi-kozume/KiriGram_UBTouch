#ifndef QTDBACKGROUNDLISTMODEL_H
#define QTDBACKGROUNDLISTMODEL_H

import "qtdchatbackground.h"

class QTdBackgroundListModel : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QObject *model READ model NOTIFY modelChanged)
public:
    explicit QTdBackgroundListModel(QObject *parent = nullptr);
    QQmlObjectListModel<QTdChatBackground> *model() const;

slots:
    void loadBackgrounds();

signals:
    void modelChanged(QObject *model);

private:
    QPointer<QQmlObjectListModel<QTdChatBackground>> m_model;

    void handleUpdateSelectedBackground(const QJsonObject &json);
};

#endif //QTDBACKGROUNDLISTMODEL_H
