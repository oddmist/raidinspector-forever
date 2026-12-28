-- Locales.lua — All user-visible strings + global pub/sub hub
-- Loaded first so all other modules can call RaidInspector.On() at load time.

-- ── Global pub/sub hub ────────────────────────────────────────────────────────
-- Defined here (first loaded file) so UI_Main/UI_Detail can register listeners
-- at module load time, before RaidInspector.lua runs its full initialization.

RaidInspector = RaidInspector or {}

local listeners = {}

function RaidInspector.On(event, fn)
    listeners[event] = listeners[event] or {}
    table.insert(listeners[event], fn)
end

function RaidInspector.Fire(event, ...)
    if not listeners[event] then return end
    for _, fn in ipairs(listeners[event]) do
        fn(...)
    end
end

-- ── String constants ──────────────────────────────────────────────────────────

local L = {}
RaidInspectorL = L

L["SCAN"]               = "Scan"
L["STOP"]               = "Stop"
L["RESET"]              = "Reset"
L["TARGET"]             = "Target"
L["RESCAN"]             = "Rescan"
L["RESCAN_FAILED"]      = "Rescan Failed"
L["CLOSE"]              = "Close"
L["ISSUES_ONLY"]        = "Issues Only"

-- Strictness mode picker
L["MODE_LABEL"]         = "CHECK MODE"
L["MODE_PRESENCE"]      = "Presence"
L["MODE_RECOMMENDED"]   = "Recommended"
L["MODE_SWEAT"]         = "Sweat"
L["MODE_PRESENCE_TIP"]    = "Any enchant counts. Only missing enchants are flagged."
L["MODE_RECOMMENDED_TIP"] = "Accepts every decent enchant for the player's spec."
L["MODE_SWEAT_TIP"]       = "Only accepts the best enchants for the player's spec."

-- Window captions
L["BRAND_TOP"]          = "Ter\195\164s"
L["BRAND_BOTTOM"]       = "Raid Inspector"
L["GEAR_CHECK"]         = "GEAR CHECK"
L["RAID_OVERVIEW"]      = "Raid Overview"
L["TOOLS"]              = "TOOLS"
L["EMPTY_LIST"]         = "Nobody inspected yet. Press Scan to check your group."
L["EMPTY_FILTER"]       = "No gear issues found."

-- Footer counts: inspected · issues · out of range
L["FOOTER_COUNTS"]      = "%d inspected  ·  %d issues  ·  %d out of range"
L["SCANNING"]           = "Scanning %d/%d"
L["SCAN_COMPLETE"]      = "Scan complete — %d/%d players"
L["NOT_IN_RAID"]        = "You must be in a raid to scan."
L["NOT_IN_GROUP"]       = "You must be in a group to scan."
L["SCAN_STOPPED"]       = "Scan stopped."
L["DATA_CLEARED"]       = "All data cleared."

-- Column headers
L["COL_NAME"]           = "Name"
L["COL_CLASS_SPEC"]     = "Class / Spec"
L["COL_STATUS"]         = "Status"
L["COL_ISSUES"]         = "Issues"
L["COL_SLOT"]           = "Slot"
L["COL_ITEM"]           = "Item"
L["COL_ACTUAL"]         = "Actual"
L["COL_RECOMMENDED"]    = "Recommended"

-- Status labels
L["STATUS_OK"]          = "OK"
L["STATUS_MISSING"]     = "Missing"
L["STATUS_WRONG"]       = "Wrong"
L["STATUS_UNSCANNED"]   = "—"
L["STATUS_OFFLINE"]     = "Offline"
L["STATUS_TIMEOUT"]     = "Timeout"

-- Detail panel
L["DETAIL_SPEC"]        = "%s / %s (%d pts)"
L["DETAIL_SPEC_UNKNOWN"]= "%s / ???"
L["ADD_REC_HINT"]       = "Right-click to add this to the recommended enchants."
L["ENCHANT_MISSING"]    = "MISSING"
L["ENCHANT_NONE_REQ"]   = "—"
L["SCAN_FOR_REC"]       = "Scan first"

-- Summary in main list
L["MISSING_ENC"]        = "Missing enchants: %d"
L["WRONG_ENC"]          = "Bad enchants: %d"
L["OFFLINE"]            = "Offline"
L["TIMEOUT"]            = "Out of range"

-- Slot names
L["SLOT_1"]             = "Head"
L["SLOT_2"]             = "Neck"
L["SLOT_3"]             = "Shoulders"
L["SLOT_4"]             = "Shirt"
L["SLOT_5"]             = "Chest"
L["SLOT_6"]             = "Waist"
L["SLOT_7"]             = "Legs"
L["SLOT_8"]             = "Feet"
L["SLOT_9"]             = "Wrists"
L["SLOT_10"]            = "Hands"
L["SLOT_11"]            = "Finger 1"
L["SLOT_12"]            = "Finger 2"
L["SLOT_13"]            = "Trinket 1"
L["SLOT_14"]            = "Trinket 2"
L["SLOT_15"]            = "Back"
L["SLOT_16"]            = "Main Hand"
L["SLOT_17"]            = "Off Hand"
L["SLOT_18"]            = "Ranged"
L["SLOT_19"]            = "Tabard"

-- Editor
L["EDITOR_TITLE"]        = "Enchant Editor"
L["EDITOR_HINT"]         = "Pick a class and a spec to see their enchants."
L["SELECT_CLASS"]        = "Select Class"
L["SELECT_SPEC"]         = "Select Spec"
L["CONTEXT_ADD_REC"]     = "Add \"%s\" to recommended"
L["ADD"]                 = "Add"
L["REMOVE"]              = "Remove"
L["ENCHANT_ID"]          = "Enchant ID"
L["NO_OVERRIDES"]        = "No custom overrides"
L["OVERRIDE_ADDED"]      = "Added enchant %s to recommended for %s %s %s."
L["HARDCODED"]           = "Default"
L["CUSTOM"]              = "Custom"

-- Import/Export
L["IMPORT"]              = "Import"
L["EXPORT"]              = "Export"
L["IMPORT_EXPORT"]       = "Import / Export"
L["IMPORT_SUCCESS"]      = "Imported %d enchant overrides."
L["IMPORT_FAILED"]       = "Import failed: invalid data."
L["EXPORT_INSTRUCTIONS"] = "Copy the text below (Ctrl+A, Ctrl+C):"
L["IMPORT_INSTRUCTIONS"] = "Paste import string below and click Import:"
L["CLEAR"]               = "Clear"

-- Broadcast
L["WHISPER"]            = "Whisper"
L["ANNOUNCE"]           = "Announce"
L["WHISPER_SENT"]       = "Whispered %d players about gear issues."
L["ANNOUNCE_SENT"]      = "Announced gear check results to raid."
L["NO_ISSUES_FOUND"]    = "No gear issues found."
L["CONFIRM_ANNOUNCE"]   = "Post gear check results to raid chat?"
L["YES"]                = "Yes"
L["NO"]                 = "No"
L["WHISPER_PREFIX"]     = "[TRI]"
L["ANNOUNCE_HEADER"]    = "[TRI] Gear check results:"
L["ANNOUNCE_LINE"]      = "[TRI] %s: %s"
L["MSG_MISSING_ENC"]    = "Missing enchants: %s"
L["MSG_WRONG_ENC"]      = "Wrong enchants: %s"
