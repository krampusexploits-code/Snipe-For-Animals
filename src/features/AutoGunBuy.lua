return function(State, Remotes, Shared, LP, Manager)
    local GunShopBuy = Remotes:WaitForChild("GunShopBuy")
    local GunShopEquip = Remotes:FindFirstChild("GunShopEquip")
    local GunShop = require(Shared:WaitForChild("GunShop"))

    local function nearShop()
        local char = LP.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        char.HumanoidRootPart.CFrame = CFrame.new(-76.8, 15, 10.5)
        task.wait(0.3)
    end

    task.spawn(function()
        while State._alive and task.wait(State.GunDelay or 3) do
            if not State.AutoGunBuy then continue end
            if State.Priority == "Train" and State.AutoTrain then continue end
            Manager.try("Gun", function()
                local money = LP:GetAttribute("Money") or 0
                local owned = GunShop.owned and GunShop.owned(LP) or {}
                local bestId, bestOrder = nil, -1
                for id, g in pairs(GunShop.ById or {}) do
                    if not owned[id] then
                        local price = g.Price or 0
                        local order = g.Order or 0
                        if price > 0 and price <= money and order > bestOrder then
                            bestOrder = order
                            bestId = id
                        end
                    end
                end
                if bestId then
                    nearShop()
                    GunShopBuy:FireServer(bestId)
                    task.wait(0.4)
                    if GunShopEquip then
                        GunShopEquip:FireServer(bestId)
                    end
                end
            end)
        end
    end)
end
