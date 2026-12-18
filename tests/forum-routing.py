"""Exercise production topic responses in a QtCore-only fixture with no network."""
from pathlib import Path
import subprocess, tempfile
root = Path(__file__).resolve().parents[1]
src = root / 'libs/qtdlib/messages'
model = (src / 'qtdmessagelistmodel.cpp').read_text()
# Compile production selection, filtering and response methods against small
# doubles for the chat, model and network boundary.
code = r'''
#include <QtCore>
#include <cassert>
struct Chat { QVariant property(const char*) {return false;} qint64 id() const { return -1000111222333LL; }
    void positionMessageListViewAtIndex(int) {} } chat;
struct Messages { bool isEmpty() const { return true; } } messages;
struct QTdClient {
    static QTdClient* instance() {return nullptr;}
    void updateChatLastMessage() {}
};
struct QTdMessageListModel {
    Chat *m_chat = &chat;
    Messages *m_model = &messages;
    qint64 m_threadId=0, m_anchor=0;
    bool m_showHidden=false, m_general=false, m_topicClosed=false, m_isHandleUpdateLastChatMessageConnected=true;
    QVariantList m_topics;
    QJsonObject m_nextTopics;
    QString m_historyTag, m_listTag="forum:list", m_topicError, m_topicName;
    QJsonArray visible;
    struct Handler {void handle(QTdMessageListModel &m,QJsonArray a){m.visible=a;}}
        olderMessagesHandler, *m_messageHandler=nullptr;
    void setMessagesRead(QList<qint64>) {}
    void topicsChanged() {}
    void modelChanged() {}
    void cleanUp(){visible={};}
    void loadMessages(int,int,int){m_historyTag="forum:history";}
    void handleUpdateChatLastMessage(){}
    template<class... Args> void connect(Args...) {}
    void selectTopic(int);
    bool belongsToTopic(const QJsonObject&) const;
    void forumResponse(const QJsonObject&);
};
#define MESSAGE_LOAD_WINDOW 60
'''
code += model[model.index('void QTdMessageListModel::selectTopic('):]
code += r'''
int main(){
    QTdMessageListModel m;
    const qint64 thread=5000000000123LL;
    QJsonObject row{{"info",QJsonObject{{"message_thread_id",thread},{"name","Main"}}},
                    {"last_message",QJsonObject{{"id",thread+4},{"message_thread_id",thread}}},{"unread_count",2}};
    QJsonObject general{{"info",QJsonObject{{"message_thread_id",1048576},{"name","General"},{"is_general",true}}}};
    QJsonObject hidden{{"info",QJsonObject{{"message_thread_id",99},{"is_hidden",true}}}};
    m.forumResponse({{"@extra","forum:list"},{"topics",QJsonArray{row,row,hidden,general}},
                     {"next_offset_message_thread_id",thread},{"next_offset_date",25}});
    assert(m.m_topics.size()==2 && m.m_topics.first().toMap()["unread"].toInt()==2);
    assert(m.m_nextTopics["offset_message_thread_id"].toDouble()==thread);
    m.selectTopic(0);
    assert(m.m_threadId==thread && m.m_anchor==thread+4);
    QJsonObject a{{"chat_id",chat.id()},{"id",thread+1},{"message_thread_id",thread}};
    auto b=a; b["message_thread_id"]=thread+2;
    auto c=a; c["chat_id"]=-1;
    QJsonObject response{{"@extra","forum:stale"},{"messages",QJsonArray{a,b,c}}};
    m.forumResponse(response);
    assert(m.visible.isEmpty());
    response["@extra"]="forum:history";
    m.forumResponse(response);
    assert(m.visible.size()==1 && m.visible.first().toObject()==a);
    m.selectTopic(1);
    assert(m.m_threadId==1048576 && !m.belongsToTopic(a));
    a["message_thread_id"]=0;
    assert(m.belongsToTopic(a));
    m.forumResponse({{"@extra","forum:history"},{"@type","error"},{"message","unavailable"}});
    assert(m.m_topicClosed && m.m_topicError=="unavailable");
    m.m_showHidden=true;
    m.m_listTag="forum:extra";
    hidden["is_pinned"]=true;
    m.forumResponse({{"@extra","forum:extra"},{"topics",QJsonArray{hidden}}});
    assert(m.m_topics.size()==3 && m.m_topics.last().toMap()["pinned"].toBool());
    assert(m.m_topics.last().toMap()["hidden"].toBool());
}
'''
with tempfile.TemporaryDirectory() as tmp:
    path = Path(tmp) / 'test.cpp'
    path.write_text(code)
    inc = root.parent/'qt-test/usr/include/x86_64-linux-gnu/qt5'
    subprocess.run(['g++','-std=c++17','-fPIC','-I'+str(inc),'-I'+str(inc/'QtCore'),str(path),'-l:libQt5Core.so.5','-o',tmp+'/fixture'],check=True)
    subprocess.run([tmp+'/fixture'],check=True)
for request in ('sendmessage','sendmessagealbum','viewmessages'):
    assert '"message_thread_id", m_threadId' in (src/'requests'/('qtd'+request+'request.cpp')).read_text()
assert model.count('setThreadId(m_threadId)') == 4
print('PASS topic selection, pagination cursor, filtering, stale replies, General and error handling. Send/read fields present.')
