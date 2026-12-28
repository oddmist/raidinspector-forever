-- BiS.lua — Decent and best enchants per class+spec for WoW Forever
-- Enchant IDs are SpellItemEnchantment effect IDs as they appear in item links.
-- These are NOT spell IDs — they come from the enchantId field of
-- |Hitem:itemID:enchantId:gem1:gem2:gem3:gem4:...|h
--
-- IDs and stats checked against the game data of build 1.60.1.71619.
-- To update for a new phase: add/change IDs in the tables below.
-- ids = list of ACCEPTABLE enchant effect IDs (any match = correct)

RaidInspectorBiS = {}
local B = RaidInspectorBiS

-- ── Enchant Effect IDs (SpellItemEnchantment) ────────────────────────────────
-- One ID can sit on several slots (1887 is +7 Agility on bracers, gloves and
-- boots), so most constants are named after the stat instead of the slot.
-- An item holds one permanent enhancement: an arcanum, an armor kit and an
-- enchant on the same piece replace each other.
local ENC = {
    -- Arcanums (head and legs)
    ARCANUM_RAPIDITY     = 2543,  -- +1% attack speed, does nothing for spells (Dire Maul East)
    ARCANUM_FOCUS        = 2544,  -- +8 spell power (Dire Maul West)
    ARCANUM_PROTECTION   = 2545,  -- +1% dodge (Dire Maul North)
    VORACITY_STR         = 1506,  -- +8 (Lesser Arcanums, Burning Steppes)
    VORACITY_STA         = 1507,
    VORACITY_AGI         = 1508,
    VORACITY_INT         = 1509,
    VORACITY_SPI         = 1510,
    RUMINATION           = 1483,  -- +150 mana
    CONSTITUTION         = 1503,  -- +150 health
    TENACITY             = 1504,  -- +125 armor
    RESILIENCE           = 1505,  -- +20 fire resistance

    -- Armor kits (chest, legs, hands, feet)
    KIT_THICK            = 8487,  -- +4 Stamina, +32 armor
    KIT_THICK_MYSTIC     = 8489,  -- +5 spell power, +32 armor
    KIT_THICK_FORCEFUL   = 8488,  -- +8 attack power, +32 armor
    KIT_RUGGED           = 8490,  -- +5 Stamina, +40 armor
    KIT_RUGGED_MYSTIC    = 8492,  -- +6 spell power, +40 armor
    KIT_RUGGED_FORCEFUL  = 8491,  -- +10 attack power, +40 armor
    KIT_WILD_LEATHER     = 8719,  -- +10 Stamina, +4 Defense

    -- Strength
    STR_5                = 856,   -- neck, bracer
    STR_7                = 927,   -- bracer, gloves
    STR_9                = 1885,  -- bracer
    STR_10               = 8207,  -- gloves
    STR_15               = 2563,  -- gloves, weapon
    STR_25_2H            = 8215,

    -- Agility
    AGI_3_MINOR          = 247,   -- cloak
    AGI_3_LESSER         = 849,   -- cloak
    AGI_5                = 904,   -- neck, bracer, boots
    AGI_5_CLOAK          = 7667,
    AGI_7                = 1887,  -- bracer, gloves, boots
    AGI_9                = 7656,  -- bracer
    AGI_10               = 8206,  -- gloves
    AGI_15               = 2564,  -- weapon (and AQ gloves later)
    AGI_25_2H            = 2646,

    -- Stamina
    STA_7                = 929,   -- bracer, boots, shield
    STA_8                = 908,   -- chest
    STA_9                = 1886,  -- bracer, shield
    STA_10               = 1892,  -- chest
    STA_12               = 7663,  -- shield

    -- Intellect, Spirit, mana
    INT_8                = 913,   -- chest
    INT_9                = 1901,  -- bracer
    INT_9_OFFHAND        = 7659,
    INT_10               = 1893,  -- chest
    INT_22               = 2568,  -- weapon
    SPI_5                = 851,   -- boots
    SPI_9_SHIELD         = 1890,
    SPI_12_OFFHAND       = 7660,
    SPI_22               = 2567,  -- weapon
    WISDOM_OFFHAND       = 7661,  -- +6 Intellect, +5 Spirit
    MP5_4                = 2565,  -- bracer

    -- All stats (chest)
    STATS_3              = 928,
    STATS_4              = 1891,

    -- Spell power and healing
    SP_6                 = 8218,  -- neck
    SP_16                = 7665,  -- bracer
    SP_30                = 2504,  -- weapon
    SP_55_2H             = 8211,
    SPELLBLASTING_2H     = 7662,  -- +65 spell power
    ARCANE_POWER         = 7647,  -- gloves, +20 arcane damage
    HOLY_POWER           = 7646,  -- gloves, +20 holy damage
    NATURAL_POWER        = 8213,  -- gloves, +20 nature damage
    WINTERS_MIGHT        = 2443,  -- weapon, +15 frost damage
    HEAL_11              = 8219,  -- neck, +11 healing / +4 spell damage
    HEAL_16              = 8209,  -- bracer, +16 / +6
    HEAL_24              = 2566,  -- bracer, +24 / +8
    HEAL_55              = 2505,  -- weapon, +55 / +19
    HEAL_100_2H          = 8212,  -- +100 / +34

    -- Defense, armor, resistance
    DEF_5                = 925,   -- neck, bracer
    DEF_7                = 923,   -- bracer
    DEF_9                = 8214,  -- bracer
    ARMOR_60             = 884,   -- cloak
    ARMOR_70             = 1889,  -- cloak
    ALL_RES_3            = 903,   -- cloak
    ALL_RES_5            = 1888,  -- cloak
    FIRE_RES_12          = 2463,  -- cloak
    FIRE_RES_15          = 2619,  -- cloak
    NATURE_RES_15        = 2620,  -- cloak

    -- Haste and movement
    HASTE_1              = 931,   -- gloves, +1% attack and casting speed
    MINOR_SPEED          = 911,   -- boots, +4% run speed
    SPEED                = 8737,  -- boots, +8% run speed

    -- Weapon procs and damage
    CRUSADER             = 1900,
    FIERY                = 803,
    REVELATION           = 8217,  -- crit chance after a spell that does not crit
    INSIGHT              = 8216,  -- Spirit proc on spell cast
    RECOVERY             = 8721,  -- heals 5% of max health on parry or dodge
    STRIKING_5           = 1897,  -- +5 weapon damage
    IMPACT_9_2H          = 1896,  -- +9 weapon damage
    COUNTERWEIGHT_2H     = 34,    -- +3% attack speed

    -- Shield
    BLOCK_2              = 863,   -- +2% block
    SHIELD_CRIT          = 7664,  -- +1% melee and spell crit
    THORIUM_SPIKE        = 1704,

    -- Scopes
    SCOPE_DEADLY         = 663,   -- +5 damage
    SCOPE_SNIPER         = 664,   -- +7 damage
    SCOPE_CRIT           = 8720,  -- SAF-T Ultra Precision Scope, +2% crit

    -- Later phases (Molten Core, Zul'Gurub, Ahn'Qiraj). Nobody can have these
    -- yet. They sit in the ids so an upgrade is never called wrong once a raid
    -- opens, but the names below leave them out so nobody is sent after them.
    -- Shoulder enchants arrive then too: see ENCHANT_REQUIRED_SLOTS in Rules.lua.
    ZG_WARRIOR           = 2583,  -- head and legs, one per class
    ZG_PALADIN           = 2584,
    ZG_ROGUE             = 2585,
    ZG_HUNTER            = 2586,
    ZG_SHAMAN            = 2587,
    ZG_MAGE              = 2588,
    ZG_WARLOCK           = 2589,
    ZG_PRIEST            = 2590,
    ZG_DRUID             = 2591,
    KIT_CORE             = 2503,  -- +3 Defense
    THREAT               = 2613,  -- gloves
    SHADOW_POWER         = 2614,  -- gloves
    FROST_POWER          = 2615,  -- gloves
    FIRE_POWER           = 2616,  -- gloves
    HEAL_35              = 2617,  -- gloves
    SUBTLETY             = 2621,  -- cloak
    DODGE                = 2622,  -- cloak
    SCOPE_BIZNICKS       = 2523,  -- +3% hit
}

-- ── Gem Color IDs ─────────────────────────────────────────────────────────────
-- Maps TBC gem item IDs → socket color category
-- Used to validate whether a socketed gem matches the spec recommendation.
-- Note: Prismatic gems (Nightmare Tear, etc.) satisfy any socket color.

B.GEM_COLORS = {
    -- Meta gems
    [25896] = "META",  -- Relentless Earthstorm Diamond
    [25901] = "META",  -- Brute Force Meta
    [25890] = "META",  -- Mystical Skyfire Diamond
    [32409] = "META",  -- Swift Skyfire Diamond
    [32410] = "META",  -- Ember Skyfire Diamond
    [32411] = "META",  -- Chaotic Skyfire Diamond (caster)
    [32412] = "META",  -- Thundering Skyfire Diamond
    [34220] = "META",  -- Destructive Skyfire Diamond
    [34222] = "META",  -- Insightful Earthstorm Diamond (healer mana)

    -- Red gems (strength/agility/spell dmg/crit)
    [24027] = "RED",   -- Bold Living Ruby (+8 str)
    [24030] = "RED",   -- Subtle Living Ruby (dodge)
    [24031] = "RED",   -- Flashing Living Ruby (parry)
    [24032] = "RED",   -- Bright Living Ruby (AP)
    [28363] = "RED",   -- Bold Stone of Blades (engineering gem, +8 str)
    [24036] = "RED",   -- Teardrop Living Ruby (+18 healing)
    [24037] = "RED",   -- Runed Living Ruby (+9 spell dmg)
    [24038] = "RED",   -- Crimson Spinel (+9 str, phase 3+)

    -- Blue gems (stamina/intellect/mp5/spell pen)
    [24047] = "BLUE",  -- Sparkling Star of Elune (+9 mp5)
    [24048] = "BLUE",  -- Solid Star of Elune (+12 sta)
    [24050] = "BLUE",  -- Lustrous Star of Elune (mp5)
    [24051] = "BLUE",  -- Stormy Star of Elune (spell pen)
    [24054] = "BLUE",  -- Royal Nightseye (+9 healing / +2 mp5)
    [32193] = "BLUE",  -- Solid Empyrean Sapphire (+12 sta, phase 3+)

    -- Yellow gems (hit/spell hit/haste/resilience)
    [24057] = "YELLOW", -- Rigid Dawnstone (+8 hit)
    [24058] = "YELLOW", -- Smooth Dawnstone (+8 crit)
    [24059] = "YELLOW", -- Gleaming Dawnstone (+8 crit)
    [24060] = "YELLOW", -- Thick Dawnstone (+6 def)
    [24061] = "YELLOW", -- Mystic Dawnstone (resilience)
    [24062] = "YELLOW", -- Brilliant Dawnstone (+8 int)
    [32196] = "YELLOW", -- Brilliant Lionseye (+8 int, phase 3+)
    [32212] = "YELLOW", -- Rigid Lionseye (+8 hit, phase 3+)

    -- Orange gems (str+hit, AP+crit, etc.) — satisfy red or yellow sockets
    [24065] = "ORANGE", -- Inscribed Noble Topaz (+5 str / +4 crit)
    [24066] = "ORANGE", -- Potent Noble Topaz (+5 spell dmg / +4 crit)
    [24067] = "ORANGE", -- Glinting Noble Topaz (+5 agi / +4 hit)
    [24068] = "ORANGE", -- Reckless Noble Topaz (+5 spell dmg / +3 haste)
    [24069] = "ORANGE", -- Veiled Noble Topaz (+5 spell dmg / +4 hit)

    -- Purple gems (str+sta, spell+sta, etc.) — satisfy red or blue sockets
    [24071] = "PURPLE", -- Shifting Nightseye (+4 str / +6 sta)
    [24072] = "PURPLE", -- Balanced Nightseye (AP+sta)
    [24073] = "PURPLE", -- Glowing Nightseye (+5 spell dmg / +6 sta)
    [24074] = "PURPLE", -- Infused Nightseye (healing+mp5)

    -- Green gems — satisfy yellow or blue sockets
    [24077] = "GREEN",  -- Dazzling Talasite (+4 int / +2 mp5)
    [24078] = "GREEN",  -- Jagged Talasite (+6 crit / +6 sta)
    [24079] = "GREEN",  -- Radiant Talasite (spell pen+mp5)
    [24080] = "GREEN",  -- Enduring Talasite (def+sta)
    [24081] = "GREEN",  -- Steady Talasite (hit+sta)
    [24082] = "GREEN",  -- Turbid Talasite (spell pen+sta)

    -- Prismatic — satisfies any socket color
    [25897] = "PRISMATIC",  -- Nightmare Tear (+2 all stats? verify)
}

