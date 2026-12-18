from pathlib import Path
import tempfile,subprocess
root = Path(__file__).resolve().parents[1]
inc = root.parent/'qt-test/usr/include/x86_64-linux-gnu/qt5'
with tempfile.TemporaryDirectory() as tmp:
    f=Path(tmp)/'scope.cpp'
    f.write_text(r'''
#include "chatscope.h"
#include <cassert>
int main() {
 ChatScope scope;
 QJsonObject dm{{"id",42},{"type",QJsonObject{{"@type","chatTypePrivate"},{"user_id",42}}}};
 assert(!scope.accepts(dm));
 for (QString type : {"userTypeBot","userTypeUnknown","userTypeRegular","userTypeDeleted","userTypeBot"}) {
    scope.user({{"id",42},{"type",QJsonObject{{"@type",type}}}});
    assert(scope.accepts(dm)==(type=="userTypeRegular"||type=="userTypeDeleted"));
 }
 QJsonObject st{{"@type","chatTypeSupergroup"},{"supergroup_id",67},{"is_channel",false}};
 QJsonObject sg{{"id",-1000000000067LL},{"type",st}};
 assert(!scope.accepts(sg));
 scope.group({{"id",67},{"is_channel",false},{"is_forum",true}});
 assert(scope.accepts(sg) && scope.groupInvite(st));
 st["is_channel"]=true;
 sg["type"]=st;
 assert(!scope.accepts(sg) && !scope.groupInvite(st));
 st["is_channel"]=false;
 sg["type"]=st;
 scope.group({{"id",67},{"is_channel",true}});
 assert(!scope.accepts(sg));
 for(QString type: {"chatTypeSecret","chatTypeBasicGroup"})
    assert(scope.accepts({{"id",-1},{"type",QJsonObject{{"@type",type}}}}));
 assert(!scope.accepts({}));
}
''')
    subprocess.run(['g++','-fPIC','-std=c++17','-I'+str(root/'libs/qtdlib/client'),'-I'+str(inc),'-I'+str(inc/'QtCore'),str(f),'-l:libQt5Core.so.5','-o',tmp+'/test'],check=True)
    subprocess.run([tmp+'/test'],check=True)
print('PASS conversation eligibility, private bots, broadcast flags, missing metadata, invites and forums')
