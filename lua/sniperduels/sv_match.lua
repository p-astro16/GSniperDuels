-- Sniper Duels - Match System
-- Handles matchmaking, lobby, and match flow

-- Join queue
function SniperDuels:JoinQueue(ply)
    if ply:IsInDuel() then
        ply:ChatPrint("[Sniper Duels] Je zit al in een duel!")
        return
    end
    
    if table.HasValue(self.Match.PlayersInQueue, ply) then
        ply:ChatPrint("[Sniper Duels] Je staat al in de queue!")
        return
    end
    
    table.insert(self.Match.PlayersInQueue, ply)
    ply:ChatPrint("[Sniper Duels] Je bent toegevoegd aan de queue. Wachten op spelers...")
    
    -- Broadcast to all
    for _, p in ipairs(player.GetAll()) do
        p:ChatPrint("[Sniper Duels] " .. ply:Nick() .. " heeft de queue gejoined. (" .. #self.Match.PlayersInQueue .. " spelers wachten)")
    end
    
    -- Check if we can start
    self:CheckStartMatch()
end

-- Remove from queue
function SniperDuels:RemoveFromQueue(ply)
    for k, v in ipairs(self.Match.PlayersInQueue) do
        if v == ply then
            table.remove(self.Match.PlayersInQueue, k)
            ply:ChatPrint("[Sniper Duels] Je hebt de queue verlaten.")
            return
        end
    end
end

-- Remove from active match
function SniperDuels:RemoveFromMatch(ply)
    for k, v in ipairs(self.Match.ActivePlayers) do
        if v == ply then
            table.remove(self.Match.ActivePlayers, k)
            ply:SetInDuel(false)
            ply:SetSDTeam(0)
            
            -- Check if match should end
            if self.Match.State == self.States.ACTIVE then
                self:CheckMatchEnd()
            end
            return
        end
    end
end

-- Check if we can start a match
function SniperDuels:CheckStartMatch()
    if self.Match.State != self.States.LOBBY then return end
    
    local queueCount = #self.Match.PlayersInQueue
    
    if queueCount >= self.Config.MinPlayers then
        self:StartCountdown()
    end
end

-- Start countdown
function SniperDuels:StartCountdown()
    self.Match.State = self.States.COUNTDOWN
    self.Match.CountdownTimer = CurTime() + self.Config.CountdownTime
    
    -- Broadcast state change
    net.Start("SniperDuels_StateChange")
    net.WriteInt(self.Match.State, 8)
    net.Broadcast()
    
    -- Announcement
    self:BroadcastAnnouncement("Match begint in " .. self.Config.CountdownTime .. " seconden!", Color(255, 200, 0))
    
    -- Countdown timer
    for i = self.Config.CountdownTime, 1, -1 do
        timer.Simple(self.Config.CountdownTime - i, function()
            self:BroadcastAnnouncement("Match start in " .. i .. "...", Color(255, 200, 0))
        end)
    end
    
    timer.Simple(self.Config.CountdownTime, function()
        self:StartMatch()
    end)
end

-- Think countdown
function SniperDuels:ThinkCountdown()
    -- Players can still leave during countdown
    if #self.Match.PlayersInQueue < self.Config.MinPlayers then
        self:CancelCountdown()
    end
end

-- Cancel countdown
function SniperDuels:CancelCountdown()
    self.Match.State = self.States.LOBBY
    self.Match.CountdownTimer = 0
    
    net.Start("SniperDuels_StateChange")
    net.WriteInt(self.Match.State, 8)
    net.Broadcast()
    
    self:BroadcastAnnouncement("Countdown geannuleerd - niet genoeg spelers", Color(255, 100, 100))
end

-- Start match
function SniperDuels:StartMatch()
    if #self.Match.PlayersInQueue < self.Config.MinPlayers then
        self:CancelCountdown()
        return
    end
    
    -- Move queued players to active
    self.Match.ActivePlayers = table.Copy(self.Match.PlayersInQueue)
    self.Match.PlayersInQueue = {}
    
    -- Reset scores
    self.Match.RedScore = 0
    self.Match.BlueScore = 0
    self.Match.CurrentRound = 0
    
    -- Assign teams
    self:AssignTeams()
    
    -- Start first round
    self:StartRound()
end

-- Assign teams
function SniperDuels:AssignTeams()
    local players = table.Copy(self.Match.ActivePlayers)
    table.Shuffle(players)
    
    for i, ply in ipairs(players) do
        if i % 2 == 0 then
            ply:SetSDTeam(self.Teams.RED)
        else
            ply:SetSDTeam(self.Teams.BLUE)
        end
        ply:SetInDuel(true)
    end
end

-- Broadcast announcement
function SniperDuels:BroadcastAnnouncement(text, color)
    net.Start("SniperDuels_Announcement")
    net.WriteString(text)
    net.WriteColor(color or Color(255, 255, 255))
    net.Broadcast()
end

-- Think active
function SniperDuels:ThinkActive()
    -- Check round timer
    if CurTime() >= self.Match.RoundTimer then
        -- Time's up - draw
        self:EndRound(0)
    end
end

-- Think round end
function SniperDuels:ThinkRoundEnd()
    -- Handled by timer in EndRound
end

-- Check match end
function SniperDuels:CheckMatchEnd()
    -- Check if a team reached max rounds
    if self.Match.RedScore >= math.ceil(self.Config.MaxRounds / 2) then
        self:EndMatch(self.Teams.RED)
    elseif self.Match.BlueScore >= math.ceil(self.Config.MaxRounds / 2) then
        self:EndMatch(self.Teams.BLUE)
    end
    
    -- Check if not enough players
    local redCount = 0
    local blueCount = 0
    
    for _, ply in ipairs(self.Match.ActivePlayers) do
        if IsValid(ply) and ply:Alive() then
            if ply:GetSDTeam() == self.Teams.RED then
                redCount = redCount + 1
            elseif ply:GetSDTeam() == self.Teams.BLUE then
                blueCount = blueCount + 1
            end
        end
    end
    
    if redCount == 0 and blueCount > 0 then
        self:EndRound(self.Teams.BLUE)
    elseif blueCount == 0 and redCount > 0 then
        self:EndRound(self.Teams.RED)
    end
end

print("[Sniper Duels] Match system loaded")
