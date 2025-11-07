-- Sniper Duels - Stats System
-- Track and manage player statistics

-- Increment kill stat
function SniperDuels:AddKill(ply, victim, wasHeadshot)
    if not IsValid(ply) then return end
    
    ply:SetSDKills(ply:GetSDKills() + 1)
    
    if wasHeadshot then
        ply:SetSDHeadshots(ply:GetSDHeadshots() + 1)
    end
    
    -- Sync stats
    self:SyncPlayerData(ply)
end

-- Increment death stat
function SniperDuels:AddDeath(ply)
    if not IsValid(ply) then return end
    
    ply:SetSDDeaths(ply:GetSDDeaths() + 1)
    
    -- Sync stats
    self:SyncPlayerData(ply)
end

-- Get K/D ratio
function SniperDuels:GetKDRatio(ply)
    if not IsValid(ply) then return 0 end
    
    local kills = ply:GetSDKills()
    local deaths = math.max(1, ply:GetSDDeaths())
    
    return kills / deaths
end

-- Get headshot percentage
function SniperDuels:GetHeadshotPercentage(ply)
    if not IsValid(ply) then return 0 end
    
    local headshots = ply:GetSDHeadshots()
    local kills = math.max(1, ply:GetSDKills())
    
    return (headshots / kills) * 100
end

-- Get leaderboard data
function SniperDuels:GetLeaderboard(category, limit)
    category = category or "kills"
    limit = limit or 10
    
    local players = player.GetAll()
    local leaderboard = {}
    
    for _, ply in ipairs(players) do
        if IsValid(ply) then
            local entry = {
                name = ply:Nick(),
                steamid = ply:SteamID64(),
                kills = ply:GetSDKills(),
                deaths = ply:GetSDDeaths(),
                headshots = ply:GetSDHeadshots(),
                coins = ply:GetSDCoins(),
                kdr = self:GetKDRatio(ply)
            }
            
            table.insert(leaderboard, entry)
        end
    end
    
    -- Sort by category
    if category == "kills" then
        table.sort(leaderboard, function(a, b) return a.kills > b.kills end)
    elseif category == "headshots" then
        table.sort(leaderboard, function(a, b) return a.headshots > b.headshots end)
    elseif category == "kdr" then
        table.sort(leaderboard, function(a, b) return a.kdr > b.kdr end)
    elseif category == "coins" then
        table.sort(leaderboard, function(a, b) return a.coins > b.coins end)
    end
    
    -- Limit results
    local result = {}
    for i = 1, math.min(limit, #leaderboard) do
        table.insert(result, leaderboard[i])
    end
    
    return result
end

-- Console command to view stats
concommand.Add("sd_stats", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    local kills = ply:GetSDKills()
    local deaths = ply:GetSDDeaths()
    local headshots = ply:GetSDHeadshots()
    local coins = ply:GetSDCoins()
    local kdr = SniperDuels:GetKDRatio(ply)
    local hsPercent = SniperDuels:GetHeadshotPercentage(ply)
    
    ply:ChatPrint("========== Your Stats ==========")
    ply:ChatPrint("Kills: " .. kills)
    ply:ChatPrint("Deaths: " .. deaths)
    ply:ChatPrint("Headshots: " .. headshots)
    ply:ChatPrint("K/D Ratio: " .. string.format("%.2f", kdr))
    ply:ChatPrint("Headshot %: " .. string.format("%.1f%%", hsPercent))
    ply:ChatPrint("Coins: " .. coins)
    ply:ChatPrint("================================")
end)

-- Console command to view leaderboard
concommand.Add("sd_leaderboard", function(ply, cmd, args)
    local category = args[1] or "kills"
    local leaderboard = SniperDuels:GetLeaderboard(category, 10)
    
    if IsValid(ply) then
        ply:ChatPrint("===== Leaderboard (" .. category .. ") =====")
        for i, entry in ipairs(leaderboard) do
            ply:ChatPrint(i .. ". " .. entry.name .. " - " .. entry[category])
        end
        ply:ChatPrint("================================")
    else
        print("===== Leaderboard (" .. category .. ") =====")
        for i, entry in ipairs(leaderboard) do
            print(i .. ". " .. entry.name .. " - " .. entry[category])
        end
        print("================================")
    end
end)

print("[Sniper Duels] Stats system loaded")
