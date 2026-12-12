-- Auto shoot with full ShotFx + HerdShoot sequence and brief scope
return function(State, Remotes, Shared, LP)
    local HerdShoot = Remotes:WaitForChild("HerdShoot")
    local ShotFx = Remotes:FindFirstChild("ShotFx")
    local ScopeReach = require(Shared:WaitForChild("ScopeReach"))
    local Eggs = require(Shared:WaitForChild("Eggs"))
    local Client = LP:WaitForChild("PlayerScripts"):WaitForChild("Client")
    local Scope
    pcall(function()
        Scope = require(Client:WaitForChild("Scope"))
    end)
    local GunVisuals = require(Shared:WaitForChild("GunVisuals"))
    local Zone = GunVisuals.Scope and GunVisuals.Scope.Zone

    local function enterBrief()
        if not Scope or not Scope.enter or not Scope.exit then return end
        if Scope.isActive and Scope.isActive() then return end
        pcall(function()
            Scope.enter({
                yaw = 0,
                pitch = math.rad((Zone and Zone.PitchDegrees) or -10),
                introDelay = 0.01,
            })
        end)
        task.delay(0.6, function()
            pcall(function()
                if Scope.isActive and Scope.isActive() then Scope.exit() end
            end)
        end)
    end

    local function isAllowed(name)
        local tier = Eggs.tierOf and Eggs.tierOf(name) or "Common"
        local list = State.AnimalList or {}
        local mode = State.ListMode or "Whitelist"
        local inList = table.find(list, name) or table.find(list, tier)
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
        while State._alive and task.wait(math.max(State.ShootDelay or 1.5, 1.0)) do
            if not State.AutoShoot then continue end
            enterBrief()
            local target = bestTarget()
            if target then
                local pos = target:GetPivot().Position
                local id = target:GetAttribute("HerdId")
                -- aim camera
                pcall(function()
                    if workspace.CurrentCamera then
                        workspace.CurrentCamera.CFrame = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, pos)
                    end
                end)
                if ShotFx then
                    pcall(function() ShotFx:FireServer(pos) end)
                end
                pcall(function()
                    HerdShoot:FireServer(id, false)
                end)
            end
        end
    end)
end
