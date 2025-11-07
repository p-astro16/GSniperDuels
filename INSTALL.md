# Sniper Duels - Installation Instructions

## Quick Start Guide

### Prerequisites
Before installing Sniper Duels, make sure you have:
- Garry's Mod installed
- A working GMod server or local game
- **ARC9 Base addon** (required)
- **ARC9 Escape from Tarkov weapons** (required)

---

## Installation Steps

### Method 1: Manual Installation (Recommended)

1. **Download the addon**
   - Locate your Garry's Mod addons folder:
     - Windows: `C:\Program Files (x86)\Steam\steamapps\common\GarrysMod\garrysmod\addons\`
     - Linux: `~/.steam/steam/steamapps/common/GarrysMod/garrysmod/addons/`

2. **Copy addon files**
   - Copy the entire `Sniper Duels` folder into your `addons` directory
   - Your structure should look like:
     ```
     addons/
     └── Sniper Duels/
         ├── addon.json
         ├── lua/
         │   ├── autorun/
         │   └── sniperduels/
         └── README.md
     ```

3. **Install dependencies**
   - Subscribe to **ARC9 Base** on Steam Workshop
   - Subscribe to **ARC9 - Escape from Tarkov** weapons
   - Or download them manually and place in addons folder

4. **Restart your game/server**
   - Fully restart GMod or your server
   - Alternatively, type `lua_refresh` in console (may require map restart)

5. **Verify installation**
   - Join a map (preferably with spawn points like `gm_construct` or `gm_flatgrass`)
   - Press **F4** - the Sniper Duels menu should appear
   - Check console for `[Sniper Duels] Successfully loaded!`

---

### Method 2: Server Installation

For dedicated servers:

1. **Upload files**
   ```bash
   # Navigate to your server's addons directory
   cd /path/to/server/garrysmod/addons/
   
   # Upload the Sniper Duels folder
   # Or use git clone if available
   ```

2. **Set permissions**
   ```bash
   # Ensure server can read/write data
   chmod -R 755 "Sniper Duels"
   ```

3. **Add to server config** (optional)
   - Edit `server.cfg` or `autoexec.cfg`:
   ```
   // Sniper Duels Settings
   hostname "My Sniper Duels Server"
   sv_defaultgamemode "sandbox"
   
   // Load on startup
   exec server_custom.cfg
   ```

4. **Restart server**
   ```bash
   # Stop server
   ./srcds_run -game garrysmod +maxplayers 16 +map gm_construct
   ```

---

## Required Workshop Items

Subscribe to these on Steam Workshop:

1. **ARC9 Base**
   - Search "ARC9" in GMod Workshop
   - Subscribe to the base addon

2. **ARC9 - Escape from Tarkov**
   - Search "ARC9 Escape from Tarkov"
   - Subscribe to weapon pack
   - Ensure it includes: SV-98, AWM, Mosin-Nagant

---

## First Launch

After installation:

1. **Test basic functionality**
   - Load any map with spawn points
   - Press **F4** to open menu
   - Try "Shooting Range" mode first

2. **Setup spawn points** (if needed)
   - As admin, stand at desired spawn location
   - Type: `sd_setspawn 1` (for Red team)
   - Move to opposite side of map
   - Type: `sd_setspawn 2` (for Blue team)

3. **Test a match**
   - Need at least 2 players
   - Both type `!joinduel` in chat
   - Match should start after 5 second countdown

---

## Troubleshooting Installation

### Issue: "No such file or directory" error
**Solution**: 
- Make sure folder name is exactly `Sniper Duels` or `sniperduels`
- Check folder is in `garrysmod/addons/` not in subfolders

### Issue: Menu doesn't open (F4 does nothing)
**Solution**:
- Check console for Lua errors
- Type `lua_refresh` in console
- Verify `addon.json` exists in addon folder
- Restart GMod completely

### Issue: Weapons don't appear
**Solution**:
- Verify ARC9 base is installed
- Verify ARC9 EFT weapons are installed
- Check workshop subscriptions are downloaded
- Type `retry` in console to reconnect

### Issue: "Sniper Duels failed to load"
**Solution**:
- Open console and look for red error messages
- Check file permissions (server)
- Ensure all Lua files are present in `lua/sniperduels/`
- Verify no conflicting addons

### Issue: Players spawn with no weapons
**Solution**:
- Make sure ARC9 weapons are mounted
- Try entering shooting range mode first
- Check server console for weapon class errors
- Verify weapon class names in `shared.lua`

---

## Optional Configuration

After installation, you can customize:

### 1. Game Settings
Edit `lua/sniperduels/shared.lua`:
```lua
SniperDuels.Config.MaxRounds = 6  -- Change to 4 for faster matches
SniperDuels.Config.RoundTime = 120  -- Change to 60 for quick rounds
```

### 2. Economy Settings
```lua
SniperDuels.Config.CoinsPerRound = 25  -- Adjust coin rewards
SniperDuels.Config.CoinsPerMatch = 150
```

### 3. Weapon List
Add or remove weapons:
```lua
SniperDuels.Config.Weapons = {
    "arc9_eft_sv98",
    "arc9_eft_awm",
    "arc9_eft_mosin",
    -- Add more here
}
```

---

## Updating the Addon

To update Sniper Duels:

1. **Backup player data**
   ```
   Copy: garrysmod/data/sniperduels/
   To safe location
   ```

2. **Replace addon files**
   - Delete old `Sniper Duels` folder
   - Copy new version

3. **Restart server**
   - Full restart required
   - Player data will be preserved

4. **Verify**
   - Check version in F4 menu (top right)
   - Test core functionality

---

## Uninstallation

To remove Sniper Duels:

1. **Backup data** (if you want to keep stats)
   ```
   garrysmod/data/sniperduels/ --> Copy elsewhere
   ```

2. **Delete addon folder**
   ```
   Delete: garrysmod/addons/Sniper Duels/
   ```

3. **Clean up data** (optional)
   ```
   Delete: garrysmod/data/sniperduels/
   ```

4. **Restart game/server**

---

## Support

If you encounter issues:

1. Check console for error messages
2. Read `CONFIGURATION.md` for commands
3. Verify all dependencies are installed
4. Try on a clean map like `gm_construct`
5. Test with no other addons enabled

For specific weapon issues, ensure ARC9 and EFT packs are up to date.

---

## Server Requirements

**Minimum:**
- GMod Server
- 2 players
- Standard map with spawn points

**Recommended:**
- 4-16 players
- Dedicated server
- ULX (for admin features)
- Custom maps with clear sightlines

---

## Next Steps

After successful installation:
1. Read `CONFIGURATION.md` for detailed settings
2. Setup custom spawn points for your maps
3. Test all features in shooting range
4. Configure shop items and pricing
5. Invite players and enjoy!

Have fun and happy sniping! 🎯