-- Helper: does this gem satisfy a socket of the given color?
function B.GemSatisfiesSocket(gemId, socketColor)
    local gemColor = B.GEM_COLORS[gemId]
    if not gemColor then return false end
    if gemColor == "PRISMATIC" then return true end
    if socketColor == "META" then return gemColor == "META" end
    -- Orange satisfies RED or YELLOW; Purple satisfies RED or BLUE; Green satisfies YELLOW or BLUE
    if gemColor == "ORANGE" then return socketColor == "RED"    or socketColor == "YELLOW" end
    if gemColor == "PURPLE" then return socketColor == "RED"    or socketColor == "BLUE"   end
    if gemColor == "GREEN"  then return socketColor == "YELLOW" or socketColor == "BLUE"   end
    return gemColor == socketColor
end

-- ── Helpers ───────────────────────────────────────────────────────────────────

-- Copy of a slot table with some slots replaced
local function Extend(base, changes)
    local result = {}
    for slotId, entry in pairs(base)    do result[slotId] = entry end
    for slotId, entry in pairs(changes) do result[slotId] = entry end
    return result
end

-- Copy of an entry that accepts more ids under the same name
local function Also(entry, ...)
    local ids = {}
    for _, id in ipairs(entry.ids) do ids[#ids + 1] = id end
    for _, id in ipairs({ ... })   do ids[#ids + 1] = id end
    return { ids = ids, name = entry.name }
end

-- ── Decent Enchant Database ───────────────────────────────────────────────────
-- Structure: B.ENCHANTS[class][specTab][slotId] = { ids={...}, name="..." }
-- specTab: 1/2/3 matching Spec.TAB_NAMES order
-- ids: list of acceptable enchant effect IDs (any match = passes)
--
-- What counts as decent: the best options for the spec plus the next rank down,
-- e.g. +7 where +9 exists, or a Thick kit where a Rugged one exists.
-- Forceful kits are left out for gloves (bears aside), where a trainer-taught
-- stat enchant beats them.

B.ENCHANTS = {}

-- ── Shared role pools ─────────────────────────────────────────────────────────

-- Strength melee. Warriors use it as is; Retribution and Enhancement extend it.
local melee = {
    [1]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_STR, ENC.VORACITY_AGI}, name="Arcanum of Rapidity / Voracity (Str, Agi)" },
    [2]  = { ids={ENC.STR_5, ENC.AGI_5}, name="+5 Strength / +5 Agility" },
    [5]  = { ids={ENC.STATS_4, ENC.STATS_3, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL}, name="+4 Stats / +3 Stats / Forceful Rugged or Thick Kit" },
    [7]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_STR, ENC.VORACITY_AGI, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL}, name="Arcanum of Rapidity / Voracity (Str, Agi) / Forceful Rugged or Thick Kit" },
    [8]  = { ids={ENC.SPEED, ENC.AGI_7, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL, ENC.AGI_5, ENC.MINOR_SPEED}, name="Speed / +7 Agility / Forceful Rugged or Thick Kit / +5 Agility / Minor Speed" },
    [9]  = { ids={ENC.STR_9, ENC.STR_7, ENC.AGI_9, ENC.AGI_7}, name="+9 or +7 Strength / +9 or +7 Agility" },
    [10] = { ids={ENC.STR_15, ENC.STR_10, ENC.AGI_10, ENC.HASTE_1, ENC.AGI_15}, name="+15 or +10 Strength / +10 Agility / Minor Haste" },
    [15] = { ids={ENC.AGI_5_CLOAK, ENC.AGI_3_LESSER, ENC.AGI_3_MINOR, ENC.SUBTLETY}, name="+5 Agility / +3 Agility" },
    [16] = { ids={ENC.CRUSADER, ENC.STR_25_2H, ENC.AGI_25_2H, ENC.FIERY, ENC.STR_15, ENC.AGI_15, ENC.STRIKING_5, ENC.IMPACT_9_2H, ENC.COUNTERWEIGHT_2H}, name="Crusader / +25 Str or Agi (2H) / Fiery / +15 Str or Agi / Superior Striking or Impact / Counterweight (2H)" },
    [17] = { ids={ENC.CRUSADER, ENC.FIERY, ENC.STR_15, ENC.AGI_15, ENC.STRIKING_5, ENC.SHIELD_CRIT, ENC.STA_12, ENC.STA_9, ENC.STA_7}, name="Crusader / +15 Str or Agi / Fiery / Superior Striking / Shield: Critical Strike, +7 to +12 Stamina" },
}

-- Cloaks have no caster or healer stat, so any armor or resistance one is fine.
local casterCloak = { ids={ENC.ALL_RES_5, ENC.ARMOR_70, ENC.ALL_RES_3, ENC.ARMOR_60, ENC.FIRE_RES_15, ENC.FIRE_RES_12, ENC.NATURE_RES_15, ENC.SUBTLETY}, name="+5 or +3 All Resistances / +70 or +60 Armor / Fire or Nature Resistance" }

local caster = {
    [1]  = { ids={ENC.ARCANUM_FOCUS, ENC.VORACITY_INT, ENC.RUMINATION}, name="Arcanum of Focus / Voracity (Int) / Rumination" },
    [2]  = { ids={ENC.SP_6}, name="+6 Spell Power" },
    [5]  = { ids={ENC.KIT_RUGGED_MYSTIC, ENC.INT_10, ENC.KIT_THICK_MYSTIC, ENC.STATS_4, ENC.INT_8}, name="Mystic Rugged Kit / +10 Intellect / Mystic Thick Kit / +4 Stats / +8 Intellect" },
    [7]  = { ids={ENC.ARCANUM_FOCUS, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_THICK_MYSTIC, ENC.VORACITY_INT, ENC.RUMINATION}, name="Arcanum of Focus / Mystic Rugged or Thick Kit / Voracity (Int) / Rumination" },
    [8]  = { ids={ENC.KIT_RUGGED_MYSTIC, ENC.SPEED, ENC.KIT_THICK_MYSTIC, ENC.MINOR_SPEED, ENC.STA_7}, name="Mystic Rugged Kit / Speed / Mystic Thick Kit / Minor Speed / +7 Stamina" },
    [9]  = { ids={ENC.SP_16, ENC.INT_9}, name="+16 Spell Power / +9 Intellect" },
    [10] = { ids={ENC.KIT_RUGGED_MYSTIC, ENC.HASTE_1, ENC.KIT_THICK_MYSTIC}, name="Mystic Rugged Kit / Minor Haste / Mystic Thick Kit" },
    [15] = casterCloak,
    [16] = { ids={ENC.SPELLBLASTING_2H, ENC.REVELATION, ENC.SP_30, ENC.SP_55_2H, ENC.INT_22}, name="Spellblasting (2H) / Revelation / +30 Spell Power / +55 Spell Power (2H) / +22 Intellect" },
    [17] = { ids={ENC.WISDOM_OFFHAND, ENC.INT_9_OFFHAND, ENC.SPI_12_OFFHAND}, name="Wisdom / +9 Intellect / +12 Spirit" },
}

local healer = {
    [1]  = { ids={ENC.ARCANUM_FOCUS, ENC.VORACITY_SPI, ENC.VORACITY_INT, ENC.RUMINATION}, name="Arcanum of Focus / Voracity (Spi, Int) / Rumination" },
    [2]  = { ids={ENC.HEAL_11, ENC.SP_6}, name="+11 Healing / +6 Spell Power" },
    [5]  = { ids={ENC.INT_10, ENC.STATS_4, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_THICK_MYSTIC, ENC.INT_8}, name="+10 Intellect / +4 Stats / Mystic Rugged or Thick Kit / +8 Intellect" },
    [7]  = { ids={ENC.ARCANUM_FOCUS, ENC.VORACITY_SPI, ENC.VORACITY_INT, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_THICK_MYSTIC, ENC.RUMINATION}, name="Arcanum of Focus / Voracity (Spi, Int) / Mystic Rugged or Thick Kit / Rumination" },
    [8]  = { ids={ENC.KIT_RUGGED_MYSTIC, ENC.SPEED, ENC.KIT_THICK_MYSTIC, ENC.MINOR_SPEED, ENC.STA_7, ENC.SPI_5}, name="Mystic Rugged Kit / Speed / Mystic Thick Kit / Minor Speed / +7 Stamina / +5 Spirit" },
    [9]  = { ids={ENC.HEAL_24, ENC.HEAL_16, ENC.SP_16, ENC.MP5_4}, name="+24 or +16 Healing / +16 Spell Power / +4 Mana per 5" },
    [10] = { ids={ENC.KIT_RUGGED_MYSTIC, ENC.HASTE_1, ENC.KIT_THICK_MYSTIC, ENC.HEAL_35}, name="Mystic Rugged Kit / Minor Haste / Mystic Thick Kit" },
    [15] = casterCloak,
    [16] = { ids={ENC.INSIGHT, ENC.HEAL_100_2H, ENC.HEAL_55, ENC.REVELATION, ENC.SP_30, ENC.SPELLBLASTING_2H, ENC.SP_55_2H, ENC.INT_22, ENC.SPI_22}, name="Insight / +100 Healing (2H) / +55 Healing / Revelation / Spell Power / +22 Intellect or Spirit" },
    [17] = { ids={ENC.WISDOM_OFFHAND, ENC.SPI_12_OFFHAND, ENC.INT_9_OFFHAND}, name="Wisdom / +12 Spirit / +9 Intellect" },
}

