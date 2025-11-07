-- Sniper Duels - Admin Panel
-- Server administration tools

-- Admin menu panel
local function OpenAdminPanel(ply)
    if not IsValid(ply) then return end
    
    net.Start("SniperDuels_OpenAdminPanel")
    net.Send(ply)
end

-- Network strings
if SERVER then
    util.AddNetworkString("SniperDuels_OpenAdminPanel")
    util.AddNetworkString("SniperDuels_AdminAction")
end

-- Server-side admin commands
if SERVER then
    -- Force start match
    concommand.Add("sd_forcestart", function(ply, cmd, args)
        if IsValid(ply) and not ply:IsAdmin() then
            ply:ChatPrint("You must be an admin!")
            return
        end
        
        if #SniperDuels.Match.PlayersInQueue >= 2 then
            SniperDuels:StartCountdown()
            
            if IsValid(ply) then
                ply:ChatPrint("[Admin] Forcing match start...")
            else
                print("[Admin] Forcing match start...")
            end
        else
            if IsValid(ply) then
                ply:ChatPrint("[Admin] Not enough players in queue!")
            end
        end
    end)
    
    -- Force end match
    concommand.Add("sd_forceend", function(ply, cmd, args)
        if IsValid(ply) and not ply:IsAdmin() then
            ply:ChatPrint("You must be an admin!")
            return
        end
        
        if SniperDuels.Match.State != SniperDuels.States.LOBBY then
            -- Determine winner based on current score
            local winner = 0
            if SniperDuels.Match.RedScore > SniperDuels.Match.BlueScore then
                winner = SniperDuels.Teams.RED
            elseif SniperDuels.Match.BlueScore > SniperDuels.Match.RedScore then
                winner = SniperDuels.Teams.BLUE
            end
            
            SniperDuels:EndMatch(winner)
            
            if IsValid(ply) then
                ply:ChatPrint("[Admin] Match forcefully ended!")
            else
                print("[Admin] Match forcefully ended!")
            end
        end
    end)
    
    -- Reset match
    concommand.Add("sd_reset", function(ply, cmd, args)
        if IsValid(ply) and not ply:IsAdmin() then
            ply:ChatPrint("You must be an admin!")
            return
        end
        
        SniperDuels.Match.State = SniperDuels.States.LOBBY
        SniperDuels.Match.CurrentRound = 0
        SniperDuels.Match.RedScore = 0
        SniperDuels.Match.BlueScore = 0
        SniperDuels.Match.ActivePlayers = {}
        SniperDuels.Match.PlayersInQueue = {}
        
        -- Reset all players
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then
                p:SetInDuel(false)
                p:SetSDTeam(0)
                p:Spawn()
            end
        end
        
        net.Start("SniperDuels_StateChange")
        net.WriteInt(SniperDuels.States.LOBBY, 8)
        net.Broadcast()
        
        if IsValid(ply) then
            ply:ChatPrint("[Admin] Match system reset!")
        else
            print("[Admin] Match system reset!")
        end
    end)
    
    -- Kick player from match
    concommand.Add("sd_kick", function(ply, cmd, args)
        if IsValid(ply) and not ply:IsAdmin() then
            ply:ChatPrint("You must be an admin!")
            return
        end
        
        if #args < 1 then
            if IsValid(ply) then
                ply:ChatPrint("Usage: sd_kick <player>")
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
        
        SniperDuels:RemoveFromMatch(target)
        SniperDuels:RemoveFromQueue(target)
        
        target:SetInDuel(false)
        target:SetSDTeam(0)
        target:Spawn()
        
        if IsValid(ply) then
            ply:ChatPrint("[Admin] Kicked " .. target:Nick() .. " from match")
        end
        
        target:ChatPrint("[Admin] You have been removed from the match")
    end)
    
    -- Set player team
    concommand.Add("sd_setteam", function(ply, cmd, args)
        if IsValid(ply) and not ply:IsAdmin() then
            ply:ChatPrint("You must be an admin!")
            return
        end
        
        if #args < 2 then
            if IsValid(ply) then
                ply:ChatPrint("Usage: sd_setteam <player> <1=Red|2=Blue|0=None>")
            end
            return
        end
        
        local targetName = args[1]
        local teamID = tonumber(args[2])
        
        if not teamID or (teamID != 0 and teamID != 1 and teamID != 2) then
            if IsValid(ply) then
                ply:ChatPrint("Invalid team ID! Use 0=None, 1=Red, 2=Blue")
            end
            return
        end
        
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
        
        target:SetSDTeam(teamID)
        
        if IsValid(ply) then
            ply:ChatPrint("[Admin] Set " .. target:Nick() .. " to team " .. SniperDuels:GetTeamName(teamID))
        end
    end)
    
    -- Toggle god mode for testing
    concommand.Add("sd_god", function(ply, cmd, args)
        if IsValid(ply) and not ply:IsAdmin() then
            ply:ChatPrint("You must be an admin!")
            return
        end
        
        if not IsValid(ply) then return end
        
        if ply:HasGodMode() then
            ply:GodDisable()
            ply:ChatPrint("[Admin] God mode disabled")
        else
            ply:GodEnable()
            ply:ChatPrint("[Admin] God mode enabled")
        end
    end)
    
    -- Reload spawn points
    concommand.Add("sd_reloadspawns", function(ply, cmd, args)
        if IsValid(ply) and not ply:IsAdmin() then
            ply:ChatPrint("You must be an admin!")
            return
        end
        
        SniperDuels:SetupSpawnPoints()
        
        if IsValid(ply) then
            ply:ChatPrint("[Admin] Spawn points reloaded!")
        else
            print("[Admin] Spawn points reloaded!")
        end
    end)
