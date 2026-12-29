-- UI_Main.lua — Main window: scrollable 40-row raid list, progress bar, filters

RaidInspectorUI = {}
local UI  = RaidInspectorUI
local U   = RaidInspectorUIUtil
local L   = RaidInspectorL

local C   = U.COLORS

local WINDOW_W  = 900
local WINDOW_H  = 560
local SIDEBAR_W = 186
local FOOTER_H  = 46
local PADDING   = 16
local ROW_H     = U.ROW_H
local MAX_ROWS  = 40

-- Column X positions (left edge within a row)
local COL_NAME      = 12
local COL_CLASS     = 160
local COL_STATUS    = 340
local COL_ISSUES    = 440

-- ── Frames ────────────────────────────────────────────────────────────────────

local mainFrame      = nil
local contentFrame   = nil
local progressBar    = nil
local progressLabel  = nil
local scanBtn        = nil
local stopBtn        = nil
local resetBtn       = nil
local whisperBtn     = nil
local announceBtn    = nil
local targetBtn      = nil
local rescanFailedBtn = nil  -- batch re-inspect of out-of-range targets
local modeButtons    = {}    -- [mode] = sidebar entry (Presence/Recommended/Sweat)
local modeTip        = nil   -- one-line explanation of the active mode
local countsText     = nil   -- footer "N inspected · N issues · N out of range"
local emptyText      = nil   -- shown instead of an empty table
local rowFrames      = {}   -- pre-created row frames
local rowData        = {}   -- ordered list of {key, record} currently displayed

local filterIssuesOnly = false
local selectedKey      = nil  -- player key of the selected row in the main list

-- Strictness modes in sidebar order
local MODES = {
    { id="presence",    label=L["MODE_PRESENCE"],    tip=L["MODE_PRESENCE_TIP"]    },
    { id="recommended", label=L["MODE_RECOMMENDED"], tip=L["MODE_RECOMMENDED_TIP"] },
    { id="sweat",       label=L["MODE_SWEAT"],       tip=L["MODE_SWEAT_TIP"]       },
}

local function AddonVersion()
    local getMeta = C_AddOns.GetAddOnMetadata
    return getMeta and getMeta("RaidInspector", "Version") or ""
end

-- ── Sidebar ───────────────────────────────────────────────────────────────────

local function SidebarCaption(parent, text, y)
    local fs = U.Text(parent, 11, C.ember)
    fs:SetPoint("TOPLEFT", PADDING, y)
    fs:SetText(text)
    local rule = U.Fill(parent, "ARTWORK", C.line, 0.7)
    rule:SetHeight(1)
    rule:SetPoint("LEFT", fs, "RIGHT", 8, 0)
    rule:SetPoint("RIGHT", parent, "TOPRIGHT", -PADDING, y - 6)
end

