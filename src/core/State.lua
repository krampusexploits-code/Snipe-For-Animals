local State = {
    AutoBoost = false,
    AutoAfkUpgrade = false,
    AutoFarmUpgrade = false,
    AutoGunBuy = false,
    AutoShoot = false,
    AutoPlace = false,
    SkipCutscene = true,
    BoostDelay = 0.15,
    UpgradeDelay = 1,
    GunDelay = 2,
    ShootDelay = 1.2,
    PlaceDelay = 2,
    TargetAfk = 1,
    BuyMode = "Best Affordable",
    ListMode = "Whitelist",
    AnimalList = {},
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
    print("[SnipeAFK] unloaded")
end
return State
