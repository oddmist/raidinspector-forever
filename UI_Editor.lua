-- UI_Editor.lua — Enchant override editor: class/spec dropdowns, slot list, add/remove

RaidInspectorUIEditor = {}
local E   = RaidInspectorUIEditor
local U   = RaidInspectorUIUtil
local L   = RaidInspectorL
local B   = RaidInspectorBiS
local S   = RaidInspectorSpec

local C   = U.COLORS

local WINDOW_W  = 680
local PADDING   = 16
local ROW_H     = U.ROW_H
local TABLE_Y   = -(U.HEADER_H + 56)

-- Column X positions (left edge within a row)
local COL_SLOT     = 12
local COL_DEFAULT  = 88
local COL_OVERRIDE = 372

-- Enchantable slots (slotId → display order)
local ENCHANTABLE_SLOTS = { 1, 2, 5, 7, 8, 9, 10, 15, 16, 17, 18 }
local WINDOW_H = -TABLE_Y + 22 + #ENCHANTABLE_SLOTS * ROW_H + PADDING

local editorFrame   = nil
local hintText      = nil
local rowFrames     = {}
local classDropdown = nil
local specDropdown  = nil
local selectedClass = nil
local selectedSpec  = nil   -- specTab (1, 2, or 3)

-- Ordered class list for dropdown
local CLASS_LIST = {
    "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST",
    "SHAMAN", "MAGE", "WARLOCK", "DRUID",
}

local CLASS_DISPLAY = {
    WARRIOR="Warrior", PALADIN="Paladin", HUNTER="Hunter", ROGUE="Rogue",
    PRIEST="Priest", SHAMAN="Shaman", MAGE="Mage", WARLOCK="Warlock", DRUID="Druid",
}

-- ── Row population ───────────────────────────────────────────────────────────

local function SetCell(cell, name, emptyText)
    cell.text:SetText(name or emptyText)
    cell.text:SetTextColor(unpack(name and C.text or C.disabled))
    cell.fullText = name
end

local function RebuildRows()
    if not editorFrame then return end

    local ready = selectedClass ~= nil and selectedSpec ~= nil
    hintText:SetShown(not ready)

    for i, slotId in ipairs(ENCHANTABLE_SLOTS) do
        local row = rowFrames[i]
        row:SetShown(ready)
        if ready then
            local specTbl  = B.ENCHANTS[selectedClass] and B.ENCHANTS[selectedClass][selectedSpec]
            local default  = specTbl and specTbl[slotId]
            local override = B.GetOverridesForSlot(selectedClass, selectedSpec, slotId)
            local custom   = override and #override.ids > 0

            SetCell(row.default, default and default.name, "--")
            SetCell(row.override, custom and override.name or nil, L["NO_OVERRIDES"])
            row.bar:SetVertexColor(unpack(custom and C.accent or C.line))
            row.removeBtn:SetShown(custom and true or false)
        end
    end
end

-- ── Add enchant popup ────────────────────────────────────────────────────────

local addFrame = nil

local function AddEnchant()
    local enchantId = tonumber(addFrame.editBox:GetText())
    if not enchantId or enchantId <= 0 then return end

    local slotId = addFrame.slotId
    local name   = B.GetEnchantName(enchantId) or ("Enchant #" .. enchantId)
    if B.AddEnchantOverride(selectedClass, selectedSpec, slotId, enchantId, name) then
        print("|cff00ccff[TRI]|r " .. string.format(L["OVERRIDE_ADDED"],
            enchantId,
            CLASS_DISPLAY[selectedClass] or selectedClass,
            S.TAB_NAMES[selectedClass] and S.TAB_NAMES[selectedClass][selectedSpec] or "?",
            U.SlotName(slotId)))
    else
        print("|cff00ccff[TRI]|r Enchant " .. name .. " is already recommended.")
    end

    addFrame:Hide()
    RebuildRows()
end

local function ShowAddPopup(slotId)
    if not addFrame then
        addFrame = U.CreateWindow({
            name = "RIEditorAddFrame", width = 300, height = U.HEADER_H + 58,
            strata = "DIALOG", title = L["ENCHANT_ID"],
        })
        addFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 100)

        local addBtn = U.CreateButton(addFrame, L["ADD"], 70, 26, true, AddEnchant)
        addBtn:SetPoint("BOTTOMRIGHT", -PADDING, PADDING)

        local editBox = CreateFrame("EditBox", nil, addFrame)
        editBox:SetHeight(26)
        editBox:SetPoint("BOTTOMLEFT", PADDING, PADDING)
        editBox:SetPoint("RIGHT", addBtn, "LEFT", -8, 0)
        U.StyleEditBox(editBox)
        U.Fill(editBox, "BACKGROUND", C.sidebar):SetAllPoints()
        U.Outline(editBox, C.line)
        editBox:SetNumeric(true)
        editBox:SetScript("OnEnterPressed", AddEnchant)
        editBox:SetScript("OnEscapePressed", function() addFrame:Hide() end)
        addFrame.editBox = editBox
    end

    addFrame.slotId = slotId
    addFrame.kicker:SetText(U.SlotName(slotId):upper())
    addFrame.editBox:SetText("")
    addFrame:Show()
    addFrame.editBox:SetFocus()
end

-- ── Remove last override from slot ───────────────────────────────────────────

