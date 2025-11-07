# 🎯 Sniper Duels
### *Competitive Sniper Combat for Garry's Mod*

<div align="center">

**Version 1.0.0** | *Geïnspireerd door Roblox Sniper Duels*

[![GMod](https://img.shields.io/badge/GMod-Addon-blue.svg)](https://store.steampowered.com/app/4000/Garrys_Mod/)
[![Lua](https://img.shields.io/badge/Lua-5.1-purple.svg)](https://www.lua.org/)
[![License](https://img.shields.io/badge/License-Free-green.svg)](LICENSE)

</div>

---

## 📖 Over Sniper Duels

**Sniper Duels** is een competitieve sniper-only duel addon voor Garry's Mod. Het draait bovenop Sandbox en biedt intense 1v1 of 4v4 gevechten met realistische ARC9 snipers. Verdien coins, unlock cosmetics, en klim de leaderboards op!

### ✨ Belangrijkste Features

🎮 **Competitief Duelsysteem**
- Best of 6 rondes (eerste naar 4 wint)
- Automatische matchmaking met queue
- Red vs Blue team battles
- One-shot kill mechanics

💰 **Economy & Progression**
- Verdien coins per kill, headshot en match win
- Shop met weapon skins en cosmetics
- Permanente statistieken tracking
- Leaderboards (kills, K/D, headshots)

🎨 **Modern UI**
- Clean F4 menu met 5 tabs
- Minimalistisch competitief HUD
- Custom scoreboard (TAB)
- Match-end MVP scherm

👻 **Spectator Mode**
- 3 camera modes (1st person, 3rd person, free cam)
- Cycle door alive teammates
- Cinematic camera bewegingen

---

## 📦 Vereisten

### Verplicht
- ✅ **Garry's Mod** (up-to-date versie)
- ✅ **[ARC9 Base](https://steamcommunity.com/workshop/)** - Weapon framework
- ✅ **[ARC9 - Escape from Tarkov](https://steamcommunity.com/workshop/)** - Weapon pack
  - Inclusief: SV-98, AWM, Mosin-Nagant

### Optioneel
- 🔧 **ULX Admin Mod** - Voor extra admin commands
- 🗺️ **Open maps** - Best met lange sightlines (bijv. gm_construct, gm_flatgrass)

---

## 🚀 Snelle Installatie

### Voor Spelers
1. **Subscribe** op Steam Workshop (wanneer gepubliceerd), OF:
2. **Download** de addon en plaats in `garrysmod/addons/`
3. **Herstart** Garry's Mod of type `lua_refresh` in console
4. **Klaar!** Druk op **F4** om te beginnen

### Voor Server Owners
1. Plaats de `Sniper Duels` folder in `garrysmod/addons/`
2. Zorg dat **ARC9** dependencies geïnstalleerd zijn
3. Restart de server
4. (Optioneel) Configure spawn points met `sd_setspawn`

📚 **Gedetailleerde instructies?** → Zie [INSTALL.md](INSTALL.md)

---

## 🎮 Hoe te Spelen

### Match Starten
```
1. Druk op F4 of type !joinduel in chat
2. Wacht op andere spelers (minimum 2)
3. 5 seconden countdown
4. FIGHT! 🔫
```

### Game Modes

| Mode | Omschrijving | Command |
|------|--------------|---------|
| 🔫 **Duel** | Competitief ranked duel | `!joinduel` of F4 → Play |
| 🎯 **Range** | Practice met unlimited ammo | `!shooting` of F4 → Range |

### Controls
- **F4** - Open/sluit menu
- **TAB** - Scoreboard
- **A/D** - Wissel spectator target (wanneer dood)
- **SPACE** - Verander camera mode (spectator)

---

## 💰 Economy Systeem

### Coins Verdienen
| Actie | Beloning |
|-------|----------|
| 🏆 Match Win | **150 coins** |
| ✅ Ronde Win | **25 coins** |
| 💥 Kill | **5 coins** |
| 🎯 Headshot | **+10 coins** (bonus) |

### Shop Items
- 🎨 Weapon Skins & Camos (500-1500 coins)
- ✨ Bullet Trail Effects (1000 coins)
- 🏅 Nameplates & Badges (2000+ coins)
- *Meer items komen binnenkort!*

---

## 🛠️ Admin Commands

### Match Beheer
```lua
sd_forcestart       -- Force start match
sd_forceend         -- Force end match
sd_reset            -- Reset hele systeem
sd_kick <player>    -- Kick uit match
```

### Economy
```lua
sd_givecoins <player> <amount>  -- Geef coins
sd_resetstats <player>          -- Reset stats
```

### Spawns
```lua
sd_setspawn <1|2>   -- Zet spawn (1=Red, 2=Blue)
sd_clearspawns      -- Reset spawns
```

📋 **Alle commands?** → Zie [CONFIGURATION.md](CONFIGURATION.md)

---

## 📊 Features Overzicht

<table>
<tr>
<td width="50%">

### 🎯 Gameplay
- ✅ Best of 6 rondes
- ✅ One-shot kills
- ✅ Team balancing
- ✅ 2 minuten per ronde
- ✅ Limited ammo (5 schoten)
- ✅ ARC9 realistische mechanics

</td>
<td width="50%">

### 💻 Systemen
- ✅ Persistent data opslag
- ✅ Auto-save (elke 5 min)
- ✅ Leaderboards
- ✅ ULX integratie
- ✅ Multi-map support
- ✅ Performance geoptimaliseerd

</td>
</tr>
</table>

---

## 📂 Project Structuur

```
Sniper Duels/
├── 📄 addon.json
├── 📖 README.md (dit bestand)
├── 📘 INSTALL.md (installatie guide)
├── ⚙️ CONFIGURATION.md (admin/config docs)
├── ✨ FEATURES.md (volledige feature lijst)
├── 📝 CHANGELOG.md (versie geschiedenis)
└── 📁 lua/
    ├── autorun/
    │   └── sniperduels_init.lua
    └── sniperduels/
        ├── shared.lua          # Config & gedeelde code
        ├── init.lua            # Server init
        ├── cl_init.lua         # Client init
        ├── sv_*.lua            # Server modules (8 files)
        └── cl_*.lua            # Client modules (4 files)
```

---

## 🎓 Quick Reference

### Speler Commands
| Command | Omschrijving |
|---------|--------------|
| `!joinduel` | Join queue |
| `!leave` | Verlaat queue |
| `!shooting` | Enter practice range |
| `!menu` | Open F4 menu |
| `!stats` / `sd_stats` | Bekijk je stats |

### Admin Commands (Top 5)
| Command | Gebruik |
|---------|---------|
| `sd_forcestart` | Start match nu |
| `sd_reset` | Reset alles |
| `sd_givecoins <player> <amount>` | Geef coins |
| `sd_setspawn <1\|2>` | Zet spawn point |
| `!sdstart` (ULX) | ULX force start |

---

## 🐛 Troubleshooting

<details>
<summary><b>Menu opent niet (F4 doet niets)</b></summary>

- Check console voor Lua errors
- Type `lua_refresh` in console
- Herstart GMod volledig
- Verifieer dat addon in `addons/` folder staat
</details>

<details>
<summary><b>Geen wapens bij spawn</b></summary>

- Controleer of ARC9 Base geïnstalleerd is
- Controleer of ARC9 EFT weapons geïnstalleerd zijn
- Bekijk server console voor weapon errors
- Probeer eerst shooting range mode
</details>

<details>
<summary><b>Spawns werken niet goed</b></summary>

- Admin: gebruik `sd_setspawn 1` en `sd_setspawn 2`
- Of gebruik `sd_reloadspawns` om opnieuw te detecteren
- Zorg dat map spawn points heeft (info_player_start)
</details>

💡 **Meer hulp nodig?** Check de [INSTALL.md](INSTALL.md) troubleshooting sectie

---

## 📈 Roadmap

### 🎯 Version 1.1 (Binnenkort)
- [ ] Meer weapon skins
- [ ] Achievement systeem
- [ ] Daily challenges
- [ ] Hit marker effects
- [ ] Sound effects pack

### 🚀 Version 1.2 (Toekomst)
- [ ] Tournament mode
- [ ] Seasonal leaderboards
- [ ] Clan/team systeem
- [ ] Replay systeem
- [ ] Custom map editor

---

## 🤝 Contributing

Feedback en suggesties zijn welkom! Als je bugs vindt of features wilt voorstellen:

1. Open een issue op GitHub (indien beschikbaar)
2. Contact de developer via Steam Workshop
3. Join de community Discord (indien beschikbaar)

---

## 📜 Credits & Licentie

**Ontwikkeld door:** Benjamin  
**Geïnspireerd door:** Roblox Sniper Duels  
**Weapon Framework:** ARC9 by Arctic  
**Engine:** Source Engine (GMod)

**Licentie:** Free to use and modify  
**Release Datum:** 7 November 2025

---

## 🌟 Support het Project

Als je Sniper Duels leuk vindt:
- ⭐ Geef een rating op Steam Workshop
- 💬 Deel met je vrienden
- 🐛 Report bugs zodat we kunnen verbeteren
- 💡 Suggereer nieuwe features

---

<div align="center">

### 🎯 Klaar om te snipen?

**[📥 Download Nu](.)** | **[📖 Docs](INSTALL.md)** | **[⚙️ Config](CONFIGURATION.md)** | **[✨ Features](FEATURES.md)**

*Veel plezier en happy sniping!* 🔫

---

Made with ❤️ for the Garry's Mod community

</div>