local function SidebarEntry(parent, icon, text, y, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(30)
    b:SetPoint("TOPLEFT", 1, y)
    b:SetPoint("TOPRIGHT", -1, y)

    U.Fill(b, "HIGHLIGHT", C.text, 0.05):SetAllPoints()
    local glow = U.Fade(b, "BACKGROUND", C.accent, 0.60, 0)
    glow:SetAllPoints()
    local bar = U.Fill(b, "ARTWORK", C.ember)
    bar:SetPoint("TOPLEFT")
    bar:SetPoint("BOTTOMLEFT")
    bar:SetWidth(3)

    local tex = U.Icon(b, icon, 16, C.muted)
    tex:SetPoint("LEFT", PADDING, 0)
    local label = U.Text(b, 14)
    label:SetPoint("LEFT", tex, "RIGHT", 10, 0)
    label:SetText(text)

    function b:SetActive(active)
        glow:SetShown(active)
        bar:SetShown(active)
        tex:SetVertexColor(unpack(active and C.ember or C.muted))
        label:SetTextColor(unpack(active and C.text or C.muted))
    end
    b:SetActive(false)
    b:SetScript("OnClick", onClick)
    return b
end

local function UpdateModes()
    local current = RaidInspectorData.GetCheckMode()
    for _, m in ipairs(MODES) do
        modeButtons[m.id]:SetActive(m.id == current)
        if m.id == current then modeTip:SetText(m.tip) end
    end
end

local function BuildSidebar()
    local side = CreateFrame("Frame", nil, mainFrame)
    side:SetPoint("TOPLEFT", 1, -2)
    side:SetPoint("BOTTOMLEFT", 1, 1)
    side:SetWidth(SIDEBAR_W)
    U.Fill(side, "BACKGROUND", C.sidebar):SetAllPoints()
    local edge = U.Fill(side, "ARTWORK", C.line)
    edge:SetWidth(1)
    edge:SetPoint("TOPRIGHT")
    edge:SetPoint("BOTTOMRIGHT")

    -- Brand
    local glow = U.Fade(side, "BORDER", C.accent, 0.30, 0)
    glow:SetPoint("TOPLEFT")
    glow:SetPoint("TOPRIGHT")
    glow:SetHeight(U.HEADER_H - 2)
    U.Rule(side, -(U.HEADER_H - 2))

    local logo = U.Icon(side, "logo", 34, C.ember)
    logo:SetPoint("TOPLEFT", PADDING - 2, -13)
    local brandTop = U.Text(side, 17, C.text)
    brandTop:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, 1)
    brandTop:SetText(L["BRAND_TOP"])
    local brandBottom = U.Text(side, 14, C.ember)
    brandBottom:SetPoint("TOPLEFT", brandTop, "BOTTOMLEFT", 0, -2)
    brandBottom:SetText(L["BRAND_BOTTOM"])

    -- Strictness picker
    SidebarCaption(side, L["MODE_LABEL"], -80)
    local y = -100
    for _, m in ipairs(MODES) do
        local id = m.id
        modeButtons[id] = SidebarEntry(side, "mode_" .. id, m.label, y, function()
            RaidInspectorData.SetCheckMode(id)
            -- Repaints an open detail panel as well as this window
            RaidInspector.Fire("SCAN_UPDATED")
        end)
        y = y - 32
    end
    modeTip = U.Text(side, 12, C.muted)
    modeTip:SetWordWrap(true)
    modeTip:SetWidth(SIDEBAR_W - 2 * PADDING)
    modeTip:SetPoint("TOPLEFT", PADDING, y - 8)

    -- Tools
    y = y - 68
    SidebarCaption(side, L["TOOLS"], y)
    SidebarEntry(side, "editor", L["EDITOR_TITLE"], y - 20, function()
        RaidInspectorUIEditor.Toggle()
    end)
    SidebarEntry(side, "transfer", L["IMPORT_EXPORT"], y - 52, function()
        RaidInspectorUIImportExport.Toggle()
    end)

    local version = U.Text(side, 11, C.disabled)
    version:SetPoint("BOTTOMLEFT", PADDING, 12)
    version:SetText("v" .. AddonVersion())
end

-- ── Player rows ───────────────────────────────────────────────────────────────

local function UpdateSelection()
    for _, r in ipairs(rowFrames) do
        r.selTex:SetShown(r.playerKey ~= nil and r.playerKey == selectedKey)
    end
end

local function BuildRow(i)
    local row = CreateFrame("Button", nil, contentFrame)
    row:SetHeight(ROW_H - 2)
    row:SetPoint("TOPLEFT",  0, -(i-1) * ROW_H)
    row:SetPoint("TOPRIGHT", 0, -(i-1) * ROW_H)
    U.StyleRow(row, i)
    U.Fill(row, "HIGHLIGHT", C.text, 0.05):SetAllPoints()

    -- Selection highlight (persistent, not just hover)
    row.selTex = U.Fade(row, "BORDER", C.accent, 0.50, 0.08)
    row.selTex:SetAllPoints()
    row.selTex:Hide()

    local function Cell(x, width)
        local fs = U.Text(row, 13)
        fs:SetPoint("LEFT", x, 0)
        fs:SetWidth(width)
        return fs
    end
    row.nameText   = Cell(COL_NAME, COL_CLASS - COL_NAME - 8)
    row.classText  = Cell(COL_CLASS, COL_STATUS - COL_CLASS - 8)
    row.statusText = Cell(COL_STATUS + 14, COL_ISSUES - COL_STATUS - 22)
    row.issueText  = Cell(COL_ISSUES, WINDOW_W - SIDEBAR_W - 2 * PADDING - 10 - COL_ISSUES - 8)

    row.dot = U.Icon(row, "circle", 8, C.muted)
    row.dot:SetPoint("LEFT", COL_STATUS, 0)

    row:SetScript("OnClick", function()
        if not row.playerKey then return end
        selectedKey = row.playerKey
        UpdateSelection()
        RaidInspectorUIDetail.ShowPlayer(row.playerKey)
    end)
    row:Hide()
    return row
