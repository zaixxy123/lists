local loadAutoGatling = getgenv().LoadAutoGatling

if type(loadAutoGatling) == "function" then
    task.spawn(loadAutoGatling)
end

TDS:Loadout("Gatling Gun", "Mercenary Base", "Trapper", "Medic", "DJ Booth")

TDS:Mode("Fallen")

TDS:GameInfo("Lay By", {
    "HiddenEnemies",
    "ExplodingEnemies",
    "Limitation",
    "Committed",
    "Quarantine",
    "Fog",
    "SpeedyEnemies"
})

TDS:VoteSkip(8, 28)
TDS:VoteSkip(33, 35)
TDS:MedicChain(3)

TDS:Place("Trapper", -3.1533522605895996, 243, 175.3380889892578)
TDS:Ready()

TDS:Place("Trapper", 2.8907995223999023, 243, 176)
TDS:Upgrade(1)
TDS:Upgrade(2)

TDS:Place("Gatling Gun", 0.058505505323410034, 243, 149.91111755371094)
TDS:Upgrade(3)
TDS:Upgrade(3)
TDS:Upgrade(3)

TDS:Place("Mercenary Base", 4.34850549697876, 243, 149.91111755371094)
TDS:Upgrade(4)
TDS:Upgrade(4)
TDS:Upgrade(4)

TDS:Upgrade(3)
TDS:Upgrade(1)
TDS:Upgrade(2)
TDS:Upgrade(1)
TDS:Upgrade(2)
TDS:Upgrade(1)
TDS:SetOption(1, "Trap", "Bear Traps")
TDS:Upgrade(2)
TDS:SetOption(2, "Trap", "Bear Traps")
TDS:Upgrade(3)
TDS:Upgrade(3)

TDS:Place("Medic", -5.454444885253906, 243, 151.9259490966797)
TDS:Upgrade(5)
TDS:Upgrade(5)
TDS:Upgrade(5)
TDS:Upgrade(5)
TDS:Upgrade(5)

TDS:Place("Medic", -4.651884078979492, 243, 154.90283203125)
TDS:Upgrade(6)
TDS:Upgrade(6)
TDS:Upgrade(6)
TDS:Upgrade(6)
TDS:Upgrade(6)

TDS:Place("Medic", 7.316783428192139, 243, 153.47178649902344)
TDS:Upgrade(7)
TDS:Upgrade(7)
TDS:Upgrade(7)
TDS:Upgrade(7)
TDS:Upgrade(7)

TDS:Place("Medic", 4.632139205932617, 243, 154.88494873046875)
TDS:Upgrade(8)
TDS:Upgrade(8)
TDS:Upgrade(8)
TDS:Upgrade(8)
TDS:Upgrade(8)

TDS:Upgrade(4)
TDS:SetOption(4, "Unit 1", "Riot Guard")
TDS:SetOption(4, "Unit 2", "Riot Guard")
TDS:SetOption(4, "Unit 3", "Riot Guard")
TDS:Upgrade(4)
TDS:Upgrade(4)

TDS:Place("Trapper", -3.108203887939453, 242.99996948242188, 235.9958038330078)
TDS:Upgrade(9)
TDS:Upgrade(9)
TDS:Upgrade(9)
TDS:Upgrade(9)
TDS:SetOption(9, "Trap", "Bear Traps")

TDS:Place("Trapper", -2.961061477661133, 242.99996948242188, 232.95936584472656)
TDS:Upgrade(10)
TDS:Upgrade(10)
TDS:Upgrade(10)
TDS:Upgrade(10)
TDS:SetOption(10, "Trap", "Bear Traps")

TDS:Place("Trapper", 2.984891891479492, 242.99996948242188, 235.9773712158203)
TDS:Upgrade(11)
TDS:Upgrade(11)
TDS:Upgrade(11)
TDS:Upgrade(11)
TDS:SetOption(11, "Trap", "Bear Traps")

TDS:Place("Trapper", 3.4961166381835938, 242.99998474121094, 232.95896911621094)
TDS:Upgrade(12)
TDS:Upgrade(12)
TDS:Upgrade(12)
TDS:Upgrade(12)
TDS:SetOption(12, "Trap", "Bear Traps")

TDS:Place("Trapper", -2.534303665161133, 242.99998474121094, 229.81787109375)
TDS:Upgrade(13)
TDS:Upgrade(13)
TDS:Upgrade(13)
TDS:Upgrade(13)
TDS:SetOption(13, "Trap", "Bear Traps")

TDS:Place("Mercenary Base", 3.8294920921325684, 243, 158.58897399902344)
TDS:Upgrade(14)
TDS:Upgrade(14)
TDS:Upgrade(14)
TDS:Upgrade(14)
TDS:SetOption(14, "Unit 1", "Riot Guard")
TDS:SetOption(14, "Unit 2", "Riot Guard")
TDS:SetOption(14, "Unit 3", "Riot Guard")
TDS:Upgrade(14)
TDS:Upgrade(14)

TDS:Place("Mercenary Base", -3.9816746711730957, 243, 158.6331024169922)
TDS:Upgrade(15)
TDS:Upgrade(15)
TDS:Upgrade(15)
TDS:Upgrade(15)
TDS:SetOption(15, "Unit 1", "Riot Guard")
TDS:SetOption(15, "Unit 2", "Riot Guard")
TDS:SetOption(15, "Unit 3", "Riot Guard")
TDS:Upgrade(15)
TDS:Upgrade(15)

TDS:Place("DJ Booth", -4.535572052001953, 243, 158.941162109375)
TDS:UpgradeTimes(16, 3)
TDS:SetOption(16, "Track", "Red")
TDS:UpgradeTimes(16, 2)
