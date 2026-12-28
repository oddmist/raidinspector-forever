-- UI_Detail.lua — Per-player detail panel: all slots, Actual vs Recommended enchants

RaidInspectorUIDetail = {}
local UD = RaidInspectorUIDetail
local U  = RaidInspectorUIUtil
local L  = RaidInspectorL

local C  = U.COLORS

local DETAIL_W  = 700
local PADDING   = 16
local ROW_H     = U.ROW_H
local TABLE_Y   = -(U.HEADER_H + 14)

-- Column X positions (left edge within a row)
local COL_SLOT   = 12
local COL_ITEM   = 88
local COL_ACTUAL = 306
local COL_REC    = 478

-- Slot IDs to display (ordered)
local DISPLAY_SLOTS = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 }
local DETAIL_H = -TABLE_Y + 22 + #DISPLAY_SLOTS * ROW_H + PADDING

-- ── Frames ────────────────────────────────────────────────────────────────────

local detailFrame  = nil
local slotRows     = {}   -- [slotId] = row frame (bar, slotLabel, icon, item/actual/rec cells)
local currentKey   = nil

-- ── Context menu ──────────────────────────────────────────────────────────────
-- Right-click on a wrong enchant: offer to add it to the recommended list

local function ShowEnchantMenu(cell)
    local record = currentKey and RaidInspectorData.GetPlayerByKey(currentKey)
    if not record or not cell.enchantWrong or cell.enchantId == 0 then return end
    local cls = record.class or "UNKNOWN"
    local sp  = record.spec or { tab=0 }
    if sp.tab == 0 then return end

    local slotId, enchantId = cell.slotId, cell.enchantId
    local enchName = RaidInspectorBiS.GetEnchantName(enchantId) or ("Enchant #" .. enchantId)
    U.ShowMenu({
        { text = string.format(L["CONTEXT_ADD_REC"], enchName),
          func = function()
              if RaidInspectorBiS.AddEnchantOverride(cls, sp.tab, slotId, enchantId, enchName) then
                  print("|cff00ccff[TRI]|r " .. string.format(L["OVERRIDE_ADDED"],
                      enchName, cls, sp.name, U.SlotName(slotId)))
              else
                  print("|cff00ccff[TRI]|r " .. enchName .. " is already recommended.")
              end
          end },
    })
end

-- ── Build detail window ───────────────────────────────────────────────────────

local function BuildRow(slotId, idx)
    local row = CreateFrame("Frame", nil, detailFrame)
    local y = TABLE_Y - 22 - (idx - 1) * ROW_H
    row:SetHeight(ROW_H - 2)
    row:SetPoint("TOPLEFT", PADDING, y)
    row:SetPoint("TOPRIGHT", -PADDING, y)
    U.StyleRow(row, idx)

    row.slotLabel = U.Text(row, 13, C.muted)
    row.slotLabel:SetPoint("LEFT", COL_SLOT, 0)
    row.slotLabel:SetText(U.SlotName(slotId))

    -- Every cell is a button so it can carry a tooltip and clicks
    local function Cell(x, width, textIndent)
        local b = CreateFrame("Button", nil, row)
        b:SetPoint("LEFT", x, 0)
        b:SetSize(width, ROW_H - 2)
        b.text = U.Text(b, 13)
        b.text:SetPoint("LEFT", textIndent or 0, 0)
        b.text:SetWidth(width - (textIndent or 0))
        return b
    end

    row.item = Cell(COL_ITEM, COL_ACTUAL - COL_ITEM - 10, 26)
    row.icon = row.item:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(18, 18)
    row.icon:SetPoint("LEFT")
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)  -- crop the icon's own border
    row.item:SetScript("OnEnter", function(self)
        if self.itemLink then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(self.itemLink)
            GameTooltip:Show()
        end
    end)
    row.item:SetScript("OnLeave", function() GameTooltip:Hide() end)

    row.actual = Cell(COL_ACTUAL, COL_REC - COL_ACTUAL - 10)
    row.actual.slotId       = slotId
    row.actual.enchantId    = 0
    row.actual.enchantWrong = false
    row.actual:RegisterForClicks("RightButtonUp")
    row.actual:SetScript("OnClick", ShowEnchantMenu)
    U.Tooltip(row.actual, function(self)
        return self.fullText, self.enchantWrong and L["ADD_REC_HINT"] or nil
    end)

    row.rec = Cell(COL_REC, DETAIL_W - 2 * PADDING - COL_REC - 8)
    U.Tooltip(row.rec, function(self) return self.fullText end)

    return row
