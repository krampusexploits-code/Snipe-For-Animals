return function(State, Remotes, Shared, LP)
    local HttpService = game:GetService("HttpService")
    local lastRare = 0
    local lastStats = 0

    local function send(content)
        if not State.WebhookUrl or State.WebhookUrl == "" then return end
        pcall(function()
            local req = (syn and syn.request) or (http and http.request) or http_request or request
            if not req then return end
            req({
                Url = State.WebhookUrl,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode({ content = content }),
            })
        end)
    end

    -- rare catch notify
    local CatchAnnounce = Remotes:FindFirstChild("CatchAnnounce")
    if CatchAnnounce then
        CatchAnnounce.OnClientEvent:Connect(function(_, animal)
            if not State.WebhookRare then return end
            local Eggs = require(Shared:WaitForChild("Eggs"))
            local tier = Eggs.tierOf and Eggs.tierOf(animal) or "Common"
            local rank = Eggs.TierRank and Eggs.TierRank[tier] or 0
            if rank >= 5 then -- Epic+
                local now = os.clock()
                if now - lastRare > 2 then
                    lastRare = now
                    send("Caught **" .. tostring(animal) .. "** (" .. tier .. ")")
                end
            end
        end)
    end

    -- periodic stats
    task.spawn(function()
        while State._alive and task.wait(30) do
            if not State.WebhookStats then continue end
            local now = os.clock()
            if now - lastStats < (State.WebhookInterval or 900) then continue end
            lastStats = now
            local ScopeReach = require(Shared:WaitForChild("ScopeReach"))
            local edge = 0
            pcall(function() edge = ScopeReach.edge(ScopeReach.zoomOf(LP)) or 0 end)
            local msg = string.format(
                "**Stats**\\nMoney: %s\\nScopePoints: %s\\nEdge: %s\\nAfkLevel: %s\\nFarmLevel: %s\\nGun: %s",
                tostring(LP:GetAttribute("Money") or 0),
                tostring(LP:GetAttribute("ScopePoints") or 0),
                tostring(math.floor(edge)),
                tostring(LP:GetAttribute("AfkTargetLevel") or 0),
                tostring(LP:GetAttribute("FarmLevel") or 1),
                tostring(LP:GetAttribute("GunId") or "none")
            )
            send(msg)
        end
    end)
end
