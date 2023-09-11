#include "qtdbackgroundlistmodel.h"
#include "request/qtdgetbackgrounds.h"
#include "request/qtdgetbackgroundurl.h"
#include "client/qtdclient.h"

QTdBackgroundListModel::QTdBackgroundListModel(QObject *parent)
        : QObject(parent)
        , m_model(Q_NULLPTR)
{
    m_model = new QQmlObjectListModel<QTdChatBackground>(this, "", "id");

    connect(QTdClient::instance(), &QTdClient::updateSelectedBackground, this, &QTdBackgroundListModel::handleUpdateSelectedBackground);
    connect(QTdClient::instance(), &QTdClient::updateChatBackground, this, &QTdBackgroundListModel::handleUpdateChatBackground);
    connect(QTdClient::instance(), &QTdClient::backgrounds, this, &QTdBackgroundListModel::handleBackgrounds);
    connect(QTdClient::instance(), &QTdClient::background, this, &QTdBackgroundListModel::handleBackground);
}

QQmlObjectListModel<QTdChatBackground> *QTdBackgroundListModel::model() const
{
    return m_model;
}

void QTdBackgroundListModel::loadBackgrounds() {
    QScopedPointer<QTdGetBackgrounds> req(new QTdGetBackgrounds);
    req->sendAsync();
}

void QTdBackgroundListModel::handleUpdateSelectedBackground(const QJsonObject &json) {
    qDebug() << "********handleUpdateSelectedBackground****";
    qDebug() << json;
}

void QTdBackgroundListModel::handleUpdateChatBackground(const QJsonObject &json) {
    qDebug() << "********handleUpdateChatBackground****";
    qDebug() << json;
}

void QTdBackgroundListModel::handleBackgrounds(const QJsonObject &data)
{
    QJsonArray backgrounds = data["backgrounds"].toArray();
    foreach (QJsonValue background, backgrounds) {
        //QScopedPointer<QTdGetBackgroundUrl> req(new QTdGetBackgroundUrl);
        //req->setName(background["name"].toString());
        //req->setType(background["type"].toObject());
        //req->sendAsync();
        m_model.add(QTdChatBackground());
    }
}

void QTdBackgroundListModel::handleBackground(const QJsonObject &data)
{
    qDebug() << "**********handleBackground**********";
https://cdn1.telegram-cdn.org/file/ab9fa7d85c.jpg?token=VyXxLLl4jMtF4GhrUuEjc65C3lT8pT6sGI-XbLTgbG7x1BbV3AcVfPjDSQdYM5OptGKvbAhLw_saLWEkbR_s-Fe-uE1iXSDgRhGzqziDkQ_XzqdOUXIYYgtFuClFYSKeR-z9Wn7fq997w6J2KRwugJ1T_d7j4fpJc87AZ1WBDe4Ae1bctWyOjRLTyX2J-1Rqv9OWZNu5pjexkQ79mW86rc-7ULntxUMakcAGEAWnSWqbgD_N6sx1VrdrJRxA0sbwpZWloCnEpRtbzu30HchjtisSNqtauwfX5OGRBM84cXQSIGVDdONo1SIg1jttPQ1G71KMlgYlM82r_qES80GdGg
    qDebug() << data;
}
