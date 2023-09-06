#include "qtdbackgroundlistmodel.h"
#include "request/qtdgetbackgrounds.h"

QTdBackgroundListModel::QTdBackgroundListModel(QObject *parent)
        : QObject(parent)
        , m_model(Q_NULLPTR)
{
    m_model = new QQmlObjectListModel<QTdChatBackground>(this, "", "id");

    connect(QTdClient::instance(), &QTdClient::updateSelectedBackground, this, &QTdMessageListModel::handleUpdateSelectedBackground);
}

void QTdBackgroundListModel::loadBackgrounds() {
    QScopedPointer<QTdGetBackgrounds> req(new QTdGetBackgrounds);
    req->sendAsync();
}

void QTdBackgroundListModel::handleUpdateSelectedBackground(const QJsonObject &json) {
    qDebug() << "********handleUpdateSelectedBackground****";
    qDebug() << json;
}
