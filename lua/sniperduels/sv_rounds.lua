-- Sniper Duels - Round System
-- Handles round start, end, and scoring

-- Start a new round
function SniperDuels:StartRound()
    self.Match.CurrentRound = self.Match.CurrentRound + 1
    self.Match.State = self.States.ACTIVE
    self.Match.RoundTimer = CurTime() + self.Config.RoundTime
    
    -- Broadcast state
    net.Start("SniperDuels_StateChange")
    net.WriteInt(self.Match.State, 8)
    net.Broadcast()
    
    -- Broadcast round info
    net.Start("SniperDuels_RoundUpdate")
    net.WriteInt(self.Match.CurrentRound, 8)
    net.WriteInt(self.Match.RedScore, 8)
    net.WriteInt(self.Match.BlueScore, 8)
    net.Broadcast()
    
    -- Announcement
    self:BroadcastAnnouncement("Ronde " .. self.Match.CurrentRound .. " / " .. self.Config.MaxRounds, Color(255, 255, 100))
    
    -- Spawn all players
    for _, ply in ipairs(self.Match.ActivePlayers) do
        if IsValid(ply) then
            self:SpawnPlayerForRound(ply)
        end
    end
    
    -- Give slight delay before combat
    timer.Simple(1, function()
        self:BroadcastAnnouncement("FIGHT!", Color(255, 50, 50))
    end)
end

-- End current round
function SniperDuels:EndRound(winningTeam)
    if self.Match.State != self.States.ACTIVE then return end
    
    self.Match.State = self.States.ROUNDEND
    
    -- Update score
    if winningTeam == self.Teams.RED then
        self.Match.RedScore = self.Match.RedScore + 1
        self:BroadcastAnnouncement("Red Team wint de ronde!", self:GetTeamColor(self.Teams.RED))
    elseif winningTeam == self.Teams.BLUE then
        self.Match.BlueScore = self.Match.BlueScore + 1
        self:BroadcastAnnouncement("Blue Team wint de ronde!", self:GetTeamColor(self.Teams.BLUE))
    else
        self:BroadcastAnnouncement("Ronde eindigt in gelijkspel!", Color(200, 200, 200))
    end
    
    -- Broadcast score update
    net.Start("SniperDuels_ScoreUpdate")
    net.WriteInt(self.Match.RedScore, 8)
    net.WriteInt(self.Match.BlueScore, 8)
    net.Broadcast()
    
    -- Award coins for round
    if winningTeam == self.Teams.RED or winningTeam == self.Teams.BLUE then
        for _, ply in ipairs(self.Match.ActivePlayers) do
            if IsValid(ply) and ply:GetSDTeam() == winningTeam then
                self:AddCoins(ply, self.Config.CoinsPerRound, "Ronde gewonnen")
            end
        end
    end
    
    -- Check if match is over
    if self.Match.RedScore >= math.ceil(self.Config.MaxRounds / 2) then
        timer.Simple(self.Config.RespawnDelay, function()
            self:EndMatch(self.Teams.RED)
        end)
    elseif self.Match.BlueScore >= math.ceil(self.Config.MaxRounds / 2) then
        timer.Simple(self.Config.RespawnDelay, function()
            self:EndMatch(self.Teams.BLUE)
        end)
    else
        -- Start next round
        timer.Simple(self.Config.RespawnDelay, function()
            self:StartRound()
        end)
    end
end

-- End match
function SniperDuels:EndMatch(winningTeam)
    self.Match.State = self.States.MATCHEND
    
    -- Calculate MVP
    local mvp = nil
    local mvpKills = 0
    
    for _, ply in ipairs(self.Match.ActivePlayers) do
        if IsValid(ply) then
            local kills = ply:GetSDKills()
            if kills > mvpKills then
                mvpKills = kills
                mvp = ply
            end
        end
    end
    
    -- Broadcast match end
    net.Start("SniperDuels_MatchEnd")
    net.WriteInt(winningTeam, 8)
    net.WriteString(IsValid(mvp) and mvp:Nick() or "Nobody")
    net.WriteInt(mvpKills, 16)
    net.WriteInt(IsValid(mvp) and mvp:GetSDHeadshots() or 0, 16)
    net.Broadcast()
    
    -- Award match coins
    for _, ply in ipairs(self.Match.ActivePlayers) do
        if IsValid(ply) then
            if ply:GetSDTeam() == winningTeam then
                self:AddCoins(ply, self.Config.CoinsPerMatch, "Match gewonnen!")
            end
            
            -- Save stats
            self:SavePlayerData(ply)
            
            -- Reset player
            timer.Simple(10, function()
                if IsValid(ply) then
                    ply:SetInDuel(false)
                    ply:SetSDTeam(0)
                    ply:Spawn()
                end
            end)
        end
    end
    
    -- Reset match
    timer.Simple(10, function()
        self.Match.State = self.States.LOBBY
        self.Match.ActivePlayers = {}
        self.Match.CurrentRound = 0
        self.Match.RedScore = 0
        self.Match.BlueScore = 0
        
        net.Start("SniperDuels_StateChange")
        net.WriteInt(self.Match.State, 8)
        net.Broadcast()
    end)
end

-- Player death handler
hook.Add("PlayerDeath", "SniperDuels_Death", function(victim, inflictor, attacker)
    if not victim:IsInDuel() then return end
    
    -- Increment deaths
    victim:SetSDDeaths(victim:GetSDDeaths() + 1)
    
    -- Handle killer stats
    if IsValid(attacker) and attacker:IsPlayer() and attacker:IsInDuel() then
        attacker:SetSDKills(attacker:GetSDKills() + 1)
        
        -- Check for headshot
        local hitgroup = victim:LastHitGroup()
        if hitgroup == HITGROUP_HEAD then
            attacker:SetSDHeadshots(attacker:GetSDHeadshots() + 1)
            SniperDuels:AddCoins(attacker, SniperDuels.Config.CoinsPerHeadshot, "Headshot!")
            SniperDuels:BroadcastAnnouncement(attacker:Nick() .. " heeft een HEADSHOT!", Color(255, 100, 100))
        else
            SniperDuels:AddCoins(attacker, SniperDuels.Config.CoinsPerKill, "Kill")
        end
    end
    
    -- Check if round should end
    timer.Simple(0.5, function()
        if SniperDuels.Match.State == SniperDuels.States.ACTIVE then
            SniperDuels:CheckRoundEnd()
        end
    end)
end)

-- Check if round should end
function SniperDuels:CheckRoundEnd()
    if self.Match.State != self.States.ACTIVE then return end
    
    local redAlive = 0
    local blueAlive = 0
    
    for _, ply in ipairs(self.Match.ActivePlayers) do
        if IsValid(ply) and ply:Alive() then
            if ply:GetSDTeam() == self.Teams.RED then
                redAlive = redAlive + 1
            elseif ply:GetSDTeam() == self.Teams.BLUE then
                blueAlive = blueAlive + 1
            end
        end
    end
    
    -- Check winners
    if redAlive > 0 and blueAlive == 0 then
        self:EndRound(self.Teams.RED)
    elseif blueAlive > 0 and redAlive == 0 then
        self:EndRound(self.Teams.BLUE)
    elseif redAlive == 0 and blueAlive == 0 then
        self:EndRound(0) -- Draw
    end
end

-- Prevent players from picking up weapons
hook.Add("PlayerCanPickupWeapon", "SniperDuels_PickupWeapon", function(ply, wep)
    if ply:IsInDuel() then
        return false -- Only use provided loadout
    end
end)

print("[Sniper Duels] Round system loaded")
