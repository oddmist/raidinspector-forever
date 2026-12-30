# Teräs Raid Inspector

A WoW Forever addon that inspects all raid and party members for missing or incorrect enchants. Built for raid leaders and officers who want to ensure their group is properly prepared before pulling.

![Interface: 16001](https://img.shields.io/badge/Interface-16001-blue) ![WoW Version: Forever](https://img.shields.io/badge/WoW-Forever-yellow)

## Features

- **Full raid scanning** — Inspects all group members' gear and enchants via a throttled queue that avoids server disconnects
- **Decent enchant database** — A pool of good enough enchants for all 9 classes and 29 specs, covering arcanums, armor kits, necklace, weapon, shield and off-hand enchants, and hunter scopes
- **Sweat Mode** — A stricter enchant validation mode that only accepts the best enchants (e.g., only a Mystic Rugged Kit or Minor Haste on most caster gloves, not a Mystic Thick Kit)
- **Whisper and announce** — Send gear issues directly to individual players or post a summary to raid/party chat
- **Enchant override editor** — Customize recommendations per class/spec/slot through an in-game editor
- **Import/Export** — Share enchant override configurations with other officers via copy-paste strings
- **Per-player detail panel** — Click any player to see a slot-by-slot breakdown with item tooltips, and actual vs recommended enchants
- **Spec detection** — Automatically detects each player's spec from their talent trees, telling Feral cats from bears and Shockadins from Retribution

## Installation

1. Download the latest zip from [Releases](https://github.com/oddmist/raidinspector-forever/releases)
2. Extract it so that the `RaidInspector` folder ends up in your WoW addons directory:
   ```
   World of Warcraft/_forever_/Interface/AddOns/RaidInspector/
   ```
3. Restart WoW or type `/reload` if already in-game

## Usage

### Slash Commands

| Command | Description |
|---------|-------------|
| `/ri` | Toggle the main window |
| `/ri scan` | Start scanning all group members |
| `/ri stop` | Stop an in-progress scan |
| `/ri reset` | Clear all data and start a fresh scan |
| `/ri show <name>` | Open the detail panel for a specific player |
| `/ri target` | Inspect your current target |
| `/ri whisper` | Whisper all players who have gear issues |
| `/ri whisper <name>` | Whisper a specific player about their issues |
| `/ri announce` | Post gear check results to raid/party chat |
| `/ri editor` | Toggle the enchant override editor |
| `/ri debugspec` | Toggle spec detection debug output |

### Main Window

The main window shows a scrollable list of all scanned players, sorted by issue severity:

- **Red** — Missing enchants on required slots
- **Orange** — Wrong enchants (not in the recommended list for their spec)
- **Green** — All enchants look good
- **Blue** — Out of range, can be retried with Rescan Failed
- **Gray** — Unscanned or offline

**Sidebar:**
- **Check mode** — How strict to judge: Presence (any enchant counts), Recommended (any decent enchant) or Sweat (only the best)
- **Enchant Editor** — Open the enchant override editor
- **Import / Export** — Share overrides as copy-paste strings

**Buttons:**
- **Scan / Stop** — Start or stop scanning
- **Target** — Inspect your current target
- **Rescan Failed** — Retry only the players who were out of range
- **Issues Only** — Filter the list to show only players with problems
- **Whisper** — Send individual whisper messages to all players with issues
- **Announce** — Post a summary to raid or party chat (shows confirmation dialog)
- **Reset** — Clear all scan data

Click any player row to open their detail panel.

### Detail Panel

Shows a slot-by-slot breakdown for one player:

- **Slot** — Equipment slot name
- **Item** — Item name colored by quality (hover for tooltip)
- **Actual** — The enchant currently on the item (green = good, red = missing, orange = wrong)
- **Recommended** — What enchants are considered acceptable for their class/spec

Right-clicking a "wrong" enchant offers to add it to the recommended list as a custom override.

### Enchant Override Editor

Customize which enchants are considered acceptable:

1. Open with `/ri editor` or from the sidebar
2. Select a class and spec from the dropdowns
3. Each row shows the default recommendation and any custom overrides
4. Use **[+]** to add an enchant by its effect ID
5. Use **[-]** to remove a custom override
6. Use **Import/Export** to share configurations with other officers

### Sweat Mode

When enabled, Sweat Mode applies a stricter set of enchant recommendations: the best option by stat weights, plus the usual guide pick where the two disagree.

Key differences from normal mode:
- **Lower ranks**: +7 where +9 exists, +3 Stats and Thick Kits are flagged
- **Head and legs**: Damage and healing casters need Arcanum of Focus (Spirit healers may also use Voracity); Intellect and mana librams are flagged
- **Gloves**: Elemental needs Natural Power, Arcane and Balance may use their school-damage enchants
- **Weapon**: Melee need Crusader, with a few spec exceptions such as Spellblasting for Retribution
- **Tanks**: Both threat and mitigation sets are recognized

## Enchant Database Coverage

The addon ships with recommendations for every class and spec combination in WoW Forever:

| Class | Specs |
|-------|-------|
| Warrior | Arms, Fury, Protection |
| Paladin | Holy, Protection, Retribution, Shockadin |
| Hunter | Beast Mastery, Marksmanship, Survival |
| Rogue | Assassination, Combat, Subtlety |
| Priest | Discipline, Holy, Shadow |
| Shaman | Elemental, Enhancement, Restoration |
| Mage | Arcane, Fire, Frost |
| Warlock | Affliction, Demonology, Destruction |
| Druid | Balance, Feral (Cat), Feral (Bear), Restoration |

Enchant slots covered: Head, Neck, Chest, Legs, Feet, Wrists, Hands, Back, Main Hand, Off Hand (weapons, shields and held off-hands), and Ranged (hunter scopes).

Shoulders are not checked. Until Zul'Gurub opens, only the Argent Dawn resistance mantles exist for them.

An enchant is decent when it is one of the best options for the spec or the next rank down. Enchants from raids that are not open yet are accepted but never recommended.

## How It Works

1. **Scanning**: Uses WoW's `NotifyInspect` API with a 1.2-second throttle between requests to avoid server issues. Each player has 3 seconds to respond. Their items arrive in pieces, so the gear is read until all of it is in, for at most 4 more seconds. Players whose gear stays incomplete are marked as Timeout and can be retried with Rescan Failed.

2. **Enchant detection**: Parses the enchant effect ID from each item's link (`|Hitem:itemID:enchantID:...|h`). These are SpellItemEnchantment IDs, not spell IDs.

3. **Spec detection**: Reads the points spent in each talent tree through `C_Traits`, for yourself and for each inspected player. A druid with most points in Feral Combat is a cat with 3/3 Shredding Attacks and a bear without. A paladin with Holy Shock and most points in Retribution is a Shockadin.

4. **Evaluation**: Compares each player's actual enchants against the recommendation database for their class/spec. User overrides are merged with the built-in data.

## SavedVariables

All data is stored in `RaidInspectorDB`:

- **Player scan data** — Cached between sessions (cleared on reset)
- **Enchant overrides** — Custom recommendations persist across sessions
- **Check mode** — Remembered between sessions

## Development

The icons in `Media/` are drawn by `python3 tools/make_media.py`.

The font is [Overpass](https://github.com/RedHatOfficial/Overpass) SemiBold, used under the SIL Open Font License (`Media/OFL.txt`). `tools/make_font.py` adjusts its line height.

Pushing a `v*` tag builds the zip, creates the GitHub release and writes the version into the TOC on `master`.

## License

MIT

## Author

Oddmist — [Teräs](https://www.terasguild.com) guild
