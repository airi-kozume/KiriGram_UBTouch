#include "signalnotifier.h"

#include <cstring>
#include <unistd.h>
#include <csignal>
#include <sys/socket.h>
#include <QQuickView>
#include <QDebug>

int SignalNotifier::sigUsr1Fd[2];

SignalNotifier::SignalNotifier(QObject *parent)
    : QObject(parent)
{
    if (socketpair(AF_UNIX, SOCK_STREAM, 0, sigUsr1Fd)) {
        qFatal("Couldn't create SIGUSR1 socketpair");
    }

    m_sigUsr1Notifier = new QSocketNotifier(sigUsr1Fd[1], QSocketNotifier::Read, this);
    connect(m_sigUsr1Notifier, SIGNAL(activated(int)), this, SLOT(handleSigUsr1(int)));
}

void SignalNotifier::sigUsr1Handler(int signal)
{
    auto bytes = write(sigUsr1Fd[0], &signal, sizeof(signal));
    Q_UNUSED(bytes);
}

void SignalNotifier::handleSigUsr1(int fd)
{
    m_sigUsr1Notifier->setEnabled(false);
    int payload;
    auto bytes = read(fd, &payload, sizeof(payload));
    Q_UNUSED(bytes);

    auto view = qobject_cast<QQuickView *>(parent());
    if (view != nullptr) {
        view->requestActivate();
    }

    m_sigUsr1Notifier->setEnabled(true);
}

void SignalNotifier::watch()
{
    struct sigaction usr1;
    memset(&usr1, 0, sizeof(usr1));
    usr1.sa_handler = SignalNotifier::sigUsr1Handler;
    usr1.sa_flags = SA_RESTART;
    sigemptyset(&usr1.sa_mask);

    if (sigaction(SIGUSR1, &usr1, 0)) {
        qFatal("Couldn't capture SIGUSR1");
    }
}
