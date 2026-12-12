local base = "https://raw.githubusercontent.com/krampusexploits-code/Snipe-For-Animals/main/src/"

local function load(path)
    local ok, res = pcall(function()
        return loadstring(game:HttpGet(base .. path))()
    end)
    if not ok then
        warn("Failed to load " .. path .. ": " .. tostring(res))
        return nil
    end
    return res
end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local Remotes = RS:WaitForChild("Remotes")
local Shared = RS:WaitForChild("Shared")
local AfkStation = require(Shared:WaitForChild("AfkStation"))
local Eggs = require(Shared:WaitForChild("Eggs"))

local State = load("core/State.lua")
local Manager = load("core/Manager.lua")
if not State or not Manager then return end

load("ui/Window.lua")(State, AfkStation, Eggs)
load("features/AutoBoost.lua")(State, Remotes)
load("features/AutoAfkUpgrade.lua")(State, Remotes, Shared, LP, Manager)
load("features/AutoFarmUpgrade.lua")(State, Remotes, Shared, LP)
load("features/AutoGunBuy.lua")(State, Remotes, Shared, LP, Manager)
load("features/AutoShoot.lua")(State, Remotes, Shared, LP, Manager)
load("features/AutoPlace.lua")(State, Remotes, Shared, LP)
load("features/AutoTrain.lua")(State, Remotes, Shared, LP, Manager)
load("features/SkipCutscene.lua")(State)
load("features/Webhook.lua")(State, Remotes, Shared, LP)

getgenv().SnipeAFKUnload = function() State.unload() end
print("Snipe AFK loaded — open with RightShift")
