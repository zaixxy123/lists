local loadAutoGatling = getgenv().LoadAutoGatling

if type(loadAutoGatling) == "function" then
    task.spawn(loadAutoGatling)
end

TDS:Loadout("Medic", "Gatling Gun", "Mercenary Base", "Trapper", "DJ Booth")

TDS:Mode("Fallen")

TDS:GameInfo("Retro The Heights", {
    "HiddenEnemies",
    "ExplodingEnemies",
    "Limitation",
    "Committed",
    "Quarantine",
    "Fog"
})

TDS:VoteSkip(1,28)
TDS:VoteSkip(33,35)
TDS:MedicChain(6)

TDS:Place("Trapper", 2.415404796600342, 1.0625, 10.37039852142334)

TDS:Ready()

TDS:Place("Trapper", 2.1595797538757324, 0.5625, 6.466505527496338)
TDS:Place("Trapper", -1.7303870916366577, 0.5625, 6.434186935424805)
TDS:Place("Trapper", -8.723848342895508, 1.0625, 0.41706693172454834)
TDS:Place("Trapper", -8.646279335021973, 1.0625, -2.730023145675659)

TDS:UpgradeTimes(5, 2)
TDS:SetOption(5, "Trap", "Landmine")
TDS:SetTarget(5, "Strongest")

TDS:UpgradeTimes(1, 2)
TDS:SetOption(1, "Trap", "Landmine")

TDS:Upgrade(4)
TDS:Upgrade(2)
TDS:Upgrade(3)

TDS:Place("Gatling Gun", -12.486294746398926, 1.5625, -31.313247680664062)

TDS:UpgradeTimes(6, 2)
TDS:UpgradeTimes(6, 2)

TDS:Place("Mercenary Base", -14.657852172851562, 1.5625, -27.587200164794922)
TDS:UpgradeTimes(7, 6)

TDS:UpgradeTimes(6, 2)

TDS:Place("Mercenary Base", -10.11735725402832, 1.5625, -27.57114601135254)
TDS:UpgradeTimes(8, 6)

TDS:UpgradeTimes(5, 2)
TDS:SetOption(5, "Trap", "Bear Traps")

TDS:UpgradeTimes(4, 3)
TDS:SetOption(4, "Trap", "Bear Traps")

TDS:UpgradeTimes(3, 3)
TDS:SetOption(3, "Trap", "Bear Traps")

TDS:UpgradeTimes(2, 3)
TDS:SetOption(2, "Trap", "Bear Traps")

TDS:Place("Mercenary Base", -5.605866432189941, 1.5625, -27.562698364257812)
TDS:UpgradeTimes(9, 6)

TDS:Place("DJ Booth", -10.137481689453125, 1.5625, -35.229957580566406)

TDS:UpgradeTimes(10, 2)
TDS:SetOption(10, "Track", "Red")
TDS:UpgradeTimes(10, 3)

TDS:Place("Medic", -8.948934555053711, 1.5625, -31.176544189453125)
TDS:UpgradeTimes(11, 5)

TDS:Place("Medic", -5.9133429527282715, 1.5625, -31.340206146240234)
TDS:UpgradeTimes(12, 5)

TDS:Place("Medic", -6.197447299957275, 1.5625, -34.33679962158203)
TDS:UpgradeTimes(13, 5)

TDS:Place("Medic", -2.8991339206695557, 1.5625, -30.945056915283203)
TDS:UpgradeTimes(14, 5)
