function reactions(current, data) {
    var choices = [], seen = []
    function add(emoji, chosen) {
        if (!emoji || seen.indexOf(emoji) >= 0) return
        seen.push(emoji)
        choices.push({emoji: emoji, chosen: chosen})
    }
    current.forEach(function(r) { if (r.chosen) add(r.emoji, true) })
    ;["top_reactions", "recent_reactions", "popular_reactions"].forEach(function(key) {
        ;(data[key] || []).forEach(function(r) {
            if (!r.needs_premium && r.type) add(r.type.emoji, false)
        })
    })
    return choices
}

function reactionRequest(chat, message, choice) {
    var req = {"@type": choice.chosen ? "removeMessageReaction" : "addMessageReaction",
               chat_id: Number(chat), message_id: Number(message),
               reaction_type: {"@type": "reactionTypeEmoji", emoji: choice.emoji}}
    if (!choice.chosen) {
        req.is_big = false
        req.update_recent_reactions = true
    }
    return req
}

function privacy(rules) {
    var base = -1, exceptions = [], prefix = "userPrivacySettingRule"
    for (var i = 0; i < rules.length; i++) {
        var type = rules[i]["@type"]
        if (type === prefix + "AllowContacts" && base === -1) base = 1
        else if (type === prefix + "AllowAll" && base === -1) base = 0
        else if (type === prefix + "RestrictAll" && (base === -1 || base === 1)) {
            if (base === -1) base = 2
        } else if (base === -1 && /^userPrivacySettingRule(Allow|Restrict)(Users|ChatMembers)$/.test(type))
            exceptions.push(rules[i])
        else return null
    }
    return {base: base < 0 ? 2 : base, exceptions: exceptions}
}

function policyRules(state, base) {
    var rules = state.exceptions.slice()
    if (base === 1) rules.push({"@type": "userPrivacySettingRuleAllowContacts"})
    rules.push({"@type": base === 0 ? "userPrivacySettingRuleAllowAll" : "userPrivacySettingRuleRestrictAll"})
    return {"@type": "userPrivacySettingRules", rules: rules}
}

// The first matching TDLib privacy rule wins. Preserve unrelated IDs,
// including exceptions for people or groups outside the loaded chat list.
function exceptionMode(state, id) {
    if (!state || !id) return 0
    var field = id < 0 ? "chat_ids" : "user_ids"
    for (var i = 0; i < state.exceptions.length; i++) {
        var r = state.exceptions[i]
        if ((r[field] || []).indexOf(id) >= 0) return r["@type"].indexOf("Allow") >= 0 ? 1 : 2
    }
    return 0
}

function changeException(state, id, mode) {
    if (!id || exceptionMode(state,id) === mode) return state
    var field = id < 0 ? "chat_ids" : "user_ids"
    var entries = []
    if (mode) {
        var rule = {"@type": "userPrivacySettingRule" + (mode === 1 ? "Allow" : "Restrict")
                             + (id < 0 ? "ChatMembers" : "Users")}
        rule[field] = [id]
        entries.push(rule)
    }
    state.exceptions.forEach(function(old) {
        if (!old[field]) { entries.push(old); return }
        var ids = old[field].filter(function(x) { return x !== id })
        if (ids.length) {
            var kept = {"@type":old["@type"]}
            kept[field] = ids
            entries.push(kept)
        }
    })
    return {base:state.base, exceptions:entries}
}
