-- Decides what is worth doing based on live stats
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
        local bestOrder = -1
        for id, g in pairs(GunShop.ById or {}) do
            if not owned[id] and (g.Price or 0) > 0 and (g.Price or 0) <= money then
                if (g.Order or 0) > bestOrder then
                    bestOrder = g.Order or 0
                end
            end
        end
        return bestOrder > 0
    end

    local function nextAfkAffordable()
        local money = LP:GetAttribute("Money") or 0
        local lvl = (LP:GetAttribute("AfkTargetLevel") or 0) + 1
        local nextLvl = AfkStation.Levels and AfkStation.Levels[lvl]
        return nextLvl and (nextLvl.Price or 0) <= money
    end

    local function highestReachableStage()
        local HerdView = workspace:FindFirstChild("HerdView")
        if not HerdView then return 1 end
        local maxS = 1
        local e = edge()
        for _, m in ipairs(HerdView:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("HerdId") then
                local stage = Eggs.stageOf and Eggs.stageOf(m.Name) or 1
                if m:GetPivot().Position.Z < e and stage > maxS then
                    maxS = stage
                end
            end
        end
        return maxS
    end

    return {
        shouldTrain = function()
            if State.Priority == "Hunt" then return false end
            if State.Priority == "Train" then return true end
            -- Auto: train if edge is low relative to progress or a big upgrade is cheap
            local e = edge()
            local farm = LP:GetAttribute("FarmLevel") or 1
            local afk = LP:GetAttribute("AfkTargetLevel") or 0
            local thresh = 250 + farm * 120 + afk * 30
            if e < thresh then return true end
            -- if next AFK level gives a lot more points and is affordable, prefer train
            if nextAfkAffordable() then
                local lvl = (LP:GetAttribute("AfkTargetLevel") or 0) + 1
                local nextLvl = AfkStation.Levels[lvl]
                if nextLvl and (nextLvl.Points or 0) > (AfkStation.Levels[lvl-1] and AfkStation.Levels[lvl-1].Points or 0) * 1.5 then
                    return true
                end
            end
            return false
        end,
        shouldBuyGun = function()
            if State.BuyPriority == "Afk" or State.BuyPriority == "Farm" then return false end
            return nextGunAffordable()
        end,
        shouldBuyAfk = function()
            if State.BuyPriority == "Gun" then return false end
            return nextAfkAffordable()
        end,
        edge = edge,
        highestStage = highestReachableStage,
    }
end
