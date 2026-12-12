local State = {
    AutoBoost = false,
    AutoAfkUpgrade = false,
    AutoFarmUpgrade = false,
    AutoGunBuy = false,
    AutoShoot = false,
    AutoPlace = false,
    AutoTrain = false,
    SkipCutscene = true,
    BoostDelay = 0.15,
    UpgradeDelay = 1,
    GunDelay = 3,
    ShootDelay = 1.5,
    PlaceDelay = 3,
    TrainDelay = 2,
    TargetAfk = 1,
    BuyMode = "Best",
    ListMode = "Whitelist",
    RarityList = {},
    Priority = "Auto",
    _alive = true,
}
function State.unload()
    State._alive = false
    State.AutoBoost = false
    State.AutoAfkUpgrade = false
    State.AutoFarmUpgrade = false
    State.AutoGunBuy = false
    State.AutoShoot = false
    State.AutoPlace = false
    State.AutoTrain = false
    print("[SnipeAFK] unloaded")
end
return State
