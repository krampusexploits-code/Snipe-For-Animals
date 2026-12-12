-- Auto AFK Boost feature
return function(State, Remotes)
    local AfkBoost = Remotes:WaitForChild("AfkBoost")
    task.spawn(function()
        while State._alive and task.wait(State.BoostDelay) do
            if State.AutoBoost then
                pcall(function()
                    AfkBoost:FireServer()
                end)
            end
        end
    end)
end
