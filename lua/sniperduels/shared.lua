-- Sniper Duels - Shared Configuration
-- Variables and enums shared between client and server

SniperDuels.Config = {}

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

-- Weapons (ARC9 EFT Snipers)
SniperDuels.Config.Weapons = {
    "arc9_eft_sv98",
    "arc9_eft_awm",
    "arc9_eft_mosin"
}

-- Utility weapons (optional)
SniperDuels.Config.UtilityWeapons = {
    flashbang = "arc9_eft_m7290",
    knife = "arc9_eft_melee_wycc"
}

-- Match States
SniperDuels.States = {
    LOBBY = 0,
    COUNTDOWN = 1,
    ACTIVE = 2,
    ROUNDEND = 3,
    MATCHEND = 4
}

-- Teams
SniperDuels.Teams = {
    RED = 1,
    BLUE = 2
}

SniperDuels.TeamColors = {
    [SniperDuels.Teams.RED] = Color(220, 50, 50),
    [SniperDuels.Teams.BLUE] = Color(50, 150, 220)
}

-- Network Strings
if SERVER then
    util.AddNetworkString("SniperDuels_StateChange")
    util.AddNetworkString("SniperDuels_RoundUpdate")
    util.AddNetworkString("SniperDuels_ScoreUpdate")
    util.AddNetworkString("SniperDuels_OpenMenu")
    util.AddNetworkString("SniperDuels_JoinDuel")
    util.AddNetworkString("SniperDuels_JoinRange")
    util.AddNetworkString("SniperDuels_UpdateCoins")
    util.AddNetworkString("SniperDuels_UpdateStats")
    util.AddNetworkString("SniperDuels_Announcement")
    util.AddNetworkString("SniperDuels_ShopPurchase")
    util.AddNetworkString("SniperDuels_MatchEnd")
    util.AddNetworkString("SniperDuels_SpectateTarget")
end

-- Player Meta Extensions
local plyMeta = FindMetaTable("Player")

function plyMeta:GetSDTeam()
    return self:GetNWInt("SD_Team", 0)
end

function plyMeta:SetSDTeam(team)
    self:SetNWInt("SD_Team", team)
end

function plyMeta:GetSDCoins()
    return self:GetNWInt("SD_Coins", 0)
end

function plyMeta:SetSDCoins(amount)
    self:SetNWInt("SD_Coins", amount)
end

function plyMeta:GetSDKills()
    return self:GetNWInt("SD_Kills", 0)
end

function plyMeta:SetSDKills(amount)
    self:SetNWInt("SD_Kills", amount)
end

function plyMeta:GetSDDeaths()
    return self:GetNWInt("SD_Deaths", 0)
end

function plyMeta:SetSDDeaths(amount)
    self:SetNWInt("SD_Deaths", amount)
end

function plyMeta:GetSDHeadshots()
    return self:GetNWInt("SD_Headshots", 0)
end

function plyMeta:SetSDHeadshots(amount)
    self:SetNWInt("SD_Headshots", amount)
end

function plyMeta:IsInDuel()
    return self:GetNWBool("SD_InDuel", false)
end

function plyMeta:SetInDuel(bool)
    self:SetNWBool("SD_InDuel", bool)
end

-- Utility Functions
function SniperDuels:IsWeaponAllowed(weaponClass)
    return table.HasValue(self.Config.Weapons, weaponClass)
end

function SniperDuels:GetTeamName(teamID)
    if teamID == self.Teams.RED then return "Red Team"
    elseif teamID == self.Teams.BLUE then return "Blue Team"
    else return "Spectator" end
end

function SniperDuels:GetTeamColor(teamID)
    return self.TeamColors[teamID] or Color(255, 255, 255)
end

print("[Sniper Duels] Shared config loaded")
