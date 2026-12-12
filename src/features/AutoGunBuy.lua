-- Auto buy guns
return function(State, Remotes, Shared, LP)
    local GunShopBuy = Remotes:WaitForChild("GunShopBuy")
    local GunShop = require(Shared:WaitForChild("GunShop"))
    local function money()
        return LP:GetAttribute("Money") or 0
    end
    task.spawn(function()
        while State._alive and task.wait(State.GunDelay) do
            if not State.AutoGunBuy then continue end
            local bestId, bestPrice = nil, math.huge
            for _, g in ipairs(GunShop.Guns or {}) do
                local id, price = g[1], g[4]
                if price and money() >= price and price < bestPrice then
                    bestId, bestPrice = id, price
                end
            end
            if State.BuyMode == "Best Affordable" and bestId then
                pcall(function()
                    GunShopBuy:FireServer(bestId)
                end)
            elseif State.BuyMode == "Next Only" and bestId then
                pcall(function()
                    GunShopBuy:FireServer(bestId)
                end)
            end
        end
    end)
end
