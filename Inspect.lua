-- Inspect.lua — Queue engine for inspecting all raid members
-- Manages NotifyInspect throttle, INSPECT_READY handling, timeout, and progress.

RaidInspectorInspect = {}
local I = RaidInspectorInspect

local THROTTLE_SEC = 1.2   -- min seconds between NotifyInspect calls
local TIMEOUT_SEC  = 3.0   -- seconds to wait for INSPECT_READY before skipping
local POLL_SEC     = 0.2   -- seconds between gear reads once data starts arriving
local SETTLE_SEC   = 0.6   -- gear counts as complete after this long without news
local GEAR_SEC     = 4.0   -- give up waiting for the remaining items after this

-- ── State ─────────────────────────────────────────────────────────────────────

local queue        = {}    -- ordered list of unit tokens: {"raid1", "raid2", ...}
local current      = 0     -- index of item currently being inspected
local isScanning   = false
local lastNotify   = 0     -- GetTime() of last NotifyInspect call
local reading      = nil   -- player whose gear is arriving, see OnInspectReady
local timeoutTimer = nil   -- C_Timer handle (or our fallback frame ticker)

-- ── Timer abstraction ─────────────────────────────────────────────────────────
-- C_Timer.After was backported to TBC Classic 2.5.x but we provide an OnUpdate
-- fallback just in case. The fallback reuses a single frame to avoid leaking
-- one frame per CallAfter invocation.

local tickerFrame      = nil   -- single reused frame for the OnUpdate fallback
local tickerTarget     = 0     -- absolute time() + seconds when callback fires
local tickerCallback   = nil   -- pending callback

local function CallAfter(seconds, fn)
    if C_Timer and C_Timer.After then
        C_Timer.After(seconds, fn)
    else
        -- Lazily create a single ticker frame
        if not tickerFrame then
            tickerFrame = CreateFrame("Frame")
            tickerFrame:SetScript("OnUpdate", function(self, dt)
                if tickerCallback and GetTime() >= tickerTarget then
                    local cb = tickerCallback
                    tickerCallback = nil
                    self:Hide()
                    cb()
                end
            end)
        end
        tickerCallback = fn
        tickerTarget   = GetTime() + seconds
        tickerFrame:Show()
    end
end

-- ── Timeout tracking ──────────────────────────────────────────────────────────

local timeoutFired = false

local function CancelTimeout()
    timeoutFired = true  -- mark stale so the pending timer is a no-op when it fires
end

local function SetTimeout(seconds, fn)
    timeoutFired = false
    local generation = {}  -- unique table reference per timeout
    local myGeneration = generation
    I._timeoutGeneration = generation

    CallAfter(seconds, function()
        -- Only fire if this is still the active timeout (not cancelled/replaced)
        if I._timeoutGeneration == myGeneration and not timeoutFired then
            fn()
        end
    end)
end

-- ── Public API ────────────────────────────────────────────────────────────────

