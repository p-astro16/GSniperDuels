-- Sniper Duels - Spectator System
-- Client-side spectator camera and controls

SniperDuels.Spectator = {
    Active = false,
    Target = nil,
    Mode = 1, -- 1 = First person, 2 = Third person, 3 = Free roam
    Distance = 150,
    Height = 50,
    Angle = Angle(0, 0, 0)
}

-- Enable spectator mode
function SniperDuels:EnableSpectator()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    self.Spectator.Active = true
    
    -- Find a target to spectate
    self:FindSpectatorTarget()
end

-- Disable spectator mode
function SniperDuels:DisableSpectator()
    self.Spectator.Active = false
    self.Spectator.Target = nil
end

-- Find next spectator target
function SniperDuels:FindSpectatorTarget()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    local myTeam = ply:GetSDTeam()
    local validTargets = {}
    
    -- Find alive teammates
    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) and p != ply and p:Alive() and p:IsInDuel() then
            if p:GetSDTeam() == myTeam then
                table.insert(validTargets, p)
            end
        end
    end
    
    if #validTargets > 0 then
        self.Spectator.Target = validTargets[1]
    else
        self.Spectator.Target = nil
    end
end

-- Cycle spectator target
function SniperDuels:CycleSpectatorTarget(direction)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    local myTeam = ply:GetSDTeam()
    local validTargets = {}
    
    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) and p != ply and p:Alive() and p:IsInDuel() and p:GetSDTeam() == myTeam then
            table.insert(validTargets, p)
        end
    end
    
    if #validTargets == 0 then
        self.Spectator.Target = nil
        return
    end
    
    -- Find current index
    local currentIndex = 1
    for i, p in ipairs(validTargets) do
        if p == self.Spectator.Target then
            currentIndex = i
            break
        end
    end
    
    -- Cycle
    if direction > 0 then
        currentIndex = currentIndex + 1
        if currentIndex > #validTargets then
            currentIndex = 1
        end
    else
        currentIndex = currentIndex - 1
        if currentIndex < 1 then
            currentIndex = #validTargets
        end
    end
    
    self.Spectator.Target = validTargets[currentIndex]
end

-- Spectator think
hook.Add("Think", "SniperDuels_SpectatorThink", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    -- Auto enable spectator when dead in duel
    if ply:IsInDuel() and not ply:Alive() and not SniperDuels.Spectator.Active then
        SniperDuels:EnableSpectator()
    end
    
    -- Disable when respawned
    if ply:Alive() and SniperDuels.Spectator.Active then
        SniperDuels:DisableSpectator()
    end
    
    -- Check if target is still valid
    if SniperDuels.Spectator.Active then
        local target = SniperDuels.Spectator.Target
        if not IsValid(target) or not target:Alive() then
            SniperDuels:FindSpectatorTarget()
        end
    end
end)

-- Spectator controls
hook.Add("PlayerButtonDown", "SniperDuels_SpectatorControls", function(ply, button)
    if not SniperDuels.Spectator.Active then return end
    
    -- Mouse1 - Next target
    if button == MOUSE_LEFT or button == KEY_D then
        SniperDuels:CycleSpectatorTarget(1)
    end
    
    -- Mouse2 - Previous target
    if button == MOUSE_RIGHT or button == KEY_A then
        SniperDuels:CycleSpectatorTarget(-1)
    end
    
    -- Space - Change camera mode
    if button == KEY_SPACE then
        SniperDuels.Spectator.Mode = SniperDuels.Spectator.Mode + 1
        if SniperDuels.Spectator.Mode > 3 then
            SniperDuels.Spectator.Mode = 1
        end
    end
end)

-- Spectator camera
hook.Add("CalcView", "SniperDuels_SpectatorCamera", function(ply, pos, angles, fov)
    if not SniperDuels.Spectator.Active then return end
    
    local target = SniperDuels.Spectator.Target
    if not IsValid(target) then return end
    
    local view = {
        origin = pos,
        angles = angles,
        fov = fov
    }
    
    if SniperDuels.Spectator.Mode == 1 then
        -- First person
        view.origin = target:EyePos()
        view.angles = target:EyeAngles()
    elseif SniperDuels.Spectator.Mode == 2 then
        -- Third person
        local targetPos = target:GetPos() + Vector(0, 0, 60)
        local viewAngles = target:EyeAngles()
        
        local offset = viewAngles:Forward() * -SniperDuels.Spectator.Distance
        offset = offset + Vector(0, 0, SniperDuels.Spectator.Height)
        
        -- Trace to avoid walls
        local trace = util.TraceLine({
            start = targetPos,
            endpos = targetPos + offset,
            filter = target
        })
        
        view.origin = trace.HitPos
        view.angles = (targetPos - view.origin):Angle()
    elseif SniperDuels.Spectator.Mode == 3 then
        -- Free roam (cinematic)
        local targetPos = target:GetPos() + Vector(0, 0, 60)
        local time = CurTime()
        
        -- Smooth orbiting camera
        local radius = 200
        local x = math.sin(time * 0.5) * radius
        local y = math.cos(time * 0.5) * radius
        local z = math.sin(time * 0.3) * 50 + 100
        
        view.origin = targetPos + Vector(x, y, z)
        view.angles = (targetPos - view.origin):Angle()
    end
    
    return view
end)

-- Spectator HUD
hook.Add("HUDPaint", "SniperDuels_SpectatorHUD", function()
    if not SniperDuels.Spectator.Active then return end
    
    local target = SniperDuels.Spectator.Target
    local scrW, scrH = ScrW(), ScrH()
    
    -- Background
    draw.RoundedBox(8, scrW / 2 - 200, 20, 400, 60, Color(0, 0, 0, 200))
    
    -- Spectating text
    draw.SimpleText("SPECTATING", "DermaDefaultBold", scrW / 2, 30, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    
    if IsValid(target) then
        draw.SimpleText(target:Nick(), "SD_HUD_Medium", scrW / 2, 45, Color(255, 200, 50), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    else
        draw.SimpleText("No targets available", "DermaDefault", scrW / 2, 50, Color(150, 150, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    
    -- Controls hint
    local modeText = ""
    if SniperDuels.Spectator.Mode == 1 then
        modeText = "First Person"
    elseif SniperDuels.Spectator.Mode == 2 then
        modeText = "Third Person"
    else
        modeText = "Free Cam"
    end
    
    draw.SimpleText("A/D: Switch Target | SPACE: Change Mode (" .. modeText .. ")", "DermaDefault", scrW / 2, scrH - 40, Color(200, 200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

print("[Sniper Duels] Spectator system loaded")
