-- Data.lua — Data model, SavedVars schema, item link parsing, player records
-- Owns RaidInspectorDB and all read/write operations on it.

RaidInspectorData = {}
local D = RaidInspectorData

-- Slot IDs we track (all but shirt=4 and tabard=19). Which of them need an enchant
-- is decided in Rules.lua; the rest are stored for display.
D.ALL_SLOTS = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 }

local DB_VERSION = 4

-- ── Initialization ────────────────────────────────────────────────────────────

function D.Init()
    RaidInspectorDB = RaidInspectorDB or {}
    local db = RaidInspectorDB
    local v = db.version or 0

    if v < 1 then
        -- Fresh install or incompatible old version
        db.players          = {}
        db.lastScan         = 0
        db.enchantOverrides = {}
    end
    if v < 2 then
        -- v1 → v2: add enchant overrides table
        db.enchantOverrides = db.enchantOverrides or {}
    end
    if v < 3 then
        -- v2 → v3: replace the sweatMode boolean with a 3-state checkMode string.
        --   sweatMode == true  → "sweat", otherwise → "recommended".
        if db.checkMode == nil then
            db.checkMode = (db.sweatMode == true) and "sweat" or "recommended"
        end
        db.sweatMode = nil
    end
    if v < 4 then
        -- v3 → v4: players are keyed by full name. Surnames used to be stored as
        -- the realm; records without one can't be completed, so they are dropped.
        local players = {}
        for _, record in pairs(db.players or {}) do
            if record.name and record.realm and record.realm ~= "" then
                record.name  = record.name .. " " .. record.realm
                record.realm = nil
                players[record.name] = record
            end
        end
        db.players = players
    end
    db.version = DB_VERSION

    db.players          = db.players          or {}
    db.lastScan         = db.lastScan         or 0
    db.enchantOverrides = db.enchantOverrides or {}
    if db.checkMode == nil then db.checkMode = "recommended" end
end

-- ── Player names ──────────────────────────────────────────────────────────────
-- Forever has no realms: UnitName returns the first name and the surname, and
-- whispers only reach the full "Name Surname". Records are keyed by it too.

function D.FullName(unit)
    local name, surname = UnitName(unit)
    if name and surname and surname ~= "" then
        return name .. " " .. surname
    end
    return name
end

-- ── Item link parser ──────────────────────────────────────────────────────────
-- Item link format:
--   |Hitem:itemID:enchantID:...|h[Name]|h|r

function D.ParseItemLink(link)
    if not link then return nil end

    -- Empty fields may be blank (::) instead of (:0:). Use %d* to accept empty
    -- strings, then default to 0.
    local itemId, enchantId = link:match("|Hitem:(%d+):(%d*):")

    if not itemId then return nil end

    -- GetItemInfo may return nil if item is not yet cached; caller handles retries
    local name, _, quality = C_Item.GetItemInfo(link)
    -- The equip location is always known, even before the item is cached
    local _, _, _, equipLoc = C_Item.GetItemInfoInstant(link)

    return {
        itemLink   = link,
        itemId     = tonumber(itemId),
        itemName   = name or ("Item:" .. itemId),
        quality    = quality or 1,
        equipLoc   = equipLoc or "",
        enchantId  = tonumber(enchantId) or 0,
        -- These are filled in by FillSlotFlags:
        enchantMissing   = false,
        enchantWrong     = false,
    }
end

-- ── Harvest self ──────────────────────────────────────────────────────────────
-- Read our own gear and spec without NotifyInspect.

function D.HarvestSelf()
    local name   = D.FullName("player")
    if not name then return end  -- guard: can be nil during logout/loading screen
    local _, class = UnitClass("player")
    local level  = UnitLevel("player")

    local record = D.BuildRecord(name, class, level)

    -- Detect spec FIRST so FillSlotFlags can use it for BiS comparisons
    record.spec = RaidInspectorSpec.DetectSelf(class)

    for _, slotId in ipairs(D.ALL_SLOTS) do
        local link = GetInventoryItemLink("player", slotId)
        if link then
            local slotData = D.ParseItemLink(link)
            if slotData then
                D.FillSlotFlags(slotData, slotId, class, record.spec)
                record.slots[slotId] = slotData
            end
        end
    end

    D.ComputeAggregates(record)
    RaidInspectorDB.players[name] = record
end

-- ── Harvest inspected unit ────────────────────────────────────────────────────
-- An inspected player's items arrive over several INSPECT_READY events, so
-- Inspect.lua reads the gear repeatedly and stores it once nothing is missing.

-- Add the unit's item links to links ([slotId] = link). Returns:
--   changed  — this read found something new
--   unread   — a slot holds an item whose link has not arrived
--   uncached — an item's name and quality have not arrived
function D.ReadGear(unit, links)
    local changed, unread, uncached = false, false, false
    for _, slotId in ipairs(D.ALL_SLOTS) do
        local link = GetInventoryItemLink(unit, slotId)
        if link and link ~= links[slotId] then
            links[slotId] = link
            changed = true
        end
        if links[slotId] then
            if not C_Item.GetItemInfo(links[slotId]) then uncached = true end
        elseif GetInventoryItemID(unit, slotId) then
            unread = true
        end
    end
    return changed, unread, uncached
end

-- complete = false marks the player as failed, so Rescan Failed retries them
function D.StoreInspected(name, class, level, spec, links, complete)
    local record = D.BuildRecord(name, class, level)
    record.spec  = spec

    for slotId, link in pairs(links) do
        local slotData = D.ParseItemLink(link)
        if slotData then
            D.FillSlotFlags(slotData, slotId, class, spec)
            record.slots[slotId] = slotData
        end
    end

    D.ComputeAggregates(record)
    if not complete then record.status = "timeout" end

    RaidInspectorDB.players[name] = record
    RaidInspectorDB.lastScan = time()
