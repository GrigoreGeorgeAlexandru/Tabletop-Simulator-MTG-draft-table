-- MTG Keyword Button
-- by Vokerr
--
-- Standalone module chip: adds keyword/effect buttons to every MTG card.
-- - Top-centre:   Apply own keywords via Pi Keywords; lord effects auto-spread.
-- - Bottom-left:  Grant/Revoke effects (keywords, P/T boost, +1/+1 counters)
--                 from equipment/enchantments to a chosen target card.
--
-- Requires: TyrantNomad's Easy Modules (Encoder v4.20+ by Tipsy Hobbit)
--
local AUTO_KEYWORDS_ENABLED = false
local VERSION = 2.1
local function IgnoreCard(obj)
    return obj.hasTag("FetchPreview")
        or obj.getVar("noencode")
end

	playmatOwners = {
 ["cbacb5"] = "White",
    ["d91867"] = "Red",
    ["e82972"] = "Yellow",
    ["87bd3d"] = "Green",
    ["eefde1"] = "Blue",
    ["dea370"] = "Purple",
    ["29f841"] = "Orange",
    ["32a082"] = "Pink",
}
moduleVersion = VERSION
mod_name      = "MTG Keyword Button"
version       = VERSION

pID           = "_MTG_KW_BUTTON"
encVersion    = 0
isRegistered  = false

PI_KEYWORDS_PID = "πKeywords"               -- Pi Keywords Encoder propID
TN_PID          = "_MTG_Simplified_UNIFIED" -- TyrantNomad Unified propID
activeLordEffects = {}
keywordCache = {}
battlefieldCards = {
    White={},
    Blue={},
    Red={},
    Green={},
    Yellow={},
    Purple={},
    Orange={},
    Pink={}
}
typeCache = {}
pendingRefresh = {}
ID_TO_NAME = {}

recentZoneEnters = recentZoneEnters or {}
Encoder = nil
ignoreNextEnter = ignoreNextEnter or {}

function IgnoreNextBattlefieldEnter(params)
    local guid = params.card.getGUID()

    ignoreNextEnter[guid] = (ignoreNextEnter[guid] or 0) + 2
end
function QueueRefresh(card)

    local guid = card.getGUID()

    if pendingRefresh[guid] then
        return
    end

    pendingRefresh[guid] = true

    Wait.frames(function()

        if not card or card.isDestroyed() then
            pendingRefresh[guid] = nil
            return
        end

        if card.held_by_color then
            pendingRefresh[guid] = nil
            QueueRefresh(card)
            return
        end

        pendingRefresh[guid] = nil
        ForceRefreshDecals(card)

    end, 0)
end

function IsCreatureCached(card)

    local guid = card.getGUID()

    if typeCache[guid] ~= nil then
        return typeCache[guid]
    end

    typeCache[guid] = IsCreatureCard(card)

    return typeCache[guid]
end
function GetKeywordCache(card)

    local guid = card.getGUID()

    if keywordCache[guid] then
        return keywordCache[guid]
    end

    local text = (card.getName() .. "\n" .. (card.getDescription() or "")):lower()

    local selfKeywords = ExtractSelfKeywords(text)
    local lordKeywords = ExtractLordKeywords(text)
    local permanentLordKeywords = ExtractPermanentLordKeywords(text)
    local customKeywords = ScanCustomKeywords(text)

    keywordCache[guid] = {
        selfKeywords = selfKeywords,
        lordKeywords = lordKeywords,
        permanentLordKeywords = permanentLordKeywords,
        customKeywords = customKeywords,
        hasLord = HasAnyKeyword(lordKeywords),
        hasPermanentLord = HasAnyKeyword(permanentLordKeywords),
    }

    return keywordCache[guid]
end

function NeedsKeywordUpdate(card, keywordSet)

    local guid = card.getGUID()

    local applied = activeLordEffects[guid]

    if not applied then
        return true
    end

    for id in pairs(keywordSet) do
        if not applied[id] then
            return true
        end
    end

    return false