end

-- ── Build main window ─────────────────────────────────────────────────────────

local function BuildMainWindow()
    mainFrame = U.CreateWindow({
        name = "RaidInspectorMainFrame", width = WINDOW_W, height = WINDOW_H,
        left = SIDEBAR_W, kicker = L["GEAR_CHECK"], title = L["RAID_OVERVIEW"],
    })
    mainFrame:SetPoint("CENTER", UIParent, "CENTER")
    -- The detail panel closes with the main window. OnHide also fires when the
    -- whole UI is hidden (Alt-Z); IsShown stays true then, so the panel is kept.
    mainFrame:SetScript("OnHide", function(self)
        if not self:IsShown() then RaidInspectorUIDetail.Hide() end
    end)
    BuildSidebar()

    local left = SIDEBAR_W + PADDING  -- content starts right of the sidebar

    -- ── Header actions: gather data ──────────────────────────────────────────
    -- Layout: [Rescan Failed (N)] [Target] [Scan/Stop]  ✕
    scanBtn = U.CreateButton(mainFrame, L["SCAN"], 84, 26, true, function()
        if not IsInGroup() then
            print("|cfff28c38[TRI]|r " .. L["NOT_IN_GROUP"])
            return
        end
        RaidInspectorInspect.StartScan()
    end)
    scanBtn:SetPoint("RIGHT", mainFrame.closeBtn, "LEFT", -12, 0)

    stopBtn = U.CreateButton(mainFrame, L["STOP"], 84, 26, false, function()
        RaidInspectorInspect.StopScan()
        UI.Refresh()
    end)
    stopBtn:SetAllPoints(scanBtn)
    stopBtn:Hide()

    -- Inspect current target
    targetBtn = U.CreateButton(mainFrame, L["TARGET"], 74, 26, false, function()
        RaidInspectorInspect.InspectTarget()
    end)
    targetBtn:SetPoint("RIGHT", scanBtn, "LEFT", -8, 0)

    -- Rescan Failed (N) — batch re-inspect of out-of-range targets
    rescanFailedBtn = U.CreateButton(mainFrame, L["RESCAN_FAILED"], 130, 26, false, function()
        RaidInspectorInspect.RescanFailed()
    end)
    rescanFailedBtn:SetPoint("RIGHT", targetBtn, "LEFT", -8, 0)

    -- ── Scan progress and list filter ────────────────────────────────────────
    progressLabel = U.Text(mainFrame, 13, C.muted)
    progressLabel:SetPoint("TOPLEFT", left, -(U.HEADER_H + 14))

    local filterSwitch = U.CreateSwitch(mainFrame, L["ISSUES_ONLY"], function(checked)
        filterIssuesOnly = checked
        UI.Refresh()
    end)
    filterSwitch:SetPoint("TOPRIGHT", -PADDING, -(U.HEADER_H + 11))

    progressBar = CreateFrame("StatusBar", nil, mainFrame)
    progressBar:SetPoint("TOPLEFT",  left, -(U.HEADER_H + 38))
    progressBar:SetPoint("TOPRIGHT", -PADDING, -(U.HEADER_H + 38))
    progressBar:SetHeight(3)
    progressBar:SetStatusBarTexture("Interface\\BUTTONS\\WHITE8X8")
    progressBar:SetStatusBarColor(unpack(C.accent))
    progressBar:SetMinMaxValues(0, 1)
    progressBar:SetValue(0)
    U.Fill(progressBar, "BACKGROUND", C.card):SetAllPoints()

    -- ── Table ────────────────────────────────────────────────────────────────
    local tableY = -(U.HEADER_H + 52)
    U.TableHeader(mainFrame, {
        { text=L["COL_NAME"],       x=COL_NAME   },
        { text=L["COL_CLASS_SPEC"], x=COL_CLASS  },
        { text=L["COL_STATUS"],     x=COL_STATUS },
        { text=L["COL_ISSUES"],     x=COL_ISSUES },
    }, tableY, left, PADDING)

    contentFrame = CreateFrame("Frame", nil, mainFrame)
    contentFrame:SetSize(WINDOW_W - left - PADDING - 10, ROW_H)
    local scrollFrame = U.CreateScroll(mainFrame, contentFrame, ROW_H * 2)
    scrollFrame:SetPoint("TOPLEFT",     left, tableY - 22)
    scrollFrame:SetPoint("BOTTOMRIGHT", -(PADDING + 10), FOOTER_H + 6)

    for i = 1, MAX_ROWS do rowFrames[i] = BuildRow(i) end

    emptyText = U.Text(mainFrame, 14, C.muted, "CENTER")
    emptyText:SetPoint("CENTER", scrollFrame, "CENTER", 0, 20)

    -- ── Footer: review + act on results ──────────────────────────────────────
    -- Layout: …counts…   [Reset] [Whisper] [Announce]
    local foot = U.Fill(mainFrame, "BORDER", C.sidebar)
    foot:SetPoint("BOTTOMLEFT", SIDEBAR_W + 1, 1)
    foot:SetPoint("BOTTOMRIGHT", -1, 1)
    foot:SetHeight(FOOTER_H - 1)
    U.Rule(mainFrame, -(WINDOW_H - FOOTER_H), SIDEBAR_W + 1, 1)

    announceBtn = U.CreateButton(mainFrame, L["ANNOUNCE"], 92, 26, false, function()
        RaidInspectorBroadcast.ConfirmAnnounce()
    end)
    announceBtn:SetPoint("BOTTOMRIGHT", -PADDING, 10)

    whisperBtn = U.CreateButton(mainFrame, L["WHISPER"], 84, 26, false, function()
        RaidInspectorBroadcast.WhisperAll()
    end)
    whisperBtn:SetPoint("RIGHT", announceBtn, "LEFT", -8, 0)

    resetBtn = U.CreateButton(mainFrame, L["RESET"], 70, 26, false, function()
        RaidInspectorInspect.StopScan()
        RaidInspectorData.ClearAll()
        RaidInspector.Fire("DATA_CLEARED")
    end)
    resetBtn:SetPoint("RIGHT", whisperBtn, "LEFT", -8, 0)

    countsText = U.Text(mainFrame, 13, C.muted)
    countsText:SetPoint("BOTTOMLEFT", left, 17)
    countsText:SetPoint("RIGHT", resetBtn, "LEFT", -12, 0)
