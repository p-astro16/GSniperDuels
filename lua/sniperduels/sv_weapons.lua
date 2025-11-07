-- Sniper Duels - Weapon System
-- Handles weapon restrictions, damage, and loadouts

-- Give player loadout
function SniperDuels:GiveLoadout(ply)
    if not IsValid(ply) then return end
    
    ply:StripWeapons()
    ply:StripAmmo()
    
    -- Give random sniper from allowed list
    local randomSniper = table.Random(self.Config.Weapons)
    local wep = ply:Give(randomSniper)
    
    if IsValid(wep) then
        -- Limit ammo to 5 shots per magazine
        ply:SetAmmo(15, wep:GetPrimaryAmmoType()) -- 5 in mag + 10 reserve
        
        -- Select weapon
        timer.Simple(0.1, function()
            if IsValid(ply) and IsValid(wep) then
                ply:SelectWeapon(randomSniper)
            end
        end)
    end
    
    -- Optional: Give knife for no-scope bonus
    ply:Give(self.Config.UtilityWeapons.knife)
end

-- Weapon switching restrictions
hook.Add("PlayerSwitchWeapon", "SniperDuels_WeaponSwitch", function(ply, oldWep, newWep)
    if not ply:IsInDuel() then return end
    
    -- Allow switching between allowed weapons only
    if not IsValid(newWep) then return false end
    
    local class = newWep:GetClass()
    if not table.HasValue(SniperDuels.Config.Weapons, class) and 
       class != SniperDuels.Config.UtilityWeapons.knife then
        return false
    end
end)

-- Damage hook for one-shot kill
hook.Add("EntityTakeDamage", "SniperDuels_Damage", function(target, dmginfo)
    if not IsValid(target) or not target:IsPlayer() then return end
    if not target:IsInDuel() then return end
    
    local attacker = dmginfo:GetAttacker()
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if not attacker:IsInDuel() then return end
    
    -- Check if friendly fire
    if target:GetSDTeam() == attacker:GetSDTeam() then
        return true -- Block friendly fire
    end
    
    -- Get weapon used
    local inflictor = dmginfo:GetInflictor()
    local weaponClass = "unknown"
    
    if IsValid(inflictor) and inflictor:IsWeapon() then
        weaponClass = inflictor:GetClass()
    end
    
    -- One-shot kill with snipers
    if table.HasValue(SniperDuels.Config.Weapons, weaponClass) then
        dmginfo:SetDamage(target:Health() + 100) -- Instant kill
    end
    
    -- Knife does extra damage but not instant kill (unless headshot)
    if weaponClass == SniperDuels.Config.UtilityWeapons.knife then
        if dmginfo:GetDamageType() == DMG_SLASH then
            dmginfo:SetDamage(75) -- High damage but not instant
        end
    end
end)

-- Scale damage based on hitgroup
hook.Add("ScalePlayerDamage", "SniperDuels_ScaleDamage", function(ply, hitgroup, dmginfo)
    if not ply:IsInDuel() then return end
    
    local attacker = dmginfo:GetAttacker()
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    
    -- Headshot with sniper = instant kill (already handled)
    -- Body shot with sniper = instant kill (already handled)
    -- All sniper shots are lethal
    
    if hitgroup == HITGROUP_HEAD then
        dmginfo:ScaleDamage(1.5) -- Extra damage (not necessary but for effect)
    end
end)

-- Prevent weapon drop
hook.Add("PlayerDropWeapon", "SniperDuels_DropWeapon", function(ply, wep)
    if ply:IsInDuel() then
        return false -- Cannot drop weapons in duel
    end
end)

-- Weapon pickup restrictions
hook.Add("PlayerCanPickupWeapon", "SniperDuels_WeaponPickup", function(ply, wep)
    if not ply:IsInDuel() then return end
    
    -- Only allow pickup if it's an allowed weapon
    local class = wep:GetClass()
    if table.HasValue(SniperDuels.Config.Weapons, class) or 
       class == SniperDuels.Config.UtilityWeapons.knife then
        return true
    end
    
    return false
end)

-- Ammo pickup restrictions
hook.Add("PlayerAmmoChanged", "SniperDuels_AmmoLimit", function(ply, ammoID, oldCount, newCount)
    if not ply:IsInDuel() then return end
    
    -- Cap ammo at reasonable amount
    if newCount > 30 then
        ply:SetAmmo(30, ammoID)
    end
end)

-- Shooting range mode
function SniperDuels:JoinShootingRange(ply)
    if ply:IsInDuel() then
        ply:ChatPrint("[Sniper Duels] Je kunt niet naar de shooting range tijdens een duel!")
        return
    end
    
    -- Teleport to range (use current position for now)
    ply:ChatPrint("[Sniper Duels] Je bent nu in de shooting range!")
    
    -- Give weapons
    ply:StripWeapons()
    
    -- Give all snipers
    for _, wepClass in ipairs(self.Config.Weapons) do
        ply:Give(wepClass)
    end
    
    -- Give unlimited ammo
    ply:SetArmor(100)
    
    -- Give knife
    ply:Give(self.Config.UtilityWeapons.knife)
    
    timer.Create("SD_ShootingRange_" .. ply:SteamID64(), 1, 0, function()
        if IsValid(ply) and not ply:IsInDuel() then
            -- Infinite ammo in range
            for _, wepClass in ipairs(SniperDuels.Config.Weapons) do
                local wep = ply:GetWeapon(wepClass)
                if IsValid(wep) then
                    ply:SetAmmo(100, wep:GetPrimaryAmmoType())
                end
            end
        else
            timer.Remove("SD_ShootingRange_" .. ply:SteamID64())
        end
    end)
end

-- Clean up range timer on disconnect
hook.Add("PlayerDisconnected", "SniperDuels_RangeCleanup", function(ply)
    timer.Remove("SD_ShootingRange_" .. ply:SteamID64())
end)

-- Weapon selection enforcement
hook.Add("Think", "SniperDuels_WeaponCheck", function()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:IsInDuel() and ply:Alive() then
            local wep = ply:GetActiveWeapon()
            
            if IsValid(wep) then
                local class = wep:GetClass()
                
                -- Force switch if holding non-allowed weapon
                if not table.HasValue(SniperDuels.Config.Weapons, class) and 
                   class != SniperDuels.Config.UtilityWeapons.knife then
                    
                    -- Try to switch to a sniper
                    for _, sniperClass in ipairs(SniperDuels.Config.Weapons) do
                        if ply:HasWeapon(sniperClass) then
                            ply:SelectWeapon(sniperClass)
                            break
                        end
                    end
                end
            end
        end
    end
end)

print("[Sniper Duels] Weapon system loaded")
