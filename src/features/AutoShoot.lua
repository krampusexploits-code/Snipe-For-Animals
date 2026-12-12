-- Auto shoot best reachable animal with whitelist/blacklist
return function(State, Remotes, Shared, LP)
    local HerdShoot = Remotes:WaitForChild("HerdShoot")
    local ScopeReach = require(Shared:WaitForChild("ScopeReach"))
    local Eggs = require(Shared:WaitForChild("Eggs"))
    local Creatures = require(Shared:WaitForChild("Creatures"))
    local LuckySnipeSwitch = nil
    pcall(function()
        LuckySnipeSwitch = require(game:GetService("Players").LocalPlayer.PlayerScripts.Client:WaitForChild("LuckySnipeSwitch"))
    end)

    local function isAllowed(name)
        local tier = Eggs.tierOf and Eggs.tierOf(name) or "Common"
        local list = State.AnimalList or {}
        local mode = State.ListMode or "Whitelist"
        local inList = table.find(list, name) or table.find(list, tier)
        if mode == "Blacklist" then
            return not inList
        else
            return #list == 0 or inList
        end
    end

    local function bestTarget()
        local HerdView = workspace:FindFirstChild("HerdView")
        if not HerdView then return nil end
        local maxStage = ScopeReach.lastOpen and ScopeReach.lastOpen() or 1
        local best, bestScore = nil, -1
        for _, model in ipairs(HerdView:GetChildren()) do
            if model:IsA("Model") and model:GetAttribute("HerdId") then
                local name = model.Name
                if Eggs.isAnimal and not Eggs.isAnimal(name) then continue end
                local stage = Eggs.stageOf and Eggs.stageOf(name) or 1
                if stage and stage <= maxStage and ScopeReach.canShoot(LP, model:GetPivot().Position.Z) and isAllowed(name) then
                    local tier = Eggs.tierOf and Eggs.tierOf(name) or "Common"
                    local rank = Eggs.TierRank and Eggs.TierRank[tier] or 0
                    local score = stage * 1000 + rank
                    if score > bestScore then
                        bestScore = score
                        best = model
                    end
                end
            end
        end
        return best
    end

    task.spawn(function()
        while task.wait(State.ShootDelay or 0.4) do
            if not State.AutoShoot then continue end
            local target = bestTarget()
            if target then
                local id = target:GetAttribute("HerdId")
                local lucky = LuckySnipeSwitch and LuckySnipeSwitch.isOn and LuckySnipeSwitch.isOn() or false
                pcall(function()
                    HerdShoot:FireServer(id, lucky)
                end)
            end
        end
    end)
end