function I.StartScan()
    if not IsInGroup() then return end

    I.StopScan()

    -- Build queue: all group members except self
    queue   = {}
    current = 1

    local inRaid = IsInRaid()
    local n = GetNumGroupMembers()
    for i = 1, n do
        local token = inRaid and ("raid" .. i) or ("party" .. i)
        if UnitExists(token) and not UnitIsUnit(token, "player") then
            table.insert(queue, token)
        end
    end

    -- Harvest self immediately — no NotifyInspect needed
    RaidInspectorData.HarvestSelf()

    isScanning = true
    lastNotify = 0

    RaidInspector.Fire("SCAN_UPDATED", 0, #queue)
    I.AdvanceQueue()
end

function I.StopScan()
    isScanning = false
    CancelTimeout()
    reading = nil
    queue   = {}
    current = 0
end

function I.IsScanning()
    return isScanning
end

function I.GetProgress()
    return math.max(0, current - 1), #queue
end

-- ── Rescan failed targets ──────────────────────────────────────────────────────
-- Re-inspect ONLY the players whose previous inspect timed out (out of range / no
-- response) and who are currently in the group and connected. Reuses the queue
-- engine, so it throttles and times out exactly like a full scan — but over a
-- handful of stragglers instead of the whole raid. Offline players are skipped:
-- walking closer can't fix a disconnect.
function I.RescanFailed()
    if not IsInGroup() then return end

    -- Names that previously timed out.
    local failedNames = {}
    for _, rec in pairs(RaidInspectorData.GetAllPlayers()) do
        if rec.status == "timeout" and rec.name then
            failedNames[rec.name] = true
        end
    end

    I.StopScan()

    -- Build a queue of currently-present, connected, previously-failed members.
    queue   = {}
    current = 1
    local inRaid = IsInRaid()
    local n = GetNumGroupMembers()
    for i = 1, n do
        local token = inRaid and ("raid" .. i) or ("party" .. i)
        if UnitExists(token)
            and not UnitIsUnit(token, "player")
            and UnitIsConnected(token) then
            local name = RaidInspectorData.FullName(token)
            if name and failedNames[name] then
                table.insert(queue, token)
            end
        end
    end

    if #queue == 0 then
        -- Nothing retryable right now — just refresh state.
        RaidInspector.Fire("SCAN_COMPLETE", RaidInspectorData.PlayerCount())
        return
    end

    isScanning = true
    lastNotify = 0
    RaidInspector.Fire("SCAN_UPDATED", 0, #queue)
    I.AdvanceQueue()
end

-- ── Queue advancement ─────────────────────────────────────────────────────────

function I.AdvanceQueue()
    if not isScanning then return end

    if current > #queue then
        -- All done
        isScanning = false
        CancelTimeout()
        local total = RaidInspectorData.PlayerCount()
        RaidInspector.Fire("SCAN_COMPLETE", total)
        return
    end

    local unit = queue[current]

    -- Skip offline players
    if not UnitIsConnected(unit) then
        local name = RaidInspectorData.FullName(unit)
        if name then
            RaidInspectorData.StoreOffline(name)
        end
        current = current + 1
        RaidInspector.Fire("SCAN_UPDATED", current - 1, #queue)
        I.AdvanceQueue()  -- immediate recursive advance (no throttle for offline)
        return
    end

    -- Throttle: ensure minimum time since last NotifyInspect
    local now = GetTime()
    local elapsed = now - lastNotify
    if elapsed < THROTTLE_SEC and lastNotify ~= 0 then
        CallAfter(THROTTLE_SEC - elapsed, I.AdvanceQueue)
        return
    end

    -- Start timeout watchdog before NotifyInspect
    local unitAtDispatch = unit
    SetTimeout(TIMEOUT_SEC, function()
        if isScanning and queue[current] == unitAtDispatch then
            local name = RaidInspectorData.FullName(unitAtDispatch)
            if name then
                RaidInspectorData.StoreTimeout(name)
            end
            current = current + 1
            RaidInspector.Fire("SCAN_UPDATED", current - 1, #queue)
            I.AdvanceQueue()
        end
    end)

    lastNotify = GetTime()
    NotifyInspect(unit)
end

-- ── Inspect single target ────────────────────────────────────────────────────
-- Inspect the current target (can be used outside of a group).

function I.InspectTarget()
    if not UnitExists("target") then
        print("|cfff28c38[TRI]|r No target selected.")
        return
    end
    if not UnitIsPlayer("target") then
        print("|cfff28c38[TRI]|r Target is not a player.")
        return
    end
    if UnitIsUnit("target", "player") then
        -- Just harvest self
        RaidInspectorData.HarvestSelf()
        RaidInspector.Fire("SCAN_UPDATED")
        RaidInspector.Fire("SCAN_COMPLETE", 1)
        return
    end
    if not CheckInteractDistance("target", 1) then
        print("|cfff28c38[TRI]|r Target is too far away to inspect.")
        return
    end

    I.StopScan()

    queue   = { "target" }
    current = 1
    isScanning = true
    lastNotify = GetTime()

    -- Start timeout watchdog
    SetTimeout(TIMEOUT_SEC, function()
        if isScanning and queue[current] == "target" then
            local name = RaidInspectorData.FullName("target")
            if name then
                RaidInspectorData.StoreTimeout(name)
            end
            isScanning = false
            RaidInspector.Fire("SCAN_UPDATED")
            print("|cfff28c38[TRI]|r Inspect timed out.")
        end
    end)

    NotifyInspect("target")
end

-- ── Inspect a specific player by name ─────────────────────────────────────────
-- Finds their unit token in the current group and inspects them.

function I.InspectByName(playerName)
    if not playerName then
        print("|cfff28c38[TRI]|r No player specified.")
        return
    end

    -- Check self
    if playerName == RaidInspectorData.FullName("player") then
        RaidInspectorData.HarvestSelf()
        RaidInspector.Fire("SCAN_UPDATED")
        print("|cfff28c38[TRI]|r Rescanned self.")
        return
    end

    -- Find unit token in group
    local unit = nil
    if IsInRaid() then
        for i = 1, GetNumGroupMembers() do
            local token = "raid" .. i
            local name = RaidInspectorData.FullName(token)
            if name == playerName then
                unit = token
                break
            end
        end
    elseif IsInGroup() then
        for i = 1, GetNumGroupMembers() - 1 do
            local token = "party" .. i
            local name = RaidInspectorData.FullName(token)
            if name == playerName then
                unit = token
                break
            end
        end
    end

    if not unit then
        print("|cfff28c38[TRI]|r " .. playerName .. " not found in group.")
        return
    end

    if not UnitIsConnected(unit) then
        RaidInspectorData.StoreOffline(playerName)
        RaidInspector.Fire("SCAN_UPDATED")
        print("|cfff28c38[TRI]|r " .. playerName .. " is offline.")
        return
    end

    I.StopScan()

    queue   = { unit }
    current = 1
    isScanning = true
    lastNotify = GetTime()

    SetTimeout(TIMEOUT_SEC, function()
        if isScanning and queue[current] == unit then
            RaidInspectorData.StoreTimeout(playerName)
            isScanning = false
            RaidInspector.Fire("SCAN_UPDATED")
            print("|cfff28c38[TRI]|r Rescan of " .. playerName .. " timed out.")
        end
    end)

    NotifyInspect(unit)
end

-- ── Reading gear ──────────────────────────────────────────────────────────────

local function FinishReading(complete)
    local r = reading
    reading = nil
    RaidInspectorData.StoreInspected(r.name, r.class, r.level, r.spec, r.links, complete)

    current = current + 1
    RaidInspector.Fire("SCAN_UPDATED", current - 1, #queue)

    -- Throttle before next inspect
    local elapsed = GetTime() - lastNotify
    CallAfter(math.max(0, THROTTLE_SEC - elapsed), I.AdvanceQueue)
end

local function PollGear(r)
    if reading ~= r then return end  -- scan stopped or restarted

    -- The target or roster changed: only what has arrived so far can be trusted
    local gone = UnitGUID(r.unit) ~= r.guid
    if not gone then
        local changed
        changed, r.unread, r.uncached = RaidInspectorData.ReadGear(r.unit, r.links)
        if changed then r.lastNews = GetTime() end
    end

    local now      = GetTime()
    local settled  = now - r.lastNews >= SETTLE_SEC
    local readable = not r.unread and next(r.links) ~= nil
    if settled and readable and not r.uncached then
        FinishReading(true)
    elseif gone or now - r.started >= GEAR_SEC then
        FinishReading(readable and settled)
    else
        CallAfter(POLL_SEC, function() PollGear(r) end)
    end
end

-- ── INSPECT_READY handler ─────────────────────────────────────────────────────
-- Called by RaidInspector.lua's OnEvent dispatch.
-- Argument: guid of the unit whose inspection data is now available.

function I.OnInspectReady(guid)
    if not isScanning then return end
    if current > #queue then return end

    local unit = queue[current]

    -- GUID validation: ignore stale events from units other than the current target
    if UnitGUID(unit) ~= guid then
        -- Could be a manual inspect by the user — just ignore and keep waiting
        return
    end

    -- One request answers with a burst of events while the items stream in.
    -- Talents are read only here: the game holds one inspected player's talents
    -- at a time, and another addon's inspect can replace them between events.
    local _, class = UnitClass(unit)
    local spec = RaidInspectorSpec.DetectFromInspect(class)
    if reading then
        reading.lastNews = GetTime()
        if spec.tab ~= 0 then reading.spec = spec end
        return
    end

    local name = RaidInspectorData.FullName(unit)
    if not name then return end  -- the timeout moves the scan on

    CancelTimeout()
    reading = {
        unit = unit, guid = guid, name = name, class = class,
        level = UnitLevel(unit), spec = spec, links = {},
        started = GetTime(), lastNews = GetTime(),
    }
    PollGear(reading)
end