end

-- ── Internal helpers ──────────────────────────────────────────────────────────

function D.BuildRecord(name, class, level)
    return {
        name    = name,
        class   = class or "UNKNOWN",
        level   = level or 0,
        scannedAt = time(),
        spec    = { tab=0, name="???", points=0 },
        slots   = {},
        missingEnchants = 0,
        wrongEnchants   = 0,
        status  = "ok",
    }
end

-- Fill enchantMissing and enchantWrong
-- Strictness depends on checkMode:
--   "presence"    — only flag an entirely MISSING enchant
--   "recommended" — also flag wrong-for-spec enchants
--   "sweat"       — same as recommended but with the BiS-only enchant whitelist
function D.FillSlotFlags(slotData, slotId, class, spec)
    local presenceOnly = (D.GetCheckMode() == "presence")

    -- Enchant flags (reset first so this function is self-contained on re-eval)
    slotData.enchantMissing = false
    slotData.enchantWrong   = false
    local enchantRequired = RaidInspectorRules.IsEnchantRequired(slotId, slotData, class)
    if enchantRequired then
        if slotData.enchantId == 0 then
            slotData.enchantMissing = true
        elseif not presenceOnly then
            -- Has an enchant — presence mode accepts any; otherwise check the recommendation
            local specTab = spec and spec.tab or 0
            local rec = RaidInspectorBiS.IsRecommendedEnchant(class, specTab, slotId, slotData.enchantId)
            -- rec: true = good, false = wrong, nil = no opinion
            if rec == false then
                slotData.enchantWrong = true
            end
        end
    end
end

-- Recompute per-player aggregate counts and status
function D.ComputeAggregates(record)
    local missingEnchants = 0
    local wrongEnchants   = 0

    for _, slot in pairs(record.slots) do
        if slot.enchantMissing  then missingEnchants = missingEnchants + 1 end
        if slot.enchantWrong    then wrongEnchants   = wrongEnchants   + 1 end
    end

    record.missingEnchants = missingEnchants
    record.wrongEnchants   = wrongEnchants

    if missingEnchants > 0 then
        record.status = "missing"
    elseif wrongEnchants > 0 then
        record.status = "wrong"
    else
        record.status = "ok"
    end
end

-- ── Public read API ───────────────────────────────────────────────────────────

function D.GetPlayerByKey(key)
    return RaidInspectorDB.players[key]
end

function D.GetAllPlayers()
    return RaidInspectorDB.players
end

function D.StoreOffline(name)
    name = name or "Unknown"
    RaidInspectorDB.players[name] = {
        name    = name,
        class   = "UNKNOWN",
        level   = 0,
        scannedAt = time(),
        spec    = { tab=0, name="???", points=0 },
        slots   = {},
        missingEnchants = 0,
        wrongEnchants   = 0,
        status  = "offline",
    }
end

function D.StoreTimeout(name)
    name = name or "Unknown"
    RaidInspectorDB.players[name] = {
        name    = name,
        class   = "UNKNOWN",
        level   = 0,
        scannedAt = time(),
        spec    = { tab=0, name="???", points=0 },
        slots   = {},
        missingEnchants = 0,
        wrongEnchants   = 0,
        status  = "timeout",
    }
end

local VALID_MODES = { presence = true, recommended = true, sweat = true }

function D.GetCheckMode()
    return (RaidInspectorDB and RaidInspectorDB.checkMode) or "recommended"
end

-- Set strictness mode and re-score every stored player in place (no re-inspect).
function D.SetCheckMode(mode)
    if not RaidInspectorDB then return end
    if not VALID_MODES[mode] then mode = "recommended" end
    RaidInspectorDB.checkMode = mode
    D.ReEvaluateAll()
end

-- Backward-compat shim — kept in case any caller still asks about sweat directly.
function D.IsSweatMode()
    return D.GetCheckMode() == "sweat"
end

-- Re-evaluate enchant flags for all stored players (after mode toggle)
function D.ReEvaluateAll()
    if not RaidInspectorDB or not RaidInspectorDB.players then return end
    for _, record in pairs(RaidInspectorDB.players) do
        -- Offline and out-of-range players have no gear to score; scoring them
        -- would turn them into "ok" and drop them from Rescan Failed.
        local inspected = record.status ~= "offline" and record.status ~= "timeout"
        if inspected and record.slots then
            for slotId, slotData in pairs(record.slots) do
                -- Reset enchant flags and recheck
                slotData.enchantMissing = false
                slotData.enchantWrong   = false
                D.FillSlotFlags(slotData, slotId, record.class, record.spec)
            end
            D.ComputeAggregates(record)
        end
    end
end

function D.ClearAll()
    RaidInspectorDB.players  = {}
    RaidInspectorDB.lastScan = 0
end

function D.PlayerCount()
    local n = 0
    for _ in pairs(RaidInspectorDB.players) do n = n + 1 end
    return n
end

-- Count of players whose inspection timed out (out of range / no response) — retryable.
function D.GetFailedCount()
    local n = 0
    if RaidInspectorDB and RaidInspectorDB.players then
        for _, rec in pairs(RaidInspectorDB.players) do
            if rec.status == "timeout" then n = n + 1 end
        end
    end
    return n
end

-- Count of players with an actual gear issue (missing or wrong enchant).
function D.GetIssueCount()
    local n = 0
    if RaidInspectorDB and RaidInspectorDB.players then
        for _, rec in pairs(RaidInspectorDB.players) do
            local s = rec.status
            if s == "missing" or s == "wrong" then n = n + 1 end
        end
    end
    return n
end
