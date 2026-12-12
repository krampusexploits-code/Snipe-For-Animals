-- Auto place best animals into pen, replace worse ones if full
return function(State, Remotes, Shared, LP)
    local EggAction = Remotes:WaitForChild("EggAction")
    local Eggs = require(Shared:WaitForChild("Eggs"))
    local Pets = require(Shared:WaitForChild("Pets"))
    local Farm = require(Shared:WaitForChild("Farm"))
    local Client = LP:WaitForChild("PlayerScripts"):WaitForChild("Client")
    local Inventory
    pcall(function()
        Inventory = require(Client:WaitForChild("Inventory"))
    end)

    local function send(action, data)
        pcall(function()
            EggAction:FireServer(action, data)
        end)
    end

    local function placePos()
        local plot = Farm.plotOf(LP.UserId)
        if not plot then return nil end
        local area = plot:GetAttribute("Area")
        if typeof(area) == "CFrame" then
            return area.Position
        end
        return plot:GetPivot().Position
    end

    task.spawn(function()
        while State._alive and task.wait(State.PlaceDelay or 2) do
            if not State.AutoPlace or not Inventory then continue end
            local state = Inventory.state
            if not state or not state.Pets then continue end

            local maxEq = Eggs.maxEquipped(LP) or 8
            local equipped = state.Equipped or {}
            local pets = state.Pets or {}

            -- rank owned by cash
            local ranked = {}
            for _, p in ipairs(pets) do
                local cash = Pets.cash and Pets.cash(p) or 0
                table.insert(ranked, { pet = p, cash = cash, id = p.id or p.Id })
            end
            table.sort(ranked, function(a, b) return a.cash > b.cash end)

            local eqCount = 0
            local worstEq, worstCash = nil, math.huge
            for _, e in ipairs(equipped) do
                eqCount += 1
                local c = Pets.cash and Pets.cash(e) or 0
                if c < worstCash then
                    worstCash = c
                    worstEq = e
                end
            end

            -- place best unequipped if room
            for _, r in ipairs(ranked) do
                local already = false
                for _, e in ipairs(equipped) do
                    if (e.id or e.Id) == r.id then already = true break end
                end
                if not already then
                    if eqCount < maxEq then
                        local pos = placePos()
                        if pos then
                            send("PlacePet", pos)
                            -- also try equip
                            if r.id then send("Equip", r.id) end
                        end
                        break
                    elseif worstEq and r.cash > worstCash then
                        -- replace worst
                        if worstEq.id or worstEq.Id then
                            send("Unequip", worstEq.id or worstEq.Id)
                        end
                        local pos = placePos()
                        if pos and r.id then
                            send("PlacePet", pos)
                            send("Equip", r.id)
                        end
                        break
                    end
                end
            end
        end
    end)
end
