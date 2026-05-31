-- UI_Main.lua — Main window: scrollable 40-row raid list, progress bar, filters

RaidInspectorUI = {}
local UI  = RaidInspectorUI
local U   = RaidInspectorUIUtil
local L   = RaidInspectorL

local WINDOW_W  = 840
local WINDOW_H  = 500
local ROW_H     = 24
local VISIBLE_ROWS = 18
local PADDING   = 10

-- Column X positions (left edge within content area)
local COL_NAME      = 0
local COL_CLASS     = 200
local COL_STATUS    = 360
local COL_ISSUES    = 460

-- ── Frames ────────────────────────────────────────────────────────────────────

local mainFrame      = nil
local scrollFrame    = nil
local contentFrame   = nil
local progressBar    = nil
local progressLabel  = nil
local scanBtn        = nil
local stopBtn        = nil
local resetBtn       = nil
local whisperBtn     = nil
local announceBtn    = nil
local editorBtn      = nil
local targetBtn      = nil
local rescanFailedBtn = nil  -- batch re-inspect of out-of-range targets
local modeDropdown   = nil   -- strictness picker (Presence/Recommended/Sweat)
local filterCheck    = nil
local countsText     = nil   -- footer "N inspected · N issues · N out of range"
local rowFrames      = {}   -- pre-created row frames (pool of VISIBLE_ROWS)
local rowData        = {}   -- ordered list of {key, record} currently displayed

local filterIssuesOnly = false
local selectedKey      = nil  -- player key of the selected row in the main list

local FOOTER_H = 30  -- reserved height for the footer strip below the table

-- Strictness mode metadata (label + ordered list for the dropdown)
local MODE_ORDER  = { "presence", "recommended", "sweat" }
local MODE_LABELS = {
    presence    = RaidInspectorL["MODE_PRESENCE"],
    recommended = RaidInspectorL["MODE_RECOMMENDED"],
    sweat       = RaidInspectorL["MODE_SWEAT"],
}

-- ── Build main window ─────────────────────────────────────────────────────────

