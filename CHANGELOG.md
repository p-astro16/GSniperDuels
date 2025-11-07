# Sniper Duels Changelog

## Version 1.0.0 - Initial Release

### ✨ New Features

#### Core Gameplay
- Implemented competitive 1v1 and 4v4 sniper duel system
- Best of 6 rounds match format
- One-shot kill mechanics for all snipers
- Automatic matchmaking with queue system
- 5-second countdown before match starts
- 2-minute round timer with automatic endings
- 3-second respawn delay between rounds

#### Weapon System
- Integration with ARC9 weapon base
- Three sniper rifles supported:
  - arc9_eft_sv98
  - arc9_eft_awm
  - arc9_eft_mosin
- Limited ammo system (5 rounds per magazine)
- Weapon restriction enforcement
- Optional knife melee weapon
- Shooting range mode with unlimited ammo

#### Economy & Progression
- Coin-based economy system
- Rewards:
  - 25 coins per round win
  - 150 coins per match win
  - 10 coins per headshot
  - 5 coins per kill
- Persistent data storage using JSON
- Auto-save every 5 minutes
- Starting coins: 500 for new players

#### User Interface
- Modern F4 menu with 5 tabs:
  - Play Duel
  - Shooting Range
  - Shop
  - Stats
  - Settings
- Custom HUD system:
  - Round counter
  - Team scores
  - Health and ammo display
  - Custom crosshair
  - Announcement system
- Match end screen with MVP display
- Custom scoreboard (TAB key)

#### Shop System
- Purchase cosmetics with coins
- Available items:
  - Red Camo (500 coins)
  - Blue Camo (500 coins)
  - Gold Sniper (1500 coins)
  - Trail Effect (1000 coins)
  - MVP Nameplate (2000 coins)

#### Statistics Tracking
- Individual player stats:
  - Kills
  - Deaths
  - Headshots
  - K/D ratio
  - Headshot percentage
  - Total coins
- Leaderboard system with multiple categories
- Real-time stat updates

#### Spectator Mode
- Auto-enable when dead
- Three camera modes:
  - First person
  - Third person
  - Free roam (cinematic)
- Cycle through alive teammates
- Smart camera controls (A/D keys)

#### Team System
- Red vs Blue team assignment
- Automatic team balancing
- Team-colored player models
- Friendly fire prevention
- Team-only spectating

#### Spawn System
- Auto-detection of map spawn points
- Custom spawn point creation
- Team-specific spawn locations
- Best spawn selection algorithm
- Admin spawn management commands

#### Admin Tools
- Match control:
  - Force start: `sd_forcestart`
  - Force end: `sd_forceend`
  - Reset system: `sd_reset`
  - Kick from match: `sd_kick`
  - Set team: `sd_setteam`
- Economy management:
  - Give coins: `sd_givecoins`
  - Reset stats: `sd_resetstats`
- Spawn management:
  - Set spawn: `sd_setspawn`
  - Clear spawns: `sd_clearspawns`
  - Reload spawns: `sd_reloadspawns`
- Testing tools:
  - God mode: `sd_god`

#### ULX Integration
- ULX command support:
  - `!sdstart` / `ulx sniperduelsstart`
  - `!sdend` / `ulx sniperduelsend`
  - `!sdreset` / `ulx sniperduelsreset`
- Admin permission system
- ULX logging integration

#### Chat Commands
- `!joinduel` / `/joinduel` - Join queue
- `!leave` / `/leave` - Leave queue
- `!shooting` / `/shooting` - Enter range
- `!menu` / `/menu` - Open F4 menu

#### Console Commands
- `sd_join` - Join duel queue
- `sd_leave` - Leave queue
- `sd_range` - Enter shooting range
- `sd_stats` - View personal stats
- `sd_leaderboard` - View leaderboards

---

### 🎨 UI/UX Improvements
- Clean, minimal HUD design
- Color-coded team elements
- Smooth fade-in/out animations
- Responsive menu system
- Clear announcement messages
- Professional scoreboard layout

---

### ⚙️ Technical Features
- Efficient network synchronization
- Optimized HUD rendering
- Smart entity management
- Minimal server performance impact
- Clean code architecture
- Modular file structure

---

### 📁 File Structure
```
Sniper Duels/
├── addon.json
├── README.md
├── INSTALL.md
├── CONFIGURATION.md
├── FEATURES.md
├── CHANGELOG.md
└── lua/
    ├── autorun/
    │   └── sniperduels_init.lua
    └── sniperduels/
        ├── shared.lua              # Config & shared code
        ├── init.lua                # Server initialization
        ├── cl_init.lua             # Client initialization
        ├── sv_match.lua            # Match system
        ├── sv_rounds.lua           # Round system
        ├── sv_weapons.lua          # Weapon handling
        ├── sv_spawning.lua         # Spawn system
        ├── sv_economy.lua          # Coin & data system
        ├── sv_stats.lua            # Statistics tracking
        ├── sv_admin.lua            # Admin commands
        ├── cl_hud.lua              # HUD rendering
        ├── cl_menu.lua             # F4 menu
        ├── cl_scoreboard.lua       # Scoreboard
        └── cl_spectator.lua        # Spectator mode
```

---

### 🐛 Known Issues
- None currently reported

---

### 📝 Notes
- Requires ARC9 Base addon
- Requires ARC9 Escape from Tarkov weapons
- Compatible with Sandbox gamemode
- Works on any map with spawn points
- ULX support is optional but recommended

---

### 🙏 Credits
- **Development**: Benjamin
- **Inspiration**: Roblox Sniper Duels
- **Weapon Framework**: ARC9 by Arctic
- **Special Thanks**: GMod community

---

## Planned Updates

### Version 1.1.0 (Planned)
- Additional weapon support
- More shop items
- Achievement system
- Custom map support
- Sound effects pack
- Hit marker effects
- Kill streak system

### Version 1.2.0 (Planned)
- Tournament mode
- Seasonal leaderboards
- Clan/team system
- Daily challenges
- Custom crosshair editor
- Replay system

---

**Release Date**: 2025-11-07
**Engine**: Garry's Mod (Source Engine)
**Language**: Lua
**License**: Free to use and modify

For bug reports, feature requests, or support, please contact the developer or check the workshop page.

Thank you for using Sniper Duels! 🎯
