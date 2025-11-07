-- Sniper Duels - Spawning System
-- Handles player spawning and spawn points

SniperDuels.SpawnPoints = {
    Red = {},
    Blue = {}
}

-- Initialize spawn points on map load
hook.Add("InitPostEntity", "SniperDuels_InitSpawns", function()
    timer.Simple(1, function()
        SniperDuels:SetupSpawnPoints()
    end)
end)

-- Setup spawn points
function SniperDuels:SetupSpawnPoints()
    self.SpawnPoints.Red = {}
    self.SpawnPoints.Blue = {}
    
    -- Find all spawn points in the map
    local allSpawns = {}
    
    -- Check for standard spawn points
    for _, ent in ipairs(ents.FindByClass("info_player_start")) do
        table.insert(allSpawns, ent:GetPos())
    end
    
    for _, ent in ipairs(ents.FindByClass("info_player_deathmatch")) do
        table.insert(allSpawns, ent:GetPos())
    end
    
    for _, ent in ipairs(ents.FindByClass("info_player_terrorist")) do
        table.insert(allSpawns, ent:GetPos())
    end
    
    for _, ent in ipairs(ents.FindByClass("info_player_counterterrorist")) do
        table.insert(allSpawns, ent:GetPos())
    end
    
    -- If no spawns found, use player spawns
    if #allSpawns == 0 then
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) then
                table.insert(allSpawns, ply:GetPos())
            end
        end
    end
    
    -- If still no spawns, create default ones
    if #allSpawns == 0 then
        table.insert(allSpawns, Vector(0, 0, 0))
        table.insert(allSpawns, Vector(500, 0, 0))
        table.insert(allSpawns, Vector(-500, 0, 0))
        table.insert(allSpawns, Vector(0, 500, 0))
    end
    
    -- Split spawns into two teams (opposite sides)
    local halfPoint = math.ceil(#allSpawns / 2)
    
    for i = 1, halfPoint do
        table.insert(self.SpawnPoints.Red, allSpawns[i])
    end
    
    for i = halfPoint + 1, #allSpawns do
        table.insert(self.SpawnPoints.Blue, allSpawns[i])
    end
    
    -- Ensure both teams have spawns
    if #self.SpawnPoints.Blue == 0 then
        table.insert(self.SpawnPoints.Blue, Vector(1000, 0, 0))
    end
    
    print("[Sniper Duels] Spawn points setup: " .. #self.SpawnPoints.Red .. " Red, " .. #self.SpawnPoints.Blue .. " Blue")
end

-- Get spawn point for team
function SniperDuels:GetSpawnPoint(team)
    local spawns = {}
    
    if team == self.Teams.RED then
        spawns = self.SpawnPoints.Red
    elseif team == self.Teams.BLUE then
        spawns = self.SpawnPoints.Blue
    end
    
    if #spawns == 0 then
        return Vector(0, 0, 0)
    end
    
    return table.Random(spawns)
end

-- Spawn player for round
function SniperDuels:SpawnPlayerForRound(ply)
    if not IsValid(ply) then return end
    
    -- Spawn the player
    ply:Spawn()
    
    -- Reset stats
    ply:SetHealth(100)
    ply:SetArmor(0)
    
    -- Get spawn position based on team
    local spawnPos = self:GetSpawnPoint(ply:GetSDTeam())
    
    -- Set position
    ply:SetPos(spawnPos + Vector(0, 0, 10)) -- Slight offset to prevent stuck
    
    -- Face opposite direction
    local angle = Angle(0, 0, 0)
    if ply:GetSDTeam() == self.Teams.RED then
        angle.y = 0 -- Face east
    else
        angle.y = 180 -- Face west
    end
    ply:SetEyeAngles(angle)
    
    -- Give loadout
    timer.Simple(0.1, function()
        if IsValid(ply) then
            self:GiveLoadout(ply)
        end
    end)
    
    -- Team color effect
    local teamColor = self:GetTeamColor(ply:GetSDTeam())
    ply:SetPlayerColor(Vector(teamColor.r / 255, teamColor.g / 255, teamColor.b / 255))
end

-- Override player spawn
hook.Add("PlayerSpawn", "SniperDuels_PlayerSpawn", function(ply)
    if ply:IsInDuel() then
        -- Duel spawning is handled by SpawnPlayerForRound
        return
    end
end)

-- Find best spawn position (avoid enemies)
function SniperDuels:FindBestSpawn(team)
    local spawns = {}
    
    if team == self.Teams.RED then
        spawns = self.SpawnPoints.Red
    elseif team == self.Teams.BLUE then
        spawns = self.SpawnPoints.Blue
    end
    
    if #spawns == 0 then
        return Vector(0, 0, 0)
    end
    
    -- Find spawn furthest from enemies
    local bestSpawn = spawns[1]
    local bestDistance = 0
    
    for _, spawnPos in ipairs(spawns) do
        local minEnemyDist = 999999
        
        -- Check distance to all enemies
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) and ply:Alive() and ply:GetSDTeam() != team and ply:GetSDTeam() != 0 then
                local dist = spawnPos:Distance(ply:GetPos())
                if dist < minEnemyDist then
                    minEnemyDist = dist
                end
            end
        end
        
        -- Pick spawn with max distance to nearest enemy
        if minEnemyDist > bestDistance then
            bestDistance = minEnemyDist
            bestSpawn = spawnPos
        end
    end
    
    return bestSpawn
end

-- Create custom spawn points (admin command)
concommand.Add("sd_setspawn", function(ply, cmd, args)
    if not IsValid(ply) then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("You must be an admin to use this command!")
        return
    end
    
    local team = tonumber(args[1])
    if not team or (team != 1 and team != 2) then
        ply:ChatPrint("Usage: sd_setspawn <1=Red|2=Blue>")
        return
    end
    
    local pos = ply:GetPos()
    
    if team == 1 then
        table.insert(SniperDuels.SpawnPoints.Red, pos)
        ply:ChatPrint("Added Red spawn at " .. tostring(pos))
    else
        table.insert(SniperDuels.SpawnPoints.Blue, pos)
        ply:ChatPrint("Added Blue spawn at " .. tostring(pos))
    end
end)

-- Clear spawn points (admin command)
concommand.Add("sd_clearspawns", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("You must be an admin to use this command!")
        return
    end
    
    SniperDuels.SpawnPoints.Red = {}
    SniperDuels.SpawnPoints.Blue = {}
    
    SniperDuels:SetupSpawnPoints()
    
    if IsValid(ply) then
        ply:ChatPrint("Spawn points reset!")
    else
        print("[Sniper Duels] Spawn points reset!")
    end
end)

print("[Sniper Duels] Spawning system loaded")
