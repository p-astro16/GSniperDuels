# Sniper Duels - Configuration Guide

## Installation

1. Place the addon in `garrysmod/addons/sniperduels/`
2. Ensure you have **ARC9 Base** and **ARC9 Escape from Tarkov** weapons installed
3. Restart your server or type `lua_refresh` in console
4. Press **F4** to open the menu

---

## Required Addons

- **ARC9 - Base** (weapon framework)
- **ARC9 - Escape from Tarkov Weapons**
  - arc9_eft_sv98
  - arc9_eft_awm
  - arc9_eft_mosin

---

## Player Commands

### Chat Commands
- `!joinduel` or `/joinduel` - Join matchmaking queue
- `!leave` or `/leave` - Leave queue
- `!shooting` or `/shooting` - Enter shooting range
- `!menu` or `/menu` - Open F4 menu

### Console Commands
- `sd_join` - Join duel queue
- `sd_leave` - Leave queue
- `sd_range` - Enter shooting range
- `sd_stats` - View your stats
- `sd_leaderboard [category]` - View leaderboard (kills, headshots, kdr, coins)

### Keybinds
- **F4** - Open/Close menu
- **TAB** - Scoreboard
- **A/D** - Cycle spectator targets (when dead)
- **SPACE** - Change spectator camera mode

---

## Admin Commands

### Match Control
- `sd_forcestart` - Force start match if enough players in queue
- `sd_forceend` - Force end current match
- `sd_reset` - Reset entire match system
- `sd_kick <player>` - Remove player from match
- `sd_setteam <player> <0|1|2>` - Set player team (0=None, 1=Red, 2=Blue)

### Economy
- `sd_givecoins <player> <amount>` - Give coins to player
- `sd_resetstats <player>` - Reset player's stats and coins

### Spawns
- `sd_setspawn <1|2>` - Set spawn point for team (1=Red, 2=Blue) at your position
- `sd_clearspawns` - Clear all custom spawns and reload defaults
- `sd_reloadspawns` - Reload spawn point system

### Testing
- `sd_god` - Toggle god mode

---

## ULX Integration

If you have ULX installed, these commands are available:

- `!sdstart` or `ulx sniperduelsstart` - Force start match
- `!sdend` or `ulx sniperduelsend` - Force end match
- `!sdreset` or `ulx sniperduelsreset` - Reset system

---

## Configuration

Edit `lua/sniperduels/shared.lua` to customize:

```lua
-- Game Settings
SniperDuels.Config.MaxRounds = 6 -- Best of 6
SniperDuels.Config.RoundTime = 120 -- 2 minutes per round
SniperDuels.Config.RespawnDelay = 3 -- Seconds between rounds
SniperDuels.Config.CountdownTime = 5 -- Lobby countdown
SniperDuels.Config.MinPlayers = 2 -- Minimum to start

-- Economy
SniperDuels.Config.CoinsPerRound = 25
SniperDuels.Config.CoinsPerMatch = 150
SniperDuels.Config.CoinsPerHeadshot = 10
SniperDuels.Config.CoinsPerKill = 5
```

---

## Game Rules

### Match Flow
1. Players join queue via F4 menu or chat command
2. When 2+ players are in queue, 5 second countdown starts
3. Players are split into Red vs Blue teams
4. Match begins - Best of 6 rounds
5. First team to win 4 rounds wins the match
6. Winner gets coins, MVP is displayed

### Round Rules
- One-shot kills with snipers
- 2 minute time limit per round
- Team elimination wins the round
- 3 second respawn between rounds
- 5 shots per magazine (limited ammo)

### Rewards
- **Round Win**: 25 coins (per player)
- **Match Win**: 150 coins (per player)
- **Kill**: 5 coins
- **Headshot**: 10 coins (bonus)

### Weapons
- Random sniper per spawn:
  - SV-98 (Russian precision rifle)
  - AWM (British sniper)
  - Mosin-Nagant (Classic bolt-action)
- Optional: Knife for melee (bonus XP)

### Spectator Mode
- Automatic when dead
- 3 camera modes: First Person, Third Person, Free Cam
- Only spectate alive teammates
- Cycle through targets with A/D

---

## Shop System

Players can spend coins on:
- Weapon skins/camos
- Bullet trail effects
- Nameplate cosmetics
- Custom crosshairs (future)

All purchases are cosmetic only - no pay-to-win!

---

## Data Storage

Player data is saved in:
```
garrysmod/data/sniperduels/players/<steamid64>.txt
```

Data includes:
- Coins
- Kills
- Deaths
- Headshots
- Last played timestamp

Auto-saves every 5 minutes and on shutdown.

---

## Troubleshooting

### No weapons spawning
- Verify ARC9 and EFT weapon pack are installed
- Check console for errors
- Try `lua_refresh` command

### Spawn points not working
- Use `sd_setspawn` as admin to manually set spawns
- Use `sd_reloadspawns` to reset
- Check map has info_player_start entities

### Players stuck in queue
- Admin can use `sd_reset` to clear everything
- Use `sd_forcestart` to manually start match

### Stats not saving
- Check `data/sniperduels/` folder exists
- Verify server has write permissions
- Check console for file errors

---

## Performance Tips

- Recommended max players: 16 (8v8)
- Best experience: 2-8 players (1v1 to 4v4)
- Disable unnecessary plugins during matches
- Use dedicated spawn points for better performance

---

## Credits

**Addon**: Sniper Duels v1.0.0
**Author**: Benjamin
**Inspired by**: Roblox Sniper Duels
**Framework**: ARC9 Weapon Base
**Compatible with**: ULX, Sandbox gamemode

For support and updates, check the workshop page!
