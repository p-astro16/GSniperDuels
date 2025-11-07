-- Sniper Duels - Server Initialization
-- Main server-side logic handler

SniperDuels.Match = {
    State = SniperDuels.States.LOBBY,
    CurrentRound = 0,
    RedScore = 0,
    BlueScore = 0,
    PlayersInQueue = {},
    ActivePlayers = {},
    CountdownTimer = 0,
    RoundTimer = 0
}

-- Initialize on server start
hook.Add("Initialize", "SniperDuels_Init", function()
    print("[Sniper Duels] Server initialization complete")
    
    -- Create data directory
    if not file.Exists("sniperduels", "DATA") then
        file.CreateDir("sniperduels")
    end
    if not file.Exists("sniperduels/players", "DATA") then
        file.CreateDir("sniperduels/players")
    end
end)

-- Player initial setup
hook.Add("PlayerInitialSpawn", "SniperDuels_PlayerSpawn", function(ply)
    -- Load player data
    SniperDuels:LoadPlayerData(ply)
    
    -- Reset player state
    ply:SetSDTeam(0)
    ply:SetInDuel(false)
    ply:SetSDKills(0)
    ply:SetSDDeaths(0)
    
    timer.Simple(1, function()
        if IsValid(ply) then
            net.Start("SniperDuels_OpenMenu")
            net.Send(ply)
        end
    end)
end)

-- Player disconnect cleanup
hook.Add("PlayerDisconnected", "SniperDuels_Disconnect", function(ply)
    SniperDuels:SavePlayerData(ply)
    SniperDuels:RemoveFromQueue(ply)
    SniperDuels:RemoveFromMatch(ply)
end)

-- Handle player spawn
hook.Add("PlayerSpawn", "SniperDuels_Spawn", function(ply)
    if ply:IsInDuel() then
        timer.Simple(0.1, function()
            if IsValid(ply) then
                SniperDuels:GiveLoadout(ply)
            end
        end)
    end
end)

-- Prevent default loadout
hook.Add("PlayerLoadout", "SniperDuels_Loadout", function(ply)
    if ply:IsInDuel() then
        ply:StripWeapons()
        return true -- Prevent default weapons
    end
end)

-- Console commands
concommand.Add("sd_join", function(ply, cmd, args)
    if IsValid(ply) then
        SniperDuels:JoinQueue(ply)
    end
end)

concommand.Add("sd_leave", function(ply, cmd, args)
    if IsValid(ply) then
        SniperDuels:RemoveFromQueue(ply)
    end
end)

concommand.Add("sd_range", function(ply, cmd, args)
    if IsValid(ply) then
        SniperDuels:JoinShootingRange(ply)
    end
end)

-- Chat commands
hook.Add("PlayerSay", "SniperDuels_Chat", function(ply, text)
    local lower = string.lower(text)
    
    if lower == "!joinduel" or lower == "/joinduel" then
        SniperDuels:JoinQueue(ply)
        return ""
    elseif lower == "!leave" or lower == "/leave" then
        SniperDuels:RemoveFromQueue(ply)
        return ""
    elseif lower == "!shooting" or lower == "/shooting" then
        SniperDuels:JoinShootingRange(ply)
        return ""
    elseif lower == "!menu" or lower == "/menu" then
        net.Start("SniperDuels_OpenMenu")
        net.Send(ply)
        return ""
    end
end)

-- Network receivers
net.Receive("SniperDuels_JoinDuel", function(len, ply)
    SniperDuels:JoinQueue(ply)
end)

net.Receive("SniperDuels_JoinRange", function(len, ply)
    SniperDuels:JoinShootingRange(ply)
end)

net.Receive("SniperDuels_ShopPurchase", function(len, ply)
    local itemID = net.ReadString()
    local itemCost = net.ReadInt(32)
    
    SniperDuels:ProcessPurchase(ply, itemID, itemCost)
end)

-- Think hook for match state management
hook.Add("Think", "SniperDuels_Think", function()
    if SniperDuels.Match.State == SniperDuels.States.COUNTDOWN then
        SniperDuels:ThinkCountdown()
    elseif SniperDuels.Match.State == SniperDuels.States.ACTIVE then
        SniperDuels:ThinkActive()
    elseif SniperDuels.Match.State == SniperDuels.States.ROUNDEND then
        SniperDuels:ThinkRoundEnd()
    end
end)

print("[Sniper Duels] Server init loaded")