-- Covers mitigation and threat sets
local tank = {
    [1]  = { ids={ENC.ARCANUM_PROTECTION, ENC.CONSTITUTION, ENC.VORACITY_STA, ENC.VORACITY_AGI, ENC.VORACITY_STR, ENC.TENACITY, ENC.RESILIENCE}, name="Arcanum of Protection / Constitution / Voracity (Sta, Agi, Str) / Tenacity / Resilience" },
    [2]  = { ids={ENC.DEF_5, ENC.AGI_5, ENC.STR_5}, name="+5 Defense / +5 Agility / +5 Strength" },
    [5]  = { ids={ENC.KIT_WILD_LEATHER, ENC.STATS_4, ENC.STA_10, ENC.KIT_RUGGED, ENC.STA_8, ENC.STATS_3, ENC.KIT_THICK, ENC.KIT_CORE}, name="Wild Leather Kit / +4 Stats / +10 Stamina / Rugged Kit / +8 Stamina / +3 Stats / Thick Kit" },
    [7]  = { ids={ENC.ARCANUM_PROTECTION, ENC.CONSTITUTION, ENC.KIT_WILD_LEATHER, ENC.VORACITY_STA, ENC.VORACITY_AGI, ENC.VORACITY_STR, ENC.KIT_RUGGED, ENC.KIT_THICK, ENC.TENACITY, ENC.RESILIENCE, ENC.KIT_CORE}, name="Arcanum of Protection / Constitution / Wild Leather Kit / Voracity (Sta, Agi, Str) / Rugged or Thick Kit / Tenacity / Resilience" },
    [8]  = { ids={ENC.KIT_WILD_LEATHER, ENC.STA_7, ENC.AGI_7, ENC.KIT_RUGGED, ENC.SPEED, ENC.KIT_THICK, ENC.MINOR_SPEED, ENC.KIT_CORE}, name="Wild Leather Kit / +7 Stamina / +7 Agility / Rugged Kit / Speed / Thick Kit / Minor Speed" },
    [9]  = { ids={ENC.DEF_9, ENC.STA_9, ENC.AGI_9, ENC.STR_9, ENC.DEF_7, ENC.STA_7, ENC.AGI_7}, name="+9 or +7 Defense / +9 or +7 Stamina / +9 or +7 Agility / +9 Strength" },
    [10] = { ids={ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED, ENC.AGI_10, ENC.STR_15, ENC.STR_10, ENC.HASTE_1, ENC.AGI_7, ENC.KIT_THICK, ENC.THREAT, ENC.AGI_15, ENC.KIT_CORE}, name="Wild Leather Kit / Rugged Kit / +10 Agility / +15 or +10 Strength / Minor Haste / +7 Agility / Thick Kit" },
    [15] = { ids={ENC.AGI_5_CLOAK, ENC.ARMOR_70, ENC.ARMOR_60, ENC.ALL_RES_5, ENC.FIRE_RES_15, ENC.FIRE_RES_12, ENC.NATURE_RES_15, ENC.DODGE}, name="+5 Agility / +70 or +60 Armor / +5 All Resistances / Fire or Nature Resistance" },
    [16] = { ids={ENC.CRUSADER, ENC.AGI_15, ENC.STR_15, ENC.FIERY, ENC.RECOVERY}, name="Crusader / +15 Agility / +15 Strength / Fiery / Recovery" },
    [17] = { ids={ENC.STA_12, ENC.STA_9, ENC.BLOCK_2, ENC.THORIUM_SPIKE, ENC.SHIELD_CRIT, ENC.STA_7}, name="+12 or +9 Stamina / +2% Block / Thorium Spike / Critical Strike / +7 Stamina" },
}

-- Shield or held off-hand for Holy, Elemental and Restoration
local spellShield = { ids={ENC.SHIELD_CRIT, ENC.STA_12, ENC.STA_9, ENC.SPI_9_SHIELD, ENC.WISDOM_OFFHAND, ENC.INT_9_OFFHAND, ENC.SPI_12_OFFHAND}, name="Shield: Critical Strike, +12 or +9 Stamina, +9 Spirit / Off-hand: Wisdom, +9 Intellect, +12 Spirit" }

-- ── WARRIOR ───────────────────────────────────────────────────────────────────
-- Tab 1=Arms, Tab 2=Fury, Tab 3=Protection
B.ENCHANTS["WARRIOR"] = {
    [1] = melee,
    [2] = melee,
    [3] = Extend(tank, {
        [1]  = Also(tank[1], ENC.ZG_WARRIOR),
        [7]  = Also(tank[7], ENC.ZG_WARRIOR),
        [17] = { ids={ENC.STA_12, ENC.STA_9, ENC.BLOCK_2, ENC.THORIUM_SPIKE, ENC.SHIELD_CRIT, ENC.STA_7, ENC.CRUSADER, ENC.AGI_15, ENC.STR_15, ENC.FIERY}, name="Shield: +12 or +9 Stamina, +2% Block, Thorium Spike, Critical Strike, +7 Stamina / Weapon: as main hand" },
    }),
}

-- ── PALADIN ───────────────────────────────────────────────────────────────────
-- Tab 1=Holy, Tab 2=Protection, Tab 3=Retribution
B.ENCHANTS["PALADIN"] = {
    [1] = Extend(healer, {
        [1]  = Also(healer[1], ENC.ZG_PALADIN),
        [7]  = Also(healer[7], ENC.ZG_PALADIN),
        [17] = spellShield,
    }),
    [2] = Extend(tank, { -- Protection: spell power is threat, so it counts too
        [1]  = { ids={ENC.ARCANUM_PROTECTION, ENC.CONSTITUTION, ENC.VORACITY_STA, ENC.ARCANUM_FOCUS, ENC.VORACITY_AGI, ENC.VORACITY_STR, ENC.TENACITY, ENC.RESILIENCE, ENC.ZG_PALADIN}, name="Arcanum of Protection / Constitution / Voracity (Sta, Agi, Str) / Focus / Tenacity / Resilience" },
        [2]  = { ids={ENC.DEF_5, ENC.SP_6, ENC.AGI_5, ENC.STR_5}, name="+5 Defense / +6 Spell Power / +5 Agility / +5 Strength" },
        [5]  = { ids={ENC.KIT_WILD_LEATHER, ENC.STA_10, ENC.STATS_4, ENC.KIT_RUGGED, ENC.KIT_RUGGED_MYSTIC, ENC.STA_8, ENC.STATS_3, ENC.KIT_THICK, ENC.KIT_THICK_MYSTIC, ENC.KIT_CORE}, name="Wild Leather Kit / +10 Stamina / +4 Stats / Rugged or Mystic Rugged Kit / +8 Stamina / +3 Stats / Thick or Mystic Thick Kit" },
        [7]  = { ids={ENC.ARCANUM_PROTECTION, ENC.CONSTITUTION, ENC.KIT_WILD_LEATHER, ENC.VORACITY_STA, ENC.ARCANUM_FOCUS, ENC.VORACITY_AGI, ENC.VORACITY_STR, ENC.KIT_RUGGED, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_THICK, ENC.KIT_THICK_MYSTIC, ENC.TENACITY, ENC.RESILIENCE, ENC.KIT_CORE, ENC.ZG_PALADIN}, name="Arcanum of Protection / Constitution / Wild Leather Kit / Voracity (Sta, Agi, Str) / Focus / Rugged, Thick or Mystic Kit / Tenacity / Resilience" },
        [8]  = { ids={ENC.KIT_WILD_LEATHER, ENC.STA_7, ENC.KIT_RUGGED, ENC.KIT_RUGGED_MYSTIC, ENC.AGI_7, ENC.SPEED, ENC.KIT_THICK, ENC.KIT_THICK_MYSTIC, ENC.MINOR_SPEED, ENC.KIT_CORE}, name="Wild Leather Kit / +7 Stamina / Rugged, Thick or Mystic Kit / +7 Agility / Speed / Minor Speed" },
        [9]  = { ids={ENC.DEF_9, ENC.STA_9, ENC.SP_16, ENC.DEF_7, ENC.STA_7, ENC.AGI_9, ENC.STR_9}, name="+9 or +7 Defense / +9 or +7 Stamina / +16 Spell Power / +9 Agility / +9 Strength" },
        [10] = { ids={ENC.HOLY_POWER, ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED, ENC.AGI_10, ENC.STR_15, ENC.HASTE_1, ENC.KIT_RUGGED_MYSTIC, ENC.STR_10, ENC.AGI_7, ENC.KIT_THICK, ENC.THREAT, ENC.AGI_15, ENC.KIT_CORE}, name="Holy Power / Wild Leather Kit / Rugged or Mystic Rugged Kit / +10 Agility / +15 or +10 Strength / Minor Haste / +7 Agility / Thick Kit" },
        [16] = { ids={ENC.CRUSADER, ENC.AGI_15, ENC.SP_30, ENC.FIERY, ENC.STR_15, ENC.REVELATION, ENC.RECOVERY}, name="Crusader / +15 Agility / +30 Spell Power / Fiery / +15 Strength / Revelation / Recovery" },
    }),
    [3] = Extend(melee, { -- Retribution: scales with spell power, and Shockadins land in this tab
        [1]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_STR, ENC.VORACITY_AGI, ENC.ARCANUM_FOCUS, ENC.VORACITY_INT}, name="Arcanum of Rapidity / Voracity (Str, Agi) / Shockadin: Focus, Voracity (Int)" },
        [2]  = { ids={ENC.STR_5, ENC.SP_6, ENC.AGI_5}, name="+5 Strength / +6 Spell Power / +5 Agility" },
        [5]  = { ids={ENC.STATS_4, ENC.STATS_3, ENC.INT_10, ENC.INT_8, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_THICK_FORCEFUL, ENC.KIT_THICK_MYSTIC}, name="+4 Stats / +3 Stats / +10 or +8 Intellect / Forceful or Mystic Kit (Rugged, Thick)" },
        [7]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_STR, ENC.VORACITY_AGI, ENC.ARCANUM_FOCUS, ENC.VORACITY_INT, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_THICK_FORCEFUL, ENC.KIT_THICK_MYSTIC}, name="Arcanum of Rapidity / Voracity (Str, Agi) / Forceful or Mystic Kit (Rugged, Thick) / Shockadin: Focus, Voracity (Int)" },
        [8]  = { ids={ENC.SPEED, ENC.AGI_7, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_MYSTIC, ENC.KIT_THICK_FORCEFUL, ENC.AGI_5, ENC.MINOR_SPEED}, name="Speed / +7 Agility / Forceful or Mystic Kit (Rugged, Thick) / +5 Agility / Minor Speed" },
        [9]  = { ids={ENC.SP_16, ENC.STR_9, ENC.STR_7, ENC.AGI_9}, name="+16 Spell Power / +9 or +7 Strength / +9 Agility" },
        [10] = { ids={ENC.HOLY_POWER, ENC.STR_15, ENC.HASTE_1, ENC.STR_10, ENC.AGI_10, ENC.AGI_15}, name="Holy Power / +15 Strength / Minor Haste / +10 Strength / +10 Agility" },
        [16] = { ids={ENC.CRUSADER, ENC.SPELLBLASTING_2H, ENC.COUNTERWEIGHT_2H, ENC.FIERY, ENC.SP_55_2H, ENC.STR_25_2H, ENC.AGI_25_2H, ENC.SP_30, ENC.STR_15, ENC.AGI_15, ENC.INT_22, ENC.IMPACT_9_2H, ENC.STRIKING_5}, name="Crusader / Spellblasting (2H) / Counterweight (2H) / Fiery / +30 or +55 Spell Power / +15 or +25 Str or Agi / +22 Intellect / Superior Striking or Impact" },
        [17] = spellShield,
    }),
}