local function RemoveOverride(slotId)
    local override = B.GetOverridesForSlot(selectedClass, selectedSpec, slotId)
    if not override or #override.ids == 0 then return end

    -- Remove the last added enchant ID
    local lastId = override.ids[#override.ids]
    B.RemoveEnchantOverride(selectedClass, selectedSpec, slotId, lastId)
    RebuildRows()
    RaidInspector.Fire("SCAN_UPDATED")
end

-- ── Build editor window ──────────────────────────────────────────────────────

local function ClassItems()
    local items = {}
    for _, class in ipairs(CLASS_LIST) do
        table.insert(items, {
            text    = CLASS_DISPLAY[class],
            checked = (selectedClass == class),
            func    = function()
                selectedClass = class
                selectedSpec  = nil
                classDropdown:SetText(CLASS_DISPLAY[class])
                specDropdown:SetText(L["SELECT_SPEC"])
                specDropdown:Enable()
                RebuildRows()
            end,
        })
    end
    return items
end

local function SpecItems()
    local items = {}
    local names = selectedClass and S.TAB_NAMES[selectedClass] or {}
    for tab = 1, 3 do
        if names[tab] then
            table.insert(items, {
                text    = names[tab],
                checked = (selectedSpec == tab),
                func    = function()
                    selectedSpec = tab
                    specDropdown:SetText(names[tab])
                    RebuildRows()
                end,
            })
        end
    end
    return items
end

local function BuildRow(slotId, i)
    local row = CreateFrame("Frame", nil, editorFrame)
    local y = TABLE_Y - 22 - (i - 1) * ROW_H
    row:SetHeight(ROW_H - 2)
    row:SetPoint("TOPLEFT", PADDING, y)
    row:SetPoint("TOPRIGHT", -PADDING, y)
    U.StyleRow(row, i)

    local slotText = U.Text(row, 13, C.muted)
    slotText:SetPoint("LEFT", COL_SLOT, 0)
    slotText:SetText(U.SlotName(slotId))

    -- Hover shows the whole list when it does not fit
    local function Cell(x, width)
        local cell = CreateFrame("Frame", nil, row)
        cell:SetPoint("LEFT", x, 0)
        cell:SetSize(width, ROW_H - 2)
        cell:EnableMouse(true)
        cell.text = U.Text(cell, 13)
        cell.text:SetPoint("LEFT")
        cell.text:SetWidth(width)
        U.Tooltip(cell, function(self) return self.fullText end)
        return cell
    end
    row.default  = Cell(COL_DEFAULT,  COL_OVERRIDE - COL_DEFAULT - 12)
    row.override = Cell(COL_OVERRIDE, WINDOW_W - 2 * PADDING - COL_OVERRIDE - 60)

    row.removeBtn = U.CreateIconButton(row, "minus", 20, function() RemoveOverride(slotId) end)
    row.removeBtn:SetPoint("RIGHT", -4, 0)
    local addBtn = U.CreateIconButton(row, "plus", 20, function() ShowAddPopup(slotId) end)
    addBtn:SetPoint("RIGHT", row.removeBtn, "LEFT", -4, 0)

    row:Hide()
    return row
end

local function BuildEditorWindow()
    editorFrame = U.CreateWindow({
        name = "RaidInspectorEditorFrame", width = WINDOW_W, height = WINDOW_H,
        strata = "HIGH", kicker = L["TOOLS"], title = L["EDITOR_TITLE"],
    })
    editorFrame:SetPoint("CENTER", UIParent, "CENTER", 200, 0)

    classDropdown = U.CreateDropdown(editorFrame, 150, L["SELECT_CLASS"], ClassItems)
    classDropdown:SetPoint("TOPLEFT", PADDING, -(U.HEADER_H + 16))
    specDropdown = U.CreateDropdown(editorFrame, 170, L["SELECT_SPEC"], SpecItems)
    specDropdown:SetPoint("LEFT", classDropdown, "RIGHT", 8, 0)
    specDropdown:Disable()

    local ieBtn = U.CreateButton(editorFrame, L["IMPORT_EXPORT"], 120, 26, false, function()
        RaidInspectorUIImportExport.Toggle()
    end)
    ieBtn:SetPoint("TOPRIGHT", -PADDING, -(U.HEADER_H + 16))

    U.TableHeader(editorFrame, {
        { text=L["COL_SLOT"],  x=COL_SLOT     },
        { text=L["HARDCODED"], x=COL_DEFAULT  },
        { text=L["CUSTOM"],    x=COL_OVERRIDE },
    }, TABLE_Y, PADDING, PADDING)

    for i, slotId in ipairs(ENCHANTABLE_SLOTS) do
        rowFrames[i] = BuildRow(slotId, i)
    end

    hintText = U.Text(editorFrame, 14, C.muted, "CENTER")
    hintText:SetPoint("CENTER", 0, -50)
    hintText:SetText(L["EDITOR_HINT"])
end

-- ── Public API ───────────────────────────────────────────────────────────────

function E.Toggle()
    if not editorFrame then BuildEditorWindow() end
    if editorFrame:IsShown() then
        editorFrame:Hide()
    else
        editorFrame:Show()
        RebuildRows()
    end
end

function E.Show()
    if not editorFrame then BuildEditorWindow() end
    editorFrame:Show()
    RebuildRows()
end

function E.Hide()
    if editorFrame then editorFrame:Hide() end
end
