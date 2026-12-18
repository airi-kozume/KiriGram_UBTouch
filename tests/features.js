// Run from repository root with jjs tests/features.js
load("app/qml/components/ChatFeatures.js")
function check(ok) { if (!ok) throw new Error("assertion failed") }
var sample = {type:{emoji:"👍"}}
var options = reactions([{emoji:"❤",chosen:true}],{
    top_reactions:[sample,{type:{emoji:"❤"}}],
    recent_reactions:[sample,{type:{custom_emoji_id:"3"}}],
    popular_reactions:[{type:{emoji:"x"},needs_premium:true}]
})
check(options.length === 2 && options[0].chosen && options[1].emoji === "👍")
var req = reactionRequest("-1001234567890","5000000000123",options[1])
check(req.message_id === 5000000000123 && req.chat_id === -1001234567890)
check(req["@type"] === "addMessageReaction" && req.reaction_type.emoji === "👍")
check(reactionRequest("1","2",options[0])["@type"] === "removeMessageReaction")
var list = [{"@type":"userPrivacySettingRuleAllowUsers",user_ids:[123]},
            {"@type":"userPrivacySettingRuleRestrictChatMembers",chat_ids:[-1000123456789]},
            {"@type":"userPrivacySettingRuleRestrictAll"}]
var state = privacy(list)
check(state.base === 2 && state.exceptions.length === 2)
for (var i=0;i<3;i++) {
    var updated = privacy(policyRules(state,i).rules)
    check(updated.base === i && JSON.stringify(updated.exceptions) === JSON.stringify(list.slice(0,2)))
}
check(!privacy([{"@type":"userPrivacySettingRuleUnknown"}]))
check(!privacy(list.slice().reverse()))
print("PASS standard reactions, large IDs, privacy defaults, exception preservation and custom rule rejection")
var edited = changeException(state,123,2)
check(exceptionMode(edited,123) === 2 && exceptionMode(state,123) === 1)
check(edited.exceptions.length === 2)
edited = changeException(edited,-1000123456789,1)
check(exceptionMode(edited,-1000123456789) === 1)
check(exceptionMode(changeException(edited,123,0),123) === 0)
check(exceptionMode(edited,123) === 2)
print("PASS user and group privacy overrides, precedence, removal and input immutability")
