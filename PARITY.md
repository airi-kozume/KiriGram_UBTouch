# Kirigram comparison and test record

Compared ~/kirigram/out/crystalgram-upstream at b8ad098 under
app/src/main/java/sis/kousaka/kirigram with the local TELEports TDLib 1.8.11
schema in libs/vendor/tdlib/td/generate/scheme/td_api.tl. Source parity does
not establish end-to-end behavior.

| Kirigram area | TELEports Kousaka Test | Limits and verification |
| --- | --- | --- |
| ChatScope | Private regular and deleted users, ordinary groups, forums and secret chats. Private bots and broadcast channels excluded before chat model insertion. Group bot posts remain available. | Offline C++ tests cover metadata, bot and broadcast flags, invites, and missing data. No account chats are deleted or left. |
| LoginActivity | Phone, code, password, logout and email address/code challenges | Live email challenge untested |
| MainActivity and ChatSettings | Contacts, public search, Saved Messages, mute, block, invites, archive/unarchive, per-list pin and auto-delete presets | Server enforces admin rights. Test changes only in disposable chats |
| ChatActivity and MessageWidgets | Replies, edits, deletion, ordinary and topic forwards, optional forward text, media, polls, standard emoji, group callback buttons and confirmed web links | Custom emoji reactions excluded by Kirigram as well. Live callback and forwarding tests outstanding |
| PrivacySettings and PrivacyRules | Six default audiences and individual or group exceptions. Re-fetch before saving. Preserve other IDs and refuse unsupported layouts | Picker uses loaded chats. Exception precedence and removal pass offline tests |
| Devices | List sessions and confirm sign-out for others | No sign-out tests |
| ForumActivity | Direct topic list, history, Back navigation, service labels, hidden option, pinned labels, text previews, creator and manager rights | Initial navigation and join labels verified on Ocean before this update. New topic features need live checks |
| MediaViewer | Existing Content Hub and playback. Copy and preview export check can_be_saved | No equivalent of Android screenshot protection verified. File rendering and media upload behavior need device checks |
| NotificationService | Ubuntu Push helper checks verified chat IDs and routes forum notifications carrying a server message ID through TDLib | New conversations must be identified first. No live delivery test. Missing metadata or unavailable history can prevent topic selection |

Build 261218102925 passed Click review, package identity, ARM64, QML compile
and lint, and started on Ocean. The personal build path was exercised only
with the public sample. See TOPICS.md for build instructions.

Run from the checkout with python3 tests/chat-scope.py, python3 tests/forum-routing.py,
python3 tests/service-events.py and jjs tests/features.js. The optional
python3 tests/build-key-path.py rebuilds using an isolated sample fixture.
