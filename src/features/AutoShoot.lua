return function(State, Remotes, Shared, LP, Manager, Priority)
    local HerdShoot = Remotes:WaitForChild("HerdShoot")
    local ShotFx = Remotes:FindFirstChild("ShotFx")
    local ScopeReach = require(Shared:WaitForChild("ScopeReach"))
    local Eggs = require(Shared:WaitForChild("Eggs"))
    local CS = game:GetService("CollectionService")

    local function standOnLine()
        if LP:GetAttribute("OnScopeLine") then return end
        local zones = CS:GetTagged("ScopeZone")
        local zone = zones[1]
        local char = LP.Character
        if zone and char and char:FindFirstChild("HumanoidRootPart") then
            -- stand slightly above the zone part
            local pos = zone.Position + Vector3.new(0, zone.Size.Y / 2 + 3, 0)
            char.HumanoidRootPart.CFrame = CFrame.new(pos)
            task.wait(0.5)
        end
    end

    local function isAllowed(name)
        local tier = Eggs.tierOf and Eggs.tierOf(name) or "Common"
        local list = State.RarityList or {}
        local mode = State.ListMode or "Whitelist"
        local inList = table.find(list, tier)
        if mode == "Blacklist" then return not inList end
        return #list == 0 or inList
    end

    local function bestTarget()
        local HerdView = workspace:FindFirstChild("HerdView")
        if not HerdView then return nil end
        local maxStage = (ScopeReach.lastOpen and ScopeReach.lastOpen()) or 99
        local best, bestScore = nil, -1
        for _, model in ipairs(HerdView:GetChildren()) do
            if model:IsA("Model") and model:GetAttribute("HerdId") then
                local name = model.Name
                if Eggs.isAnimal and not Eggs.isAnimal(name) then continue end
                local stage = (Eggs.stageOf and Eggs.stageOf(name)) or 1
                if stage > maxStage then continue end
                local z = model:GetPivot().Position.Z
                local can = ScopeReach.canShoot and ScopeReach.canShoot(LP, z) or false
                if can and isAllowed(name) then
                    local tier = (Eggs.tierOf and Eggs.tierOf(name)) or "Common"
                    local rank = (Eggs.TierRank and Eggs.TierRank[tier]) or 0
                    local score = stage * 10000 + rank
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
        while State._alive and task.wait(math.max(State.ShootDelay or 1.8, 1.5)) do
            if not State.AutoShoot then continue end
            if Priority.shouldTrain() and State.AutoTrain then continue end
            Manager.try("Shoot", function()
                standOnLine()
                local target = bestTarget()
                if target then
                    local pos = target:GetPivot().Position
                    local id = target:GetAttribute("HerdId")
                    if ShotFx then ShotFx:FireServer(pos) end
                    HerdShoot:FireServer(id, false)
                end
            end)
        end
    end)
end