end

-- ── Row update ────────────────────────────────────────────────────────────────

local function UpdateRow(rowIdx, key, record)
    local row = rowFrames[rowIdx]
    if not row then return end

    row.playerKey = key
    row:Show()

    local name   = record.name or key
    local class  = record.class or "UNKNOWN"
    local spec   = record.spec
    local status = record.status or "unscanned"

    -- Name (class color)
    local cc = U.ClassColor(class)
    row.nameText:SetText(name)
    row.nameText:SetTextColor(cc.r, cc.g, cc.b)

    -- Class / Spec
    local specLabel = (spec and spec.tab ~= 0) and spec.name or "???"
    local classStr  = (class ~= "UNKNOWN") and (class:sub(1,1) .. class:sub(2):lower()) or "?"
    row.classText:SetText(classStr .. " - " .. specLabel)
    row.classText:SetTextColor(cc.r, cc.g, cc.b)

    row.bar:SetVertexColor(cc.r, cc.g, cc.b)

    -- Status dot + label
    local sc = U.StatusColor(status)
    row.dot:SetVertexColor(sc.r, sc.g, sc.b)
    row.statusText:SetText(U.StatusLabel(status))
    row.statusText:SetTextColor(sc.r, sc.g, sc.b)

    -- Issues summary
    row.issueText:SetText(U.StatusSummary(record))
end

-- ── Refresh ───────────────────────────────────────────────────────────────────

