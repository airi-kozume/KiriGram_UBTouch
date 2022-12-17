#ifndef QTDCLOSEDVECTORPATH_H
#define QTDCLOSEDVECTORPATH_H

#include <QObject>
#include <QList>
#include <QVariant>
#include "common/qabstracttdobject.h"
#include "stickers/qtdvectorpathcommand.h"

/**
 * @brief The QTdClosedVectorPath class
 *
 * https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1closed_vector_path.html
 */
class QTdClosedVectorPath : public QTdObject
{
    Q_OBJECT

    Q_PROPERTY(QString svg READ svg NOTIFY pathChanged)
public:
    explicit QTdClosedVectorPath(QObject *parent = nullptr);

    QVariantList commands() const;
    QString svg() const;

    void unmarshalJson(const QJsonObject &json);

signals:
    void pathChanged();

private:
    Q_DISABLE_COPY(QTdClosedVectorPath)

    QList<QTdVectorPathCommand *> m_commands;
};

#endif // QTDCLOSEDVECTORPATH_H