-- ── HUNTER ────────────────────────────────────────────────────────────────────
-- All 3 specs share the same pool. Tab 1=BM, Tab 2=MM, Tab 3=SV
local hunterEnchants = {
    [1]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_AGI, ENC.ZG_HUNTER}, name="Arcanum of Rapidity / Voracity (Agi)" },
    [2]  = { ids={ENC.AGI_5}, name="+5 Agility" },
    [5]  = { ids={ENC.STATS_4, ENC.STATS_3, ENC.INT_10, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL}, name="+4 Stats / +3 Stats / +10 Intellect / Forceful Rugged or Thick Kit" },
    [7]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_AGI, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL, ENC.ZG_HUNTER}, name="Arcanum of Rapidity / Voracity (Agi) / Forceful Rugged or Thick Kit" },
    [8]  = { ids={ENC.AGI_7, ENC.SPEED, ENC.AGI_5, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL, ENC.MINOR_SPEED}, name="+7 Agility / Speed / +5 Agility / Forceful Rugged or Thick Kit / Minor Speed" },
    [9]  = { ids={ENC.AGI_9, ENC.AGI_7}, name="+9 Agility / +7 Agility" },
    [10] = { ids={ENC.AGI_10, ENC.HASTE_1, ENC.AGI_7, ENC.AGI_15}, name="+10 Agility / Minor Haste / +7 Agility" },
    [15] = melee[15],
    [16] = { ids={ENC.AGI_25_2H, ENC.AGI_15, ENC.COUNTERWEIGHT_2H, ENC.FIERY, ENC.INT_22}, name="+25 Agility (2H) / +15 Agility / Counterweight (2H) / Fiery / +22 Intellect" },
    [17] = { ids={ENC.AGI_15, ENC.FIERY, ENC.INT_22}, name="+15 Agility / Fiery / +22 Intellect" },
    [18] = { ids={ENC.SCOPE_CRIT, ENC.SCOPE_SNIPER, ENC.SCOPE_DEADLY, ENC.SCOPE_BIZNICKS}, name="SAF-T Ultra Precision / Sniper / Deadly Scope" },
}
B.ENCHANTS["HUNTER"] = { [1]=hunterEnchants, [2]=hunterEnchants, [3]=hunterEnchants }

-- ── ROGUE ─────────────────────────────────────────────────────────────────────
-- All 3 specs share the same pool. Tab 1=Assassination, Tab 2=Combat, Tab 3=Subtlety
local rogueEnchants = Extend(melee, {
    [1]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_AGI, ENC.VORACITY_STR, ENC.ZG_ROGUE}, name="Arcanum of Rapidity / Voracity (Agi, Str)" },
    [2]  = { ids={ENC.AGI_5, ENC.STR_5}, name="+5 Agility / +5 Strength" },
    [7]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_AGI, ENC.VORACITY_STR, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL, ENC.ZG_ROGUE}, name="Arcanum of Rapidity / Voracity (Agi, Str) / Forceful Rugged or Thick Kit" },
    [9]  = { ids={ENC.AGI_9, ENC.AGI_7, ENC.STR_9}, name="+9 or +7 Agility / +9 Strength" },
    [10] = { ids={ENC.AGI_10, ENC.HASTE_1, ENC.STR_15, ENC.AGI_7, ENC.AGI_15}, name="+10 Agility / Minor Haste / +15 Strength / +7 Agility" },
    [16] = { ids={ENC.CRUSADER, ENC.AGI_15, ENC.FIERY, ENC.STR_15, ENC.STRIKING_5}, name="Crusader / +15 Agility / Fiery / +15 Strength / Superior Striking" },
    [17] = { ids={ENC.CRUSADER, ENC.AGI_15, ENC.FIERY, ENC.STR_15, ENC.STRIKING_5}, name="Crusader / +15 Agility / Fiery / +15 Strength / Superior Striking" },
})
B.ENCHANTS["ROGUE"] = { [1]=rogueEnchants, [2]=rogueEnchants, [3]=rogueEnchants }

-- ── PRIEST ────────────────────────────────────────────────────────────────────
-- Tab 1=Discipline, Tab 2=Holy, Tab 3=Shadow
local priestHealEnchants = Extend(healer, {
    [1]  = Also(healer[1], ENC.ZG_PRIEST),
    [7]  = Also(healer[7], ENC.ZG_PRIEST),
})
B.ENCHANTS["PRIEST"] = {
    [1] = priestHealEnchants,
    [2] = priestHealEnchants,
    [3] = Extend(caster, { -- Shadow
        [10] = Also(caster[10], ENC.SHADOW_POWER),
        [16] = { ids={ENC.SPELLBLASTING_2H, ENC.REVELATION, ENC.SP_30, ENC.INSIGHT, ENC.SP_55_2H, ENC.INT_22}, name="Spellblasting (2H) / Revelation / +30 Spell Power / Insight / +55 Spell Power (2H) / +22 Intellect" },
    }),
}

-- ── SHAMAN ────────────────────────────────────────────────────────────────────
-- Tab 1=Elemental, Tab 2=Enhancement, Tab 3=Restoration
B.ENCHANTS["SHAMAN"] = {
    [1] = Extend(caster, { -- Elemental
        [1]  = Also(caster[1], ENC.ZG_SHAMAN),
        [7]  = Also(caster[7], ENC.ZG_SHAMAN),
        [10] = { ids={ENC.NATURAL_POWER, ENC.HASTE_1, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_THICK_MYSTIC}, name="Natural Power / Minor Haste / Mystic Rugged or Thick Kit" },
        [17] = spellShield,
    }),
    [2] = Extend(melee, { -- Enhancement: Intellect and spell power count too
        [1]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_STR, ENC.VORACITY_AGI, ENC.VORACITY_INT}, name="Arcanum of Rapidity / Voracity (Str, Agi, Int)" },
        [2]  = { ids={ENC.STR_5, ENC.SP_6, ENC.AGI_5}, name="+5 Strength / +6 Spell Power / +5 Agility" },
        [5]  = { ids={ENC.STATS_4, ENC.INT_10, ENC.STATS_3, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL}, name="+4 Stats / +10 Intellect / +3 Stats / Forceful Rugged or Thick Kit" },
        [7]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_STR, ENC.VORACITY_AGI, ENC.VORACITY_INT, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL}, name="Arcanum of Rapidity / Voracity (Str, Agi, Int) / Forceful Rugged or Thick Kit" },
        [8]  = { ids={ENC.SPEED, ENC.AGI_7, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_THICK_FORCEFUL, ENC.KIT_THICK_MYSTIC, ENC.AGI_5, ENC.MINOR_SPEED}, name="Speed / +7 Agility / Forceful or Mystic Kit (Rugged, Thick) / +5 Agility / Minor Speed" },
        [9]  = { ids={ENC.STR_9, ENC.SP_16, ENC.STR_7, ENC.INT_9, ENC.AGI_9, ENC.AGI_7}, name="+9 or +7 Strength / +16 Spell Power / +9 Intellect / +9 or +7 Agility" },
        [16] = { ids={ENC.CRUSADER, ENC.SPELLBLASTING_2H, ENC.STR_25_2H, ENC.AGI_25_2H, ENC.SP_55_2H, ENC.FIERY, ENC.INT_22, ENC.STR_15, ENC.AGI_15, ENC.STRIKING_5, ENC.IMPACT_9_2H, ENC.COUNTERWEIGHT_2H}, name="Crusader / Spellblasting (2H) / +25 Str or Agi (2H) / +55 Spell Power (2H) / Fiery / +22 Intellect / +15 Str or Agi / Superior Striking or Impact / Counterweight (2H)" },
        [17] = { ids={ENC.CRUSADER, ENC.FIERY, ENC.STR_15, ENC.AGI_15, ENC.STRIKING_5, ENC.INT_22, ENC.SHIELD_CRIT, ENC.STA_12, ENC.STA_9, ENC.STA_7, ENC.WISDOM_OFFHAND, ENC.INT_9_OFFHAND}, name="Weapon: as main hand / Shield: Critical Strike, +7 to +12 Stamina / Off-hand: Wisdom, +9 Intellect" },
    }),
    [3] = Extend(healer, { -- Restoration
        [1]  = Also(healer[1], ENC.ZG_SHAMAN),
        [7]  = Also(healer[7], ENC.ZG_SHAMAN),
        [17] = spellShield,
    }),
}

-- ── MAGE ──────────────────────────────────────────────────────────────────────
-- Tab 1=Arcane, Tab 2=Fire, Tab 3=Frost
local mage = Extend(caster, {
    [1]  = Also(caster[1], ENC.ZG_MAGE),
    [7]  = Also(caster[7], ENC.ZG_MAGE),
})
B.ENCHANTS["MAGE"] = {
    [1] = Extend(mage, { -- Arcane
        [10] = { ids={ENC.ARCANE_POWER, ENC.KIT_RUGGED_MYSTIC, ENC.HASTE_1, ENC.KIT_THICK_MYSTIC}, name="Arcane Power / Mystic Rugged Kit / Minor Haste / Mystic Thick Kit" },
    }),
    [2] = Extend(mage, { -- Fire
        [10] = Also(caster[10], ENC.FIRE_POWER),
    }),
    [3] = Extend(mage, { -- Frost
        [10] = { ids={ENC.HASTE_1, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_THICK_MYSTIC, ENC.FROST_POWER}, name="Minor Haste / Mystic Rugged or Thick Kit" },
        [16] = { ids={ENC.SPELLBLASTING_2H, ENC.REVELATION, ENC.SP_30, ENC.SP_55_2H, ENC.WINTERS_MIGHT, ENC.INT_22}, name="Spellblasting (2H) / Revelation / +30 Spell Power / +55 Spell Power (2H) / Winter's Might / +22 Intellect" },
    }),
}

-- ── WARLOCK ───────────────────────────────────────────────────────────────────
-- Tab 1=Affliction, Tab 2=Demonology, Tab 3=Destruction
local warlockEnchants = Extend(caster, {
    [1]  = Also(caster[1], ENC.ZG_WARLOCK),
    [7]  = Also(caster[7], ENC.ZG_WARLOCK),
    [10] = Also(caster[10], ENC.SHADOW_POWER, ENC.FIRE_POWER),
})
B.ENCHANTS["WARLOCK"] = { [1]=warlockEnchants, [2]=warlockEnchants, [3]=warlockEnchants }

