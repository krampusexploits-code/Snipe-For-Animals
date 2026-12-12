return function(State, Remotes, Shared, LP)
    local GunShopBuy = Remotes:WaitForChild("GunShopBuy")
    local GunShopEquip = Remotes:FindFirstChild("GunShopEquip")
    local GunShop = require(Shared:WaitForChild("GunShop"))

    task.spawn(function()
        while State._alive and task.wait(State.GunDelay or 2) do
            if not State.AutoGunBuy then continue end
            local money = LP:GetAttribute("Money") or 0
            local owned = GunShop.owned and GunShop.owned(LP) or {}
            local bestId, bestPrice, bestOrder = nil, -1, -1
            for id, g in pairs(GunShop.ById or {}) do
                if not owned[id] then
                    local price = GunShop.price and GunShop.price(LP, g) or g.Price or 0
                    local order = g.Order or 0
                    if price > 0 and price <= money and order > bestOrder then
                        bestOrder = order
                        bestPrice = price
                        bestId = id
                    end
                end
            end
            if bestId then
                pcall(function()
                    GunShopBuy:FireServer(bestId)
                end)
                if GunShopEquip then
                    task.delay(0.3, function()
                        pcall(function()
                            GunShopEquip:FireServer(bestId)
                        end)
                    end)
                end
            end
        end
    end)
end