end

local function BuildDetailFrame()
    detailFrame = U.CreateWindow({
        name = "RaidInspectorDetailFrame", width = DETAIL_W, height = DETAIL_H,
    })
    -- Anchor next to main window if it exists, otherwise center on screen
    local anchor = _G["RaidInspectorMainFrame"]
    if anchor then
        detailFrame:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 8, 0)
    else
        detailFrame:SetPoint("CENTER", UIParent, "CENTER", 200, 0)
    end

    local whisperBtn = U.CreateButton(detailFrame, L["WHISPER"], 80, 26, false, function()
        if currentKey then
            RaidInspectorBroadcast.WhisperPlayer(currentKey)
        end
    end)
    whisperBtn:SetPoint("RIGHT", detailFrame.closeBtn, "LEFT", -12, 0)

    -- Rescan this player — its natural home is here, where a player is selected
    -- (useful right after they walk into range).
    local rescanBtn = U.CreateButton(detailFrame, L["RESCAN"], 80, 26, false, function()
        local record = currentKey and RaidInspectorData.GetPlayerByKey(currentKey)
        if record and record.name then
            RaidInspectorInspect.InspectByName(record.name)
        end
    end)
    rescanBtn:SetPoint("RIGHT", whisperBtn, "LEFT", -8, 0)
    detailFrame.title:SetPoint("RIGHT", rescanBtn, "LEFT", -12, 0)

    U.TableHeader(detailFrame, {
        { text=L["COL_SLOT"],        x=COL_SLOT   },
        { text=L["COL_ITEM"],        x=COL_ITEM   },
        { text=L["COL_ACTUAL"],      x=COL_ACTUAL },
        { text=L["COL_RECOMMENDED"], x=COL_REC    },
    }, TABLE_Y, PADDING, PADDING)

    for idx, slotId in ipairs(DISPLAY_SLOTS) do
        slotRows[slotId] = BuildRow(slotId, idx)
    end
end

-- ── Populate rows ─────────────────────────────────────────────────────────────

-- status picks the colour; nil leaves the cell muted
local function SetCell(cell, text, status, fullText)
    cell.text:SetText(text or "")
    if status then
        U.SetStatusColor(cell.text, status)
    else
        cell.text:SetTextColor(unpack(C.disabled))
    end
    cell.fullText = fullText
end

local function ItemIcon(itemId)
    local get = C_Item and C_Item.GetItemIconByID or GetItemIcon
    return itemId and get and get(itemId) or nil
end

-- Curated name first, then the real name off the item tooltip
local function EnchantName(slot)
    return RaidInspectorBiS.GetEnchantName(slot.enchantId)
        or RaidInspectorRules.ResolveEnchantName(slot.itemLink, slot.enchantId)
end