end

-- Client-side admin panel (if implemented)
if CLIENT then
    net.Receive("SniperDuels_OpenAdminPanel", function()
        -- TODO: Create admin GUI panel
        chat.AddText(Color(255, 100, 100), "[Admin] ", Color(255, 255, 255), "Admin panel coming soon! Use console commands for now.")
        chat.AddText(Color(200, 200, 200), "Commands: sd_forcestart, sd_forceend, sd_reset, sd_kick, sd_setteam")
    end)
end

-- ULX Integration (if ULX is present)
if SERVER and ulx then
    -- ULX command to start match
    function ulx.sniperduelsstart(calling_ply)
        if #SniperDuels.Match.PlayersInQueue >= 2 then
            SniperDuels:StartCountdown()
            ulx.fancyLogAdmin(calling_ply, "#A forced a Sniper Duels match to start")
        else
            ULib.tsayError(calling_ply, "Not enough players in queue!", true)
        end
    end
    local sniperduelsstart = ulx.command("Sniper Duels", "ulx sniperduelsstart", ulx.sniperduelsstart, "!sdstart")
    sniperduelsstart:defaultAccess(ULib.ACCESS_ADMIN)
    sniperduelsstart:help("Force start a Sniper Duels match")
    
    -- ULX command to end match
    function ulx.sniperduelsend(calling_ply)
        if SniperDuels.Match.State != SniperDuels.States.LOBBY then
            local winner = 0
            if SniperDuels.Match.RedScore > SniperDuels.Match.BlueScore then
                winner = SniperDuels.Teams.RED
            elseif SniperDuels.Match.BlueScore > SniperDuels.Match.RedScore then
                winner = SniperDuels.Teams.BLUE
            end
            
            SniperDuels:EndMatch(winner)
            ulx.fancyLogAdmin(calling_ply, "#A ended the Sniper Duels match")
        else
            ULib.tsayError(calling_ply, "No active match!", true)
        end
    end
    local sniperduelsend = ulx.command("Sniper Duels", "ulx sniperduelsend", ulx.sniperduelsend, "!sdend")
    sniperduelsend:defaultAccess(ULib.ACCESS_ADMIN)
    sniperduelsend:help("Force end the current Sniper Duels match")
    
    -- ULX command to reset
    function ulx.sniperduelsreset(calling_ply)
        SniperDuels.Match.State = SniperDuels.States.LOBBY
        SniperDuels.Match.CurrentRound = 0
        SniperDuels.Match.RedScore = 0
        SniperDuels.Match.BlueScore = 0
        SniperDuels.Match.ActivePlayers = {}
        
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then
                p:SetInDuel(false)
                p:SetSDTeam(0)
            end
        end
        
        ulx.fancyLogAdmin(calling_ply, "#A reset the Sniper Duels system")
    end
    local sniperduelsreset = ulx.command("Sniper Duels", "ulx sniperduelsreset", ulx.sniperduelsreset, "!sdreset")
    sniperduelsreset:defaultAccess(ULib.ACCESS_ADMIN)
    sniperduelsreset:help("Reset the Sniper Duels match system")
    
    print("[Sniper Duels] ULX integration loaded")
end

print("[Sniper Duels] Admin panel loaded")
