-- Linoria window + controls
return function(State, AfkStation)
    local repo = "https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/"
    local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
    local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
    local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

    local Window = Library:CreateWindow({
        Title = "Snipe For Animals",
        Center = true,
        AutoShow = true,
    })

    local Tabs = {
        Farm = Window:AddTab("Farm"),
        Settings = Window:AddTab("UI Settings"),
    }

    local AFK = Tabs.Farm:AddLeftGroupbox("AFK Station")
    local Upgrades = Tabs.Farm:AddRightGroupbox("Upgrades")
    local Guns = Tabs.Farm:AddLeftGroupbox("Guns")

    local levels = {}
    for i, lvl in ipairs(AfkStation.Levels or {}) do
        levels[i] = i .. " - " .. (lvl.Name or "Level")
    end

    AFK:AddToggle("AutoBoost", {
        Text = "Auto AFK Boost",
        Default = false,
        Callback = function(v) State.AutoBoost = v end,
    })

    AFK:AddSlider("BoostDelay", {
        Text = "Boost Delay",
        Default = 0.15,
        Min = 0.05,
        Max = 1,
        Rounding = 2,
        Callback = function(v) State.BoostDelay = v end,
    })

    AFK:AddDropdown("TargetAfk", {
        Text = "AFK Level Target",
        Values = levels,
        Default = levels[1] or "1",
        Callback = function(v)
            State.TargetAfk = tonumber(v:match("^(%d+)")) or 1
        end,
    })

    Upgrades:AddToggle("AutoAfkUpgrade", {
        Text = "Auto AFK Upgrade",
        Default = false,
        Callback = function(v) State.AutoAfkUpgrade = v end,
    })

    Upgrades:AddToggle("AutoFarmUpgrade", {
        Text = "Auto Farm Upgrade",
        Default = false,
        Callback = function(v) State.AutoFarmUpgrade = v end,
    })

    Upgrades:AddSlider("UpgradeDelay", {
        Text = "Upgrade Delay",
        Default = 1,
        Min = 0.2,
        Max = 5,
        Rounding = 1,
        Callback = function(v) State.UpgradeDelay = v end,
    })

    Guns:AddToggle("AutoBuyGun", {
        Text = "Auto Buy Gun",
        Default = false,
        Callback = function(v) State.AutoGunBuy = v end,
    })

    Guns:AddDropdown("BuyMode", {
        Text = "Buy Mode",
        Values = { "Best Affordable", "Next Only", "Cheapest Missing" },
        Default = "Best Affordable",
        Callback = function(v) State.BuyMode = v end,
    })

    Guns:AddSlider("GunDelay", {
        Text = "Gun Buy Delay",
        Default = 2,
        Min = 0.5,
        Max = 10,
        Rounding = 1,
        Callback = function(v) State.GunDelay = v end,
    })

    ThemeManager:SetLibrary(Library)
    SaveManager:SetLibrary(Library)
    SaveManager:IgnoreThemeSettings()
    SaveManager:SetIgnoreIndexes({})
    ThemeManager:SetFolder("SnipeAFK")
    SaveManager:SetFolder("SnipeAFK")
    SaveManager:BuildConfigSection(Tabs.Settings)
    ThemeManager:ApplyToTab(Tabs.Settings)

    Library:Notify("AFK ready", 3)
    return Library
end
