-- UI_Util.lua — Shared UI helpers: colors, slot names, status textures

RaidInspectorUIUtil = {}
local U = RaidInspectorUIUtil
local L = RaidInspectorL

-- ── Class colors ──────────────────────────────────────────────────────────────

function U.ClassColor(class)
    if RAID_CLASS_COLORS and RAID_CLASS_COLORS[class] then
        return RAID_CLASS_COLORS[class]
    end
    return { r=0.8, g=0.8, b=0.8 }  -- fallback gray
end

function U.ClassColorStr(class)
    local c = U.ClassColor(class)
    return string.format("|cff%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255)
end

-- ── Item quality colors ───────────────────────────────────────────────────────

local QUALITY_COLORS = {
    [0] = { r=0.62, g=0.62, b=0.62 },  -- Poor (gray)
    [1] = { r=1,    g=1,    b=1    },  -- Common (white)
    [2] = { r=0.12, g=1,    b=0    },  -- Uncommon (green)
    [3] = { r=0,    g=0.44, b=0.87 },  -- Rare (blue)
    [4] = { r=0.64, g=0.21, b=0.93 },  -- Epic (purple)
    [5] = { r=1,    g=0.50, b=0    },  -- Legendary (orange)
}

function U.QualityColor(quality)
    return QUALITY_COLORS[quality] or QUALITY_COLORS[1]
end

function U.QualityColorStr(quality)
    local c = U.QualityColor(quality)
    return string.format("|cff%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255)
end

-- ── Status colors ─────────────────────────────────────────────────────────────

U.STATUS_COLORS = {
    ok       = { r=0.36, g=0.80, b=0.45 },  -- green
    wrong    = { r=1,    g=0.72, b=0.25 },  -- amber
    missing  = { r=0.95, g=0.32, b=0.30 },  -- red
    unscanned= { r=0.45, g=0.47, b=0.52 },  -- gray
    offline  = { r=0.45, g=0.47, b=0.52 },  -- gray (can't fix — disconnected)
    timeout  = { r=0.50, g=0.66, b=0.86 },  -- blue (retryable — out of range)
}

function U.StatusColor(status)
    return U.STATUS_COLORS[status] or U.STATUS_COLORS.unscanned
end

function U.SetTextColor(fontString, r, g, b)
    fontString:SetTextColor(r, g, b)
end

local STATUS_LABELS = {
    ok        = L["STATUS_OK"],
    wrong     = L["STATUS_WRONG"],
    missing   = L["STATUS_MISSING"],
    unscanned = L["STATUS_UNSCANNED"],
    offline   = L["STATUS_OFFLINE"],
    timeout   = L["STATUS_TIMEOUT"],
}

function U.StatusLabel(status)
    return STATUS_LABELS[status] or L["STATUS_UNSCANNED"]
end

function U.SetStatusColor(fontString, status)
    local c = U.StatusColor(status)
    fontString:SetTextColor(c.r, c.g, c.b)
end

-- ── Status summary string ─────────────────────────────────────────────────────

function U.StatusSummary(record)
    if not record then return L["STATUS_UNSCANNED"] end
    local s = record.status

    if s == "offline" then return L["OFFLINE"] end
    if s == "timeout" then return L["TIMEOUT"] end
    if s == "unscanned" then return L["STATUS_UNSCANNED"] end
    if s == "ok" then return "" end

    local parts = {}
    if record.missingEnchants > 0 then
        table.insert(parts, string.format(L["MISSING_ENC"], record.missingEnchants))
    end
    if record.wrongEnchants > 0 then
        table.insert(parts, string.format(L["WRONG_ENC"], record.wrongEnchants))
    end
    return table.concat(parts, ", ")
end

-- ── Slot names ────────────────────────────────────────────────────────────────

function U.SlotName(slotId)
    return L["SLOT_" .. slotId] or ("Slot " .. slotId)
end

-- ── Theme ─────────────────────────────────────────────────────────────────────
-- Dark flat panels. Every window is built from the helpers below, so a colour
-- changed here changes everywhere. The colours are sampled from the Teräs guild
-- banner: crimson flags, ember glow, charred brown walls and warm steel.

U.COLORS = {
    accent   = { 0.72, 0.20, 0.16 },  -- crimson: fills, glows, selection
    ember    = { 0.95, 0.55, 0.22 },  -- captions, icons, highlighted text
    window   = { 0.090, 0.050, 0.042 },
    sidebar  = { 0.055, 0.028, 0.022 },
    card     = { 0.165, 0.092, 0.074 },
    control  = { 0.125, 0.066, 0.053 },
    line     = { 0.34, 0.20, 0.16 },
    text     = { 0.98, 0.94, 0.91 },
    muted    = { 0.76, 0.61, 0.54 },
    disabled = { 0.56, 0.43, 0.37 },
}
local C = U.COLORS

local MEDIA = "Interface\\AddOns\\RaidInspector\\Media\\"
local WHITE = "Interface\\BUTTONS\\WHITE8X8"

-- Overpass has Latin and Cyrillic glyphs. Korean and Chinese clients keep
-- the font their locale uses.
local CJK  = { koKR=true, zhCN=true, zhTW=true }
local FONT = CJK[GetLocale()] and STANDARD_TEXT_FONT or MEDIA .. "Overpass-SemiBold.ttf"

-- The game finds new font files only after a restart, so fall back until then
local function SetFont(region, size)
    local ok, found = pcall(region.SetFont, region, FONT, size, "")
    if not (ok and found) then
        region:SetFont(STANDARD_TEXT_FONT, size, "")
    end
end

function U.Text(parent, size, color, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    SetFont(fs, size or 13)
    fs:SetTextColor(unpack(color or C.text))
    fs:SetShadowColor(0, 0, 0, 0.8)
    fs:SetShadowOffset(1, -1)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)  -- one line, cut off with "..." when too long
    return fs
end

function U.Fill(parent, layer, color, alpha)
    local t = parent:CreateTexture(nil, layer or "BACKGROUND")
    t:SetTexture(WHITE)
    t:SetVertexColor(color[1], color[2], color[3], alpha or 1)
    return t
end

function U.Icon(parent, name, size, color)
    local t = parent:CreateTexture(nil, "ARTWORK")
    t:SetTexture(MEDIA .. name .. ".tga")
    t:SetSize(size, size)
    t:SetVertexColor(unpack(color or C.text))
    return t
end

-- Left-to-right fade between two alphas, and into a second colour if given
function U.Fade(parent, layer, color, fromAlpha, toAlpha, toColor)
    local t = parent:CreateTexture(nil, layer or "BACKGROUND")
    t:SetTexture(WHITE)
    local r, g, b = unpack(color)
    if t.SetGradient and CreateColor then
        local r2, g2, b2 = unpack(toColor or color)
        t:SetGradient("HORIZONTAL",
            CreateColor(r, g, b, fromAlpha), CreateColor(r2, g2, b2, toAlpha))
    else
        t:SetVertexColor(r, g, b, math.max(fromAlpha, toAlpha) / 2)
    end
    return t
end

-- 1px outline; returns a function that recolours it
function U.Outline(frame, color, alpha)
    local edges = {}
    for i, p in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" },
                         { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local t = U.Fill(frame, "BORDER", color, alpha)
        t:SetPoint(p[1])
        t:SetPoint(p[2])
        if i <= 2 then t:SetHeight(1) else t:SetWidth(1) end
        edges[i] = t
    end
    return function(newColor, newAlpha)
        for _, t in ipairs(edges) do
            t:SetVertexColor(newColor[1], newColor[2], newColor[3], newAlpha or 1)
        end
    end
end

-- Horizontal hairline across a frame, y counted down from its top
function U.Rule(parent, y, left, right)
    local t = U.Fill(parent, "ARTWORK", C.line, 0.7)
    t:SetHeight(1)
    t:SetPoint("TOPLEFT", left or 0, y)
    t:SetPoint("TOPRIGHT", -(right or 0), y)
    return t
end

function U.Tooltip(frame, getText)
    frame:SetScript("OnEnter", function(self)
        local text, hint = getText(self)
        if not text or text == "" then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(text, 1, 1, 1, 1, true)
        if hint then GameTooltip:AddLine(hint, C.ember[1], C.ember[2], C.ember[3], true) end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- ── Window ────────────────────────────────────────────────────────────────────

U.HEADER_H = 62

-- opts: name, width, height, kicker, title, strata, left (header indent past a sidebar)
function U.CreateWindow(opts)
    local f = CreateFrame("Frame", opts.name, UIParent)
    f:SetSize(opts.width, opts.height)
    f:SetFrameStrata(opts.strata or "MEDIUM")
    f:SetToplevel(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop",  f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    f:Hide()

    local left = opts.left or 0
    U.Fill(f, "BACKGROUND", C.window, 0.98):SetAllPoints()
    U.Outline(f, C.line, 1)

    -- Warm glow behind the header, accent line above and below it
    local glow = U.Fade(f, "BORDER", C.accent, 0.04, 0.30)
    glow:SetPoint("TOPLEFT", left, -1)
    glow:SetPoint("TOPRIGHT", -1, -1)
    glow:SetHeight(U.HEADER_H - 1)

    local top = U.Fade(f, "ARTWORK", C.accent, 1, 1, C.ember)
    top:SetPoint("TOPLEFT")
    top:SetPoint("TOPRIGHT")
    top:SetHeight(2)

    local under = U.Fade(f, "ARTWORK", C.ember, 0.8, 0, C.accent)
    under:SetPoint("TOPLEFT", left + 16, -U.HEADER_H)
    under:SetPoint("TOPRIGHT", -16, -U.HEADER_H)
    under:SetHeight(1)

    f.kicker = U.Text(f, 11, C.ember)
    f.kicker:SetPoint("TOPLEFT", left + 16, -13)
    f.kicker:SetText(opts.kicker or "")

    f.title = U.Text(f, 20, C.text)
    f.title:SetPoint("TOPLEFT", left + 16, -28)
    f.title:SetText(opts.title or "")

    local close = CreateFrame("Button", nil, f)
    close:SetSize(24, 24)
    close:SetPoint("TOPRIGHT", -12, -19)
    local x = U.Icon(close, "close", 16, C.muted)
    x:SetPoint("CENTER")
    close:SetScript("OnEnter", function() x:SetVertexColor(unpack(C.ember)) end)
    close:SetScript("OnLeave", function() x:SetVertexColor(unpack(C.muted)) end)
    close:SetScript("OnClick", function() f:Hide() end)
    f.closeBtn = close

    return f
end

-- ── Button ────────────────────────────────────────────────────────────────────
-- primary = filled with the accent, for the one main action of a window

function U.CreateButton(parent, text, width, height, primary, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, height or 26)

    local bg = U.Fill(b, "BACKGROUND", C.control)
    bg:SetAllPoints()
    local setOutline = U.Outline(b, C.line)

    local label = U.Text(b, 13, C.text, "CENTER")
    label:SetPoint("CENTER")
    label:SetText(text or "")
    b.label = label

    -- Not the button's built-in text: that stays blank when it is set before a
    -- bundled font has finished loading.
    function b:SetText(value) label:SetText(value) end

    local hovered = false
    local function Paint()
        local enabled = b:IsEnabled()
        if primary and enabled then
            bg:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 1)
            label:SetTextColor(unpack(C.text))
            setOutline(hovered and C.ember or C.accent)
        else
            local fill = (hovered and enabled) and C.card or C.control
            bg:SetVertexColor(fill[1], fill[2], fill[3], 1)
            label:SetTextColor(unpack(enabled and C.text or C.disabled))
            setOutline((hovered and enabled) and C.ember or C.line)
        end
    end
    b:SetScript("OnEnter",   function() hovered = true;  Paint() end)
    b:SetScript("OnLeave",   function() hovered = false; Paint() end)
    b:SetScript("OnEnable",  Paint)
    b:SetScript("OnDisable", Paint)
    b:SetScript("OnClick",   onClick)
    Paint()
    return b
end

-- Small square button holding only an icon
function U.CreateIconButton(parent, icon, size, onClick)
    local b = U.CreateButton(parent, "", size, size, false, onClick)
    U.Icon(b, icon, size - 8, C.text):SetPoint("CENTER")
    return b
end

-- ── Edit box ──────────────────────────────────────────────────────────────────

function U.StyleEditBox(editBox)
    SetFont(editBox, 13)
    editBox:SetTextColor(unpack(C.text))
    editBox:SetTextInsets(8, 8, 4, 4)
    editBox:SetAutoFocus(false)
end

-- ── Switch ────────────────────────────────────────────────────────────────────

function U.CreateSwitch(parent, text, onChange)
    local b = CreateFrame("Button", nil, parent)
    local label = U.Text(b, 13, C.text)
    label:SetPoint("LEFT")
    label:SetText(text)
    b:SetSize(label:GetStringWidth() + 42, 20)

    local track = U.Icon(b, "pill", 32, C.line)
    track:SetSize(32, 16)
    track:SetPoint("RIGHT")
    local knob = b:CreateTexture(nil, "OVERLAY")
    knob:SetTexture(MEDIA .. "circle.tga")
    knob:SetSize(12, 12)

    local checked = false
    function b:GetChecked() return checked end
    function b:SetChecked(value)
        checked = value and true or false
        track:SetVertexColor(unpack(checked and C.accent or C.line))
        knob:ClearAllPoints()
        knob:SetPoint("CENTER", track, checked and "RIGHT" or "LEFT", checked and -8 or 8, 0)
    end
    b:SetChecked(false)
    b:SetScript("OnClick", function()
        b:SetChecked(not checked)
        onChange(checked)
    end)
    return b
end

-- ── Menu and dropdown ─────────────────────────────────────────────────────────
-- items = { { text=, checked=, func= }, ... }. One menu frame serves them all.

local menu = nil
local MENU_ROW_H = 24

local function BuildMenu()
    -- Invisible full-screen button behind the menu: a click elsewhere closes it
    local catcher = CreateFrame("Button", nil, UIParent)
    catcher:SetAllPoints(UIParent)
    catcher:SetFrameStrata("FULLSCREEN_DIALOG")
    catcher:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    catcher:SetScript("OnClick", function() catcher:Hide() end)
    catcher:Hide()

    menu = CreateFrame("Frame", nil, catcher)
    menu:EnableMouse(true)
    menu:SetClampedToScreen(true)
    menu.catcher = catcher
    menu.rows    = {}
    U.Fill(menu, "BACKGROUND", C.sidebar):SetAllPoints()
    U.Outline(menu, C.line)
end

local function MenuRow(i)
    if menu.rows[i] then return menu.rows[i] end
    local row = CreateFrame("Button", nil, menu)
    row:SetHeight(MENU_ROW_H)
    row:SetPoint("TOPLEFT", 1, -4 - (i - 1) * MENU_ROW_H)
    row:SetPoint("TOPRIGHT", -1, -4 - (i - 1) * MENU_ROW_H)
    U.Fade(row, "HIGHLIGHT", C.accent, 0.30, 0):SetAllPoints()
    row.label = U.Text(row, 13)
    row.label:SetPoint("LEFT", 10, 0)
    row:SetScript("OnClick", function(self)
        menu.catcher:Hide()
        self.func()
    end)
    menu.rows[i] = row
    return row
end

-- Opens under `anchor`, or at the mouse when anchor is nil
function U.ShowMenu(items, anchor)
    if not menu then BuildMenu() end
    local width = anchor and anchor:GetWidth() or 0
    for i, item in ipairs(items) do
        local row = MenuRow(i)
        row.label:SetText(item.text)
        row.label:SetTextColor(unpack(item.checked and C.ember or C.text))
        row.func = item.func
        row:Show()
        width = math.max(width, row.label:GetStringWidth() + 24)
    end
    for i = #items + 1, #menu.rows do menu.rows[i]:Hide() end

    menu:SetSize(width, #items * MENU_ROW_H + 8)
    menu:ClearAllPoints()
    if anchor then
        menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    else
        local x, y = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    end
    menu.catcher:Show()
end

function U.CreateDropdown(parent, width, placeholder, getItems)
    local b = U.CreateButton(parent, placeholder, width, 26, false, function(self)
        local items = getItems()
        if #items > 0 then U.ShowMenu(items, self) end
    end)
    b.label:ClearAllPoints()
    b.label:SetPoint("LEFT", 10, 0)
    U.Icon(b, "chevron", 14, C.muted):SetPoint("RIGHT", -8, 0)
    return b
end

-- ── Scroll area ───────────────────────────────────────────────────────────────
-- Mouse wheel plus a slim draggable thumb. Anchor the returned ScrollFrame and
-- leave 10px free on its right for the thumb.

function U.CreateScroll(parent, child, step)
    local sf = CreateFrame("ScrollFrame", nil, parent)
    child:SetParent(sf)
    sf:SetScrollChild(child)
    sf:EnableMouseWheel(true)

    local rail = CreateFrame("Frame", nil, sf)
    rail:SetWidth(6)
    rail:SetPoint("TOPLEFT", sf, "TOPRIGHT", 4, 0)
    rail:SetPoint("BOTTOMLEFT", sf, "BOTTOMRIGHT", 4, 0)
    U.Fill(rail, "BACKGROUND", C.sidebar):SetAllPoints()

    local thumb = CreateFrame("Button", nil, rail)
    thumb:SetWidth(6)
    local fill = U.Fill(thumb, "ARTWORK", C.line)
    fill:SetAllPoints()

    local function Range() return sf:GetVerticalScrollRange() or 0 end

    local function Update()
        local range, height = Range(), sf:GetHeight()
        if range < 1 or height <= 0 then
            rail:Hide()
            return
        end
        rail:Show()
        local size = math.max(24, height * height / (height + range))
        thumb:SetHeight(size)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", rail, "TOP", 0, -(sf:GetVerticalScroll() / range) * (height - size))
    end

    local function ScrollTo(value)
        sf:SetVerticalScroll(math.max(0, math.min(Range(), value)))
        Update()
    end

    sf:SetScript("OnMouseWheel", function(_, delta) ScrollTo(sf:GetVerticalScroll() - delta * (step or 40)) end)
    sf:SetScript("OnScrollRangeChanged", function() ScrollTo(sf:GetVerticalScroll()) end)
    sf:SetScript("OnSizeChanged", Update)

    local function MouseY()
        local _, y = GetCursorPosition()
        return y / sf:GetEffectiveScale()
    end
    local function StopDrag()
        thumb:SetScript("OnUpdate", nil)
        fill:SetVertexColor(unpack(C.line))
    end
    thumb:SetScript("OnMouseDown", function()
        local startY, startScroll = MouseY(), sf:GetVerticalScroll()
        fill:SetVertexColor(unpack(C.accent))
        thumb:SetScript("OnUpdate", function()
            local travel = sf:GetHeight() - thumb:GetHeight()
            if travel > 0 then
                ScrollTo(startScroll + (startY - MouseY()) / travel * Range())
            end
        end)
    end)
    thumb:SetScript("OnMouseUp", StopDrag)
    thumb:SetScript("OnHide", StopDrag)

    Update()
    return sf
end

-- ── Table ─────────────────────────────────────────────────────────────────────

U.ROW_H = 26

-- columns = { { text=, x= }, ... }; draws the captions and the line under them
function U.TableHeader(parent, columns, y, left, right)
    for _, col in ipairs(columns) do
        local fs = U.Text(parent, 12, C.ember)
        fs:SetPoint("TOPLEFT", left + col.x, y)
        fs:SetText(col.text)
    end
    U.Rule(parent, y - 18, left, right)
end

-- Row background plus a coloured bar on its left edge (row.bar)
function U.StyleRow(row, index)
    U.Fill(row, "BACKGROUND", C.card, index % 2 == 1 and 0.75 or 0.35):SetAllPoints()
    row.bar = U.Fill(row, "ARTWORK", C.line)
    row.bar:SetPoint("TOPLEFT")
    row.bar:SetPoint("BOTTOMLEFT")
    row.bar:SetWidth(3)
end
