-- Skip shot cutscenes
return function(State)
    local RS = game:GetService("ReplicatedStorage")
    local Client = game:GetService("Players").LocalPlayer.PlayerScripts:WaitForChild("Client")
    local ShotCutscene
    pcall(function()
        ShotCutscene = require(Client:WaitForChild("ShotCutscene"))
    end)
    if not ShotCutscene then return end

    task.spawn(function()
        while State._alive and task.wait(0.1) do
            if State.SkipCutscene and ShotCutscene.isPlaying and ShotCutscene.isPlaying() then
                pcall(function()
                    ShotCutscene.cancel()
                end)
            end
        end
    end)
end
