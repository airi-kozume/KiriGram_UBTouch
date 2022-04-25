#include <QJsonArray>
#include "qtdvectorpathcommand.h"

QTdVectorPathCommand::QTdVectorPathCommand(QObject *parent)
    : QTdObject(parent)
{
}

QTdVectorPathCommand *QTdVectorPathCommand::create(const QJsonObject &json, QObject *parent)
{
    const QString type = json["@type"].toString();

    if (type == "vectorPathCommandLine") {
        return new QTdVectorPathCommandLine(parent);
    } else if (type == "vectorPathCommandCubicBezierCurve") {
        return new QTdVectorPathCommandCubicBezierCurve(parent);
    }

    return nullptr;
}

QTdVectorPathCommandLine::QTdVectorPathCommandLine(QObject *parent)
    : QTdVectorPathCommand(parent)
    , m_endPoint(nullptr)
{
    setType(VECTOR_PATH_COMMAND_LINE);
}

QTdPoint *QTdVectorPathCommandLine::endPoint() const
{
    return m_endPoint;
}

QString QTdVectorPathCommandLine::svg() const
{
    return QString("L %1 %2")
            .arg(m_endPoint->x())
            .arg(m_endPoint->y());
}

void QTdVectorPathCommandLine::unmarshalJson(const QJsonObject &json)
{
    m_endPoint = new QTdPoint(this);
    m_endPoint->unmarshalJson(json["end_point"].toObject());

    QTdVectorPathCommand::unmarshalJson(json);
    emit commandChanged();
}

QTdVectorPathCommandCubicBezierCurve::QTdVectorPathCommandCubicBezierCurve(QObject *parent)
    : QTdVectorPathCommand(parent)
    , m_startControlPoint(nullptr)
    , m_endControlPoint(nullptr)
    , m_endPoint(nullptr)
{
    setType(VECTOR_PATH_COMMAND_CUBIC_BEZIER_CURVE);
}

QTdPoint *QTdVectorPathCommandCubicBezierCurve::startControlPoint() const
{
    return m_startControlPoint;
}

QTdPoint *QTdVectorPathCommandCubicBezierCurve::endControlPoint() const
{
    return m_endControlPoint;
}

QTdPoint *QTdVectorPathCommandCubicBezierCurve::endPoint() const
{
    return m_endPoint;
}

QString QTdVectorPathCommandCubicBezierCurve::svg() const
{
    return QString("C %1 %2, %3 %4, %5 %6")
            .arg(m_startControlPoint->x())
            .arg(m_startControlPoint->y())
            .arg(m_endControlPoint->x())
            .arg(m_endControlPoint->y())
            .arg(m_endPoint->x())
            .arg(m_endPoint->y());
}

void QTdVectorPathCommandCubicBezierCurve::unmarshalJson(const QJsonObject &json)
{
    m_startControlPoint = new QTdPoint(this);
    m_startControlPoint->unmarshalJson(json["start_control_point"].toObject());

    m_endControlPoint = new QTdPoint(this);
    m_endControlPoint->unmarshalJson(json["end_control_point"].toObject());

    m_endPoint = new QTdPoint(this);
    m_endPoint->unmarshalJson(json["end_point"].toObject());

    QTdVectorPathCommand::unmarshalJson(json);
    emit commandChanged();
}