#ifndef QTDVECTORPATHCOMMAND_H
#define QTDVECTORPATHCOMMAND_H

#include <QObject>
#include <QPointer>
#include "common/qabstracttdobject.h"
#include "common/qtdpoint.h"

/**
 * @brief The QTdVectorPathCommand class
 *
 * https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1_vector_path_command.html
 */
class QTdVectorPathCommand : public QTdObject
{
    Q_OBJECT
    Q_PROPERTY(QString svg READ svg NOTIFY commandChanged)
    Q_PROPERTY(QTdPoint *endPoint READ endPoint NOTIFY commandChanged)
public:
    explicit QTdVectorPathCommand(QObject *parent = nullptr);

    virtual QTdPoint *endPoint() const = 0;
    virtual QString svg() const = 0;

    static QTdVectorPathCommand *create(const QJsonObject &json, QObject *parent = nullptr);

signals:
    void commandChanged();

private:
    Q_DISABLE_COPY(QTdVectorPathCommand)
};

/**
 * @brief The QTdVectorPathCommandLine class
 *
 * https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1vector_path_command_line.html
 */
class QTdVectorPathCommandLine : public QTdVectorPathCommand
{
    Q_OBJECT
public:
    explicit QTdVectorPathCommandLine(QObject *parent = nullptr);

    QTdPoint *endPoint() const;
    QString svg() const;

    void unmarshalJson(const QJsonObject &json) final;

signals:
    void commandChanged();

private:
    Q_DISABLE_COPY(QTdVectorPathCommandLine)

    QPointer<QTdPoint> m_endPoint;
};

/**
 * @brief The QTdVectorPathCommandCubicBezierCurve class
 *
 * https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1vector_path_command_cubic_bezier_curve.html
 */
class QTdVectorPathCommandCubicBezierCurve : public QTdVectorPathCommand
{
    Q_OBJECT
    Q_PROPERTY(QTdPoint *startControlPoint READ startControlPoint NOTIFY commandChanged)
    Q_PROPERTY(QTdPoint *endControlPoint READ endControlPoint NOTIFY commandChanged)
public:
    explicit QTdVectorPathCommandCubicBezierCurve(QObject *parent = nullptr);

    QTdPoint *startControlPoint() const;
    QTdPoint *endControlPoint() const;
    QTdPoint *endPoint() const;
    QString svg() const;

    void unmarshalJson(const QJsonObject &json) final;

signals:
    void commandChanged();

private:
    Q_DISABLE_COPY(QTdVectorPathCommandCubicBezierCurve)

    QPointer<QTdPoint> m_startControlPoint;
    QPointer<QTdPoint> m_endControlPoint;
    QPointer<QTdPoint> m_endPoint;
};

#endif // QTDVECTORPATHCOMMAND_H