-- ── DRUID ─────────────────────────────────────────────────────────────────────
-- Tab 1=Balance, Tab 2=Feral Combat, Tab 3=Restoration
B.ENCHANTS["DRUID"] = {
    [1] = Extend(caster, { -- Balance
        [10] = { ids={ENC.ARCANE_POWER, ENC.HASTE_1, ENC.NATURAL_POWER, ENC.KIT_RUGGED_MYSTIC, ENC.KIT_THICK_MYSTIC}, name="Arcane Power / Minor Haste / Natural Power / Mystic Rugged or Thick Kit" },
    }),
    [2] = { -- Feral Combat: cats and bears share this tab
        [1]  = { ids={ENC.VORACITY_AGI, ENC.VORACITY_STR, ENC.ARCANUM_RAPIDITY, ENC.VORACITY_STA, ENC.CONSTITUTION, ENC.ARCANUM_PROTECTION, ENC.TENACITY, ENC.RESILIENCE}, name="Voracity (Agi, Str) / Arcanum of Rapidity / Bear: Voracity (Sta), Constitution, Protection, Tenacity, Resilience" },
        [2]  = { ids={ENC.AGI_5, ENC.STR_5, ENC.DEF_5}, name="+5 Agility / +5 Strength / Bear: +5 Defense" },
        [5]  = { ids={ENC.STATS_4, ENC.STATS_3, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL, ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED, ENC.STA_10, ENC.STA_8, ENC.KIT_THICK, ENC.KIT_CORE}, name="+4 Stats / +3 Stats / Forceful Rugged or Thick Kit / Bear: Wild Leather, Rugged or Thick Kit, +10 or +8 Stamina" },
        [7]  = { ids={ENC.VORACITY_AGI, ENC.VORACITY_STR, ENC.ARCANUM_RAPIDITY, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL, ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED, ENC.KIT_THICK, ENC.VORACITY_STA, ENC.CONSTITUTION, ENC.ARCANUM_PROTECTION, ENC.TENACITY, ENC.RESILIENCE, ENC.KIT_CORE}, name="Voracity (Agi, Str) / Arcanum of Rapidity / Forceful Rugged or Thick Kit / Bear: Wild Leather, Rugged or Thick Kit, Voracity (Sta), Constitution, Protection, Tenacity, Resilience" },
        [8]  = { ids={ENC.AGI_7, ENC.SPEED, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_THICK_FORCEFUL, ENC.AGI_5, ENC.MINOR_SPEED, ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED, ENC.STA_7, ENC.KIT_THICK, ENC.KIT_CORE}, name="+7 Agility / Speed / Forceful Rugged or Thick Kit / +5 Agility / Minor Speed / Bear: Wild Leather, Rugged or Thick Kit, +7 Stamina" },
        [9]  = { ids={ENC.AGI_9, ENC.STR_9, ENC.AGI_7, ENC.STR_7, ENC.DEF_9, ENC.STA_9, ENC.DEF_7, ENC.STA_7}, name="+9 or +7 Agility / +9 or +7 Strength / Bear: +9 or +7 Defense, +9 or +7 Stamina" },
        [10] = { ids={ENC.STR_15, ENC.AGI_10, ENC.STR_10, ENC.HASTE_1, ENC.AGI_7, ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_RUGGED, ENC.KIT_THICK, ENC.THREAT, ENC.AGI_15, ENC.KIT_CORE}, name="+15 or +10 Strength / +10 Agility / Minor Haste / +7 Agility / Bear: Wild Leather, Forceful Rugged, Rugged or Thick Kit" },
        [15] = { ids={ENC.AGI_5_CLOAK, ENC.AGI_3_LESSER, ENC.AGI_3_MINOR, ENC.ARMOR_70, ENC.ARMOR_60, ENC.ALL_RES_5, ENC.FIRE_RES_15, ENC.FIRE_RES_12, ENC.NATURE_RES_15, ENC.DODGE, ENC.SUBTLETY}, name="+5 or +3 Agility / Bear: +70 or +60 Armor, +5 All Resistances, Fire or Nature Resistance" },
        [16] = { ids={ENC.AGI_25_2H, ENC.STR_25_2H, ENC.CRUSADER, ENC.IMPACT_9_2H, ENC.AGI_15, ENC.STR_15, ENC.RECOVERY}, name="+25 Agility or Strength (2H) / Crusader / Superior Impact (2H) / +15 Agility or Strength / Bear: Recovery" },
    },
    [3] = Extend(healer, { -- Restoration
        [1]  = Also(healer[1], ENC.ZG_DRUID),
        [7]  = Also(healer[7], ENC.ZG_DRUID),
    }),
}

-- ── Sweat Mode Enchant Database ───────────────────────────────────────────────
-- Strict enchant whitelist: the best option by stat weights plus the usual guide
-- pick where the two disagree. One-handers and two-handers share slot 16, so
-- each weapon entry holds the best enchant for both.
-- When sweat mode is active, IsRecommendedEnchant checks this table instead.

B.SWEAT_ENCHANTS = {}

-- ── Shared sweat templates ───────────────────────────────────────────────────

local sweatMelee = {
    [1]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_STR}, name="Arcanum of Rapidity / Voracity (Str)" },
    [2]  = { ids={ENC.STR_5}, name="+5 Strength" },
    [5]  = { ids={ENC.STATS_4}, name="+4 Stats" },
    [7]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_STR}, name="Arcanum of Rapidity / Voracity (Str)" },
    [8]  = { ids={ENC.SPEED, ENC.AGI_7}, name="Speed / +7 Agility" },
    [9]  = { ids={ENC.STR_9}, name="+9 Strength" },
    [10] = { ids={ENC.STR_15}, name="+15 Strength" },
    [15] = { ids={ENC.AGI_5_CLOAK, ENC.SUBTLETY}, name="+5 Agility" },
    [16] = { ids={ENC.CRUSADER}, name="Crusader" },
    [17] = { ids={ENC.CRUSADER, ENC.SHIELD_CRIT, ENC.STA_12}, name="Crusader / Shield: Critical Strike, +12 Stamina" },
}

local sweatCloak = { ids={ENC.ALL_RES_5, ENC.ARMOR_70, ENC.FIRE_RES_15, ENC.NATURE_RES_15, ENC.SUBTLETY}, name="+5 All Resistances / +70 Armor / +15 Fire or Nature Resistance" }

local sweatCaster = {
    [1]  = { ids={ENC.ARCANUM_FOCUS}, name="Arcanum of Focus" },
    [2]  = { ids={ENC.SP_6}, name="+6 Spell Power" },
    [5]  = { ids={ENC.KIT_RUGGED_MYSTIC, ENC.INT_10}, name="Mystic Rugged Kit / +10 Intellect" },
    [7]  = { ids={ENC.ARCANUM_FOCUS}, name="Arcanum of Focus" },
    [8]  = { ids={ENC.KIT_RUGGED_MYSTIC, ENC.SPEED}, name="Mystic Rugged Kit / Speed" },
    [9]  = { ids={ENC.SP_16}, name="+16 Spell Power" },
    [10] = { ids={ENC.KIT_RUGGED_MYSTIC, ENC.HASTE_1}, name="Mystic Rugged Kit / Minor Haste" },
    [15] = sweatCloak,
    [16] = { ids={ENC.SPELLBLASTING_2H, ENC.REVELATION, ENC.SP_30}, name="Spellblasting (2H) / Revelation / +30 Spell Power" },
    [17] = { ids={ENC.WISDOM_OFFHAND, ENC.INT_9_OFFHAND}, name="Wisdom / +9 Intellect" },
}

local sweatHealer = {
    [1]  = { ids={ENC.ARCANUM_FOCUS}, name="Arcanum of Focus" },
    [2]  = { ids={ENC.HEAL_11}, name="+11 Healing" },
    [5]  = { ids={ENC.INT_10, ENC.STATS_4, ENC.KIT_RUGGED_MYSTIC}, name="+10 Intellect / +4 Stats / Mystic Rugged Kit" },
    [7]  = { ids={ENC.ARCANUM_FOCUS}, name="Arcanum of Focus" },
    [8]  = { ids={ENC.KIT_RUGGED_MYSTIC, ENC.SPEED}, name="Mystic Rugged Kit / Speed" },
    [9]  = { ids={ENC.HEAL_24}, name="+24 Healing" },
    [10] = { ids={ENC.KIT_RUGGED_MYSTIC, ENC.HASTE_1, ENC.HEAL_35}, name="Mystic Rugged Kit / Minor Haste" },
    [15] = sweatCloak,
    [16] = { ids={ENC.INSIGHT, ENC.HEAL_100_2H, ENC.HEAL_55}, name="Insight / +100 Healing (2H) / +55 Healing" },
    [17] = { ids={ENC.WISDOM_OFFHAND, ENC.SPI_12_OFFHAND, ENC.INT_9_OFFHAND}, name="Wisdom / +12 Spirit / +9 Intellect" },
}

-- Shield or held off-hand for Holy, Elemental and Restoration
local sweatSpellShield = { ids={ENC.SHIELD_CRIT, ENC.SPI_9_SHIELD, ENC.WISDOM_OFFHAND, ENC.INT_9_OFFHAND, ENC.SPI_12_OFFHAND}, name="Shield: Critical Strike, +9 Spirit / Off-hand: Wisdom, +9 Intellect, +12 Spirit" }

-- Covers mitigation and threat sets
local sweatTank = {
    [1]  = { ids={ENC.ARCANUM_PROTECTION, ENC.CONSTITUTION, ENC.VORACITY_STA, ENC.VORACITY_AGI}, name="Arcanum of Protection / Constitution / Voracity (Sta, Agi)" },
    [2]  = { ids={ENC.DEF_5, ENC.AGI_5}, name="+5 Defense / +5 Agility" },
    [5]  = { ids={ENC.KIT_WILD_LEATHER, ENC.STATS_4, ENC.STA_10}, name="Wild Leather Kit / +4 Stats / +10 Stamina" },
    [7]  = { ids={ENC.ARCANUM_PROTECTION, ENC.CONSTITUTION, ENC.KIT_WILD_LEATHER, ENC.VORACITY_STA, ENC.VORACITY_AGI}, name="Arcanum of Protection / Constitution / Wild Leather Kit / Voracity (Sta, Agi)" },
    [8]  = { ids={ENC.KIT_WILD_LEATHER, ENC.STA_7, ENC.AGI_7, ENC.SPEED}, name="Wild Leather Kit / +7 Stamina / +7 Agility / Speed" },
    [9]  = { ids={ENC.DEF_9, ENC.STA_9, ENC.AGI_9, ENC.STR_9}, name="+9 Defense / +9 Stamina / +9 Agility / +9 Strength" },
    [10] = { ids={ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED, ENC.AGI_10, ENC.STR_15, ENC.THREAT, ENC.AGI_15}, name="Wild Leather Kit / Rugged Kit / +10 Agility / +15 Strength" },
    [15] = { ids={ENC.AGI_5_CLOAK, ENC.ARMOR_70, ENC.FIRE_RES_15, ENC.NATURE_RES_15, ENC.DODGE}, name="+5 Agility / +70 Armor / +15 Fire or Nature Resistance" },
    [16] = { ids={ENC.CRUSADER, ENC.AGI_15}, name="Crusader / +15 Agility" },
    [17] = { ids={ENC.STA_12, ENC.STA_9, ENC.THORIUM_SPIKE}, name="+12 or +9 Stamina / Thorium Spike" },
}

