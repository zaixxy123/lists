-- Shared late-game Fallen strategy route.
-- Used by Auto Max, Premium Coins, and Timescale Ticket fallback.

return {
    MatchTimeoutMinutes = 20,
    DisableMatchTimeout = true,

    Matchmaking = {Difficulty = "Fallen", Type = "survival"},
    RequiredTowers = {
        "Hacker",
        "Gatling Gun",
        "Mercenary Base",
        "Trapper",
        "DJ Booth",
        "Medic"
    },
    Priority = {
        "Lay By",
        "The Heights",
        "Retro The Heights",
        "Forgetten Docks",
        "Winter Abyss",
        "Construction Crazy"
    },
    Maps = {
        ["Lay By"] = "strategies/fallen/late/lay_by.lua",
        ["Winter Abyss"] = "strategies/fallen/late/winter_abyss.lua",
        ["The Heights"] = "strategies/fallen/late/the_heights.lua",
        ["Retro The Heights"] = "strategies/fallen/late/retro_the_heights.lua",
        ["Forgetten Docks"] = "strategies/fallen/late/forgetten_docks.lua",
        ["Construction Crazy"] = "https://raw.githubusercontent.com/zaixxy123/lists/refs/heads/main/strategies/fallen/late/construction_crazy.lua"
    }
}
