-- Old Fallen strategy route, kept as the Starter variant.

return {
    MatchTimeoutMinutes = 20,
    DisableMatchTimeout = true,

    Matchmaking = {Difficulty = "Fallen", Type = "survival"},
    RequiredTowers = {
        "Hacker",
        "Gatling Gun",
        "Mercenary Base",
        "Turret",
        "Soldier"
    },
    Priority = {
        "Cataclysm",
        "Retro The Heights",
        "Forgetten Docks",
        "Winter Abyss"
    },
    Maps = {
        ["Cataclysm"] = "strategies/fallen/starter/cataclysm.lua",
        ["Retro The Heights"] = "strategies/fallen/starter/retro_the_heights.lua",
        ["Forgetten Docks"] = "strategies/fallen/starter/forgetten_docks.lua",
        ["Winter Abyss"] = "strategies/fallen/starter/winter_abyss.lua"
    }
}