-- ── WARRIOR (Sweat) ──────────────────────────────────────────────────────────
B.SWEAT_ENCHANTS["WARRIOR"] = {
    [1] = sweatMelee,
    [2] = sweatMelee,
    [3] = Extend(sweatTank, {
        [1]  = Also(sweatTank[1], ENC.ZG_WARRIOR),
        [7]  = Also(sweatTank[7], ENC.ZG_WARRIOR),
        [17] = { ids={ENC.STA_12, ENC.STA_9, ENC.THORIUM_SPIKE, ENC.CRUSADER, ENC.AGI_15}, name="Shield: +12 or +9 Stamina, Thorium Spike / Weapon: Crusader, +15 Agility" },
    }),
}

-- ── PALADIN (Sweat) ──────────────────────────────────────────────────────────
B.SWEAT_ENCHANTS["PALADIN"] = {
    [1] = Extend(sweatHealer, { -- Holy
        [1]  = Also(sweatHealer[1], ENC.ZG_PALADIN),
        [7]  = Also(sweatHealer[7], ENC.ZG_PALADIN),
        [16] = { ids={ENC.HEAL_100_2H, ENC.REVELATION, ENC.INSIGHT, ENC.HEAL_55}, name="+100 Healing (2H) / Revelation / Insight / +55 Healing" },
        [17] = sweatSpellShield,
    }),
    [2] = Extend(sweatTank, { -- Protection
        [1]  = { ids={ENC.ARCANUM_PROTECTION, ENC.CONSTITUTION, ENC.VORACITY_STA, ENC.ARCANUM_FOCUS, ENC.ZG_PALADIN}, name="Arcanum of Protection / Constitution / Voracity (Sta) / Focus" },
        [2]  = { ids={ENC.DEF_5, ENC.SP_6, ENC.AGI_5}, name="+5 Defense / +6 Spell Power / +5 Agility" },
        [5]  = { ids={ENC.KIT_WILD_LEATHER, ENC.STA_10, ENC.STATS_4, ENC.KIT_RUGGED, ENC.KIT_RUGGED_MYSTIC}, name="Wild Leather Kit / +10 Stamina / +4 Stats / Rugged or Mystic Rugged Kit" },
        [7]  = { ids={ENC.ARCANUM_PROTECTION, ENC.CONSTITUTION, ENC.KIT_WILD_LEATHER, ENC.VORACITY_STA, ENC.ARCANUM_FOCUS, ENC.KIT_RUGGED, ENC.ZG_PALADIN}, name="Arcanum of Protection / Constitution / Wild Leather Kit / Voracity (Sta) / Focus / Rugged Kit" },
        [8]  = { ids={ENC.KIT_WILD_LEATHER, ENC.STA_7, ENC.KIT_RUGGED, ENC.KIT_RUGGED_MYSTIC, ENC.SPEED}, name="Wild Leather Kit / +7 Stamina / Rugged or Mystic Rugged Kit / Speed" },
        [9]  = { ids={ENC.DEF_9, ENC.STA_9, ENC.SP_16}, name="+9 Defense / +9 Stamina / +16 Spell Power" },
        [10] = { ids={ENC.HOLY_POWER, ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED, ENC.THREAT}, name="Holy Power / Wild Leather Kit / Rugged Kit" },
        [16] = { ids={ENC.CRUSADER, ENC.AGI_15, ENC.SP_30}, name="Crusader / +15 Agility / +30 Spell Power" },
        [17] = { ids={ENC.STA_12, ENC.STA_9, ENC.BLOCK_2}, name="+12 or +9 Stamina / +2% Block" },
    }),
    [3] = Extend(sweatMelee, { -- Retribution, Shockadin included
        [1]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.ARCANUM_FOCUS}, name="Arcanum of Rapidity / Shockadin: Focus" },
        [2]  = { ids={ENC.STR_5, ENC.SP_6}, name="+5 Strength / +6 Spell Power" },
        [5]  = { ids={ENC.STATS_4, ENC.INT_10}, name="+4 Stats / Shockadin: +10 Intellect" },
        [7]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.ARCANUM_FOCUS}, name="Arcanum of Rapidity / Shockadin: Focus" },
        [8]  = { ids={ENC.SPEED, ENC.AGI_7, ENC.KIT_RUGGED_MYSTIC}, name="Speed / +7 Agility / Shockadin: Mystic Rugged Kit" },
        [9]  = { ids={ENC.SP_16, ENC.STR_9}, name="+16 Spell Power / +9 Strength" },
        [10] = { ids={ENC.HOLY_POWER, ENC.STR_15, ENC.HASTE_1}, name="Holy Power / +15 Strength / Minor Haste" },
        [16] = { ids={ENC.CRUSADER, ENC.SPELLBLASTING_2H, ENC.COUNTERWEIGHT_2H}, name="Crusader / Spellblasting (2H) / Counterweight (2H)" },
        [17] = sweatSpellShield,
    }),
}

-- ── HUNTER (Sweat) ───────────────────────────────────────────────────────────
local sweatHunter = {
    [1]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_AGI, ENC.ZG_HUNTER}, name="Arcanum of Rapidity / Voracity (Agi)" },
    [2]  = { ids={ENC.AGI_5}, name="+5 Agility" },
    [5]  = sweatMelee[5],
    [7]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_AGI, ENC.ZG_HUNTER}, name="Arcanum of Rapidity / Voracity (Agi)" },
    [8]  = { ids={ENC.AGI_7, ENC.SPEED}, name="+7 Agility / Speed" },
    [9]  = { ids={ENC.AGI_9}, name="+9 Agility" },
    [10] = { ids={ENC.AGI_10, ENC.HASTE_1, ENC.AGI_15}, name="+10 Agility / Minor Haste" },
    [15] = sweatMelee[15],
    [16] = { ids={ENC.AGI_25_2H, ENC.AGI_15}, name="+25 Agility (2H) / +15 Agility" },
    [17] = { ids={ENC.AGI_15}, name="+15 Agility" },
    [18] = { ids={ENC.SCOPE_CRIT, ENC.SCOPE_SNIPER, ENC.SCOPE_BIZNICKS}, name="SAF-T Ultra Precision / Sniper Scope" },
}
B.SWEAT_ENCHANTS["HUNTER"] = {
    [1] = sweatHunter,
    [2] = Extend(sweatHunter, { -- Marksmanship
        [16] = { ids={ENC.AGI_25_2H, ENC.FIERY, ENC.AGI_15}, name="+25 Agility (2H) / Fiery / +15 Agility" },
    }),
    [3] = Extend(sweatHunter, { -- Survival
        [16] = { ids={ENC.AGI_25_2H, ENC.COUNTERWEIGHT_2H, ENC.AGI_15, ENC.FIERY}, name="+25 Agility (2H) / Counterweight (2H) / +15 Agility / Fiery" },
    }),
}

-- ── ROGUE (Sweat) ────────────────────────────────────────────────────────────
local sweatRogue = Extend(sweatMelee, {
    [1]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_AGI, ENC.ZG_ROGUE}, name="Arcanum of Rapidity / Voracity (Agi)" },
    [2]  = { ids={ENC.AGI_5}, name="+5 Agility" },
    [7]  = { ids={ENC.ARCANUM_RAPIDITY, ENC.VORACITY_AGI, ENC.ZG_ROGUE}, name="Arcanum of Rapidity / Voracity (Agi)" },
    [9]  = { ids={ENC.AGI_9}, name="+9 Agility" },
    [10] = { ids={ENC.AGI_10, ENC.AGI_15}, name="+10 Agility" },
    [17] = { ids={ENC.CRUSADER, ENC.AGI_15}, name="Crusader / +15 Agility" },
})
B.SWEAT_ENCHANTS["ROGUE"] = { [1]=sweatRogue, [2]=sweatRogue, [3]=sweatRogue }

-- ── PRIEST (Sweat) ───────────────────────────────────────────────────────────
local sweatPriestHeal = Extend(sweatHealer, {
    [1]  = { ids={ENC.ARCANUM_FOCUS, ENC.VORACITY_SPI, ENC.ZG_PRIEST}, name="Arcanum of Focus / Voracity (Spi)" },
    [7]  = { ids={ENC.ARCANUM_FOCUS, ENC.VORACITY_SPI, ENC.ZG_PRIEST}, name="Arcanum of Focus / Voracity (Spi)" },
})
B.SWEAT_ENCHANTS["PRIEST"] = {
    [1] = sweatPriestHeal,
    [2] = sweatPriestHeal,
    [3] = Extend(sweatCaster, { -- Shadow
        [10] = Also(sweatCaster[10], ENC.SHADOW_POWER),
        [16] = { ids={ENC.SPELLBLASTING_2H, ENC.REVELATION, ENC.SP_30, ENC.INSIGHT}, name="Spellblasting (2H) / Revelation / +30 Spell Power / Insight" },
    }),
}

-- ── SHAMAN (Sweat) ───────────────────────────────────────────────────────────
B.SWEAT_ENCHANTS["SHAMAN"] = {
    [1] = Extend(sweatCaster, { -- Elemental
        [1]  = Also(sweatCaster[1], ENC.ZG_SHAMAN),
        [7]  = Also(sweatCaster[7], ENC.ZG_SHAMAN),
        [10] = { ids={ENC.NATURAL_POWER}, name="Natural Power" },
        [17] = sweatSpellShield,
    }),
    [2] = Extend(sweatMelee, { -- Enhancement
        [1]  = { ids={ENC.ARCANUM_RAPIDITY}, name="Arcanum of Rapidity" },
        [7]  = { ids={ENC.ARCANUM_RAPIDITY}, name="Arcanum of Rapidity" },
        [9]  = { ids={ENC.STR_9, ENC.SP_16}, name="+9 Strength / +16 Spell Power" },
        [17] = { ids={ENC.CRUSADER, ENC.SHIELD_CRIT, ENC.WISDOM_OFFHAND, ENC.INT_9_OFFHAND}, name="Crusader / Shield: Critical Strike / Off-hand: Wisdom, +9 Intellect" },
    }),
    [3] = Extend(sweatHealer, { -- Restoration
        [1]  = Also(sweatHealer[1], ENC.ZG_SHAMAN),
        [7]  = Also(sweatHealer[7], ENC.ZG_SHAMAN),
        [17] = sweatSpellShield,
    }),
}

-- ── MAGE (Sweat) ─────────────────────────────────────────────────────────────
local sweatMage = Extend(sweatCaster, {
    [1]  = Also(sweatCaster[1], ENC.ZG_MAGE),
    [7]  = Also(sweatCaster[7], ENC.ZG_MAGE),
})
B.SWEAT_ENCHANTS["MAGE"] = {
    [1] = Extend(sweatMage, { -- Arcane
        [10] = { ids={ENC.ARCANE_POWER, ENC.KIT_RUGGED_MYSTIC, ENC.HASTE_1}, name="Arcane Power / Mystic Rugged Kit / Minor Haste" },
    }),
    [2] = Extend(sweatMage, { -- Fire
        [10] = Also(sweatCaster[10], ENC.FIRE_POWER),
    }),
    [3] = Extend(sweatMage, { -- Frost
        [10] = { ids={ENC.HASTE_1, ENC.FROST_POWER}, name="Minor Haste" },
    }),
}

