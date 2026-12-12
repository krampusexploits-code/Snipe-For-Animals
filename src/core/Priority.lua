-- Prefer, don't ignore. All actions still run; priority just orders them.
return function(State, Shared, LP)
    local ScopeReach = require(Shared:WaitForChild("ScopeReach"))
    local GunShop = require(Shared:WaitForChild("GunShop"))
    local AfkStation = require(Shared:WaitForChild("AfkStation"))
    local Eggs = require(Shared:WaitForChild("Eggs"))

    local function edge()
        local e = 0
        pcall(function()
            e = ScopeReach.edge(ScopeReach.zoomOf(LP)) or 0
        end)
        return e
    end

    local function nextGunAffordable()
        local money = LP:GetAttribute("Money") or 0
        local owned = GunShop.owned and GunShop.owned(LP) or {}
        for id, g in pairs(GunShop.ById or {}) do
            if not owned[id] and (g.Price or 0) > 0 and (g.Price or 0) <= money then
                return true
            end
        end
        return false
    end

    local function nextAfkAffordable()
        local money = LP:GetAttribute("Money") or 0
        local lvl = (LP:GetAttribute("AfkTargetLevel") or 0) + 1
        local nextLvl = AfkStation.Levels and AfkStation.Levels[lvl]
        return nextLvl and (nextLvl.Price or 0) <= money
    end

    local function score(action)
        local s = 0
        local e = edge()
        local farm = LP:GetAttribute("FarmLevel") or 1
        local afk = LP:GetAttribute("AfkTargetLevel") or 0
        local thresh = 250 + farm * 120 + afk * 30

        if action == "Train" then
            if e < thresh then s = s + 50 end
            if nextAfkAffordable() then s = s + 20 end
            if State.Priority == "Train" then s = s + 40 end
            if State.Priority == "Hunt" then s = s - 10 end
        elseif action == "Shoot" then
            s = s + 30
            if e >= thresh then s = s + 20 end
            if State.Priority == "Hunt" then s = s + 40 end
            if State.Priority == "Train" then s = s - 10 end
        elseif action == "Gun" then
            if nextGunAffordable() then s = s + 60 end
            if State.BuyPriority == "Gun" then s = s + 30 end
        elseif action == "Afk" then
            if nextAfkAffordable() then s = s + 40 end
            if State.BuyPriority == "Afk" then s = s + 30 end
        end
        return s
    end

    return {
        -- never hard-block; just report preference
        preferTrain = function() return score("Train") > score("Shoot") end,
        preferGun = function() return score("Gun") >= 50 end,
        preferAfk = function() return score("Afk") >= 30 end,
        edge = edge,
    }
end
