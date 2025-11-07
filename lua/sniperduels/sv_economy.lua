-- Sniper Duels - Economy System
-- Handles coins, rewards, and data persistence

-- Load player data
function SniperDuels:LoadPlayerData(ply)
    if not IsValid(ply) then return end
    
    local steamID = ply:SteamID64()
    local filePath = "sniperduels/players/" .. steamID .. ".txt"
    
    if file.Exists(filePath, "DATA") then
        local data = file.Read(filePath, "DATA")
        local playerData = util.JSONToTable(data)
        
        if playerData then
            ply:SetSDCoins(playerData.coins or 0)
            ply:SetSDKills(playerData.kills or 0)
            ply:SetSDDeaths(playerData.deaths or 0)
            ply:SetSDHeadshots(playerData.headshots or 0)
            
            -- Sync to client
            self:SyncPlayerData(ply)
            
            print("[Sniper Duels] Loaded data for " .. ply:Nick())
        end
    else
        -- New player - give starting coins
        ply:SetSDCoins(500)
        ply:SetSDKills(0)
        ply:SetSDDeaths(0)
        ply:SetSDHeadshots(0)
        
        self:SavePlayerData(ply)
        self:SyncPlayerData(ply)
        
        print("[Sniper Duels] Created new profile for " .. ply:Nick())
    end
end

-- Save player data
function SniperDuels:SavePlayerData(ply)
    if not IsValid(ply) then return end
    
    local steamID = ply:SteamID64()
    local filePath = "sniperduels/players/" .. steamID .. ".txt"
    
    local playerData = {
        coins = ply:GetSDCoins(),
        kills = ply:GetSDKills(),
        deaths = ply:GetSDDeaths(),
        headshots = ply:GetSDHeadshots(),
        lastPlayed = os.time()
    }
    
    local json = util.TableToJSON(playerData, true)
    file.Write(filePath, json)
end

-- Sync data to client
function SniperDuels:SyncPlayerData(ply)
    if not IsValid(ply) then return end
    
    net.Start("SniperDuels_UpdateCoins")
    net.WriteInt(ply:GetSDCoins(), 32)
    net.Send(ply)
    
    net.Start("SniperDuels_UpdateStats")
    net.WriteInt(ply:GetSDKills(), 32)
    net.WriteInt(ply:GetSDDeaths(), 32)
    net.WriteInt(ply:GetSDHeadshots(), 32)
    net.Send(ply)
end

-- Add coins to player
function SniperDuels:AddCoins(ply, amount, reason)
    if not IsValid(ply) then return end
    
    local current = ply:GetSDCoins()
    local newAmount = current + amount
    
    ply:SetSDCoins(newAmount)
    
    -- Notify player
    if reason then
        ply:ChatPrint("[Sniper Duels] +" .. amount .. " coins! (" .. reason .. ")")
    end
    
    -- Sync to client
    net.Start("SniperDuels_UpdateCoins")
    net.WriteInt(newAmount, 32)
    net.Send(ply)
    
    -- Save data
    self:SavePlayerData(ply)
end

-- Remove coins from player
function SniperDuels:RemoveCoins(ply, amount, reason)
    if not IsValid(ply) then return end
    
    local current = ply:GetSDCoins()
    local newAmount = math.max(0, current - amount)
    
    ply:SetSDCoins(newAmount)
    
    if reason then
        ply:ChatPrint("[Sniper Duels] -" .. amount .. " coins. (" .. reason .. ")")
    end
    
    net.Start("SniperDuels_UpdateCoins")
    net.WriteInt(newAmount, 32)
    net.Send(ply)
    
    self:SavePlayerData(ply)
end

-- Process shop purchase
function SniperDuels:ProcessPurchase(ply, itemID, itemCost)
    if not IsValid(ply) then return end
    
    local coins = ply:GetSDCoins()
    
    if coins >= itemCost then
        self:RemoveCoins(ply, itemCost, "Shop purchase: " .. itemID)
        
        -- TODO: Apply the purchased item (skin, cosmetic, etc.)
        ply:ChatPrint("[Shop] Je hebt " .. itemID .. " gekocht!")
        
        return true
    else
        ply:ChatPrint("[Shop] Niet genoeg coins! Je hebt " .. (itemCost - coins) .. " meer nodig.")
        return false
    end
end

-- Auto-save timer
timer.Create("SniperDuels_AutoSave", 300, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then
            SniperDuels:SavePlayerData(ply)
        end
    end
    print("[Sniper Duels] Auto-saved all player data")
end)

-- Save on server shutdown
hook.Add("ShutDown", "SniperDuels_Shutdown", function()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then
            SniperDuels:SavePlayerData(ply)
        end
    end
    print("[Sniper Duels] Saved all player data on shutdown")
end)

-- Admin command to give coins
concommand.Add("sd_givecoins", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("You must be an admin!")
        return
    end
    
    if #args < 2 then
        if IsValid(ply) then
            ply:ChatPrint("Usage: sd_givecoins <player> <amount>")
        else
            print("Usage: sd_givecoins <player> <amount>")
        end
        return
    end
    
    local targetName = args[1]
    local amount = tonumber(args[2])
    
    if not amount or amount <= 0 then
        if IsValid(ply) then
            ply:ChatPrint("Invalid amount!")
        end
        return
    end
    
    -- Find player
    local target = nil
    for _, p in ipairs(player.GetAll()) do
        if string.find(string.lower(p:Nick()), string.lower(targetName)) then
            target = p
            break
        end
    end
    
    if not IsValid(target) then
        if IsValid(ply) then
            ply:ChatPrint("Player not found!")
        end
        return
    end
    
    SniperDuels:AddCoins(target, amount, "Admin gift")
    
    if IsValid(ply) then
        ply:ChatPrint("Gave " .. amount .. " coins to " .. target:Nick())
    else
        print("Gave " .. amount .. " coins to " .. target:Nick())
    end
end)

-- Admin command to reset player stats
concommand.Add("sd_resetstats", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("You must be an admin!")
        return
    end
    
    if #args < 1 then
        if IsValid(ply) then
            ply:ChatPrint("Usage: sd_resetstats <player>")
        end
        return
    end
    
    local targetName = args[1]
    local target = nil
    
    for _, p in ipairs(player.GetAll()) do
        if string.find(string.lower(p:Nick()), string.lower(targetName)) then
            target = p
            break
        end
    end
    
    if not IsValid(target) then
        if IsValid(ply) then
            ply:ChatPrint("Player not found!")
        end
        return
    end
    
    target:SetSDKills(0)
    target:SetSDDeaths(0)
    target:SetSDHeadshots(0)
    target:SetSDCoins(500) -- Reset to starting amount
    
    SniperDuels:SavePlayerData(target)
    SniperDuels:SyncPlayerData(target)
    
    if IsValid(ply) then
        ply:ChatPrint("Reset stats for " .. target:Nick())
    end
    
    target:ChatPrint("[Sniper Duels] Your stats have been reset by an admin.")
end)

print("[Sniper Duels] Economy system loaded")