-- ── WARLOCK (Sweat) ──────────────────────────────────────────────────────────
local sweatWarlock = Extend(sweatCaster, {
    [1]  = Also(sweatCaster[1], ENC.ZG_WARLOCK),
    [7]  = Also(sweatCaster[7], ENC.ZG_WARLOCK),
    [10] = Also(sweatCaster[10], ENC.SHADOW_POWER, ENC.FIRE_POWER),
})
B.SWEAT_ENCHANTS["WARLOCK"] = { [1]=sweatWarlock, [2]=sweatWarlock, [3]=sweatWarlock }

-- ── DRUID (Sweat) ────────────────────────────────────────────────────────────
B.SWEAT_ENCHANTS["DRUID"] = {
    [1] = Extend(sweatCaster, { -- Balance
        [10] = { ids={ENC.ARCANE_POWER, ENC.NATURAL_POWER, ENC.HASTE_1}, name="Arcane Power / Natural Power / Minor Haste" },
    }),
    [2] = { -- Feral Combat: cats and bears share this tab
        [1]  = { ids={ENC.VORACITY_AGI, ENC.VORACITY_STR, ENC.VORACITY_STA, ENC.CONSTITUTION}, name="Voracity (Agi, Str) / Bear: Voracity (Sta), Constitution" },
        [2]  = { ids={ENC.AGI_5, ENC.DEF_5}, name="+5 Agility / Bear: +5 Defense" },
        [5]  = { ids={ENC.STATS_4, ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED}, name="+4 Stats / Bear: Wild Leather or Rugged Kit" },
        [7]  = { ids={ENC.VORACITY_AGI, ENC.VORACITY_STR, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED}, name="Voracity (Agi, Str) / Bear: Forceful Rugged, Wild Leather or Rugged Kit" },
        [8]  = { ids={ENC.AGI_7, ENC.SPEED, ENC.KIT_RUGGED_FORCEFUL, ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED}, name="+7 Agility / Speed / Bear: Forceful Rugged, Wild Leather or Rugged Kit" },
        [9]  = { ids={ENC.AGI_9, ENC.STR_9, ENC.DEF_9}, name="+9 Agility / +9 Strength / Bear: +9 Defense" },
        [10] = { ids={ENC.STR_15, ENC.AGI_10, ENC.KIT_WILD_LEATHER, ENC.KIT_RUGGED, ENC.THREAT, ENC.AGI_15}, name="+15 Strength / +10 Agility / Bear: Wild Leather or Rugged Kit" },
        [15] = { ids={ENC.AGI_5_CLOAK, ENC.ARMOR_70, ENC.DODGE, ENC.SUBTLETY}, name="+5 Agility / Bear: +70 Armor" },
        [16] = { ids={ENC.AGI_25_2H, ENC.STR_25_2H, ENC.CRUSADER, ENC.IMPACT_9_2H, ENC.AGI_15, ENC.RECOVERY}, name="+25 Agility or Strength (2H) / Crusader / Superior Impact (2H) / +15 Agility / Bear: Recovery" },
    },
    [3] = Extend(sweatHealer, { -- Restoration
        [1]  = { ids={ENC.ARCANUM_FOCUS, ENC.VORACITY_SPI, ENC.ZG_DRUID}, name="Arcanum of Focus / Voracity (Spi)" },
        [7]  = { ids={ENC.ARCANUM_FOCUS, ENC.VORACITY_SPI, ENC.ZG_DRUID}, name="Arcanum of Focus / Voracity (Spi)" },
    }),
}

-- ── BiS Gem Recommendations ───────────────────────────────────────────────────
-- Per spec: what color gems to use per socket type.
-- Structure: B.GEMS[class][specTab] = { meta=..., red=..., blue=..., yellow=..., prismatic=... }

B.GEMS = {}

local physDpsGems = {
    meta      = { color="META",   name="Relentless Earthstorm Diamond" },
    red       = { color="RED",    name="Bold Living Ruby / Stone of Blades" },
    yellow    = { color="YELLOW", name="Rigid Dawnstone (hit cap) / Bold" },
    blue      = { color="BLUE",   name="1x Shifting Nightseye for meta; else Bold" },
    prismatic = { color="RED",    name="Bold Living Ruby" },
}
local casterDpsGems = {
    meta      = { color="META",   name="Chaotic Skyfire Diamond" },
    red       = { color="RED",    name="Runed Living Ruby" },
    yellow    = { color="YELLOW", name="Veiled Noble Topaz (hit) / Potent (crit)" },
    blue      = { color="BLUE",   name="Glowing Nightseye (spell dmg+sta)" },
    prismatic = { color="RED",    name="Runed Living Ruby" },
}
local healerGems = {
    meta      = { color="META",   name="Insightful Earthstorm Diamond (mana) / Brute Force" },
    red       = { color="RED",    name="Teardrop Living Ruby (+18 healing)" },
    yellow    = { color="YELLOW", name="Brilliant Dawnstone (+8 int) / Smooth (crit)" },
    blue      = { color="BLUE",   name="Royal Nightseye (+9 healing / +2 mp5)" },
    prismatic = { color="RED",    name="Teardrop Living Ruby" },
}
local tankGems = {
    meta      = { color="META",   name="Brute Force / Relentless Earthstorm Diamond" },
    red       = { color="RED",    name="Shifting Nightseye (str+sta) / Bold" },
    yellow    = { color="YELLOW", name="Thick Dawnstone (+6 defense) / Rigid (hit)" },
    blue      = { color="BLUE",   name="Solid Star of Elune (+12 stamina)" },
    prismatic = { color="BLUE",   name="Solid Star of Elune" },
}

B.GEMS["WARRIOR"]  = { [1]=physDpsGems,   [2]=physDpsGems,   [3]=tankGems    }
B.GEMS["PALADIN"]  = { [1]=healerGems,    [2]=tankGems,      [3]=physDpsGems }
B.GEMS["HUNTER"]   = { [1]=physDpsGems,   [2]=physDpsGems,   [3]=physDpsGems }
B.GEMS["ROGUE"]    = { [1]=physDpsGems,   [2]=physDpsGems,   [3]=physDpsGems }
B.GEMS["PRIEST"]   = { [1]=healerGems,    [2]=healerGems,    [3]=casterDpsGems }
B.GEMS["SHAMAN"]   = { [1]=casterDpsGems, [2]=physDpsGems,   [3]=healerGems  }
B.GEMS["MAGE"]     = { [1]=casterDpsGems, [2]=casterDpsGems, [3]=casterDpsGems }
B.GEMS["WARLOCK"]  = { [1]=casterDpsGems, [2]=casterDpsGems, [3]=casterDpsGems }
B.GEMS["DRUID"]    = { [1]=casterDpsGems, [2]=physDpsGems,   [3]=healerGems  }

-- ── Query API ─────────────────────────────────────────────────────────────────

-- Returns user override entry for a class/spec/slot, or nil
function B.GetOverridesForSlot(class, specTab, slotId)
    local db = RaidInspectorDB and RaidInspectorDB.enchantOverrides
    if not db then return nil end
    local ct = db[class]
    if not ct then return nil end
    local st = ct[specTab]
    if not st then return nil end
    return st[slotId]
end

-- Returns the active enchant database table (sweat or normal)
local function GetActiveEnchantTable()
    if RaidInspectorDB and RaidInspectorDB.checkMode == "sweat" then
        return B.SWEAT_ENCHANTS
    end
    return B.ENCHANTS
end

-- Returns: true (matches), false (wrong enchant), nil (no recommendation for this slot/spec)
-- Checks BOTH user overrides and the active enchant table (union).
-- In sweat mode, uses SWEAT_ENCHANTS instead of ENCHANTS.
function B.IsRecommendedEnchant(class, specTab, slotId, actualEnchantId)
    if not class or specTab == 0 or not slotId then return nil end

    -- Check user overrides first
    local override = B.GetOverridesForSlot(class, specTab, slotId)
    if override then
        for _, id in ipairs(override.ids) do
            if id == actualEnchantId then return true end
        end
    end

    -- Check active table (sweat or normal)
    local enchTable = GetActiveEnchantTable()
    local classTbl = enchTable[class]
    if not classTbl then return (override and false) or nil end
    local specTbl = classTbl[specTab]
    if not specTbl then return (override and false) or nil end
    local rec = specTbl[slotId]
    if not rec then return (override and false) or nil end

    for _, id in ipairs(rec.ids) do
        if id == actualEnchantId then return true end
    end
    return false
end

-- Returns the recommended enchant name string, or nil
function B.GetRecommendedEnchantName(class, specTab, slotId)
    if not class or specTab == 0 or not slotId then return nil end

    local parts = {}

    -- Active table name
    local enchTable = GetActiveEnchantTable()
    local classTbl = enchTable[class]
    if classTbl then
        local specTbl = classTbl[specTab]
        if specTbl and specTbl[slotId] then
            table.insert(parts, specTbl[slotId].name)
        end
    end

    -- Override name
    local override = B.GetOverridesForSlot(class, specTab, slotId)
    if override and override.name then
        table.insert(parts, override.name)
    end

    if #parts == 0 then return nil end
    return table.concat(parts, " / ")
end

-- Returns merged list of all recommended enchant IDs (active table + overrides)
function B.GetAllRecommendedIds(class, specTab, slotId)
    local result = {}
    local seen = {}

    -- Active table
    local enchTable = GetActiveEnchantTable()
    local classTbl = enchTable[class]
    if classTbl then
        local specTbl = classTbl[specTab]
        if specTbl and specTbl[slotId] then
            for _, id in ipairs(specTbl[slotId].ids) do
                if not seen[id] then
                    table.insert(result, id)
                    seen[id] = true
                end
            end
        end
    end

    -- Overrides
    local override = B.GetOverridesForSlot(class, specTab, slotId)
    if override then
        for _, id in ipairs(override.ids) do
            if not seen[id] then
                table.insert(result, id)
                seen[id] = true
            end
        end
    end

    return result
end

-- ── Enchant Override Management ───────────────────────────────────────────────

function B.AddEnchantOverride(class, specTab, slotId, enchantId, name, skipRefresh)
    if not RaidInspectorDB then return false end
    local db = RaidInspectorDB.enchantOverrides
    if not db then return false end

    -- Check if already in hardcoded tables (both normal and sweat)
    for _, tbl in ipairs({ B.ENCHANTS, B.SWEAT_ENCHANTS }) do
        local ct = tbl[class]
        if ct then
            local st = ct[specTab]
            if st and st[slotId] then
                for _, id in ipairs(st[slotId].ids) do
                    if id == enchantId then return false end  -- already recommended
                end
            end
        end
    end

    -- Check if already in overrides
    db[class] = db[class] or {}
    db[class][specTab] = db[class][specTab] or {}

    local existing = db[class][specTab][slotId]
    if existing then
        for _, id in ipairs(existing.ids) do
            if id == enchantId then return false end  -- already present
        end
        table.insert(existing.ids, enchantId)
        existing.name = existing.name .. " / " .. (name or tostring(enchantId))
    else
        db[class][specTab][slotId] = {
            ids = { enchantId },
            name = name or ("Enchant #" .. enchantId),
        }
    end

    -- Re-evaluate all scanned players so the change takes effect immediately
    if not skipRefresh then
        RaidInspectorData.ReEvaluateAll()
        RaidInspector.Fire("SCAN_UPDATED")
    end
    return true
