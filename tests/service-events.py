"""Compile the service-event factory branch against an isolated content fixture."""
from pathlib import Path
import tempfile, subprocess
root = Path(__file__).resolve().parents[1]
s = (root/'libs/qtdlib/messages/qtdmessagecontentfactory.cpp').read_text()
body = s[s.index('if (type == "messageChatJoinByRequest"'):s.index(' else if (type == "messageChatJoinByLink"')]
code = '''
#include <QtCore>
#include <cassert>
struct QTdMessageAction {
    QTdMessageAction(void*) {}
    QString text;
    void setTypeText(QString value) {text = value;}
};
#define gettext(x) QStringLiteral(x)
QTdMessageAction* make(QString type, QJsonObject json={}) {
    void *parent = nullptr;
''' + body + '''
    return nullptr;
}
int main() {
    assert(make("messageChatJoinByRequest")->text=="joined after approval");
    assert(make("messageForumTopicCreated")->text=="created a topic");
    assert(make("messageForumTopicEdited")->text=="edited the topic");
    assert(make("messageForumTopicIsClosedToggled",{{"is_closed",true}})->text=="closed the topic");
    assert(make("messageForumTopicIsClosedToggled")->text=="reopened the topic");
    assert(make("messageForumTopicIsHiddenToggled",{{"is_hidden",true}})->text=="hid the topic");
    assert(make("messageForumTopicIsHiddenToggled")->text=="unhid the topic");
    assert(!make("messageChatJoinByLink"));
}
'''
with tempfile.TemporaryDirectory() as tmp:
    path=Path(tmp)/'fixture.cpp'
    path.write_text(code)
    inc=root.parent/'qt-test/usr/include/x86_64-linux-gnu/qt5'
    subprocess.run(['g++','-std=c++17','-fPIC','-I'+str(inc),'-I'+str(inc/'QtCore'),str(path),'-l:libQt5Core.so.5','-o',tmp+'/test'],check=True)
    subprocess.run([tmp+'/test'],check=True)
print("PASS join request and forum service messages")
