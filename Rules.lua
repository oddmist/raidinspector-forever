-- Rules.lua — Enchant slot requirements and gem socket detection
-- IsEnchantRequired: is an enchant mandatory for this slot/class?
-- GetExpectedGemCount: how many gem sockets does this item have?

RaidInspectorRules = {}
local R = RaidInspectorRules

-- ── Enchant required slots ────────────────────────────────────────────────────
-- Slots that require enchants for ALL classes (unless overridden below).

R.ENCHANT_REQUIRED_SLOTS = {
    [1]  = true,   -- Head       (Arcanum from a libram)
    [2]  = true,   -- Neck       (Enchant Necklace)
    [5]  = true,   -- Chest      (Enchant Chest or armor kit)
    [7]  = true,   -- Legs       (Arcanum from a libram or armor kit)
    [8]  = true,   -- Feet       (Enchant Boots or armor kit)
    [9]  = true,   -- Wrists     (Enchant Bracer)
    [10] = true,   -- Hands      (Enchant Gloves or armor kit)
    [15] = true,   -- Back       (Enchant Cloak)
    [16] = true,   -- Main Hand  (weapon enchant always expected)
    -- [3] Shoulders: only Argent Dawn resistance mantles exist until Zul'Gurub
    --     opens, so nothing is asked for. Add [3] = true here and shoulder pools
    --     in BiS.lua when the Zandalar signets arrive.
    -- [17] Off Hand: conditional — see IsEnchantRequired
    -- [18] Ranged: only for hunters — see IsEnchantRequired
}

-- equipLoc values that can receive an off-hand enchant
local ENCHANTABLE_OFFHAND_LOCS = {
    INVTYPE_WEAPON       = true,  -- one-hand weapon wielded in off-hand
    INVTYPE_WEAPONOFFHAND = true, -- explicit off-hand weapon type
    INVTYPE_SHIELD        = true, -- shields can have enchants (e.g. shield spike)
    INVTYPE_HOLDABLE      = true, -- held off-hands (e.g. Enchant Off-Hand - Wisdom)
}

-- ── IsEnchantRequired ─────────────────────────────────────────────────────────
-- slotData: table with .enchantId, .equipLoc fields (from Data.ParseItemLink)
-- Returns true if a player should have an enchant in this slot.

function R.IsEnchantRequired(slotId, slotData, class)
    if R.ENCHANT_REQUIRED_SLOTS[slotId] then
        return true
    end

    -- Slot 17 — Off Hand: weapons, shields and held off-hands
    if slotId == 17 then
        return ENCHANTABLE_OFFHAND_LOCS[slotData.equipLoc] == true
    end

    -- Slot 18 — Ranged: only hunters are expected to have a scope
    if slotId == 18 then
        return class == "HUNTER"
    end

    return false
end

-- ── Gem socket detection ──────────────────────────────────────────────────────
-- The item link alone cannot distinguish "no sockets" from "sockets but empty"
-- (both show gem1=0 gem2=0 etc.). We use a hidden scan tooltip to count socket
-- lines, which is the only reliable approach in TBC Classic.

local scanTooltip = nil

local function EnsureScanTooltip()
    if scanTooltip then return end
    scanTooltip = CreateFrame("GameTooltip", "RaidInspectorScanTooltip", nil, "GameTooltipTemplate")
    scanTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
end

-- Specific socket line patterns (English client).
-- Matches "Red Socket", "Blue Socket", "Yellow Socket", "Meta Socket",
-- "Prismatic Socket" — but NOT "Socket Bonus: ..." which also contains "Socket".
local SOCKET_COLORS = {
    ["Red Socket"]       = true,
    ["Blue Socket"]      = true,
    ["Yellow Socket"]    = true,
    ["Meta Socket"]      = true,
    ["Prismatic Socket"] = true,
}

