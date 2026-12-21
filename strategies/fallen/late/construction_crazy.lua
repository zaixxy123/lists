local loadAutoGatling = getgenv().LoadAutoGatling

if type(loadAutoGatling) == "function" then
    task.spawn(loadAutoGatling)
end

TDS:Loadout("Gatling Gun", "Mercenary Base", "Trapper", "Medic", "None")

TDS:Mode("Fallen")

TDS:GameInfo("Construction Crazy", {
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

TDS:Place("Trapper", 2.5211079120635986, 0.5050032734870911, -23.38418197631836)

TDS:Ready()

TDS:Place("Trapper", 5.517609596252441, 0.5050032734870911, -23.70815658569336)
TDS:Place("Trapper", 7.667214393615723, 0.5050032734870911, -25.85776138305664)

TDS:Place("Trapper", 3.956716537475586, 0.5050032734870911, -13.677450180053711)
TDS:Place("Trapper", 6.996716499328613, 0.5050032734870911, -13.677450180053711)

TDS:UpgradeTimes(5, 2)
TDS:SetOption(5, "Trap", "Landmine")
TDS:SetTarget(5, "Strongest")

TDS:UpgradeTimes(1, 2)
TDS:SetOption(1, "Trap", "Landmine")

TDS:Upgrade(4)
TDS:Upgrade(2)
TDS:Upgrade(3)

TDS:Place("Gatling Gun", 20.200410842895508, 0.2550067901611328, 10.597542762756348)
TDS:UpgradeTimes(6, 4)

TDS:Place("Mercenary Base", 16.093175888061523, 0.2550067901611328, 11.836380004882812)
TDS:UpgradeTimes(7, 4)
TDS:SetOption(7, "Unit 1", "Riot Guard")
TDS:SetOption(7, "Unit 2", "Riot Guard")
TDS:SetOption(7, "Unit 3", "Riot Guard")
TDS:UpgradeTimes(7, 2)

TDS:UpgradeTimes(6, 2)

TDS:Place("Mercenary Base", -45.674781799316406, 0.2550067901611328, 0.8736104965209961)
TDS:UpgradeTimes(8, 4)
TDS:SetOption(8, "Unit 1", "Riot Guard")
TDS:SetOption(8, "Unit 2", "Riot Guard")
TDS:SetOption(8, "Unit 3", "Riot Guard")
TDS:UpgradeTimes(8, 2)

TDS:UpgradeTimes(5, 2)
TDS:SetOption(5, "Trap", "Bear Traps")

TDS:UpgradeTimes(4, 3)
TDS:SetOption(4, "Trap", "Bear Traps")

TDS:UpgradeTimes(3, 3)
TDS:SetOption(3, "Trap", "Bear Traps")

TDS:UpgradeTimes(2, 3)
TDS:SetOption(2, "Trap", "Bear Traps")

TDS:Place("Mercenary Base", -45.55415344238281, 0.2550067901611328, 8.163532257080078)
TDS:UpgradeTimes(9, 4)
TDS:SetOption(9, "Unit 1", "Riot Guard")
TDS:SetOption(9, "Unit 2", "Riot Guard")
TDS:SetOption(9, "Unit 3", "Riot Guard")
TDS:UpgradeTimes(9, 2)

TDS:Place("Medic", 20.2000789642334, 0.2550067901611328, 7.05754280090332)
TDS:UpgradeTimes(10, 5)

TDS:Place("Medic", 20.2000789642334, 0.2550067901611328, 4.01754280090332)
TDS:UpgradeTimes(11, 5)

TDS:Place("Medic", 19.345369338989258, 0.2550067901611328, 14.032729148864746)
TDS:UpgradeTimes(12, 5)

TDS:Place("Medic", 16.724693298339844, 0.2550067901611328, 15.573395729064941)
TDS:UpgradeTimes(13, 5)
