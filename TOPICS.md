# TELEports Kousaka Test

Based on UBports TELEports 431b701c478dd707db295c3bebc4d2be8b781620.
Test-only package sis.kousaka.teleports uses the published sample from Telegram
Desktop SourceFiles/config.h (API ID 17349). The sample can be rate limited.
No Kirigram credentials. The app excludes private bot conversations and broadcast channels in both modes.
Do not publish the sample package.

## Local credentials and build
On this WSL host edit ~/.config/kousaka/teleports.env (mode 600).
Use two unquoted assignments with no spaces. API_ID is a positive decimal
integer and API_HASH is 32 hexadecimal characters. Never paste these into
chat, commit them, or share the personal package or its build directory.

    cd ~/kousaka_apps/teleports
    ./build-kousaka --personal

The rootless Clickable build uses the existing local toolchain. The wrapper
validates the external file, stages an ignored header and configuration with
owner-only permissions, and removes both on exit. The values are compiled
into the client. The checkout and build cache should remain private. If a
forced shutdown interrupts the wrapper, check the two ignored files
libs/qtdlib/auth/local-api.h and clickable-personal.yaml before retrying.
The resulting Click goes under ~/kousaka_apps/artifacts/personal/.
Run ./build-kousaka without flags for a sample build in ../artifacts/sample/.
Both modes use the same Click identity and update the same app.


## Rebuild on this WSL host
From ~/kousaka_apps/teleports use the rootless Podman image and local
Clickable 8.10.0 virtual environment. No Docker daemon required.

    source ../env/bin/activate
    git submodule update --init
    echo "439ea802c6d8407875550cff3fcd23381c8a2847c89414a6e085342ef8bbd0d2  ../td.zip" | sha256sum -c -
    unzip -qo ../td.zip
    podman image exists localhost/kousaka-tools:1 || podman build --layers=false -f Containerfile.topics -t localhost/kousaka-tools:1 - < /dev/null
    clickable build --config clickable-topics.yaml --arch arm64 --libs quickflux rlottie rlottie-qml
    clickable build --config clickable-topics.yaml --arch arm64
    python3 tests/forum-routing.py
    ../qt-test/usr/lib/qt5/bin/qmllint app/qml/pages/MessageListPage.qml

The QtCore fixture uses locally extracted qtbase5-dev and qtdeclarative5-dev-tools
debs in ../qt-test. The cached ARM64 td.zip came from the upstream main
pipeline tdlib-arm64 job. The moving URL may change. Keep this copy.
https://gitlab.com/api/v4/projects/ubports%2Fdevelopment%2Fapps%2Fteleports/jobs/artifacts/main/download?job=tdlib-arm64

The upstream ubuntu-sdk-20.04 framework and TDLib 1.8.11 are retained.
Kirigram targets a newer schema. Here the ID is message_thread_id.
The picker uses the returned ID for General, including when filtering
live unthreaded messages. History uses a cached topic message when available.

## Device checks
Open a forum group. It should show Topics directly. Use refresh to reload.
Check unread counts, older history, two different threads and General.
Closed topics are read-only except for their creator and topic managers. Clear the composer before switching.
Back from a topic returns to Topics. Back again leaves the group. Check ordinary
group and direct chats. Test replies, media and albums in a test group.
Check forwarding with optional text to two different topics. Topic administration
and cross-device topic drafts are outside the Kirigram comparison. No account
tests are automated.

## Kousaka identity
The launcher label is TELEports Kousaka Test. Click package sis.kousaka.teleports
uses the teleports hook, so the versionless push ID is sis.kousaka.teleports_teleports.
The old test and Store packages have separate application data. Sign in through
the new app. Verify a notification from an unmuted chat with the app suspended.
Check the artifact with python3 tests/identity.py PATH_TO_CLICK.
