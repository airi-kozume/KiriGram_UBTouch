#ifndef SIGNALNOTIFIER_H
#define SIGNALNOTIFIER_H

#include <QObject>
#include <QSocketNotifier>

class SignalNotifier : public QObject
{
    Q_OBJECT

public:
    SignalNotifier(QObject *parent = nullptr);

    static void sigUsr1Handler(int unused);
    static void watch();

public slots:
    void handleSigUsr1(int fd);

private:
    static int sigUsr1Fd[2];

    QSocketNotifier *m_sigUsr1Notifier;
};

#endif // SIGNALNOTIFIER_H
