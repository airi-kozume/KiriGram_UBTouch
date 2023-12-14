#include "qtdbackgroundlistmodel.h"
#include "request/qtdgetbackgrounds.h"
#include "client/qtdclient.h"

QTdBackgroundListModel::QTdBackgroundListModel(QObject *parent)
    : QObject(parent)
    , m_model(Q_NULLPTR)
{
    m_model = new QQmlObjectListModel<QTdChatBackground>(this, "", "id");

    connect(QTdClient::instance(), &QTdClient::updateSelectedBackground, this, &QTdBackgroundListModel::handleUpdateSelectedBackground);
    connect(QTdClient::instance(), &QTdClient::updateChatBackground, this, &QTdBackgroundListModel::handleUpdateChatBackground);
    connect(QTdClient::instance(), &QTdClient::backgrounds, this, &QTdBackgroundListModel::handleBackgrounds);
}

QQmlObjectListModel<QTdChatBackground> *QTdBackgroundListModel::model() const
{
    return m_model.data();
}

void QTdBackgroundListModel::loadBackgrounds()
{
    QScopedPointer<QTdGetBackgrounds> req(new QTdGetBackgrounds);
    req->sendAsync();
}

void QTdBackgroundListModel::handleUpdateSelectedBackground(const QJsonObject &json)
{
    qDebug() << "********handleUpdateSelectedBackground****";
    qDebug() << json;
}

void QTdBackgroundListModel::handleUpdateChatBackground(const QJsonObject &json)
{
    qDebug() << "********handleUpdateChatBackground****";
    qDebug() << json;
}

void QTdBackgroundListModel::handleBackgrounds(const QJsonObject &data)
{
    QJsonArray backgrounds = data["backgrounds"].toArray();
    foreach (QJsonValue background, backgrounds) {
        QJsonObject bck = background.toObject();
        auto chatBackground = new QTdChatBackground();
        chatBackground->unmarshalJson(bck);

        if (!bck["document"].toObject()["thumbnail"].isNull()) {
            chatBackground->document()->thumbnail()->file()->downloadFile();
            chatBackground->document()->document()->downloadFile();
            m_model->append(chatBackground);
        }
    }
}
