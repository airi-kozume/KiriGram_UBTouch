#ifndef QTDGETMESSAGELINKINFOREQUEST_H
#define QTDGETMESSAGELINKINFOREQUEST_H

#include <QObject>
/**
* qtdrequest is needed for sendAsync()
*/
#include "common/qtdrequest.h"

/**
 * @brief The QTdGetMessageLinkInfoRequest class
 *
 * https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_link_info.html
 */
class QTdGetMessageLinkInfoRequest : public QTdRequest
{
    Q_OBJECT
public:
    explicit QTdGetMessageLinkInfoRequest(QObject *parent = nullptr);

    void getLinkInfo(const QString &linkInfo);

    QJsonObject marshalJson() Q_DECL_FINAL;
    QFuture<QTdResponse> sendAsync() Q_DECL_FINAL;

private:
    QString m_linkInfo;
};

#endif // QTDGETMESSAGELINKINFOREQUEST_H
