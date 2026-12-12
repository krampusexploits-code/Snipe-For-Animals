return function(State, Remotes, Shared, LP)
    local GunShopBuy = Remotes:WaitForChild("GunShopBuy")
    local GunShopEquip = Remotes:FindFirstChild("GunShopEquip")
    local GunShop = require(Shared:WaitForChild("GunShop"))

    local function nearShop()
        local char = LP.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local hrp = char.HumanoidRootPart
        -- known shop area from live test
        hrp.CFrame = CFrame.new(-76.8, 15, 10.5)
        task.wait(0.3)
    end

    task.spawn(function()
        while State._alive and task.wait(State.GunDelay or 3) do
            if not State.AutoGunBuy then continue end
            local money = LP:GetAttribute("Money") or 0
            local owned = GunShop.owned and GunShop.owned(LP) or {}
            local bestId, bestPrice, bestOrder = nil, -1, -1
            for id, g in pairs(GunShop.ById or {}) do
                if not owned[id] then
                    local price = g.Price or 0
                    local order = g.Order or 0
                    if price > 0 and price <= money and order > bestOrder then
                        bestOrder = order
                        bestPrice = price
                        bestId = id
                    end
                end
            end
            if bestId then
                nearShop()
                pcall(function()
                    GunShopBuy:FireServer(bestId)
                end)
                task.wait(0.4)
                if GunShopEquip then
                    pcall(function()
                        GunShopEquip:FireServer(bestId)
                    end)
                end
            end
        end
    end)
end
