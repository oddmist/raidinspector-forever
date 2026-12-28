-- Spec.lua — Spec names and spec detection from the talent trees
-- WoW Forever keeps a class's three talent trees as groups of one Trait tree.
-- The game reports the points spent in each group, for your own talents and for
-- the player you last inspected, so the group with the most points is the spec.
-- Two specs share a tree with another one and are told apart by a talent.

RaidInspectorSpec = {}
local S = RaidInspectorSpec

-- Spec names per class. 1-3 are the talent trees in the order the game shows
-- them, 4 is a spec that shares one of those trees. Saved overrides use these
-- numbers, so add new specs at the end.
S.TAB_NAMES = {
    WARRIOR   = { "Arms",           "Fury",          "Protection"   },
    PALADIN   = { "Holy",           "Protection",    "Retribution",  "Shockadin"  },
    HUNTER    = { "Beast Mastery",  "Marksmanship",  "Survival"     },
    ROGUE     = { "Assassination",  "Combat",        "Subtlety"     },
    PRIEST    = { "Discipline",     "Holy",          "Shadow"       },
    SHAMAN    = { "Elemental",      "Enhancement",   "Restoration"  },
    MAGE      = { "Arcane",         "Fire",          "Frost"        },
    WARLOCK   = { "Affliction",     "Demonology",    "Destruction"  },
    DRUID     = { "Balance",        "Feral (Cat)",   "Restoration",  "Feral (Bear)" },
}

-- Trait group IDs of the three trees, in TAB_NAMES order
local TREE_GROUPS = {
    WARRIOR   = { 11650, 11657, 11670 },
    PALADIN   = { 11486, 11541, 11559 },
    HUNTER    = { 11372, 11371, 11370 },
    ROGUE     = { 11580, 11573, 11572 },
    PRIEST    = { 11608, 11615, 11622 },
    SHAMAN    = { 11326, 11363, 11362 },
    MAGE      = { 11582, 11594, 11601 },
    WARLOCK   = { 11629, 11636, 11637 },
    DRUID     = { 11328, 11347, 11340 },
}

local HOLY, PROTECTION, RETRIBUTION, SHOCKADIN = 1, 2, 3, 4
local CAT, BEAR = 2, 4

local NODE_HOLY_SHOCK        = 105323
local NODE_SHREDDING_ATTACKS = 104945  -- 3 ranks, only useful in cat form

-- Debug flag: /ri debugspec to toggle
S.debugMode = false

local function Debug(...)
    if S.debugMode then
        print("|cfff28c38[TRI Debug]|r " .. string.format(...))
    end
end

local function Unknown()
    return { tab=0, name="???", points=0 }
end

-- ── Reading talents ───────────────────────────────────────────────────────────

-- Points spent per tree { n, n, n }, or nil when the config holds no trees of
-- this class.
local function ReadTreePoints(configID, class)
    local config = C_Traits.GetConfigInfo(configID)
    local treeID = config and config.treeIDs and config.treeIDs[1]
    if not treeID then return nil end

    local tabOfGroup = {}
    for tab, groupID in ipairs(TREE_GROUPS[class]) do tabOfGroup[groupID] = tab end

    local groupIDs = {}
    for _, group in ipairs(C_Traits.GetGroupDisplayInfoByTreeID(treeID) or {}) do
        Debug("tree %d group %d = %s", treeID, group.groupID, tostring(group.displayName))
        if tabOfGroup[group.groupID] then table.insert(groupIDs, group.groupID) end
    end
    if #groupIDs == 0 then return nil end

    local points = { 0, 0, 0 }
    for _, info in ipairs(C_Traits.GetGroupCurrencyInfo(configID, groupIDs) or {}) do
        local tab      = tabOfGroup[info.traitNodeGroupID]
        local currency = info.currencyInfos and info.currencyInfos[1]
        if tab and currency then points[tab] = currency.spent or 0 end
    end
    return points
end

local function TalentRank(configID, nodeID)
    local node = C_Traits.GetNodeInfo(configID, nodeID)
    return node and math.max(node.activeRank or 0, node.ranksPurchased or 0) or 0
end

-- ── Points to spec ────────────────────────────────────────────────────────────

local function PickTab(class, points, configID)
    local best = 1
    for tab = 2, 3 do
        if points[tab] > points[best] then best = tab end
    end

    if class == "PALADIN" then
        -- Holy Shock with most of the other points in Retribution
        if points[RETRIBUTION] > points[PROTECTION]
            and points[RETRIBUTION] >= points[HOLY]
            and TalentRank(configID, NODE_HOLY_SHOCK) > 0
        then
            return SHOCKADIN, points[RETRIBUTION]
        end
    elseif class == "DRUID" and best == CAT then
        -- Every cat maxes Shredding Attacks and bears have no use for it
        if TalentRank(configID, NODE_SHREDDING_ATTACKS) < 3 then
            return BEAR, points[best]
        end
    end
    return best, points[best]
end

local function Detect(configID, class, label)
    if not configID or not TREE_GROUPS[class] then
        Debug("%s: no talent data", label)
        return Unknown()
    end
    -- pcall: the game can withhold values, and an error here would stall the scan
    local ok, points = pcall(ReadTreePoints, configID, class)
    if not ok then
        Debug("%s: reading talents failed: %s", label, tostring(points))
        return Unknown()
    end
    if not points or points[1] + points[2] + points[3] == 0 then
        Debug("%s: no %s talents in config %d", label, class, configID)
        return Unknown()
    end

    local tab, spent = PickTab(class, points, configID)
    local name = S.TAB_NAMES[class][tab]
    Debug("%s: %d/%d/%d = %s", label, points[1], points[2], points[3], name)
    return { tab=tab, name=name, points=spent }
end

-- ── Public API ────────────────────────────────────────────────────────────────

function S.DetectSelf(class)
    local configID = C_ClassTalents.GetActiveConfigID()
        or C_SpecializationInfo.GetCombatConfigIDForSpecGroup(C_SpecializationInfo.GetActiveSpecGroup())
    return Detect(configID, class, "Self")
end

-- Call from INSPECT_READY: the game holds one inspected player's talents at a
-- time and replaces them when the next player's data arrives.
function S.DetectFromInspect(class)
    local configID = C_Traits.HasValidInspectData() and Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID or nil
    return Detect(configID, class, "Inspect")
end
