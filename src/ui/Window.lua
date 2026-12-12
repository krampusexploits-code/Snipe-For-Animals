-- Linoria window + controls
return function(State, AfkStation, Eggs)
    local repo = "https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/"
    local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
    local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
    local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

    local Window = Library:CreateWindow({
        Title = "Snipe For Animals",
        Center = true,
        AutoShow = true,
        MenuFadeTime = 0.2,
    })

    local Tabs = {
        Farm = Window:AddTab("Farm"),
        Hunt = Window:AddTab("Hunt"),
        Settings = Window:AddTab("UI Settings"),
    }

    local AFK = Tabs.Farm:AddLeftGroupbox("AFK Station")
    local Upgrades = Tabs.Farm:AddRightGroupbox("Upgrades")
    local Guns = Tabs.Farm:AddLeftGroupbox("Guns")
    local Shoot = Tabs.Hunt:AddLeftGroupbox("Auto Shoot")
    local Filter = Tabs.Hunt:AddRightGroupbox("Filter")

    local levels = {}
    for i, lvl in ipairs(AfkStation.Levels or {}) do
        levels[i] = i .. " - " .. (lvl.Name or "Level")
    end

    local rarities = Eggs.TierOrder or { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" }

    AFK:AddToggle("AutoBoost", { Text = "Auto AFK Boost", Default = false, Callback = function(v) State.AutoBoost = v end })
    AFK:AddSlider("BoostDelay", { Text = "Boost Delay", Default = 0.15, Min = 0.05, Max = 1, Rounding = 2, Callback = function(v) State.BoostDelay = v end })
    AFK:AddDropdown("TargetAfk", { Text = "AFK Level Target", Values = levels, Default = levels[1] or "1", Callback = function(v) State.TargetAfk = tonumber(v:match("^(%d+)")) or 1 end })

    Upgrades:AddToggle("AutoAfkUpgrade", { Text = "Auto AFK Upgrade", Default = false, Callback = function(v) State.AutoAfkUpgrade = v end })
    Upgrades:AddToggle("AutoFarmUpgrade", { Text = "Auto Farm Upgrade", Default = false, Callback = function(v) State.AutoFarmUpgrade = v end })
    Upgrades:AddSlider("UpgradeDelay", { Text = "Upgrade Delay", Default = 1, Min = 0.2, Max = 5, Rounding = 1, Callback = function(v) State.UpgradeDelay = v end })

    Guns:AddToggle("AutoBuyGun", { Text = "Auto Buy Gun", Default = false, Callback = function(v) State.AutoGunBuy = v end })
    Guns:AddDropdown("BuyMode", { Text = "Buy Mode", Values = { "Best Affordable", "Next Only" }, Default = "Best Affordable", Callback = function(v) State.BuyMode = v end })
    Guns:AddSlider("GunDelay", { Text = "Gun Buy Delay", Default = 2, Min = 0.5, Max = 10, Rounding = 1, Callback = function(v) State.GunDelay = v end })

    Shoot:AddToggle("AutoShoot", { Text = "Auto Shoot Best", Default = false, Callback = function(v) State.AutoShoot = v end })
    Shoot:AddToggle("AutoTrain", { Text = "Auto Range Train", Default = false, Callback = function(v) State.AutoTrain = v end })
    Shoot:AddToggle("SkipCutscene", { Text = "Skip Cutscenes", Default = true, Callback = function(v) State.SkipCutscene = v end })
    Shoot:AddSlider("ShootDelay", { Text = "Shoot Delay", Default = 1.8, Min = 0.1, Max = 2, Rounding = 2, Callback = function(v) State.ShootDelay = v end })
    Shoot:AddToggle("AutoPlace", { Text = "Auto Place Best", Default = false, Callback = function(v) State.AutoPlace = v end })
    Shoot:AddSlider("PlaceDelay", { Text = "Place Delay", Default = 2, Min = 0.5, Max = 10, Rounding = 1, Callback = function(v) State.PlaceDelay = v end })

    Filter:AddDropdown("ListMode", {
        Text = "Filter Mode",
        Values = { "Whitelist", "Blacklist" },
        Default = "Whitelist",
        Callback = function(v) State.ListMode = v end,
    })

    Filter:AddDropdown("Priority", { Text = "Priority", Values = {"Auto", "Hunt", "Train"}, Default = "Auto", Callback = function(v) State.Priority = v end })
    Filter:AddDropdown("BuyPriority", { Text = "Buy Priority", Values = {"Auto", "Gun", "Afk", "Farm"}, Default = "Auto", Callback = function(v) State.BuyPriority = v end })
    Filter:AddDropdown("AnimalFilter", {
        Text = "Rarities",
        Values = rarities,
        Multi = true,
        Default = {},
        Callback = function(v) State.RarityList = v or {} end,
    })

    local WebhookTab = Tabs.Farm:AddRightGroupbox("Webhook")
    WebhookTab:AddInput("WebhookUrl", { Text = "Webhook URL", Default = "", Placeholder = "https://discord.com/api/webhooks/...", Callback = function(v) State.WebhookUrl = v end })
    WebhookTab:AddToggle("WebhookRare", { Text = "Rare Catch Alerts", Default = false, Callback = function(v) State.WebhookRare = v end })
    WebhookTab:AddToggle("WebhookStats", { Text = "Stats Every 15m", Default = false, Callback = function(v) State.WebhookStats = v end })
    WebhookTab:AddSlider("WebhookInterval", { Text = "Stats Interval (s)", Default = 900, Min = 60, Max = 3600, Rounding = 0, Callback = function(v) State.WebhookInterval = v end })
    ThemeManager:SetLibrary(Library)
    SaveManager:SetLibrary(Library)
    SaveManager:IgnoreThemeSettings()
    SaveManager:SetIgnoreIndexes({})
    ThemeManager:SetFolder("SnipeAFK")
    SaveManager:SetFolder("SnipeAFK")
    SaveManager:BuildConfigSection(Tabs.Settings)
    ThemeManager:ApplyToTab(Tabs.Settings)

    Library:Notify("UI ready — RightShift to toggle", 5)
    return Library
end