local function BuildMainWindow()
    mainFrame = CreateFrame("Frame", "RaidInspectorMainFrame", UIParent, "BackdropTemplate")
    mainFrame:SetSize(WINDOW_W, WINDOW_H)
    mainFrame:SetPoint("CENTER", UIParent, "CENTER")
    mainFrame:SetMovable(true)
    mainFrame:EnableMouse(true)
    mainFrame:RegisterForDrag("LeftButton")
    mainFrame:SetScript("OnDragStart", mainFrame.StartMoving)
    mainFrame:SetScript("OnDragStop",  mainFrame.StopMovingOrSizing)
    mainFrame:SetClampedToScreen(true)
    mainFrame:Hide()
    U.SetBasicBackdrop(mainFrame)

    -- ── Row 1: Title + Close button ──────────────────────────────────────────
    local title = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    title:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PADDING + 4, -PADDING)
    title:SetText(L["ADDON_NAME"])

    local closeBtn = CreateFrame("Button", nil, mainFrame, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -2, -2)
    closeBtn:SetScript("OnClick", function() mainFrame:Hide() end)

    -- ── Top action bar: gather data + how strict to judge ────────────────────
    -- Layout: [Scan/Stop] [Rescan Failed (N)] [Target]   [====progress====]   Mode: [▾]
    local row2Y = -32

    -- Scan / Stop (far left)
    scanBtn = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    scanBtn:SetSize(60, 22)
    scanBtn:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PADDING, row2Y)
    scanBtn:SetText(L["SCAN"])
    scanBtn:SetScript("OnClick", function()
        if not IsInGroup() then
            print("|cff00ccff[TRI]|r " .. L["NOT_IN_GROUP"])
            return
        end
        RaidInspectorInspect.StartScan()
    end)

    stopBtn = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    stopBtn:SetSize(60, 22)
    stopBtn:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PADDING, row2Y)
    stopBtn:SetText(L["STOP"])
    stopBtn:Hide()
    stopBtn:SetScript("OnClick", function()
        RaidInspectorInspect.StopScan()
        stopBtn:Hide()
        scanBtn:Show()
        UI.Refresh()
    end)

    -- Rescan Failed (N) — batch re-inspect of out-of-range targets
    rescanFailedBtn = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    rescanFailedBtn:SetSize(124, 22)
    rescanFailedBtn:SetPoint("LEFT", scanBtn, "RIGHT", 6, 0)
    rescanFailedBtn:SetText(L["RESCAN_FAILED"])
    rescanFailedBtn:SetScript("OnClick", function()
        RaidInspectorInspect.RescanFailed()
    end)

    -- Target (inspect current target)
    targetBtn = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    targetBtn:SetSize(60, 22)
    targetBtn:SetPoint("LEFT", rescanFailedBtn, "RIGHT", 6, 0)
    targetBtn:SetText(L["TARGET"])
    targetBtn:SetScript("OnClick", function()
        RaidInspectorInspect.InspectTarget()
    end)

    -- Mode dropdown (far right) — strictness picker
    modeDropdown = CreateFrame("Frame", "RaidInspectorModeDropdown", mainFrame, "UIDropDownMenuTemplate")
    modeDropdown:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -PADDING + 16, row2Y + 4)
    UIDropDownMenu_SetWidth(modeDropdown, 100)
    UIDropDownMenu_Initialize(modeDropdown, function(_, level)
        local cur = RaidInspectorData.GetCheckMode()
        for _, m in ipairs(MODE_ORDER) do
            local info = UIDropDownMenu_CreateInfo()
            info.text    = MODE_LABELS[m]
            info.value   = m
            info.checked = (cur == m)
            info.func    = function(btn)
                RaidInspectorData.SetCheckMode(btn.value)
                UIDropDownMenu_SetSelectedValue(modeDropdown, btn.value)
                UIDropDownMenu_SetText(modeDropdown, MODE_LABELS[btn.value])
                UI.Refresh()
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)
    do
        local cur = RaidInspectorData.GetCheckMode()
        UIDropDownMenu_SetSelectedValue(modeDropdown, cur)
        UIDropDownMenu_SetText(modeDropdown, MODE_LABELS[cur])
    end

    local modeLabel = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    modeLabel:SetPoint("RIGHT", modeDropdown, "LEFT", 4, 2)
    modeLabel:SetText(L["MODE_LABEL"])

    -- Progress bar fills the space between Target and the Mode label
    local barBg = CreateFrame("StatusBar", nil, mainFrame)
    barBg:SetPoint("LEFT",  targetBtn, "RIGHT", 10, 0)
    barBg:SetPoint("RIGHT", modeLabel, "LEFT", -10, 0)
    barBg:SetHeight(14)
    barBg:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    barBg:SetStatusBarColor(0.2, 0.2, 0.2)
    barBg:SetMinMaxValues(0, 1)
    barBg:SetValue(0)

    progressBar = CreateFrame("StatusBar", nil, mainFrame)
    progressBar:SetAllPoints(barBg)
    progressBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    progressBar:SetStatusBarColor(0.1, 0.7, 0.1)
    progressBar:SetMinMaxValues(0, 1)
    progressBar:SetValue(0)

    progressLabel = progressBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    progressLabel:SetPoint("CENTER", progressBar, "CENTER", 0, 0)
    progressLabel:SetText("")

    -- ── Footer: review + act on results (below the table) ────────────────────
    -- Layout: [Reset][Editor]   [Whisper][Announce]   …counts…   ☐ Issues Only
    local footerY = PADDING + 4

    local fdiv = mainFrame:CreateTexture(nil, "ARTWORK")
    fdiv:SetPoint("BOTTOMLEFT",  mainFrame, "BOTTOMLEFT",  PADDING,  FOOTER_H + PADDING - 4)
    fdiv:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -PADDING, FOOTER_H + PADDING - 4)
    fdiv:SetHeight(1)
    U.SetSolidColor(fdiv, 0.4, 0.4, 0.5, 0.3)

    -- Manage cluster (far left)
    resetBtn = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    resetBtn:SetSize(60, 22)
    resetBtn:SetPoint("BOTTOMLEFT", mainFrame, "BOTTOMLEFT", PADDING, footerY)
    resetBtn:SetText(L["RESET"])
    resetBtn:SetScript("OnClick", function()
        RaidInspectorInspect.StopScan()
        RaidInspectorData.ClearAll()
        RaidInspector.Fire("DATA_CLEARED")
    end)

    editorBtn = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    editorBtn:SetSize(60, 22)
    editorBtn:SetPoint("LEFT", resetBtn, "RIGHT", 4, 0)
    editorBtn:SetText(L["EDITOR"])
    editorBtn:SetScript("OnClick", function()
        RaidInspectorUIEditor.Toggle()
    end)

    -- Broadcast cluster (acts on the results above)
    whisperBtn = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    whisperBtn:SetSize(72, 22)
    whisperBtn:SetPoint("LEFT", editorBtn, "RIGHT", 16, 0)
    whisperBtn:SetText(L["WHISPER"])
    whisperBtn:SetScript("OnClick", function()
        RaidInspectorBroadcast.WhisperAll()
    end)

    announceBtn = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    announceBtn:SetSize(76, 22)
    announceBtn:SetPoint("LEFT", whisperBtn, "RIGHT", 4, 0)
    announceBtn:SetText(L["ANNOUNCE"])
    announceBtn:SetScript("OnClick", function()
        RaidInspectorBroadcast.ConfirmAnnounce()
    end)

    -- Issues-only filter (far right)
    filterCheck = CreateFrame("CheckButton", nil, mainFrame, "UICheckButtonTemplate")
    filterCheck:SetSize(20, 20)
    filterCheck:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -PADDING, footerY)
    local filterLabel = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    filterLabel:SetPoint("RIGHT", filterCheck, "LEFT", -2, 0)
    filterLabel:SetText(L["ISSUES_ONLY"])
    filterCheck:SetChecked(filterIssuesOnly)
    filterCheck:SetScript("OnClick", function(self)
        filterIssuesOnly = self:GetChecked()
        UI.Refresh()
    end)

    -- Live counts (between broadcast cluster and the filter)
    countsText = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    countsText:SetPoint("LEFT",  announceBtn, "RIGHT", 16, 4)
    countsText:SetPoint("RIGHT", filterLabel, "LEFT", -12, 0)
    countsText:SetJustifyH("LEFT")
    countsText:SetTextColor(0.7, 0.7, 0.8)
    countsText:SetText("")

    -- ── Row 3: Column headers ────────────────────────────────────────────────
    local headerY = -58
    local headers = {
        { text=L["COL_NAME"],       x=PADDING + COL_NAME  },
        { text=L["COL_CLASS_SPEC"], x=PADDING + COL_CLASS },
        { text=L["COL_STATUS"],     x=PADDING + COL_STATUS},
        { text=L["COL_ISSUES"],     x=PADDING + COL_ISSUES},
    }
    for _, h in ipairs(headers) do
        local fs = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        fs:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", h.x, headerY)
        fs:SetText(h.text)
        fs:SetTextColor(0.85, 0.85, 0.65)
    end

    -- Divider line
    local div = mainFrame:CreateTexture(nil, "ARTWORK")
    div:SetPoint("TOPLEFT",  mainFrame, "TOPLEFT",  PADDING, -72)
    div:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -PADDING, -72)
    div:SetHeight(1)
    U.SetSolidColor(div, 0.4, 0.4, 0.5, 0.3)

    -- Scroll frame
    scrollFrame = CreateFrame("ScrollFrame", "RaidInspectorScrollFrame", mainFrame, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT",     mainFrame, "TOPLEFT",     PADDING,  -76)
    scrollFrame:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -28,      PADDING + FOOTER_H)

    contentFrame = CreateFrame("Frame", "RaidInspectorContentFrame", scrollFrame)
    contentFrame:SetSize(WINDOW_W - 40, ROW_H * 40)
    scrollFrame:SetScrollChild(contentFrame)

    -- Pre-create row frames
    for i = 1, 40 do
        local row = CreateFrame("Button", nil, contentFrame)
        row:SetHeight(ROW_H)
        row:SetPoint("TOPLEFT",  contentFrame, "TOPLEFT",  0,       -(i-1) * ROW_H)
        row:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", -PADDING, -(i-1) * ROW_H)

        -- Row striping
        U.AddRowStripe(row, i)

        -- Highlight on hover
        local hl = row:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        U.SetSolidColor(hl, 1, 1, 1, 0.06)

        -- Status dot
        local dot = row:CreateTexture(nil, "ARTWORK")
        dot:SetSize(8, 8)
        dot:SetPoint("LEFT", row, "LEFT", COL_STATUS, 0)
        dot:SetTexture("Interface\\BUTTONS\\WHITE8X8")
        dot:SetVertexColor(0.5, 0.5, 0.5)

        -- Name
        local nameText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        nameText:SetPoint("LEFT", row, "LEFT", COL_NAME, 0)
        nameText:SetWidth(190)
        nameText:SetJustifyH("LEFT")

        -- Class/Spec
        local classText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        classText:SetPoint("LEFT", row, "LEFT", COL_CLASS, 0)
        classText:SetWidth(155)
        classText:SetJustifyH("LEFT")

        -- Issues
        local issueText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        issueText:SetPoint("LEFT", row, "LEFT", COL_ISSUES, 0)
        issueText:SetWidth(220)
        issueText:SetJustifyH("LEFT")

        -- Selection highlight (persistent, not just hover)
        local sel = row:CreateTexture(nil, "BACKGROUND", nil, 1)
        sel:SetAllPoints()
        U.SetSolidColor(sel, 0.3, 0.6, 1.0, 0.15)
        sel:Hide()

        row.dot       = dot
        row.nameText  = nameText
        row.classText = classText
        row.issueText = issueText
        row.selTex    = sel
        row:Hide()

        row:SetScript("OnClick", function()
            if row.playerKey then
                selectedKey = row.playerKey
                -- Update selection highlight on all rows
                for _, r in ipairs(rowFrames) do
                    if r.selTex then
                        if r.playerKey == selectedKey then
                            r.selTex:Show()
                        else
                            r.selTex:Hide()
                        end
                    end
                end
                RaidInspectorUIDetail.ShowPlayer(row.playerKey)
            end
        end)

        rowFrames[i] = row
    end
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

    -- Status dot
    local sc = U.StatusColor(status)
    row.dot:SetVertexColor(sc.r, sc.g, sc.b)

    -- Issues summary
    local summary = U.StatusSummary(record)
    row.issueText:SetText(summary)
    local ic = U.StatusColor(status)
    row.issueText:SetTextColor(ic.r, ic.g, ic.b)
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

    -- Sort: missing first, then wrong, then warn, then ok, then unscanned/offline
    local statusOrder = { missing=1, wrong=2, warn=3, ok=4, unscanned=5, offline=6, timeout=6 }
    table.sort(rowData, function(a, b)
        local ao = statusOrder[a.record.status] or 5
        local bo = statusOrder[b.record.status] or 5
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
    contentFrame:SetHeight(math.max(ROW_H * #visible, ROW_H))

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
    if countsText then
        countsText:SetText(string.format(L["FOOTER_COUNTS"],
            RaidInspectorData.PlayerCount(),
            RaidInspectorData.GetIssueCount(),
            failedCount))
    end

    -- Update selection highlight
    for _, r in ipairs(rowFrames) do
        if r.selTex then
            if r.playerKey and r.playerKey == selectedKey then
                r.selTex:Show()
            else
                r.selTex:Hide()
            end
        end
    end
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
