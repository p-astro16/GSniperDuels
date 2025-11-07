-- Sniper Duels - HUD System
-- Clean, minimalistic HUD for competitive gameplay

local hudEnabled = true
local scrW, scrH = ScrW(), ScrH()

-- Colors
local colorWhite = Color(255, 255, 255)
local colorBlack = Color(0, 0, 0, 200)
local colorRed = Color(220, 50, 50)
local colorBlue = Color(50, 150, 220)
local colorYellow = Color(255, 200, 50)
local colorGreen = Color(50, 255, 100)

-- Fonts
surface.CreateFont("SD_HUD_Large", {
    font = "Roboto",
    size = 48,
    weight = 700,
    antialias = true
})

surface.CreateFont("SD_HUD_Medium", {
    font = "Roboto",
    size = 32,
    weight = 600,
    antialias = true
})

surface.CreateFont("SD_HUD_Small", {
    font = "Roboto",
    size = 24,
    weight = 500,
    antialias = true
})

surface.CreateFont("SD_HUD_Tiny", {
    font = "Roboto",
    size = 18,
    weight = 400,
    antialias = true
})

-- Hide default HUD
local hideHUD = {
    CHudHealth = true,
    CHudBattery = true,
    CHudAmmo = true,
    CHudSecondaryAmmo = true,
    CHudDamageIndicator = true
}

hook.Add("HUDShouldDraw", "SniperDuels_HideHUD", function(name)
    if LocalPlayer():IsInDuel() and hideHUD[name] then
        return false
    end
end)

-- Main HUD Draw
hook.Add("HUDPaint", "SniperDuels_HUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsInDuel() then return end
    
    scrW, scrH = ScrW(), ScrH()
    
    -- Draw round info (top left)
    SniperDuels:DrawRoundInfo()
    
    -- Draw scores (top center)
    SniperDuels:DrawScores()
    
    -- Draw health/ammo (bottom)
    SniperDuels:DrawVitals()
    
    -- Draw crosshair (center)
    SniperDuels:DrawCrosshair()
    
    -- Draw announcements
    SniperDuels:DrawAnnouncements()
    
    -- Draw killfeed (top right)
    SniperDuels:DrawKillfeed()
end)