end

function B.RemoveEnchantOverride(class, specTab, slotId, enchantId)
    if not RaidInspectorDB then return end
    local db = RaidInspectorDB.enchantOverrides
    if not db or not db[class] or not db[class][specTab] or not db[class][specTab][slotId] then return end

    local rec = db[class][specTab][slotId]
    local found = false
    for i, id in ipairs(rec.ids) do
        if id == enchantId then
            table.remove(rec.ids, i)
            found = true
            break
        end
    end

    -- Rebuild name from remaining IDs
    if #rec.ids == 0 then
        db[class][specTab][slotId] = nil
    else
        local names = {}
        for _, id in ipairs(rec.ids) do
            table.insert(names, B.GetEnchantName(id) or ("Enchant #" .. id))
        end
        rec.name = table.concat(names, " / ")
    end

    -- Re-evaluate all scanned players so the removal takes effect immediately
    if found then
        RaidInspectorData.ReEvaluateAll()
        RaidInspector.Fire("SCAN_UPDATED")
    end
end

-- ── Enchant Name Lookup ───────────────────────────────────────────────────────
-- Comprehensive mapping of enchant effect IDs → display names.
-- Used to show human-readable enchant names in the UI for ANY enchant,
-- not just the ones in the BiS recommendation tables.

B.ENCHANT_NAMES = {
    -- Arcanums (head and legs)
    [2543] = "Arcanum of Rapidity",
    [2544] = "Arcanum of Focus",
    [2545] = "Arcanum of Protection",
    [1506] = "Voracity: +8 Str",
    [1507] = "Voracity: +8 Sta",
    [1508] = "Voracity: +8 Agi",
    [1509] = "Voracity: +8 Int",
    [1510] = "Voracity: +8 Spi",
    [1483] = "Rumination: +150 Mana",
    [1503] = "Constitution: +150 HP",
    [1504] = "Tenacity: +125 Armor",
    [1505] = "Resilience: +20 Fire",
    -- Class enchants (Zul'Gurub) and guards (Naxxramas)
    [2583] = "Presence of Might",
    [2584] = "Syncretist's Sigil",
    [2585] = "Death's Embrace",
    [2586] = "Falcon's Call",
    [2587] = "Vodouisant's Vigilant Embrace",
    [2588] = "Presence of Sight",
    [2589] = "Hoodoo Hex",
    [2590] = "Prophetic Aura",
    [2591] = "Animist's Caress",
    [2681] = "Savage Guard: +10 Nature",
    [2682] = "Ice Guard: +10 Frost",
    [2683] = "Shadow Guard: +10 Shadow",

    -- Armor kits (chest, legs, hands, feet)
    [15]   = "Light Kit",
    [8481] = "Medium Kit",
    [8482] = "Mystic Medium Kit",
    [8483] = "Forceful Medium Kit",
    [8484] = "Heavy Kit",
    [8485] = "Mystic Heavy Kit",
    [8486] = "Forceful Heavy Kit",
    [8487] = "Thick Kit",
    [8488] = "Forceful Thick Kit",
    [8489] = "Mystic Thick Kit",
    [8490] = "Rugged Kit",
    [8491] = "Forceful Rugged Kit",
    [8492] = "Mystic Rugged Kit",
    [8719] = "Wild Leather Kit",
    [2503] = "Core Kit",

    -- Shoulders
    [2483] = "Flame Mantle: +5 Fire",
    [2484] = "Frost Mantle: +5 Frost",
    [2485] = "Arcane Mantle: +5 Arcane",
    [2486] = "Nature Mantle: +5 Nature",
    [2487] = "Shadow Mantle: +5 Shadow",
    [2488] = "Chromatic Mantle: +5 All",
    [2604] = "Zandalar Signet of Serenity",
    [2605] = "Zandalar Signet of Mojo",
    [2606] = "Zandalar Signet of Might",
    [2715] = "Resilience of the Scourge",
    [2716] = "Fortitude of the Scourge",
    [2717] = "Might of the Scourge",
    [2721] = "Power of the Scourge",

    -- Strength
    [248]  = "+3 Strength",
    [823]  = "+4 Strength",
    [856]  = "+5 Strength",
    [927]  = "+7 Strength",
    [1885] = "+9 Strength",
    [8207] = "+10 Strength",
    [2563] = "+15 Strength",
    [8215] = "+25 Strength (2H)",

    -- Agility
    [247]  = "+3 Agility",
    [849]  = "+3 Agility",
    [8204] = "+4 Agility",
    [904]  = "+5 Agility",
    [7667] = "+5 Agility",
    [1887] = "+7 Agility",
    [2618] = "Lesser Agility (2H)",
    [7656] = "+9 Agility",
    [8206] = "+10 Agility",
    [2564] = "+15 Agility",
    [2646] = "+25 Agility (2H)",

    -- Stamina
    [41]   = "+2 Stamina",
    [66]   = "+3 Stamina",
    [242]  = "+3 Stamina",
    [254]  = "+4 Stamina",
    [852]  = "+5 Stamina",
    [850]  = "+6 Stamina",
    [929]  = "+7 Stamina",
    [908]  = "+8 Stamina",
    [1886] = "+9 Stamina",
    [1892] = "+10 Stamina",
    [7663] = "+12 Stamina",

    -- Intellect
    [24]   = "+2 Intellect",
    [246]  = "+3 Intellect",
    [8734] = "+3 Intellect",
    [843]  = "+4 Intellect",
    [723]  = "+5 Intellect (2H)",
    [905]  = "+5 Intellect",
    [857]  = "+6 Intellect",
    [1883] = "+7 Intellect",
    [913]  = "+8 Intellect",
    [1901] = "+9 Intellect",
    [1904] = "+9 Intellect (2H)",
    [7659] = "+9 Intellect",
    [1893] = "+10 Intellect",
    [2568] = "+22 Intellect",

    -- Spirit and mana
    [243]  = "+3 Spirit",
    [255]  = "+3 Spirit",
    [8203] = "+4 Spirit",
    [851]  = "+5 Spirit",
    [907]  = "+7 Spirit",
    [1884] = "+9 Spirit",
    [1890] = "+9 Spirit",
    [1903] = "+9 Spirit (2H)",
    [7660] = "+12 Spirit",
    [2567] = "+22 Spirit",
    [7661] = "Wisdom: +6 Int +5 Spi",
    [2565] = "+4 Mana per 5 sec",

    -- All stats
    [847]  = "+1 All Stats",
    [866]  = "+2 All Stats",
    [928]  = "+3 All Stats",
    [1891] = "+4 All Stats",

    -- Spell power
    [8218] = "+6 Spell Power",
    [7655] = "+12 Spell Power",
    [7665] = "+16 Spell Power",
    [2504] = "+30 Spell Power",
    [8211] = "+55 Spell Power (2H)",
    [7662] = "Spellblasting (2H)",
    [7646] = "Holy Power",
    [7647] = "Arcane Power",
    [8213] = "Natural Power",
    [2614] = "Shadow Power",
    [2615] = "Frost Power",
    [2616] = "Fire Power",
    [2443] = "Winter's Might",

    -- Healing
    [8208] = "Minor Healing Power",
    [8219] = "+11 Healing",
    [8209] = "+16 Healing",
    [2566] = "+24 Healing",
    [2617] = "+35 Healing",
    [2505] = "+55 Healing",
    [8212] = "+100 Healing (2H)",

    -- Defense, armor and absorption
    [924]  = "+3 Defense",
    [925]  = "+5 Defense",
    [923]  = "+7 Defense",
    [8214] = "+9 Defense",
    [783]  = "+10 Armor",
    [744]  = "+20 Armor",
    [848]  = "+30 Armor",
    [884]  = "+60 Armor",
    [1889] = "+70 Armor",
    [2622] = "+1% Dodge",
    [44]   = "Minor Absorption",
    [63]   = "Lesser Absorption",
    [8220] = "Absorption",

    -- Resistances
    [65]   = "+2 All Resistances",
    [903]  = "+3 All Resistances",
    [1888] = "+5 All Resistances",
    [256]  = "+10 Fire Resistance",
    [2463] = "+12 Fire Resistance",
    [2619] = "+15 Fire Resistance",
    [2620] = "+15 Nature Resistance",
    [804]  = "+10 Shadow Resistance",
    [926]  = "+8 Frost Resistance",

    -- Haste, movement, threat and stealth
    [931]  = "Minor Haste",
    [911]  = "Minor Speed",
    [8737] = "Speed",
    [464]  = "Mithril Spurs",
    [930]  = "Riding Skill",
    [910]  = "Stealth",
    [2613] = "+2% Threat",
    [2621] = "Subtlety",

    -- Professions
    [844]  = "Mining +2",
    [906]  = "Mining +5",
    [845]  = "Herbalism +2",
    [909]  = "Herbalism +5",
    [846]  = "Fishing +2",
    [865]  = "Skinning +5",
    [8210] = "Skinning +10",
    [8695] = "Lotus Claw",

    -- Weapon procs
    [1900] = "Crusader",
    [803]  = "Fiery Weapon",
    [36]   = "Fiery Blaze",
    [1894] = "Icy Chill",
    [1898] = "Lifestealing",
    [1899] = "Unholy Weapon",
    [912]  = "Demonslaying",
    [8216] = "Insight",
    [8217] = "Revelation",
    [8721] = "Recovery",
    [249]  = "Beastslaying +2",
    [853]  = "Beastslaying +6",
    [854]  = "Elemental Slayer +6",

    -- Weapon damage
    [250]  = "+1 Weapon Damage",
    [241]  = "+2 Weapon Damage",
    [943]  = "+3 Weapon Damage",
    [805]  = "+4 Weapon Damage",
    [1897] = "+5 Weapon Damage",
    [8205] = "+6 Damage (2H)",
    [963]  = "+7 Damage (2H)",
    [1896] = "+9 Damage (2H)",
    [34]   = "Counterweight (2H)",
    [37]   = "Weapon Chain",

    -- Shields
    [863]  = "+2% Block",
    [7664] = "Shield: Critical Strike",
    [43]   = "Iron Spike",
    [463]  = "Mithril Spike",
    [1704] = "Thorium Spike",

    -- Scopes
    [30]   = "Crude Scope",
    [32]   = "Standard Scope",
    [33]   = "Accurate Scope",
    [663]  = "Deadly Scope",
    [664]  = "Sniper Scope",
    [2523] = "Biznicks Accurascope",
    [8720] = "SAF-T Precision Scope",
}

-- Returns the enchant display name for any enchant effect ID, or nil
function B.GetEnchantName(enchantId)
    if not enchantId or enchantId == 0 then return nil end
    return B.ENCHANT_NAMES[enchantId]
end

-- Returns gem guidance table { meta, red, blue, yellow, prismatic } or nil
function B.GetGemGuidance(class, specTab)
    if not class or specTab == 0 then return nil end
    local classTbl = B.GEMS[class]
    if not classTbl then return nil end
    return classTbl[specTab]
end
