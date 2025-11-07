-- Sniper Duels - Menu System
-- Modern F4 menu with tabs for Play, Shop, Settings, Stats

local MENU = {}
MENU.Frame = nil
MENU.ActiveTab = "play"

-- Colors
local colorPrimary = Color(30, 30, 35)
local colorSecondary = Color(40, 40, 45)
local colorAccent = Color(220, 50, 50)
local colorAccentHover = Color(255, 70, 70)
local colorText = Color(255, 255, 255)
local colorTextDim = Color(180, 180, 180)

-- Open menu
function SniperDuels:OpenMenu()
    if IsValid(MENU.Frame) then
        MENU.Frame:Remove()
    end
    
    local scrW, scrH = ScrW(), ScrH()
    local width, height = 1000, 700
    
    -- Main frame
    MENU.Frame = vgui.Create("DFrame")
    MENU.Frame:SetSize(width, height)
    MENU.Frame:Center()
    MENU.Frame:SetTitle("")
    MENU.Frame:SetDraggable(true)
    MENU.Frame:ShowCloseButton(false)
    MENU.Frame:MakePopup()
    
    MENU.Frame.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, colorPrimary)
        
        -- Header
        draw.RoundedBoxEx(8, 0, 0, w, 60, colorAccent, true, true, false, false)
        draw.SimpleText("SNIPER DUELS", "SD_HUD_Medium", 20, 30, colorText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Version
        draw.SimpleText("v" .. SniperDuels.Version, "DermaDefault", w - 20, 30, colorTextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    
    -- Close button
    local closeBtn = vgui.Create("DButton", MENU.Frame)
    closeBtn:SetSize(40, 40)
    closeBtn:SetPos(width - 50, 10)
    closeBtn:SetText("X")
    closeBtn:SetFont("SD_HUD_Medium")
    closeBtn:SetTextColor(colorText)
    closeBtn.Paint = function(self, w, h)
        if self:IsHovered() then
            draw.RoundedBox(4, 0, 0, w, h, Color(255, 50, 50, 100))
        end
    end
    closeBtn.DoClick = function()
        MENU.Frame:Remove()
    end
    
    -- Tab buttons
    local tabY = 70
    local tabs = {
        {id = "play", name = "🎮 Play Duel"},
        {id = "range", name = "🎯 Shooting Range"},
        {id = "shop", name = "💰 Shop"},
        {id = "stats", name = "📊 Stats"},
        {id = "settings", name = "⚙️ Settings"}
    }
    
    for i, tab in ipairs(tabs) do
        local btn = vgui.Create("DButton", MENU.Frame)
        btn:SetSize(180, 50)
        btn:SetPos(20, tabY + (i - 1) * 60)
        btn:SetText("")
        
        btn.Paint = function(self, w, h)
            local bgColor = colorSecondary
            if MENU.ActiveTab == tab.id then
                bgColor = colorAccent
            elseif self:IsHovered() then
                bgColor = colorAccentHover
            end
            
            draw.RoundedBox(6, 0, 0, w, h, bgColor)
            draw.SimpleText(tab.name, "DermaDefaultBold", w / 2, h / 2, colorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        btn.DoClick = function()
            MENU.ActiveTab = tab.id
            SniperDuels:RefreshMenuContent()
        end
    end
    
    -- Content panel
    MENU.ContentPanel = vgui.Create("DPanel", MENU.Frame)
    MENU.ContentPanel:SetSize(width - 240, height - 90)
    MENU.ContentPanel:SetPos(220, 70)
    MENU.ContentPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, colorSecondary)
    end
    
    -- Load initial content
    SniperDuels:RefreshMenuContent()
    
    self.Client.MenuOpen = true
end

-- Close menu
function SniperDuels:CloseMenu()
    if IsValid(MENU.Frame) then
        MENU.Frame:Remove()
    end
    self.Client.MenuOpen = false
end

-- Refresh content based on active tab
function SniperDuels:RefreshMenuContent()
    if not IsValid(MENU.ContentPanel) then return end
    
    MENU.ContentPanel:Clear()
    
    if MENU.ActiveTab == "play" then
        self:CreatePlayTab()
    elseif MENU.ActiveTab == "range" then
        self:CreateRangeTab()
    elseif MENU.ActiveTab == "shop" then
        self:CreateShopTab()
    elseif MENU.ActiveTab == "stats" then
        self:CreateStatsTab()
    elseif MENU.ActiveTab == "settings" then
        self:CreateSettingsTab()
    end
end

-- Play tab
function SniperDuels:CreatePlayTab()
    local panel = MENU.ContentPanel
    
    -- Title
    local title = vgui.Create("DLabel", panel)
    title:SetPos(20, 20)
    title:SetSize(700, 40)
    title:SetFont("SD_HUD_Large")
    title:SetText("Join a Duel")
    title:SetTextColor(colorText)
    
    -- Description
    local desc = vgui.Create("DLabel", panel)
    desc:SetPos(20, 70)
    desc:SetSize(700, 60)
    desc:SetFont("DermaDefault")
    desc:SetText("Compete in 1v1 or 4v4 sniper duels. Best of 6 rounds wins!\nEarn coins for every win and unlock cosmetics in the shop.")
    desc:SetTextColor(colorTextDim)
    desc:SetWrap(true)
    desc:SetAutoStretchVertical(true)
    
    -- Join button
    local joinBtn = vgui.Create("DButton", panel)
    joinBtn:SetSize(300, 80)
    joinBtn:SetPos(panel:GetWide() / 2 - 150, 180)
    joinBtn:SetText("")
    
    joinBtn.Paint = function(self, w, h)
        local bgColor = colorAccent
        if self:IsHovered() then
            bgColor = colorAccentHover
        end
        draw.RoundedBox(8, 0, 0, w, h, bgColor)
        draw.SimpleText("JOIN DUEL", "SD_HUD_Large", w / 2, h / 2, colorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    joinBtn.DoClick = function()
        net.Start("SniperDuels_JoinDuel")
        net.SendToServer()
        
        SniperDuels:CloseMenu()
        chat.AddText(Color(100, 255, 100), "[Sniper Duels] ", colorText, "Je bent toegevoegd aan de queue!")
    end
    
    -- Current coins display
    local coinsLabel = vgui.Create("DLabel", panel)
    coinsLabel:SetPos(20, panel:GetTall() - 60)
    coinsLabel:SetSize(700, 40)
    coinsLabel:SetFont("SD_HUD_Medium")
    coinsLabel:SetText("💰 Coins: " .. LocalPlayer():GetSDCoins())
    coinsLabel:SetTextColor(Color(255, 200, 50))
end

-- Shooting Range tab
function SniperDuels:CreateRangeTab()
    local panel = MENU.ContentPanel
    
    local title = vgui.Create("DLabel", panel)
    title:SetPos(20, 20)
    title:SetSize(700, 40)
    title:SetFont("SD_HUD_Large")
    title:SetText("Shooting Range")
    title:SetTextColor(colorText)
    
    local desc = vgui.Create("DLabel", panel)
    desc:SetPos(20, 70)
    desc:SetSize(700, 60)
    desc:SetFont("DermaDefault")
    desc:SetText("Practice your aim with unlimited ammo and all available snipers.\nNo time limit, no pressure - just pure practice!")
    desc:SetTextColor(colorTextDim)
    desc:SetWrap(true)
    desc:SetAutoStretchVertical(true)
    
    local enterBtn = vgui.Create("DButton", panel)
    enterBtn:SetSize(300, 80)
    enterBtn:SetPos(panel:GetWide() / 2 - 150, 180)
    enterBtn:SetText("")
    
    enterBtn.Paint = function(self, w, h)
        local bgColor = Color(50, 150, 220)
        if self:IsHovered() then
            bgColor = Color(70, 170, 240)
        end
        draw.RoundedBox(8, 0, 0, w, h, bgColor)
        draw.SimpleText("ENTER RANGE", "SD_HUD_Large", w / 2, h / 2, colorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    enterBtn.DoClick = function()
        net.Start("SniperDuels_JoinRange")
        net.SendToServer()
        
        SniperDuels:CloseMenu()
    end
end

-- Shop tab
function SniperDuels:CreateShopTab()
    local panel = MENU.ContentPanel
    
    local title = vgui.Create("DLabel", panel)
    title:SetPos(20, 20)
    title:SetSize(700, 40)
    title:SetFont("SD_HUD_Large")
    title:SetText("Shop")
    title:SetTextColor(colorText)
    
    local coinsLabel = vgui.Create("DLabel", panel)
    coinsLabel:SetPos(panel:GetWide() - 200, 20)
    coinsLabel:SetSize(180, 40)
    coinsLabel:SetFont("SD_HUD_Medium")
    coinsLabel:SetText("💰 " .. LocalPlayer():GetSDCoins())
    coinsLabel:SetTextColor(Color(255, 200, 50))
    coinsLabel:SetContentAlignment(6)
    
    -- Shop items (placeholder)
    local scroll = vgui.Create("DScrollPanel", panel)
    scroll:SetPos(20, 80)
    scroll:SetSize(panel:GetWide() - 40, panel:GetTall() - 100)
    
    local shopItems = {
        {name = "Red Camo", price = 500, desc = "Classic red weapon skin"},
        {name = "Blue Camo", price = 500, desc = "Classic blue weapon skin"},
        {name = "Gold Sniper", price = 1500, desc = "Shiny golden finish"},
        {name = "Trail Effect", price = 1000, desc = "Bullet trail cosmetic"},
        {name = "Nameplate: MVP", price = 2000, desc = "Show off your MVP status"}
    }
    
    for i, item in ipairs(shopItems) do
        local itemPanel = vgui.Create("DPanel", scroll)
        itemPanel:SetSize(scroll:GetWide() - 20, 80)
        itemPanel:Dock(TOP)
        itemPanel:DockMargin(0, 0, 0, 10)
        
        itemPanel.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, colorPrimary)
        end
        
        local itemName = vgui.Create("DLabel", itemPanel)
        itemName:SetPos(15, 15)
        itemName:SetSize(400, 25)
        itemName:SetFont("DermaDefaultBold")
        itemName:SetText(item.name)
        itemName:SetTextColor(colorText)
        
        local itemDesc = vgui.Create("DLabel", itemPanel)
        itemDesc:SetPos(15, 40)
        itemDesc:SetSize(400, 20)
        itemDesc:SetFont("DermaDefault")
        itemDesc:SetText(item.desc)
        itemDesc:SetTextColor(colorTextDim)
        
        local buyBtn = vgui.Create("DButton", itemPanel)
        buyBtn:SetSize(120, 50)
        buyBtn:SetPos(itemPanel:GetWide() - 140, 15)
        buyBtn:SetText("")
        
        buyBtn.Paint = function(self, w, h)
            local canAfford = LocalPlayer():GetSDCoins() >= item.price
            local bgColor = canAfford and Color(50, 200, 100) or Color(100, 100, 100)
            
            if self:IsHovered() and canAfford then
                bgColor = Color(70, 220, 120)
            end
            
            draw.RoundedBox(6, 0, 0, w, h, bgColor)
            draw.SimpleText("💰 " .. item.price, "DermaDefaultBold", w / 2, h / 2, colorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        buyBtn.DoClick = function()
            if LocalPlayer():GetSDCoins() >= item.price then
                net.Start("SniperDuels_ShopPurchase")
                net.WriteString(item.name)
                net.WriteInt(item.price, 32)
                net.SendToServer()
                
                chat.AddText(Color(100, 255, 100), "[Shop] ", colorText, "Je hebt " .. item.name .. " gekocht!")
            else
                chat.AddText(Color(255, 100, 100), "[Shop] ", colorText, "Niet genoeg coins!")
            end
        end
    end
end

-- Stats tab
function SniperDuels:CreateStatsTab()
    local panel = MENU.ContentPanel
    local ply = LocalPlayer()
    
    local title = vgui.Create("DLabel", panel)
    title:SetPos(20, 20)
    title:SetSize(700, 40)
    title:SetFont("SD_HUD_Large")
    title:SetText("Your Statistics")
    title:SetTextColor(colorText)
    
    -- Stats display
    local stats = {
        {"Kills", ply:GetSDKills()},
        {"Deaths", ply:GetSDDeaths()},
        {"Headshots", ply:GetSDHeadshots()},
        {"K/D Ratio", string.format("%.2f", ply:GetSDKills() / math.max(1, ply:GetSDDeaths()))},
        {"Coins", ply:GetSDCoins()},
        {"Headshot %", string.format("%.1f%%", (ply:GetSDHeadshots() / math.max(1, ply:GetSDKills())) * 100)}
    }
    
    local yPos = 100
    for i, stat in ipairs(stats) do
        local statPanel = vgui.Create("DPanel", panel)
        statPanel:SetSize(panel:GetWide() - 40, 60)
        statPanel:SetPos(20, yPos)
        
        statPanel.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, colorPrimary)
            draw.SimpleText(stat[1], "DermaLarge", 20, h / 2, colorTextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(tostring(stat[2]), "SD_HUD_Large", w - 20, h / 2, colorAccent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        
        yPos = yPos + 70
    end
end

-- Settings tab
function SniperDuels:CreateSettingsTab()
    local panel = MENU.ContentPanel
    
    local title = vgui.Create("DLabel", panel)
    title:SetPos(20, 20)
    title:SetSize(700, 40)
    title:SetFont("SD_HUD_Large")
    title:SetText("Settings")
    title:SetTextColor(colorText)
    
    -- Sensitivity slider
    local sensLabel = vgui.Create("DLabel", panel)
    sensLabel:SetPos(20, 80)
    sensLabel:SetSize(300, 25)
    sensLabel:SetFont("DermaDefaultBold")
    sensLabel:SetText("Mouse Sensitivity")
    sensLabel:SetTextColor(colorText)
    
    local sensSlider = vgui.Create("DNumSlider", panel)
    sensSlider:SetPos(20, 100)
    sensSlider:SetSize(400, 50)
    sensSlider:SetMin(0.1)
    sensSlider:SetMax(2.0)
    sensSlider:SetDecimals(1)
    sensSlider:SetValue(SniperDuels.Client.Settings.Sensitivity)
    sensSlider.OnValueChanged = function(self, val)
        SniperDuels.Client.Settings.Sensitivity = val
        SniperDuels:SaveClientSettings()
    end
    
    -- FOV slider
    local fovLabel = vgui.Create("DLabel", panel)
    fovLabel:SetPos(20, 180)
    fovLabel:SetSize(300, 25)
    fovLabel:SetFont("DermaDefaultBold")
    fovLabel:SetText("Field of View")
    fovLabel:SetTextColor(colorText)
    
    local fovSlider = vgui.Create("DNumSlider", panel)
    fovSlider:SetPos(20, 200)
    fovSlider:SetSize(400, 50)
    fovSlider:SetMin(70)
    fovSlider:SetMax(110)
    fovSlider:SetDecimals(0)
    fovSlider:SetValue(SniperDuels.Client.Settings.FOV)
    fovSlider.OnValueChanged = function(self, val)
        SniperDuels.Client.Settings.FOV = val
        SniperDuels:SaveClientSettings()
    end
    
    -- Save button
    local saveBtn = vgui.Create("DButton", panel)
    saveBtn:SetSize(200, 50)
    saveBtn:SetPos(20, panel:GetTall() - 70)
    saveBtn:SetText("")
    
    saveBtn.Paint = function(self, w, h)
        local bgColor = Color(50, 200, 100)
        if self:IsHovered() then
            bgColor = Color(70, 220, 120)
        end
        draw.RoundedBox(6, 0, 0, w, h, bgColor)
        draw.SimpleText("SAVE SETTINGS", "DermaDefaultBold", w / 2, h / 2, colorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    saveBtn.DoClick = function()
        SniperDuels:SaveClientSettings()
        chat.AddText(Color(100, 255, 100), "[Sniper Duels] ", colorText, "Settings saved!")
    end
end

print("[Sniper Duels] Menu system loaded")