-- Draw round info
function SniperDuels:DrawRoundInfo()
    local x, y = 30, 30
    local round = self.Client.CurrentRound
    local maxRounds = self.Config.MaxRounds
    
    -- Background
    draw.RoundedBox(8, x - 10, y - 10, 200, 70, colorBlack)
    
    -- Round text
    draw.SimpleText("ROUND", "SD_HUD_Tiny", x, y, colorWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(round .. " / " .. maxRounds, "SD_HUD_Large", x, y + 20, colorYellow, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

-- Draw scores
function SniperDuels:DrawScores()
    local centerX = scrW / 2
    local y = 30
    
    local redScore = self.Client.RedScore
    local blueScore = self.Client.BlueScore
    
    -- Background
    draw.RoundedBox(8, centerX - 150, y - 10, 300, 80, colorBlack)
    
    -- Red team
    draw.RoundedBox(6, centerX - 140, y, 130, 60, colorRed)
    draw.SimpleText("RED", "SD_HUD_Tiny", centerX - 75, y + 5, colorWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(redScore, "SD_HUD_Large", centerX - 75, y + 25, colorWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    
    -- VS text
    draw.SimpleText("VS", "SD_HUD_Small", centerX, y + 30, colorWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Blue team
    draw.RoundedBox(6, centerX + 10, y, 130, 60, colorBlue)
    draw.SimpleText("BLUE", "SD_HUD_Tiny", centerX + 75, y + 5, colorWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(blueScore, "SD_HUD_Large", centerX + 75, y + 25, colorWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- Draw health and ammo
function SniperDuels:DrawVitals()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    local x = scrW / 2
    local y = scrH - 80
    
    local health = math.max(0, ply:Health())
    local wep = ply:GetActiveWeapon()
    
    -- Health
    local healthColor = colorGreen
    if health < 50 then
        healthColor = colorYellow
    end
    if health < 25 then
        healthColor = colorRed
    end
    
    draw.RoundedBox(8, x - 200, y - 10, 180, 60, colorBlack)
    draw.SimpleText("HEALTH", "SD_HUD_Tiny", x - 110, y, colorWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(health, "SD_HUD_Large", x - 110, y + 20, healthColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    
    -- Ammo
    if IsValid(wep) and wep:GetPrimaryAmmoType() != -1 then
        local clip = wep:Clip1()
        local reserve = ply:GetAmmoCount(wep:GetPrimaryAmmoType())
        
        draw.RoundedBox(8, x + 20, y - 10, 180, 60, colorBlack)
        draw.SimpleText("AMMO", "SD_HUD_Tiny", x + 110, y, colorWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(clip .. " / " .. reserve, "SD_HUD_Medium", x + 110, y + 22, colorWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
end

-- Draw crosshair
function SniperDuels:DrawCrosshair()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return end
    
    -- Don't draw if scoped (weapon has its own scope)
    if wep.GetZoom and wep:GetZoom() then return end
    
    local x, y = scrW / 2, scrH / 2
    local size = 10
    local gap = 5
    local thickness = 2
    
    local color = self.Client.Settings.CrosshairColor or colorGreen
    
    -- Draw crosshair lines
    draw.RoundedBox(0, x - gap - size, y - thickness / 2, size, thickness, color) -- Left
    draw.RoundedBox(0, x + gap, y - thickness / 2, size, thickness, color) -- Right
    draw.RoundedBox(0, x - thickness / 2, y - gap - size, thickness, size, color) -- Top
    draw.RoundedBox(0, x - thickness / 2, y + gap, thickness, size, color) -- Bottom
    
    -- Center dot
    draw.RoundedBox(0, x - 1, y - 1, 2, 2, color)
end

-- Draw announcements
function SniperDuels:DrawAnnouncements()
    local y = scrH / 2 + 100
    
    for i, ann in ipairs(self.Announcements) do
        local alpha = 255
        local elapsed = CurTime() - ann.time
        
        -- Fade out in last second
        if elapsed > ann.duration - 1 then
            alpha = 255 * (1 - (elapsed - (ann.duration - 1)))
        end
        
        local color = ColorAlpha(ann.color, alpha)
        local bgColor = ColorAlpha(colorBlack, alpha * 0.8)
        
        -- Measure text
        surface.SetFont("SD_HUD_Large")
        local tw, th = surface.GetTextSize(ann.text)
        
        -- Background
        draw.RoundedBox(8, scrW / 2 - tw / 2 - 20, y - 10, tw + 40, th + 20, bgColor)
        
        -- Text
        draw.SimpleText(ann.text, "SD_HUD_Large", scrW / 2, y, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        
        y = y + th + 30
    end
end

-- Killfeed
SniperDuels.Killfeed = {}

net.Receive("SniperDuels_Announcement", function()
    -- This is handled in cl_init but we can add to killfeed here if needed
end)

function SniperDuels:DrawKillfeed()
    -- TODO: Implement proper killfeed with icons
    -- For now, announcements serve this purpose
end

-- Helper function for color with alpha
function ColorAlpha(color, alpha)
    return Color(color.r, color.g, color.b, alpha)
end

-- Match end screen
SniperDuels.MatchEndScreen = {
    Active = false,
    WinnerTeam = 0,
    MVPName = "",
    MVPKills = 0,
    MVPHeadshots = 0,
    ShowTime = 0
}

net.Receive("SniperDuels_MatchEnd", function()
    SniperDuels.MatchEndScreen.Active = true
    SniperDuels.MatchEndScreen.WinnerTeam = net.ReadInt(8)
    SniperDuels.MatchEndScreen.MVPName = net.ReadString()
    SniperDuels.MatchEndScreen.MVPKills = net.ReadInt(16)
    SniperDuels.MatchEndScreen.MVPHeadshots = net.ReadInt(16)
    SniperDuels.MatchEndScreen.ShowTime = CurTime()
    
    timer.Simple(10, function()
        SniperDuels.MatchEndScreen.Active = false
    end)
end)

hook.Add("HUDPaint", "SniperDuels_MatchEnd", function()
    if not SniperDuels.MatchEndScreen.Active then return end
    
    local screen = SniperDuels.MatchEndScreen
    local alpha = 255
    
    -- Fade in
    local elapsed = CurTime() - screen.ShowTime
    if elapsed < 0.5 then
        alpha = 255 * (elapsed / 0.5)
    end
    
    -- Background
    draw.RoundedBox(0, 0, 0, scrW, scrH, ColorAlpha(Color(0, 0, 0), alpha * 0.8))
    
    -- Winner text
    local winnerText = ""
    local winnerColor = colorWhite
    
    if screen.WinnerTeam == SniperDuels.Teams.RED then
        winnerText = "RED TEAM WINS!"
        winnerColor = colorRed
    elseif screen.WinnerTeam == SniperDuels.Teams.BLUE then
        winnerText = "BLUE TEAM WINS!"
        winnerColor = colorBlue
    end
    
    draw.SimpleText(winnerText, "SD_HUD_Large", scrW / 2, scrH / 2 - 100, ColorAlpha(winnerColor, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- MVP info
    draw.SimpleText("MVP: " .. screen.MVPName, "SD_HUD_Medium", scrW / 2, scrH / 2, ColorAlpha(colorYellow, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("Kills: " .. screen.MVPKills .. " | Headshots: " .. screen.MVPHeadshots, "SD_HUD_Small", scrW / 2, scrH / 2 + 40, ColorAlpha(colorWhite, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Return to lobby hint
    draw.SimpleText("Returning to lobby...", "SD_HUD_Tiny", scrW / 2, scrH / 2 + 100, ColorAlpha(Color(150, 150, 150), alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

print("[Sniper Duels] HUD system loaded")
