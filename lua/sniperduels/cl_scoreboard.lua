-- Sniper Duels - Scoreboard
-- Custom scoreboard for duel matches

local SCOREBOARD = {}
SCOREBOARD.Frame = nil
SCOREBOARD.Visible = false

-- Open scoreboard
function SniperDuels:OpenScoreboard()
    if IsValid(SCOREBOARD.Frame) then return end
    
    local scrW, scrH = ScrW(), ScrH()
    local width, height = 800, 600
    
    SCOREBOARD.Frame = vgui.Create("DFrame")
    SCOREBOARD.Frame:SetSize(width, height)
    SCOREBOARD.Frame:Center()
    SCOREBOARD.Frame:SetTitle("")
    SCOREBOARD.Frame:SetDraggable(false)
    SCOREBOARD.Frame:ShowCloseButton(false)
    SCOREBOARD.Frame:SetVisible(true)
    
    SCOREBOARD.Frame.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(30, 30, 35, 250))
        
        -- Title
        draw.SimpleText("SNIPER DUELS", "SD_HUD_Large", w / 2, 20, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        
        -- Match info
        if LocalPlayer():IsInDuel() then
            local roundText = "Round " .. SniperDuels.Client.CurrentRound .. " / " .. SniperDuels.Config.MaxRounds
            draw.SimpleText(roundText, "DermaDefaultBold", w / 2, 65, Color(200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end
    
    -- Team panels
    local redPanel = vgui.Create("DPanel", SCOREBOARD.Frame)
    redPanel:SetSize(width / 2 - 30, height - 120)
    redPanel:SetPos(20, 100)
    redPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(220, 50, 50, 200))
        draw.SimpleText("RED TEAM", "DermaLarge", w / 2, 10, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("Score: " .. SniperDuels.Client.RedScore, "DermaDefaultBold", w / 2, 40, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    
    local bluePanel = vgui.Create("DPanel", SCOREBOARD.Frame)
    bluePanel:SetSize(width / 2 - 30, height - 120)
    bluePanel:SetPos(width / 2 + 10, 100)
    bluePanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(50, 150, 220, 200))
        draw.SimpleText("BLUE TEAM", "DermaLarge", w / 2, 10, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("Score: " .. SniperDuels.Client.BlueScore, "DermaDefaultBold", w / 2, 40, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    
    -- Player lists
    local redScroll = vgui.Create("DScrollPanel", redPanel)
    redScroll:SetSize(redPanel:GetWide() - 20, redPanel:GetTall() - 80)
    redScroll:SetPos(10, 70)
    
    local blueScroll = vgui.Create("DScrollPanel", bluePanel)
    blueScroll:SetSize(bluePanel:GetWide() - 20, bluePanel:GetTall() - 80)
    blueScroll:SetPos(10, 70)
    
    -- Populate player lists
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then
            local scroll = nil
            local team = ply:GetSDTeam()
            
            if team == SniperDuels.Teams.RED then
                scroll = redScroll
            elseif team == SniperDuels.Teams.BLUE then
                scroll = blueScroll
            end
            
            if scroll then
                local playerPanel = vgui.Create("DPanel", scroll)
                playerPanel:SetSize(scroll:GetWide() - 10, 40)
                playerPanel:Dock(TOP)
                playerPanel:DockMargin(0, 0, 0, 5)
                
                playerPanel.Paint = function(self, w, h)
                    draw.RoundedBox(4, 0, 0, w, h, Color(0, 0, 0, 100))
                    
                    -- Name
                    draw.SimpleText(ply:Nick(), "DermaDefaultBold", 10, h / 2, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    
                    -- Stats
                    local kills = ply:GetSDKills()
                    local deaths = ply:GetSDDeaths()
                    local ping = ply:Ping()
                    
                    draw.SimpleText(kills .. " / " .. deaths, "DermaDefault", w - 80, h / 2, Color(200, 200, 200), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(ping .. "ms", "DermaDefault", w - 10, h / 2, Color(150, 150, 150), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end
        end
    end
    
    SCOREBOARD.Visible = true
end

-- Close scoreboard
function SniperDuels:CloseScoreboard()
    if IsValid(SCOREBOARD.Frame) then
        SCOREBOARD.Frame:Remove()
        SCOREBOARD.Frame = nil
    end
    SCOREBOARD.Visible = false
end

-- Hook for TAB key
hook.Add("ScoreboardShow", "SniperDuels_ScoreboardShow", function()
    SniperDuels:OpenScoreboard()
    return true -- Override default scoreboard
end)

hook.Add("ScoreboardHide", "SniperDuels_ScoreboardHide", function()
    SniperDuels:CloseScoreboard()
    return true
end)

print("[Sniper Duels] Scoreboard loaded")