function R.GetExpectedGemCount(itemLink)
    if not itemLink then return 0 end

    EnsureScanTooltip()
    -- Re-own tooltip before each scan — ownership can be lost between calls
    scanTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

    local ok = pcall(function()
        scanTooltip:ClearLines()
        scanTooltip:SetHyperlink(itemLink)
    end)

    if not ok then
        return R.CountGemsInLink(itemLink)
    end

    local count = 0
    local numLines = scanTooltip:NumLines() or 0
    for i = 1, numLines do
        local leftText = _G["RaidInspectorScanTooltipTextLeft" .. i]
        if leftText then
            local txt = leftText:GetText()
            if txt and SOCKET_COLORS[txt] then
                count = count + 1
            end
        end
    end

    -- If tooltip returned nothing, fall back to counting gems in item link
    if count == 0 then
        return R.CountGemsInLink(itemLink)
    end

    return count
end

-- Fallback: count non-zero gem values in item link (undercounts empty sockets)
function R.CountGemsInLink(itemLink)
    if not itemLink then return 0 end
    local _, enchId, g1, g2, g3, g4 =
        itemLink:match("|Hitem:(%d+):(%d*):(%d*):(%d*):(%d*):(%d*):")
    if not g1 then return 0 end
    local n = 0
    for _, v in ipairs({ tonumber(g1), tonumber(g2), tonumber(g3), tonumber(g4) }) do
        if v and v ~= 0 then n = n + 1 end
    end
    return n
end

-- ── Enchant name resolution (differential tooltip scan) ───────────────────────
-- There is no enchantId→name API in TBC Classic, but the client renders the
-- permanent enchant as a green line on the item tooltip. Green is also used for
-- intrinsic effects (Equip:/Use:/socket bonuses) and for built-in effects on
-- quest/drop items, so we cannot just grab "a green line". Instead we diff the
-- item's tooltip WITH its enchant against the SAME item with the enchant zeroed:
-- every line intrinsic to the item appears in both and cancels, leaving only the
-- permanent enchant. Results are cached per enchantId (the text is constant).

local enchantNameCache = {}   -- [enchantId] = name string, or false = unresolvable

-- Read every non-empty left-column line of a hyperlink's tooltip into an array.
local function ScanTooltipLines(link)
    EnsureScanTooltip()
    scanTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
    local lines = {}
    local ok = pcall(function()
        scanTooltip:ClearLines()
        scanTooltip:SetHyperlink(link)
    end)
    if not ok then return lines end
    local numLines = scanTooltip:NumLines() or 0
    for i = 1, numLines do
        local leftText = _G["RaidInspectorScanTooltipTextLeft" .. i]
        if leftText then
            local txt = leftText:GetText()
            if txt and txt ~= "" then
                table.insert(lines, txt)
            end
        end
    end
    return lines
end

-- itemLink → same link with the enchant field (2nd field) set to 0, gems kept.
local function ZeroEnchant(itemLink)
    -- |Hitem:itemID:enchantID:gem1:... → |Hitem:itemID:0:gem1:...
    local base = itemLink:gsub("(|Hitem:%d+):%d*:", "%1:0:", 1)
    return base
end

-- Returns a human-readable enchant name for the given enchantId/itemLink, or nil.
function R.ResolveEnchantName(itemLink, enchantId)
    if not itemLink or not enchantId or enchantId == 0 then return nil end

    local cached = enchantNameCache[enchantId]
    if cached ~= nil then
        if cached == false then return nil end
        return cached
    end

    local baseLink = ZeroEnchant(itemLink)
    if baseLink == itemLink then
        -- Pattern didn't change anything (unexpected link shape) — give up.
        enchantNameCache[enchantId] = false
        return nil
    end

    local enchLines = ScanTooltipLines(itemLink)
    local baseLines = ScanTooltipLines(baseLink)

    -- Multiset of base lines so duplicate intrinsic lines cancel correctly.
    local baseCount = {}
    for _, t in ipairs(baseLines) do
        baseCount[t] = (baseCount[t] or 0) + 1
    end

    local result = nil
    for _, t in ipairs(enchLines) do
        if (baseCount[t] or 0) > 0 then
            baseCount[t] = baseCount[t] - 1          -- intrinsic line, cancels out
        else
            -- Line unique to the enchanted item = the permanent enchant.
            result = t:gsub("^[Ee]nchanted:%s*", "") -- strip the "Enchanted: " prefix if present
            break
        end
    end

    enchantNameCache[enchantId] = result or false
    return result
end