end
function onObjectFlip(obj)
--print("FLIP ->", object.getName()
    if obj.tag ~= "Card" then
        return
    end

    if not AUTO_KEYWORDS_ENABLED then
        if obj.is_face_down then
            DisableManualKeywordButton(obj)
        elseif IsOnBattlefield(obj) then
            EnableManualKeywordButton(obj)
        end
        return
    end

    
    local guid = obj.getGUID()

    keywordCache[guid] = nil
    typeCache[guid] = nil
    pendingRefresh[guid] = nil

    if obj.is_face_down then
        ResetKeywords(obj)
		RemoveLordEffects(obj)
        return
    end

    for color, cards in pairs(battlefieldCards) do
        if cards[guid] then
			--print("FLIP calling ApplyKeywords")
            ApplyKeywordsToCard(obj, color)
            ApplyExistingLordEffects(obj, color)
            break
        end
    end
end
function onObjectDestroy(obj)

    if obj.tag ~= "Card" then
        return
    end

    local guid = obj.getGUID()

    keywordCache[guid] = nil
    typeCache[guid] = nil
    pendingRefresh[guid] = nil

    activeLordEffects[guid] = nil

    for _, cards in pairs(battlefieldCards) do
        cards[guid] = nil
    end

    if AUTO_KEYWORDS_ENABLED then
        ResetKeywords(obj)
        RemoveLordEffects(obj)
    end
    activeLordEffects[obj.getGUID()] = nil
end
-- ─────────────────────────────────────────────────────────────────────────────
-- GRANT / REVOKE OVERLAY STATE
-- ─────────────────────────────────────────────────────────────────────────────

grantOverlayCards      = {}
pendingGrantKeywords   = nil   -- { internalKey = 1 }  icons to ADD
pendingGrantRemovedKws = {}    -- { internalKey = true } icons to REMOVE
pendingGrantPTBoost    = nil   -- {power=N, toughness=N} or nil
pendingGrantCounters   = 0


revokeOverlayCards      = {}
pendingRevokeKeywords   = nil
pendingRevokeRemovedKws = {}
pendingRevokePTBoost    = nil
pendingRevokeCounters   = 0


-- ─────────────────────────────────────────────────────────────────────────────
-- TRIGGER PHRASE TABLES
-- All lowercase; matched with plain string.find (no Lua patterns / %f[]).
-- ─────────────────────────────────────────────────────────────────────────────

LORD_TRIGGERS = {
    "creatures you control have",    "creatures you control get",
    "creatures you control gain",    "creatures you control are",
    "each creature you control has", "each creature you control gets",
    "each creature you control gains",
    "all creatures you control have", "all creatures you control get",
    "all creatures you control gain",
    "other creatures you control have", "other creatures you control get",
    "other creatures you control gain",
}

PERMANENT_LORD_TRIGGERS = {
    "permanents you control have",    "permanents you control get",
    "permanents you control gain",    "permanents you control are",
    "each permanent you control has", "each permanent you control gets",
    "each permanent you control gains",
    "all permanents you control have", "all permanents you control get",
    "all permanents you control gain",
    "other permanents you control have", "other permanents you control get",
    "other permanents you control gain",
}

GRANT_TRIGGERS = {
    "equipped creature gets",  "equipped creature has",  "equipped creature gains",
    "enchanted creature gets", "enchanted creature has", "enchanted creature gains",
    "attached creature gets",  "attached creature has",  "attached creature gains",
    "target creature gets",    "target creature has",    "target creature gains",
}

-- Unified list — used by IsTriggerSentence.
ALL_TRIGGER_LISTS = { LORD_TRIGGERS, PERMANENT_LORD_TRIGGERS, GRANT_TRIGGERS }

-- ─────────────────────────────────────────────────────────────────────────────
-- KEYWORD → Pi Keywords internal ID map
-- ─────────────────────────────────────────────────────────────────────────────

KEYWORD_PROPERTY_MAP = {
    ["Deathtouch"]     = "mtg_deathtouchcounter",
    ["Defender"]       = "mtg_defendercounter",
    ["Double strike"]  = "mtg_doublestrikecounter",
    ["First strike"]   = "mtg_firststrikecounter",
    ["Flying"]         = "mtg_flyingcounter",
    ["Haste"]          = "mtg_hastecounter",
    ["Hexproof"]       = "mtg_hexproofcounter",
    ["Indestructible"] = "mtg_indestructiblecounter",
    ["Lifelink"]       = "mtg_lifelinkcounter",
    ["Menace"]         = "mtg_menacecounter",
    ["Reach"]          = "mtg_reachcounter",
    ["Shield"]         = "mtg_shieldcounter",
    ["Stun"]           = "mtg_stuncounter",
    ["Suspend"]        = "mtg_suspendcounter",
    ["Trample"]        = "mtg_tramplecounter",
    ["Vigilance"]      = "mtg_vigilancecounter",
    ["Ward"]           = "mtg_wardcounter",
    ["Exerted"]        = "mtg_exert",
    ["Monstrous"]      = "mtg_monstrous",
    ["Renowned"]       = "mtg_renowned",
    ["Frozen"]         = "mtg_frozen",
}

-- Pre-built lowercase → id map (avoids repeated :lower() calls at scan time).
KW_LOWER = {}
for kw, id in pairs(KEYWORD_PROPERTY_MAP) do KW_LOWER[kw:lower()] = id end
	for name,id in pairs(KEYWORD_PROPERTY_MAP) do
    ID_TO_NAME[id] = name
end
-- ─────────────────────────────────────────────────────────────────────────────
-- CUSTOM KEYWORD DECALS
-- For keywords not in Pi Keywords (e.g. Shroud). Position is local card space.
-- ─────────────────────────────────────────────────────────────────────────────

CUSTOM_KEYWORD_DECALS = {
    ["Shroud"] = {
        decalName = "kwbtn_shroud",
        url       = "https://static.wikia.nocookie.net/mtgsalvation_gamepedia/images/5/5a/Duels_Shroud.png/revision/latest?cb=20220816052826",
        position  = {0.75, 0.15, 0.75},
        rotation  = {270, 0, 0},
        scale     = {0.4, 0.4, 0.4},
    },
    -- Add more entries here: copy the Shroud block, edit key/decalName/url.
}

-- Pre-built membership set for fast "is this a managed decal?" checks.
MANAGED_DECAL_NAMES = {}
for _, def in pairs(CUSTOM_KEYWORD_DECALS) do
    MANAGED_DECAL_NAMES[def.decalName] = true
end

-- ─────────────────────────────────────────────────────────────────────────────
-- BYTE-WALK HELPERS
-- TTS Lua 5.1: no %f[] frontier patterns. Only safe patterns used throughout.
-- ─────────────────────────────────────────────────────────────────────────────

local function IsWordChar(s, pos)
    if pos < 1 or pos > #s then return false end
    local b = string.byte(s, pos)
    return (b >= 97 and b <= 122) or (b >= 65 and b <= 90) or (b >= 48 and b <= 57)
end

-- True if `wordL` (lowercased) appears as a whole word in `textL` (lowercased).
local function HasWordInTextL(textL, wordL)
    local i = 1
    while true do
        local s, e = string.find(textL, wordL, i, true)
        if not s then return false end
        if not IsWordChar(textL, s - 1) and not IsWordChar(textL, e + 1) then
            return true
        end
        i = e + 1
    end
end

-- Public entry used by IsCreatureCard (caller may pass mixed-case inputs).
function HasWordInText(text, word)
    return HasWordInTextL(text:lower(), word:lower())
end

-- Trim leading/trailing whitespace via byte walk.
local function TrimLine(s)
    local i, j = 1, #s
    while i <= j do
        local b = string.byte(s, i)
        if b == 32 or b == 9 or b == 10 or b == 13 then i = i + 1 else break end
    end
    while j >= i do
        local b = string.byte(s, j)
        if b == 32 or b == 9 or b == 10 or b == 13 then j = j - 1 else break end
    end
    return (j >= i) and string.sub(s, i, j) or ""
end

-- ─────────────────────────────────────────────────────────────────────────────
-- SENTENCE SPLITTER  (safe patterns only)
-- ─────────────────────────────────────────────────────────────────────────────

function SplitSentences(text)
    local result = {}
    local lower = text:lower():gsub("\r", ""):gsub("%.[%s]", "\n"):gsub("%.$", "\n")
    for line in (lower .. "\n"):gmatch("([^\n]*)\n") do
        line = TrimLine(line)
        if #line > 2 then result[#result + 1] = line end
    end
    return result
end

-- ─────────────────────────────────────────────────────────────────────────────
-- TRIGGER MATCHING HELPERS
-- ─────────────────────────────────────────────────────────────────────────────

-- True if `sentence` matches any phrase in `triggerList`.
local function SentenceMatchesList(sentence, triggerList)
    for _, trigger in ipairs(triggerList) do
        if string.find(sentence, trigger, 1, true) then return true end
    end
    return false
end

-- True if `sentence` is a lord or grant line (not the card's own ability).
function IsTriggerSentence(sentence)
    for _, list in ipairs(ALL_TRIGGER_LISTS) do
        if SentenceMatchesList(sentence, list) then return true end
    end
    return false
end

-- ─────────────────────────────────────────────────────────────────────────────
-- KEYWORD SET HELPERS
-- ─────────────────────────────────────────────────────────────────────────────

function HasAnyKeyword(set)
    return set ~= nil and next(set) ~= nil
end

function KeywordSetToString(set)
    local names = {}

    for id in pairs(set) do
        local name = ID_TO_NAME[id]
        if name then
            names[#names+1] = name
        end
    end

    table.sort(names)
    return table.concat(names,", ")
end

-- Scan all KW_LOWER entries present in `sentence` into `result` ({[id]=1}).
local function ScanKwsIntoResult(sentence, result)
    for kwL, id in pairs(KW_LOWER) do
        if string.find(sentence, kwL, 1, true) then result[id] = 1 end
    end
end

-- ─────────────────────────────────────────────────────────────────────────────
-- KEYWORD EXTRACTION
-- ─────────────────────────────────────────────────────────────────────────────

-- Own keywords: skip lord/grant sentences to prevent lord effects self-applying.
function ExtractSelfKeywords(text)
    local result = {}
    for _, sentence in ipairs(SplitSentences(text)) do
        if not IsTriggerSentence(sentence) then
            ScanKwsIntoResult(sentence, result)
        end
    end
    return result
end

-- Creature-lord keywords (apply to creatures in zone only).
function ExtractLordKeywords(text)
    local result = {}
    for _, sentence in ipairs(SplitSentences(text)) do
        if SentenceMatchesList(sentence, LORD_TRIGGERS) then
            ScanKwsIntoResult(sentence, result)
        end
    end
    return result
end

-- Permanent-lord keywords (apply to all permanents in zone).
function ExtractPermanentLordKeywords(text)
    local result = {}
    for _, sentence in ipairs(SplitSentences(text)) do
        if SentenceMatchesList(sentence, PERMANENT_LORD_TRIGGERS) then
            ScanKwsIntoResult(sentence, result)
        end
    end
    return result
end

-- Grant effects: returns keywords(add), ptBoost, counterBoost, removedKws.
-- 2-pass: detect "loses [kw]" first, then skip those when collecting adds.
function ExtractGrantEffects(text)
    local keywords   = {}
    local removedKws = {}
    local ptPower, ptToughness, counterBoost = 0, 0, 0

    for _, sentence in ipairs(SplitSentences(text)) do
        if SentenceMatchesList(sentence, GRANT_TRIGGERS) then
            -- Pass 1: collect removals.
            for kwL, id in pairs(KW_LOWER) do
                if string.find(sentence, "loses " .. kwL, 1, true) then
                    removedKws[id] = true
                end
            end
            -- Pass 2: collect additions (skipping removals).
            for kwL, id in pairs(KW_LOWER) do
                if not removedKws[id] and string.find(sentence, kwL, 1, true) then
                    keywords[id] = 1
                end
            end
            -- Pass 3: +X/+Y detection.
            local i = 1
            while true do
                local s, e, pStr, tStr = sentence:find("%+(%d+)/%+(%d+)", i)
                if not s then break end
                local pVal = tonumber(pStr) or 0
                local tVal = tonumber(tStr) or 0
                if string.find(sentence, "counter", 1, true) then
                    if pVal == tVal then counterBoost = counterBoost + pVal
                    else ptPower = ptPower + pVal ; ptToughness = ptToughness + tVal end
                else
                    ptPower = ptPower + pVal ; ptToughness = ptToughness + tVal
                end
                i = e + 1
            end
        end
    end

    local ptBoost = (ptPower ~= 0 or ptToughness ~= 0)
        and {power = ptPower, toughness = ptToughness} or nil

    return keywords, ptBoost, counterBoost, removedKws
end

-- Human-readable summary of grant effects.
function BuildGrantSummary(keywords, ptBoost, counterBoost, removedKws)
    local parts = {}
    if keywords and HasAnyKeyword(keywords) then
        parts[#parts + 1] = KeywordSetToString(keywords)
    end
    if ptBoost then
        local ps = ptBoost.power     >= 0 and "+" or ""
        local ts = ptBoost.toughness >= 0 and "+" or ""
        parts[#parts + 1] = ps..ptBoost.power.."/"..ts..ptBoost.toughness.." base P/T"
    end
    if counterBoost and counterBoost > 0 then
        parts[#parts + 1] = "+"..counterBoost.."/+"..counterBoost.." counters"
    end
    if removedKws and HasAnyKeyword(removedKws) then
       parts[#parts+1] =
    "Removes: "..KeywordSetToString(removedKws)
    end
    return #parts > 0 and table.concat(parts, " | ") or "(various)"
end

-- ─────────────────────────────────────────────────────────────────────────────
-- ZONE & CARD TYPE HELPERS
-- ─────────────────────────────────────────────────────────────────────────────

function GetCardsInPlayerZone(playerColor)
    local data = Global.getTable('data')
    if not data or not data[playerColor] then return {} end
    local zoneObj = data[playerColor]["playmat"]
    if not zoneObj then return {} end
    
    local cards = {}
    for guid,obj in pairs(battlefieldCards[playerColor]) do

    if not obj or obj.isDestroyed() then
        battlefieldCards[playerColor][guid]=nil

    elseif obj.tag == "Card" and IsOnBattlefield(obj) then
    cards[#cards+1] = obj
else
    battlefieldCards[playerColor][guid] = nil
	

    end

end
    return cards
end

-- True if the card's type line (first 10 description lines) contains "creature".
function IsCreatureCard(card)
    if not card or card.isDestroyed() then return false end
    local desc = (card.getDescription() or ""):lower()
    local n = 0
    for line in (desc .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        if n > 10 then break end
        if HasWordInTextL(line, "creature") then return true end
    end
    return false
end

-- Fast check: does the full card text contain a grant trigger phrase?
function CardHasGrantTrigger(text)
    return SentenceMatchesList(text, GRANT_TRIGGERS)
end

-- ─────────────────────────────────────────────────────────────────────────────
-- CUSTOM KEYWORD DECALS
-- ─────────────────────────────────────────────────────────────────────────────

-- Returns { [dispName] = true } for custom keywords found in non-trigger text.
function ScanCustomKeywords(text)
    local found = {}
    if not next(CUSTOM_KEYWORD_DECALS) then return found end
    local selfParts = {}
    for _, sentence in ipairs(SplitSentences(text)) do
        if not IsTriggerSentence(sentence) then selfParts[#selfParts + 1] = sentence end
    end
    local selfText = table.concat(selfParts, " ")
    for dispName in pairs(CUSTOM_KEYWORD_DECALS) do
        if string.find(selfText, dispName:lower(), 1, true) then
            found[dispName] = true
        end
    end
    return found
end

-- Apply/remove custom decals to match `matchedKwNames` ({ [dispName] = true }).
function ApplyCustomDecals(card, matchedKwNames)
    if not card or card.isDestroyed() then return end

    -- Build wanted decal set.
    local wanted = {}
    for dispName in pairs(matchedKwNames) do
        local def = CUSTOM_KEYWORD_DECALS[dispName]
        if def then wanted[def.decalName] = dispName end
    end

    -- Partition existing decals: keep unmanaged + still-wanted managed.
    local existing = card.getDecals() or {}
    local keep, present = {}, {}
    for _, dec in ipairs(existing) do
        if MANAGED_DECAL_NAMES[dec.name] then
            if wanted[dec.name] then
                keep[#keep + 1] = dec
                present[dec.name] = true
            end
        else
            keep[#keep + 1] = dec
        end
    end

    -- Append newly-wanted decals.
    for decalName, dispName in pairs(wanted) do
        if not present[decalName] then
            local def = CUSTOM_KEYWORD_DECALS[dispName]
            keep[#keep + 1] = {
                name     = def.decalName,
                url      = def.url,
                position = def.position,
                rotation = def.rotation,
                scale    = def.scale,
            }
        end
    end

    card.setDecals(keep)
end

-- Remove ALL managed custom decals from a card.
function RemoveAllCustomDecals(card)
    if not card or card.isDestroyed() then return end
    local existing = card.getDecals() or {}
    local keep = {}
    for _, dec in ipairs(existing) do
        if not MANAGED_DECAL_NAMES[dec.name] then keep[#keep + 1] = dec end
    end
    card.setDecals(keep)
end

-- ─────────────────────────────────────────────────────────────────────────────
-- ENCODER HELPER
-- ─────────────────────────────────────────────────────────────────────────────

-- Ensure `card` is encoded with `propID` enabled. Returns Encoder or nil.
local function EnsureCardProp(card, propID)
    local enc = Global.getVar('Encoder')
    if not enc then return nil end
    if not enc.call("APIpropertyExists", {propID = propID}) then return nil end
    if not enc.call("APIobjectExists", {obj = card}) then
        enc.call("APIencodeObject", {obj = card})
    end
    --if not enc.call("APIobjIsPropEnabled", {obj = card, propID = propID}) then
        enc.call("APIobjEnableProp", {obj = card, propID = propID})
  --  end
    return enc
end

-- ─────────────────────────────────────────────────────────────────────────────
-- STARTUP & REGISTRATION
-- ─────────────────────────────────────────────────────────────────────────────

function onload()
    self.setName("[80DAFF]"..mod_name.." [FFFFFF]v"..version)
    Timer.destroy("kwBtnAutoRegister")
    Timer.create({
        identifier     = "kwBtnAutoRegister",
        function_name  = "RegisterModule",
        function_owner = self,
        delay          = 2,
    })
    CreateChipButtons()
	 
	
	
end
	
function RegisterModule()
    local enc = Global.getVar('Encoder')
    if not enc then
        --broadcastToAll("[MTG KW Button] Encoder not found. Ensure TyrantNomad's Easy Modules (Encoder v4.20+) is on the table.")
        return
    end

    local ver = enc.getVar("version")
    if ver then encVersion = tonumber(ver:match("%d+%.%d+")) or 0 end
    if encVersion < 4.2 then
        --broadcastToAll("[MTG KW Button] Encoder version too old (need v4.20+). Type 'force encoder update'.")
        return
    end

    if enc.call("APIpropertyExists", {propID = pID}) then
        isRegistered = true
        Encoder = enc
        CreateChipButtons()
        Wait.frames(EnableManualButtonsOnBattlefield, 1)
        return
    end

    local props
    if encVersion < 4.4 then
        props = {propID=pID, name="MTG Keyword Button", values={"kwBtnData"},
                 funcOwner=self, callOnActivate=false, visible=false, activateFunc='DoNothing'}
    else
        props = {propID=pID, name="MTG Keyword Button", values={"kwBtnData"},
                 funcOwner=self, tags="basic", visible=false, visible_in_hand=0, activateFunc='DoNothing'}
    end
    enc.call("APIregisterProperty", props)
    enc.call("APIregisterValue", {valueID='kwBtnData', validType='nil',
        desc="MTG Keyword Button data", default={}})

    isRegistered = true
    Encoder = enc
    CreateChipButtons()
    --broadcastToAll("[MTG KW Button] Registered. 'Apply Keywords' button will now appear on all cards.")
	
	Wait.frames(EnableManualButtonsOnBattlefield, 1)
end

-- Manual-only path: enable the card button without scanning or applying keywords.
function EnableManualKeywordButton(card)
    if not card or card.isDestroyed() or card.tag ~= "Card" then
        return
    end
    if IgnoreCard(card) then
        return
    end

    local enc = Global.getVar("Encoder")
    if not enc or not isRegistered then
        return
    end
    if not enc.call("APIpropertyExists", {propID = pID}) then
        return
    end

    if not enc.call("APIobjectExists", {obj = card}) then
        enc.call("APIencodeObject", {obj = card})
    end

    enc.call("APIobjEnableProp", {obj = card, propID = pID})

    if card.getLuaScript() == "" then
        enc.call("APIrebuildButtons", {obj = card})
    end
end

function DisableManualKeywordButton(card)
    if not card or card.isDestroyed() or card.tag ~= "Card" then
        return
    end

    local enc = Global.getVar("Encoder")
    if not enc or not isRegistered then
        return
    end
    if not enc.call("APIpropertyExists", {propID = pID}) then
        return
    end

    enc.call("APIobjDisableProp", {obj = card, propID = pID})
end

function EnableManualButtonsOnBattlefield()
    if not isRegistered then
        return
    end

    for zoneGuid in pairs(playmatOwners) do
        local zone = getObjectFromGUID(zoneGuid)
        if zone then
            for _, object in ipairs(zone.getObjects() or {}) do
                EnableManualKeywordButton(object)
            end
        end
    end
end

-- ─────────────────────────────────────────────────────────────────────────────
-- AUTO-ENABLE ON DROPPED CARDS
-- ─────────────────────────────────────────────────────────────────────────────
function IsBattlefieldZone(zone)
    if not zone then return false end

    local data = Global.getTable("data")
    if not data then return false end

    for _, info in pairs(data) do
        if info.playmat == zone then
            return true
        end
    end

    return false
end
function RebuildKeywords(card)
--print("[Rebuild]", card.getName(), card.getGUID(), os.clock())
    if not card or card.isDestroyed() or card.is_face_down then
        return
    end

    local final = {}

    -- Intrinsic keywords
    local cache = GetKeywordCache(card)
    for id in pairs(cache.selfKeywords) do
        final[id] = 1
    end

    -- Remaining lord effects
    local active = activeLordEffects[card.getGUID()]
    if active then
        for id in pairs(active) do
            final[id] = 1
        end
    end

    -- TODO later:
    -- equipment / aura granted keywords
    -- +1/+1 counters
    -- anything else that grants keywords

    PushKeywordsToCard(card, final, false)
end
function RemoveLordEffects(lordCard)
    local lordGUID = lordCard.getGUID()
	
    for targetGUID, keywordTable in pairs(activeLordEffects) do
        local target = getObjectFromGUID(targetGUID)
		if not target or target.isDestroyed() then
    activeLordEffects[targetGUID]=nil
else
        

            local removeSet = {}

            for keywordID, lords in pairs(keywordTable) do
                lords[lordGUID] = nil

                if next(lords) == nil then
                    removeSet[keywordID] = 1
                    keywordTable[keywordID] = nil
                end
            end

         if HasAnyKeyword(removeSet) then
    if not IsOnBattlefield(target) then
    activeLordEffects[targetGUID] = nil
else
    RebuildKeywords(target)
end
end

            if next(keywordTable) == nil then
                activeLordEffects[targetGUID] = nil
            end
        end
    end
end
local function RegisterLordEffect(lordCard, targetCard, keywordSet)
    local targetGUID = targetCard.getGUID()
    local lordGUID = lordCard.getGUID()

    activeLordEffects[targetGUID] = activeLordEffects[targetGUID] or {}

    for keywordID in pairs(keywordSet) do
        activeLordEffects[targetGUID][keywordID] =
            activeLordEffects[targetGUID][keywordID] or {}

        activeLordEffects[targetGUID][keywordID][lordGUID] = true
    end
end
function onObjectSpawn(obj)

    if not AUTO_KEYWORDS_ENABLED then
        return
    end

    if obj.tag ~= "Card" then
        return
    end

    Wait.frames(function()

        if not obj or obj.isDestroyed() then
            return
        end

        if not IsOnBattlefield(obj) then
            DisableKeywordsForCard(obj)
        end

    end,0)
end

function IsOnBattlefield(card)

    local zones = card.getZones()

    for _,zone in ipairs(zones) do
        if IsBattlefieldZone(zone) then
            return true
        end
    end

    return false
end
function DisableKeywordsForCard(object)
	--print("Disable "..object.getName())

    local enc = Encoder
    if not enc then return end

    if not enc.call("APIpropertyExists", {propID = pID}) then
        return
    end

    -- Remove from every battlefield list.
    for _, cards in pairs(battlefieldCards) do
        cards[object.getGUID()] = nil
    end

    keywordCache[object.getGUID()] = nil
    typeCache[object.getGUID()] = nil
    pendingRefresh[object.getGUID()] = nil

    ResetKeywords(object)
    RemoveLordEffects(object)
    activeLordEffects[object.getGUID()] = nil

    --if enc.call("APIobjIsPropEnabled", {obj = object, propID = pID}) then
        enc.call("APIobjDisableProp", {obj = object, propID = pID})
  -- end

    enc.call("APIobjSetPropData", {
        obj = object,
        propID = pID,
        data = {}
    })
end

function onObjectLeaveZone(zone, object)
    if object.tag ~= "Card" then
        return
    end
	if IgnoreCard(object) then
    return
end
    if not IsBattlefieldZone(zone) then
        return
    end

    if not AUTO_KEYWORDS_ENABLED then
        DisableManualKeywordButton(object)
        return
    end

    local enc = Encoder
    if not enc then
        return
    end

    if not enc.call("APIpropertyExists", {propID = pID}) then
        return
    end

    -- Remove from battlefield tracking immediately.
    local ownerColor = playmatOwners[zone.getGUID()]
    if ownerColor then
        battlefieldCards[ownerColor][object.getGUID()] = nil
    end

    -- Clear all cached data.
    keywordCache[object.getGUID()] = nil
    typeCache[object.getGUID()] = nil
    pendingRefresh[object.getGUID()] = nil

    ResetKeywords(object)
    RemoveLordEffects(object)
    activeLordEffects[object.getGUID()] = nil

    -- Disable the property if it is enabled.
    --if enc.call("APIobjIsPropEnabled", {obj = object, propID = pID}) then
        enc.call("APIobjDisableProp", {obj = object, propID = pID})
   -- end

    -- Clear its stored property data.
    enc.call("APIobjSetPropData", {
        obj = object,
        propID = pID,
        data = {}
    })
end
function onObjectEnterZone(zone, object)
	--print(object.getName(), object.getGUID(), "entered battlefield")
    if object.tag ~= "Card" or not isRegistered then
    return
end
   
	if IgnoreCard(object) then
    return
end

if not IsBattlefieldZone(zone) then
    if AUTO_KEYWORDS_ENABLED then
        DisableKeywordsForCard(object)
    end
    return
end

if not AUTO_KEYWORDS_ENABLED then
    EnableManualKeywordButton(object)
    return
end

	--print("START IGNORE",object.getName(),ignoreNextEnter[object.getGUID()])
local guid = object.getGUID()

local count = ignoreNextEnter[guid]
if count then
    count = count - 1

    if count <= 0 then
        ignoreNextEnter[guid] = nil
    else
        ignoreNextEnter[guid] = count
    end

    return
end

if recentZoneEnters[guid] then
    return
end

recentZoneEnters[guid] = true

Wait.frames(function()
    recentZoneEnters[guid] = nil
end, 0)
    if object.is_face_down then
        return
    end

    local enc = Encoder
    if not enc then
        return
    end

    Wait.condition(function()

        if not object or object.isDestroyed() then
            return
        end

        if not enc.call("APIpropertyExists", {propID = pID}) then
            return
        end
		
            local ownerColor = playmatOwners[zone.getGUID()]
			if ownerColor
and battlefieldCards[ownerColor][guid] == object then
    return
end
--print("ENTER:", object.getName(),zone.getGUID(),zone.getName())
        if not enc.call("APIobjectExists", {obj = object}) then
            enc.call("APIencodeObject", {obj = object})
        end

       -- if not enc.call("APIobjIsPropEnabled", {obj = object, propID = pID}) then
            enc.call("APIobjEnableProp", {obj = object, propID = pID})


            if ownerColor then
                battlefieldCards[ownerColor][object.getGUID()] = object
            end
			local onBattlefield = false
for _, z in ipairs(object.getZones()) do
    if IsBattlefieldZone(z) then
        onBattlefield = true
        break
    end
	
end

if not onBattlefield then
    return
end
			Wait.frames(function()

        keywordCache[object.getGUID()] = nil
        typeCache[object.getGUID()] = nil
		--print("ENTER calling ApplyKeywords")

        ApplyKeywordsToCard(object, ownerColor)
        ApplyExistingLordEffects(object, ownerColor)

    end,0)

            if object.getLuaScript() == "" then
                enc.call("APIrebuildButtons", {obj = object})
            end
      --  end

    end,
    function()
        return object
            and not object.isDestroyed()
            and not object.held_by_color
            and object.resting
    end)

end
-- ─────────────────────────────────────────────────────────────────────────────
-- MODULE CHIP UI
-- ─────────────────────────────────────────────────────────────────────────────

function CreateChipButtons()
    local existing = self.getButtons() or {}
    for i = #existing, 1, -1 do self.removeButton(i - 1) end

    local pink = {1, 156/255, 196/255}
    self.createButton({label="MTG KEYWORD", click_function="DoNothing",
        function_owner=self, position={0,0.15,-0.21}, height=0, width=0,
        font_size=70, font_color=pink})
    self.createButton({click_function="DoNothing", function_owner=self,
        position={0,0.15,-0.05}, rotation={180,0,0}, height=110, width=800,
        color={90/255,24/255,51/255}})
    self.createButton({label="BUTTON v"..VERSION, click_function="DoNothing",
        function_owner=self, position={0,0.15,-0.05}, height=0, width=0,
        font_size=80, font_color=pink})
    self.createButton({
        label          = isRegistered and "REGISTERED" or "NOT REGISTERED",
        click_function = isRegistered and "DoNothing" or "RegisterModule",
        function_owner = self,
        position       = {0,0.15,0.22},
        height         = isRegistered and 0 or 70,
        width          = isRegistered and 0 or 500,
        font_size      = 60,
        color          = isRegistered and {0,0,0,0} or pink,
        font_color     = isRegistered and pink or {90/255,24/255,51/255},
    })
end

-- ─────────────────────────────────────────────────────────────────────────────
-- ENCODER HOOK: called by Encoder when rebuilding buttons on each card
-- ─────────────────────────────────────────────────────────────────────────────

function createButtons(t)
    local enc = Global.getVar('Encoder')
    if not enc then return end

    local flip    = enc.call("APIgetFlip", {obj = t.obj})
    local yOff    = 0.35 * flip
    local topZ    = -1.475
    local bottomZ =  1.475
    local rot     = {0, 0, 90 - 90 * flip}
    local HL, MID = "[FFCC00]", "[DDDDDD]"

    -- TOP-CENTRE: Apply Keywords
    t.obj.createButton({
        tooltip =
            HL.."APPLY KEYWORDS ON CARD[-]\n"..
            MID.."Click: Scan card text; apply own\n"..
            MID.."keyword icons via Pi Keywords.\n"..
            MID.."Automatic keyword/lord updates remain\n"..
            MID.."disabled.[-]\n"..
            MID.."R-Click: Remove all keyword icons.",
        click_function = "ApplyKeywordsClick",
        function_owner = self,
        label="", height=80, width=167, color={0.3,0.3,0.3,0.3},
        position={0, yOff, topZ}, rotation=rot, scale={1,1,0.7},
    })

    -- BOTTOM-LEFT: Grant/Revoke Effects (only on cards with grant trigger text)
    local cardText = (t.obj.getName().."\n"..(t.obj.getDescription() or "")):lower()
    if AUTO_KEYWORDS_ENABLED and CardHasGrantTrigger(cardText) then
        local kws, pt, ctr, rmv = ExtractGrantEffects(cardText)
        local grantStr = BuildGrantSummary(kws, pt, ctr, rmv)
        t.obj.createButton({
            tooltip =
                HL.."GRANT EFFECTS TO TARGET[-]\n"..
                MID.."Effects: "..grantStr.."[-]\n"..
                MID.."Click: Gold overlay — click target.[-]\n"..
                MID.."R-Click (idle): Red overlay to REVOKE.[-]\n"..
                MID.."R-Click (active): Cancel. Auto-cancel 10s.",
            click_function = "GrantButtonClick",
            function_owner = self,
            label="", height=80, width=167, color={0.3,0.3,0.3,0.3},
            position={-0.9, yOff, bottomZ}, rotation=rot, scale={1,1,0.7},
        })
    end
end

-- ─────────────────────────────────────────────────────────────────────────────
-- APPLY BUTTON CLICK
-- ─────────────────────────────────────────────────────────────────────────────

function ApplyKeywordsClick(tar, ply, alt)
--print("CLICK ->", object.getName())
    if not tar or tar.isDestroyed() then return end
    if alt then
        ResetKeywords(tar)
		if Player[ply] and  Player[ply].seated then
        printToColor("[MTG KW Button] Removed keywords from "..tar.getName(), ply, ply) end
    else
        local owner

for color,cards in pairs(battlefieldCards) do
    if cards[tar.getGUID()] then
        owner=color
        break
    end
end
--print("CLICK calling ApplyKeywords")
ApplyKeywordsToCard(tar, owner)
		if Player[ply] and  Player[ply].seated then
        printToColor("[MTG KW Button] Applied keywords to "..tar.getName(), ply,ply) end
    end
end

-- ─────────────────────────────────────────────────────────────────────────────
-- KEYWORD SCAN & APPLY
-- ─────────────────────────────────────────────────────────────────────────────

function ApplyKeywordsToCard(card, playerColor)
-- print("Apply:", card.getName(), playerColor)
--print("ApplyKeywordsToCard",card.getName(),card.getGUID(),os.clock())


if card.is_face_down then
    ResetKeywords(card)
    return
end
--broadcastToAll("test 1")
    if not card or card.isDestroyed() then return end
	--broadcastToAll("test 2")
    local enc = Global.getVar('Encoder')
    if not enc or not enc.call("APIpropertyExists", {propID = PI_KEYWORDS_PID}) then return end
	--broadcastToAll("test 3")
    local cache = GetKeywordCache(card)

    -- 1. Own keywords (sentence-filtered — skips lord/grant lines).
    PushKeywordsToCard(card, cache.selfKeywords, false)

    -- 1b. Custom decals deferred 10 frames so Pi Keywords finishes rebuilding first.
  local customMatches = cache.customKeywords

Wait.frames(function()
    if card and not card.isDestroyed()  and  not card.is_face_down then
        ApplyCustomDecals(card, customMatches)
    end
end,0)
	

    -- 2. Lord effects.
    if not playerColor then return end
     
    local allLordKws = {}
    local totalCount = 0

    -- 2a. Creature lords.
    local lordKws = cache.lordKeywords
	local hasLord = HasAnyKeyword(lordKws)
    if hasLord then
        for _, target in ipairs(GetCardsInPlayerZone(playerColor)) do
            if target ~= card and not target.isDestroyed() and IsCreatureCached(target) then
				if NeedsKeywordUpdate(target, lordKws) then
                PushKeywordsToCard(target, lordKws, true)
				end
				RegisterLordEffect(card, target, lordKws)

                totalCount = totalCount + 1
            end
        end
        for k, v in pairs(lordKws) do allLordKws[k] = v end
    end

    -- 2b. Permanent lords.
    local permKws = cache.permanentLordKeywords
	local hasPerm = HasAnyKeyword(permKws)
    if hasPerm then
        for _, target in ipairs(GetCardsInPlayerZone(playerColor)) do
            if target ~= card and not target.isDestroyed() then
			
			if NeedsKeywordUpdate(target, permKws) then
                PushKeywordsToCard(target, permKws, true)
				end
				RegisterLordEffect(card, target, permKws)

                totalCount = totalCount + 1
            end
        end
        for k, v in pairs(permKws) do allLordKws[k] = v end
    end

    if totalCount > 0 then
		if Player[playerColor] and  Player[playerColor].seated then
        printToColor(
            "[MTG KW Button] Lord effect ("..KeywordSetToString(allLordKws)..
            ") applied to "..totalCount.." card(s) in your zone.",
            playerColor,playerColor)  end
    end
end
function ApplyExistingLordEffects(card, playerColor)
--print("Active before:", activeLordEffects[card.getGUID()])
    if not card or card.isDestroyed() or card.is_face_down then
        return
    end
--	print("Battlefield contains:")
--for guid,obj in pairs(battlefieldCards[playerColor]) do
   -- print(obj.getName(), guid)
--end
    local cards = battlefieldCards[playerColor]
    if not cards then
        return
    end

    for _, lordCard in pairs(cards) do
		if lordCard.isDestroyed() then
		cards[lordCard.getGUID()] = nil
		elseif lordCard ~= card
    and not lordCard.isDestroyed()
    and not lordCard.is_face_down
    and IsOnBattlefield(lordCard)
then
	
            local cache = GetKeywordCache(lordCard)
		
		if  cache.hasLord or cache.hasPermanentLord then
    

            -- Creature lords
            if IsCreatureCached(card) and cache.hasLord then
				
--print("ApplyExistingLordEffects:","target =", card.getName(), card.getGUID(),"lord =", lordCard.getName(), lordCard.getGUID())
	--print("Needs?", NeedsKeywordUpdate(card, cache.lordKeywords))
                if NeedsKeywordUpdate(card, cache.lordKeywords) then
					--print("Needs update")
                    PushKeywordsToCard(card, cache.lordKeywords, true)
					--print("Applied")
                end
                RegisterLordEffect(lordCard, card, cache.lordKeywords)
            end

            -- Permanent lords
            if cache.hasPermanentLord then
                if NeedsKeywordUpdate(card, cache.permanentLordKeywords) then
                    PushKeywordsToCard(card, cache.permanentLordKeywords, true)
                end
                RegisterLordEffect(lordCard, card, cache.permanentLordKeywords)
            end

        end end
    end
end
-- Push keyword data into Pi Keywords via the Encoder.
-- additive=false → replace all; additive=true → merge, leave others unchanged.
function PushKeywordsToCard(card, keywordSet, additive)
    local enc = EnsureCardProp(card, PI_KEYWORDS_PID)
    if not enc then return end

    local data = enc.call("APIobjGetPropData", {obj = card, propID = PI_KEYWORDS_PID})
    if not data then return end

    local activeIcons, iconSet, changed = {}, {}, false

    for _, id in pairs(KEYWORD_PROPERTY_MAP) do
        if additive then
            if keywordSet[id] then
                local want = keywordSet[id]
                if type(data[id]) == 'boolean' then want = true end
                if data[id] ~= want then data[id] = want ; changed = true end
            end
            local val = data[id]
            if not iconSet[id] and
               ((type(val)=='number' and val>0) or (type(val)=='boolean' and val)) then
                activeIcons[#activeIcons+1] = id ; iconSet[id] = true
            end
        else
            local want = keywordSet[id] or 0
            if type(data[id]) == 'boolean' then want = want > 0 end
            if data[id] ~= want then data[id] = want ; changed = true end
            if not iconSet[id] and
               ((type(want)=='number' and want>0) or (type(want)=='boolean' and want)) then
                activeIcons[#activeIcons+1] = id ; iconSet[id] = true
            end
        end
    end

    local old = data['activeIcons'] or {}
    table.sort(activeIcons) ; table.sort(old)
    if table.concat(activeIcons,",") ~= table.concat(old,",") then changed = true end

    if changed then
        data['activeIcons'] = activeIcons
        enc.call("APIobjSetPropData", {obj = card, propID = PI_KEYWORDS_PID, data = data})
        QueueRefresh(card)
    end
end

-- Remove specific Pi Keywords icons from a card.
function RemoveKeywordsFromCard(card, keywordSet)
    local enc = EnsureCardProp(card, PI_KEYWORDS_PID)
    if not enc then return end

    local data = enc.call("APIobjGetPropData", {obj = card, propID = PI_KEYWORDS_PID})
    if not data then return end

    local changed = false
    for id in pairs(keywordSet) do
        if type(data[id]) == 'number' and data[id] > 0 then
            data[id] = 0 ; changed = true
        elseif type(data[id]) == 'boolean' and data[id] then
            data[id] = false ; changed = true
        end
    end

    if changed then
        local activeIcons = {}
        for _, id in pairs(KEYWORD_PROPERTY_MAP) do
            local val = data[id]
            if (type(val)=='number' and val>0) or (type(val)=='boolean' and val) then
                activeIcons[#activeIcons+1] = id
            end
        end
        table.sort(activeIcons)
        data['activeIcons'] = activeIcons
        enc.call("APIobjSetPropData", {obj = card, propID = PI_KEYWORDS_PID, data = data})
        QueueRefresh(card)
    end
end

-- Force Pi Keywords to redraw decals by briefly toggling the iconLayout field.
function ForceRefreshDecals(card)
    local enc = Global.getVar('Encoder')
    if not enc or not enc.call("APIpropertyExists", {propID = PI_KEYWORDS_PID}) then return end

    local data = enc.call("APIobjGetPropData", {obj = card, propID = PI_KEYWORDS_PID})
    if not data then return end

    local orig = data['iconLayout'] or 'above'
    local temp = (orig == "above") and "above" or "above"

data["iconLayout"] = temp

enc.call("APIobjSetPropData", {
    obj = card,
    propID = PI_KEYWORDS_PID,
    data = data
})

local prop = enc.call("APIgetProp", {
    propID = PI_KEYWORDS_PID
})

 Wait.frames(function()
    if not card or card.isDestroyed() then return end

    local data = enc.call("APIobjGetPropData", {
        obj = card,
        propID = PI_KEYWORDS_PID
    })
    if not data then return end

    data["iconLayout"] = orig
    enc.call("APIobjSetPropData", {
        obj = card,
        propID = PI_KEYWORDS_PID,
        data = data
    })

    if prop and prop.funcOwner then
        local updateDecals = prop.funcOwner.getVar("updateDecals") or {}
        updateDecals[card.getGUID()] = true
        prop.funcOwner.setVar("updateDecals", updateDecals)
    end

    enc.call("APIrebuildButtons", {obj = card})
end, 0)
end

-- Reset all keywords and custom decals on a card.
function ResetKeywords(card)
    local enc = EnsureCardProp(card, PI_KEYWORDS_PID)
    if not enc then return end

    local data = enc.call("APIobjGetPropData", {obj = card, propID = PI_KEYWORDS_PID})
    if data then
        data['activeIcons'] = {}
        for _, id in pairs(KEYWORD_PROPERTY_MAP) do
            data[id] = type(data[id]) == 'boolean' and false or 0
        end
        enc.call("APIobjSetPropData", {obj = card, propID = PI_KEYWORDS_PID, data = data})
        QueueRefresh(card)
    end
    RemoveAllCustomDecals(card)
end

-- ─────────────────────────────────────────────────────────────────────────────
-- TYRANTNOMAD P/T & COUNTER HELPERS
-- ─────────────────────────────────────────────────────────────────────────────

-- Internal: read TN unified data, apply delta (sign=+1 for grant, -1 for revoke).
local function ApplyTNEffect(card, ptBoost, counterBoost, sign)
    local enc = EnsureCardProp(card, TN_PID)
    if not enc then return end

    local encData = enc.call("APIobjGetPropData", {obj = card, propID = TN_PID})
    if not encData then return end
    local data = encData["tyrantUnified"]
    if not data then return end

    local changed = false
    if ptBoost and (ptBoost.power ~= 0 or ptBoost.toughness ~= 0) then
        data.power          = (data.power     or 0) + sign * ptBoost.power
        data.toughness      = (data.toughness or 0) + sign * ptBoost.toughness
        data.displayPowTou  = true
        changed = true
    end
    if counterBoost and counterBoost > 0 then
        local cur = data.plusOneCounters or 0
        data.plusOneCounters = sign == 1 and (cur + counterBoost)
                                          or math.max(0, cur - counterBoost)
        data.displayPlusOne = true
        changed = true
    end

    if changed then
        encData["tyrantUnified"] = data
        enc.call("APIobjSetPropData", {obj = card, propID = TN_PID, data = encData})
        enc.call("APIrebuildButtons", {obj = card})
    end
end

function ApplyTNGrantToCard(card, ptBoost, counterBoost)
    ApplyTNEffect(card, ptBoost, counterBoost, 1)
end

function ApplyTNRevokeFromCard(card, ptBoost, counterBoost)
    ApplyTNEffect(card, ptBoost, counterBoost, -1)
end

-- ─────────────────────────────────────────────────────────────────────────────
-- GRANT BUTTON
-- Left-click         → gold overlay; click a card to apply effects.
-- Right-click (idle) → red overlay to REVOKE (subtract) effects.
-- Right-click (active overlay) → cancel.
-- ─────────────────────────────────────────────────────────────────────────────

function GrantButtonClick(sourceCard, ply, alt)
    if not sourceCard or sourceCard.isDestroyed() then return end
    local cardText = (sourceCard.getName().."\n"..(sourceCard.getDescription() or "")):lower()

    if alt then
        -- Right-click: cancel active overlays, or start revoke.
        if #grantOverlayCards > 0 then
            CleanupGrantOverlays()
			if Player[ply] and  Player[ply].seated then
            printToColor("[MTG KW Button] Grant targeting cancelled.", ply, ply) end
        elseif #revokeOverlayCards > 0 then
            CleanupRevokeOverlays()
			if Player[ply] and  Player[ply].seated then
            printToColor("[MTG KW Button] Revoke targeting cancelled.", ply, ply) end
        else
            if not CardHasGrantTrigger(cardText) then
				if Player[ply] and  Player[ply].seated then
                printToColor("[MTG KW Button] No grant trigger detected.", ply, ply) end
                return
            end
            local kws, pt, ctr, rmv = ExtractGrantEffects(cardText)
            pendingRevokeKeywords   = kws
            pendingRevokeRemovedKws = rmv
            pendingRevokePTBoost    = pt
            pendingRevokeCounters   = ctr
            StartRevokeTargeting(sourceCard, kws, pt, ctr, rmv, ply)
        end
        return
    end

    -- Left-click: start grant targeting.
    if not CardHasGrantTrigger(cardText) then
	if Player[ply] and  Player[ply].seated then
        printToColor("[MTG KW Button] No grant trigger detected on this card.", ply, ply) end
        return
    end

    local kws, pt, ctr, rmv = ExtractGrantEffects(cardText)

    -- Fallback: if sentence splitter fragmented the grant line, scan full text.
    if not HasAnyKeyword(kws) then
        for kwL, id in pairs(KW_LOWER) do
            if not rmv[id] and string.find(cardText, kwL, 1, true) then
                kws[id] = 1
            end
        end
    end

    if not HasAnyKeyword(kws) and not pt and ctr == 0 and not HasAnyKeyword(rmv) then
	if Player[ply] and  Player[ply].seated then
        printToColor("[MTG KW Button] Grant trigger found but no effects detected.", ply, ply) end
        return
    end

    CleanupGrantOverlays()
    pendingGrantKeywords   = kws
    pendingGrantRemovedKws = rmv
    pendingGrantPTBoost    = pt
    pendingGrantCounters   = ctr
    StartGrantTargeting(sourceCard, kws, pt, ctr, rmv, ply)
end

-- ─────────────────────────────────────────────────────────────────────────────
-- GRANT OVERLAY
-- ─────────────────────────────────────────────────────────────────────────────

function StartGrantTargeting(sourceCard, kws, pt, ctr, rmv, ply)
    local grantStr = BuildGrantSummary(kws, pt, ctr, rmv)
	if Player[ply] and  Player[ply].seated then
    printToColor(
        "[MTG KW Button] Grant mode — "..grantStr..
        "\nClick any card to apply. R-Click grant button or wait 10s to cancel.",
        ply, ply) end

    grantOverlayCards = {}
    for _, cards in pairs(battlefieldCards) do
    for _, obj in pairs(cards) do
        if obj.tag == "Card" and obj ~= sourceCard and not obj.isDestroyed() then
            obj.createButton({
                tooltip        = "[FFCC00]APPLY GRANT HERE[-]\n[DDDDDD]Grants: "..grantStr,
                click_function = "GrantEffectsToCard",
                function_owner = self,
                label="+FX", font_size=80, height=220, width=500,
                color={0.75,0.55,0.05,0.92}, font_color={1,1,1},
                position={0,0.4,0.7}, scale={1,1,1},
            })
            grantOverlayCards[#grantOverlayCards+1] = {guid = obj.getGUID()}
        end
    end end

    if #grantOverlayCards == 0 then
		if Player[ply] and  Player[ply].seated then
        printToColor("[MTG KW Button] No valid target cards found.", ply, ply) end
        CleanupGrantOverlays()
        return
    end

    Timer.destroy("kwBtnGrantTimeout")
    Timer.create({identifier="kwBtnGrantTimeout", function_name="CleanupGrantOverlays",
                  function_owner=self, delay=10})
end

function GrantEffectsToCard(tar, ply)
    if not tar or tar.isDestroyed() then CleanupGrantOverlays() return end

    local kws = pendingGrantKeywords   or {}
    local rmv = pendingGrantRemovedKws or {}
    local pt  = pendingGrantPTBoost
    local ctr = pendingGrantCounters   or 0

    if not HasAnyKeyword(kws) and not HasAnyKeyword(rmv) and not pt and ctr == 0 then
        CleanupGrantOverlays() return
    end

    if HasAnyKeyword(kws) then PushKeywordsToCard(tar, kws, true) end
    if HasAnyKeyword(rmv) then RemoveKeywordsFromCard(tar, rmv) end
    if pt or ctr > 0       then ApplyTNGrantToCard(tar, pt, ctr) end
	if Player[ply] and  Player[ply].seated then
    printToColor(
        "[MTG KW Button] Granted "..BuildGrantSummary(kws, pt, ctr, rmv)..
        " to "..tar.getName()..".",
        ply, ply) end

    CleanupGrantOverlays()
end

function CleanupGrantOverlays()
    Timer.destroy("kwBtnGrantTimeout")
    for _, entry in ipairs(grantOverlayCards) do
        local obj = getObjectFromGUID(entry.guid)
        if obj and not obj.isDestroyed() then
            local btns = obj.getButtons() or {}
            for i = #btns, 1, -1 do
                if btns[i] and btns[i].click_function == "GrantEffectsToCard" then
                    obj.removeButton(i - 1)
                end
            end
        end
    end
    grantOverlayCards    = {}
    pendingGrantKeywords = nil ; pendingGrantRemovedKws = {}
    pendingGrantPTBoost  = nil ; pendingGrantCounters   = 0
end

-- ─────────────────────────────────────────────────────────────────────────────
-- REVOKE OVERLAY
-- ─────────────────────────────────────────────────────────────────────────────

function StartRevokeTargeting(sourceCard, kws, pt, ctr, rmv, ply)
    local grantStr = BuildGrantSummary(kws, pt, ctr, rmv)
	if Player[ply] and  Player[ply].seated then
    printToColor(
        "[MTG KW Button] Revoke mode — will undo: "..grantStr..
        "\nClick any card to remove effects. R-Click source to cancel (10s auto-cancel).",
        ply,ply) end
 
    revokeOverlayCards = {}
    for _, cards in pairs(battlefieldCards) do
    for _, obj in pairs(cards) do
        if obj.tag == "Card" and obj ~= sourceCard and not obj.isDestroyed() then
            obj.createButton({
                tooltip        = "[FF4444]REVOKE EFFECTS HERE[-]\n[DDDDDD]Undoes: "..grantStr,
                click_function = "RevokeEffectsFromCard",
                function_owner = self,
                label="-FX", font_size=80, height=220, width=500,
                color={0.8,0.2,0.1,0.92}, font_color={1,1,1},
                position={0,0.4,0.7}, scale={1,1,1},
            })
            revokeOverlayCards[#revokeOverlayCards+1] = {guid = obj.getGUID()}
        end
    end end

    if #revokeOverlayCards == 0 then
	if Player[ply] and  Player[ply].seated then
        printToColor("[MTG KW Button] No valid target cards found.", ply, ply) end
        CleanupRevokeOverlays()
        return
    end

    Timer.destroy("kwBtnRevokeTimeout")
    Timer.create({identifier="kwBtnRevokeTimeout", function_name="CleanupRevokeOverlays",
                  function_owner=self, delay=10})
end

function RevokeEffectsFromCard(tar, ply)
    if not tar or tar.isDestroyed() then CleanupRevokeOverlays() return end

    local kws = pendingRevokeKeywords   or {}
    local rmv = pendingRevokeRemovedKws or {}
    local pt  = pendingRevokePTBoost
    local ctr = pendingRevokeCounters   or 0

    if HasAnyKeyword(kws) then RemoveKeywordsFromCard(tar, kws) end
    if HasAnyKeyword(rmv) then
        local restore = {}
        for k in pairs(rmv) do restore[k] = 1 end
        PushKeywordsToCard(tar, restore, true)
    end
    if pt or ctr > 0 then ApplyTNRevokeFromCard(tar, pt, ctr) end
if Player[ply] and  Player[ply].seated then
    printToColor(
        "[MTG KW Button] Revoked ["..BuildGrantSummary(kws, pt, ctr, rmv)..
        "] from "..tar.getName()..".",
        ply, ply) end

    CleanupRevokeOverlays()
end

function CleanupRevokeOverlays()
    Timer.destroy("kwBtnRevokeTimeout")
    for _, entry in ipairs(revokeOverlayCards) do
        local obj = getObjectFromGUID(entry.guid)
        if obj and not obj.isDestroyed() then
            local btns = obj.getButtons() or {}
            for i = #btns, 1, -1 do
                if btns[i] and btns[i].click_function == "RevokeEffectsFromCard" then
                    obj.removeButton(i - 1)
                end
            end
        end
    end
    revokeOverlayCards      = {}
    pendingRevokeKeywords   = nil ; pendingRevokeRemovedKws = {}
    pendingRevokePTBoost    = nil ; pendingRevokeCounters   = 0
end

-- ─────────────────────────────────────────────────────────────────────────────
-- MISC
-- ─────────────────────────────────────────────────────────────────────────────

function DoNothing() end
