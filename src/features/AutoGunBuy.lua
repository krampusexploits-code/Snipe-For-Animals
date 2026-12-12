return function(State, Remotes, Shared, LP, Manager, Priority)
    local GunShopBuy = Remotes:WaitForChild("GunShopBuy")
    local GunShopEquip = Remotes:FindFirstChild("GunShopEquip")
    local GunShop = require(Shared:WaitForChild("GunShop"))
    local lastBuy = 0

    local function nearShop()
        local char = LP.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        char.HumanoidRootPart.CFrame = CFrame.new(-76.8, 12, 10.5)
        task.wait(0.4)
    end

    task.spawn(function()
        while State._alive and task.wait(2) do
            if not State.AutoGunBuy then continue end
            if os.clock() - lastBuy < (State.GunDelay or 5) then continue end
            local money = LP:GetAttribute("Money") or 0
            local owned = GunShop.owned and GunShop.owned(LP) or {}
            local bestId, bestOrder = nil, -1
            for id, g in pairs(GunShop.ById or {}) do
                if not owned[id] and (g.Price or 0) > 0 and (g.Price or 0) <= money and (g.Order or 0) > bestOrder then
                    bestOrder = g.Order or 0
                    bestId = id
                end
            end
            if not bestId then continue end
            Manager.try("Gun", function()
                nearShop()
                GunShopBuy:FireServer(bestId)
                task.wait(0.3)
                if GunShopEquip then GunShopEquip:FireServer(bestId) end
                lastBuy = os.clock()
            end)
        end
    end)
end
