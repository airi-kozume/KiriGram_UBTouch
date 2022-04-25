#include <QScopedPointer>
#include <QJsonArray>
#include <QtAlgorithms>
#include <QDebug>

#include "qtdclosedvectorpath.h"
#include "models/QmlObjectListModel.h"

QTdClosedVectorPath::QTdClosedVectorPath(QObject *parent)
    : QTdObject(parent)
{
}

QVariantList QTdClosedVectorPath::commands() const
{
    return qListToVariant(m_commands);
}

QString QTdClosedVectorPath::svg() const
{
    if (m_commands.isEmpty()) {
        return "";
    }

    QStringList ret;
    auto last = m_commands.last();
    ret << QString("M %1 %2").arg(last->endPoint()->x()).arg(last->endPoint()->y());
    for (auto cmd : m_commands) {
        ret << cmd->svg();
    }
    return ret.join(" ");
}

void QTdClosedVectorPath::unmarshalJson(const QJsonObject &json)
{
    qDeleteAll(m_commands);
    m_commands.clear();
    auto commands = json["commands"].toArray();

    for (const QJsonValue &commandObj : commands) {
        QScopedPointer<QTdVectorPathCommand> command(QTdVectorPathCommand::create(commandObj.toObject(), this));
        command->unmarshalJson(commandObj.toObject());

        m_commands.append(command.take());
    }

    QTdObject::unmarshalJson(json);
    emit pathChanged();
}