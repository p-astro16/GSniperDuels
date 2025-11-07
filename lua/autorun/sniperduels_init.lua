-- Sniper Duels - Main Initialization
-- This file loads the addon on both client and server

SniperDuels = SniperDuels or {}
SniperDuels.Version = "1.0.0"
SniperDuels.Author = "Benjamin"

-- Print startup message
print("[Sniper Duels] Loading version " .. SniperDuels.Version .. "...")

-- Load shared files
if SERVER then
    AddCSLuaFile("sniperduels/shared.lua")
    AddCSLuaFile("sniperduels/cl_init.lua")
    AddCSLuaFile("sniperduels/cl_hud.lua")
    AddCSLuaFile("sniperduels/cl_menu.lua")
    AddCSLuaFile("sniperduels/cl_scoreboard.lua")
    AddCSLuaFile("sniperduels/cl_spectator.lua")
    
    include("sniperduels/shared.lua")
    include("sniperduels/init.lua")
    include("sniperduels/sv_match.lua")
    include("sniperduels/sv_rounds.lua")
    include("sniperduels/sv_weapons.lua")
    include("sniperduels/sv_economy.lua")
    include("sniperduels/sv_stats.lua")
    include("sniperduels/sv_spawning.lua")
    include("sniperduels/sv_admin.lua")
else
    include("sniperduels/shared.lua")
    include("sniperduels/cl_init.lua")
    include("sniperduels/cl_hud.lua")
    include("sniperduels/cl_menu.lua")
    include("sniperduels/cl_scoreboard.lua")
    include("sniperduels/cl_spectator.lua")
end

print("[Sniper Duels] Successfully loaded!")