function UI.Refresh()
    if not mainFrame or not mainFrame:IsShown() then return end

    -- Build sorted display list
    rowData = {}
    local players = RaidInspectorData.GetAllPlayers()

    for key, record in pairs(players) do
        table.insert(rowData, { key=key, record=record })
    end

    -- Sort: missing first, then wrong, then ok, then unscanned/offline
    local statusOrder = { missing=1, wrong=2, ok=3, unscanned=4, offline=5, timeout=5 }
    table.sort(rowData, function(a, b)
        local ao = statusOrder[a.record.status] or 4
        local bo = statusOrder[b.record.status] or 4
        if ao ~= bo then return ao < bo end
        return (a.record.name or "") < (b.record.name or "")
    end)

    -- Filter
    local visible = {}
    for _, entry in ipairs(rowData) do
        if not filterIssuesOnly
            or (entry.record.status ~= "ok" and entry.record.status ~= "unscanned")
        then
            table.insert(visible, entry)
        end
    end

    -- Update row frames
    for i, entry in ipairs(visible) do
        if i <= #rowFrames then
            UpdateRow(i, entry.key, entry.record)
        end
    end
    -- Hide unused rows
    for i = #visible + 1, #rowFrames do
        rowFrames[i]:Hide()
        rowFrames[i].playerKey = nil
    end

    -- Adjust content frame height
    contentFrame:SetHeight(ROW_H * math.max(1, math.min(#visible, MAX_ROWS)))

    emptyText:SetShown(#visible == 0)
    emptyText:SetText(#rowData == 0 and L["EMPTY_LIST"] or L["EMPTY_FILTER"])
    UpdateModes()

    -- Update progress, button states, and footer counts
    local scanning    = RaidInspectorInspect.IsScanning()
    local failedCount = RaidInspectorData.GetFailedCount()

    if scanning then
        local done, total = RaidInspectorInspect.GetProgress()
        local pct = total > 0 and (done / total) or 0
        progressBar:SetValue(pct)
        progressLabel:SetText(string.format(L["SCANNING"], done, total))
        scanBtn:Hide()
        stopBtn:Show()
        -- Disable buttons during scan
        whisperBtn:Disable()
        announceBtn:Disable()
        resetBtn:Disable()
        targetBtn:Disable()
        rescanFailedBtn:Disable()
    else
        local total = RaidInspectorData.PlayerCount()
        if total > 0 then
            progressBar:SetValue(1)
            progressLabel:SetText(string.format(L["SCAN_COMPLETE"], total, total))
        else
            progressBar:SetValue(0)
            progressLabel:SetText("")
        end
        scanBtn:Show()
        stopBtn:Hide()
        -- Enable buttons when not scanning
        whisperBtn:Enable()
        announceBtn:Enable()
        resetBtn:Enable()
        targetBtn:Enable()
        -- Rescan Failed is only meaningful when something actually failed
        if failedCount > 0 then rescanFailedBtn:Enable() else rescanFailedBtn:Disable() end
    end

    -- Rescan Failed label always carries the live count
    rescanFailedBtn:SetText(string.format("%s (%d)", L["RESCAN_FAILED"], failedCount))

    -- Footer counts: inspected · issues · out of range
    countsText:SetText(string.format(L["FOOTER_COUNTS"],
        RaidInspectorData.PlayerCount(),
        RaidInspectorData.GetIssueCount(),
        failedCount))

    UpdateSelection()
end

-- ── Show / Hide / Toggle ──────────────────────────────────────────────────────

function UI.ShowMain()
    if not mainFrame then BuildMainWindow() end
    mainFrame:Show()
    UI.Refresh()
end

function UI.HideMain()
    if mainFrame then mainFrame:Hide() end
end

function UI.ToggleMain()
    if not mainFrame then BuildMainWindow() end
    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        mainFrame:Show()
        UI.Refresh()
    end
end

-- ── Event subscriptions ───────────────────────────────────────────────────────

RaidInspector.On("SCAN_UPDATED", function()
    UI.Refresh()
end)

RaidInspector.On("SCAN_COMPLETE", function()
    UI.Refresh()
end)

RaidInspector.On("DATA_CLEARED", function()
    selectedKey = nil
    UI.Refresh()
end)