local function PopulateRow(row, slot, slotId, class, specTab)
    row.item.itemLink       = slot and slot.itemLink or nil
    row.actual.enchantId    = slot and slot.enchantId or 0
    row.actual.enchantWrong = false
    row.bar:SetVertexColor(unpack(C.line))

    if not slot then
        row.icon:Hide()
        row.item.text:SetText("")
        SetCell(row.actual, "")
        SetCell(row.rec, "")
        return
    end

    -- Item name in its quality color
    local qc = U.QualityColor(slot.quality)
    row.item.text:SetText(slot.itemName)
    row.item.text:SetTextColor(qc.r, qc.g, qc.b)
    row.icon:SetTexture(ItemIcon(slot.itemId))
    row.icon:Show()

    if not RaidInspectorRules.IsEnchantRequired(slotId, slot, class) then
        SetCell(row.actual, L["ENCHANT_NONE_REQ"])
        SetCell(row.rec, L["ENCHANT_NONE_REQ"])
        return
    end

    -- Actual enchant
    local status
    if slot.enchantMissing then
        status = "missing"
        SetCell(row.actual, L["ENCHANT_MISSING"], status)
    elseif slot.enchantWrong then
        status = "wrong"
        local name = EnchantName(slot) or ("Enchant #" .. slot.enchantId)
        row.actual.enchantWrong = true
        SetCell(row.actual, name, status, name)
    else
        status = "ok"
        local name = EnchantName(slot) or ("Enchant #" .. slot.enchantId)
        SetCell(row.actual, name, status, name)
    end
    local sc = U.StatusColor(status)
    row.bar:SetVertexColor(sc.r, sc.g, sc.b)

    -- Recommended enchants
    if specTab == 0 then
        SetCell(row.rec, L["SCAN_FOR_REC"])
    else
        local recName = RaidInspectorBiS.GetRecommendedEnchantName(class, specTab, slotId)
        SetCell(row.rec, recName or L["ENCHANT_NONE_REQ"], nil, recName)
        if recName then row.rec.text:SetTextColor(unpack(C.text)) end
    end
end

local function PopulateRows(record)
    local specTab = record.spec and record.spec.tab or 0
    for _, slotId in ipairs(DISPLAY_SLOTS) do
        PopulateRow(slotRows[slotId], record.slots and record.slots[slotId],
            slotId, record.class or "UNKNOWN", specTab)
    end
end

local function PopulateHeader(record)
    local class    = record.class or "UNKNOWN"
    local spec     = record.spec  or { tab=0, name="???", points=0 }
    local cc       = U.ClassColor(class)
    local classStr = (class ~= "UNKNOWN") and class or "?"

    if spec.tab ~= 0 then
        detailFrame.kicker:SetText(string.format(L["DETAIL_SPEC"], classStr, spec.name:upper(), spec.points))
    else
        detailFrame.kicker:SetText(string.format(L["DETAIL_SPEC_UNKNOWN"], classStr))
    end
    detailFrame.title:SetText(record.name)
    detailFrame.title:SetTextColor(cc.r, cc.g, cc.b)
end

-- ── Public API ────────────────────────────────────────────────────────────────

function UD.ShowPlayer(keyOrName)
    if not detailFrame then BuildDetailFrame() end

    -- Accept either a full "Name-Realm" key or just a name
    local record = RaidInspectorData.GetPlayerByKey(keyOrName)
    if not record then
        -- Try by name only (search players table)
        for k, r in pairs(RaidInspectorData.GetAllPlayers()) do
            if r.name == keyOrName then
                record = r
                keyOrName = k
                break
            end
        end
    end

    if not record then
        detailFrame:Hide()
        return
    end

    currentKey = keyOrName

    PopulateHeader(record)
    PopulateRows(record)

    detailFrame:Show()
end

function UD.Hide()
    if detailFrame then detailFrame:Hide() end
end

function UD.IsShown()
    return detailFrame and detailFrame:IsShown()
end

function UD.GetCurrentKey()
    if detailFrame and detailFrame:IsShown() then
        return currentKey
    end
    return nil
end

-- Refresh when scan data updates
RaidInspector.On("SCAN_UPDATED", function()
    if detailFrame and detailFrame:IsShown() and currentKey then
        local record = RaidInspectorData.GetPlayerByKey(currentKey)
        if record then
            PopulateHeader(record)
            PopulateRows(record)
        end
    end
end)

RaidInspector.On("DATA_CLEARED", function()
    UD.Hide()
end)
