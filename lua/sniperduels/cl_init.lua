-- Sniper Duels - Client Initialization
-- Main client-side handler

SniperDuels.Client = {
    MenuOpen = false,
    InDuel = false,
    CurrentRound = 0,
    RedScore = 0,
    BlueScore = 0,
    MyTeam = 0,
    Spectating = false,
    SpectateTarget = nil,
    Settings = {
        Sensitivity = 1.0,
        CrosshairColor = Color(0, 255, 0),
        FOV = 90,
        ShowKillfeed = true
    }
}

-- Load client settings
function SniperDuels:LoadClientSettings()
    local data = file.Read("sniperduels/client_settings.txt", "DATA")
    if data then
        local settings = util.JSONToTable(data)
        if settings then
            self.Client.Settings = table.Merge(self.Client.Settings, settings)
        end
    end
end

-- Save client settings
function SniperDuels:SaveClientSettings()
    local json = util.TableToJSON(self.Client.Settings)
    file.Write("sniperduels/client_settings.txt", json)
end

-- Initialize on client
hook.Add("Initialize", "SniperDuels_ClientInit", function()
    SniperDuels:LoadClientSettings()
    print("[Sniper Duels] Client initialized")
end)

-- Key binds
hook.Add("PlayerButtonDown", "SniperDuels_Keys", function(ply, button)
    if button == KEY_F4 then
        SniperDuels:ToggleMenu()
    end
end)

-- Network handlers
net.Receive("SniperDuels_OpenMenu", function()
    SniperDuels:OpenMenu()
end)

net.Receive("SniperDuels_StateChange", function()
    local newState = net.ReadInt(8)
    SniperDuels.Match.State = newState
end)

net.Receive("SniperDuels_RoundUpdate", function()
    SniperDuels.Client.CurrentRound = net.ReadInt(8)
    SniperDuels.Client.RedScore = net.ReadInt(8)
    SniperDuels.Client.BlueScore = net.ReadInt(8)
end)

net.Receive("SniperDuels_ScoreUpdate", function()
    SniperDuels.Client.RedScore = net.ReadInt(8)
    SniperDuels.Client.BlueScore = net.ReadInt(8)
end)

net.Receive("SniperDuels_UpdateCoins", function()
    local coins = net.ReadInt(32)
    LocalPlayer():SetSDCoins(coins)
end)

net.Receive("SniperDuels_UpdateStats", function()
    local kills = net.ReadInt(32)
    local deaths = net.ReadInt(32)
    local headshots = net.ReadInt(32)
    
    LocalPlayer():SetSDKills(kills)
    LocalPlayer():SetSDDeaths(deaths)
    LocalPlayer():SetSDHeadshots(headshots)
end)

net.Receive("SniperDuels_Announcement", function()
    local text = net.ReadString()
    local color = net.ReadColor()
    
    SniperDuels:ShowAnnouncement(text, color)
end)

net.Receive("SniperDuels_MatchEnd", function()
    local winnerTeam = net.ReadInt(8)
    local mvpName = net.ReadString()
    local mvpKills = net.ReadInt(16)
    local mvpHeadshots = net.ReadInt(16)
    
    SniperDuels:ShowMatchEnd(winnerTeam, mvpName, mvpKills, mvpHeadshots)
end)

net.Receive("SniperDuels_SpectateTarget", function()
    local target = net.ReadEntity()
    SniperDuels.Client.SpectateTarget = target
end)

-- Toggle menu
function SniperDuels:ToggleMenu()
    if self.Client.MenuOpen then
        self:CloseMenu()
    else
        self:OpenMenu()
    end
end

-- Announcement system
SniperDuels.Announcements = {}

function SniperDuels:ShowAnnouncement(text, color)
    table.insert(self.Announcements, {
        text = text,
        color = color or Color(255, 255, 255),
        time = CurTime(),
        duration = 3
    })
end

-- Think hook
hook.Add("Think", "SniperDuels_ClientThink", function()
    -- Clean up old announcements
    for i = #SniperDuels.Announcements, 1, -1 do
        local ann = SniperDuels.Announcements[i]
        if CurTime() - ann.time > ann.duration then
            table.remove(SniperDuels.Announcements, i)
        end
    end
end)

print("[Sniper Duels] Client init loaded")
