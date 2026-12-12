local base = "https://raw.githubusercontent.com/krampusexploits-code/Snipe-For-Animals/main/src/"

local function load(path)
    local ok, res = pcall(function()
        return loadstring(game:HttpGet(base .. path))()
    end)
    if not ok or not res then
        warn("load fail " .. path .. " " .. tostring(res))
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
if not State then
    warn("no state")
    return
end
if not Manager then
    Manager = { try = function(_, fn) pcall(fn) end }
end

local PriorityFn = load("core/Priority.lua")
local Priority = PriorityFn and PriorityFn(State, Shared, LP) or {
    preferTrain = function() return false end,
    preferGun = function() return true end,
    preferAfk = function() return true end,
    edge = function() return 0 end,
}

local win = load("ui/Window.lua")
if win then pcall(win, State, AfkStation, Eggs) end

local function run(path, ...)
    local fn = load(path)
    if fn then pcall(fn, ...) end
end

run("features/AutoBoost.lua", State, Remotes)
run("features/AutoAfkUpgrade.lua", State, Remotes, Shared, LP, Manager, Priority)
run("features/AutoFarmUpgrade.lua", State, Remotes, Shared, LP)
run("features/AutoGunBuy.lua", State, Remotes, Shared, LP, Manager, Priority)
run("features/AutoShoot.lua", State, Remotes, Shared, LP, Manager, Priority)
run("features/AutoPlace.lua", State, Remotes, Shared, LP)
run("features/AutoTrain.lua", State, Remotes, Shared, LP, Manager, Priority)
run("features/SkipCutscene.lua", State)
run("features/Webhook.lua", State, Remotes, Shared, LP)

getgenv().SnipeAFKUnload = function()
    if State.unload then State.unload() end
end
print("Snipe AFK loaded")
