TDS:Loadout("Hacker", "Gatling Gun", "Militant", "Mercenary Base", "DJ Booth")
TDS:Mode("Trial")

TDS:Place("Militant", -28.694787979125977, 0.8214142918586731, 3.934636116027832)
TDS:Ready()
TDS:VoteSkip(1, 39)

-- [ Wave 1 ] --
TDS:Upgrade(1)

-- [ Wave 3 ] --
TDS:Place("Militant", -25.68185043334961, 1.130422592163086, 3.421346664428711)
TDS:Upgrade(2)

-- [ Wave 5 ] --
TDS:Place("Militant", -27.54037094116211, -0.3483209013938904, 6.839570045471191)
TDS:Upgrade(3)
TDS:Upgrade(3)

-- [ Wave 6 ] --
TDS:Place("Militant", -30.79547119140625, 0.3610422611236572, 6.118812561035156)
TDS:Upgrade(4)
TDS:Upgrade(4)

-- [ Wave 8 ] --
TDS:Place("Militant", -24.00389862060547, 0.577660322189331, 5.890203475952148)
TDS:Upgrade(5)

TDS:WaitForWave(8)

TDS:Sell(1)
TDS:Sell(2)
TDS:Sell(3)
TDS:Sell(4)
TDS:Sell(5)

-- [ Wave 9 ] --
TDS:Place("Gatling Gun", -6.699947834014893, 6.323760509490967, -15.85334587097168)

-- [ Wave 10 ] --
TDS:Upgrade(6)

-- [ Wave 12 ] --
TDS:Upgrade(6)

-- [ Wave 13 ] --
TDS:Place("DJ Booth", -2.544778823852539, 1.3863470554351807, -8.489822387695312)
TDS:Upgrade(7)
TDS:Upgrade(7)
TDS:SetOption(7, "Track", "Green")

-- [ Wave 14 ] --
TDS:Upgrade(7)
TDS:Place("Hacker", -16.921566009521484, 0.46793943643569946, -7.182356834411621)
TDS:Upgrade(8)
TDS:Upgrade(8)

-- [ Wave 15 ] --
TDS:Place("Hacker", -1.9502830505371094, 0.16929280757904053, 3.6961240768432617)
TDS:Upgrade(9)
TDS:Upgrade(9)

-- [ Wave 16 ] --
TDS:Place("Mercenary Base", -1.7247066497802734, 1.586883544921875, -13.165400505065918)
TDS:Upgrade(10)
TDS:Upgrade(10)

-- [ Wave 17 ] --
TDS:Upgrade(10)

-- [ Wave 20 ] --
TDS:Upgrade(6)

-- [ Wave 21 ] --
TDS:Upgrade(6)

-- [ Wave 22 ] --
TDS:Upgrade(7)

-- [ Wave 23 ] --
TDS:Upgrade(7)

-- [ Wave 24 ] --
TDS:Sell(8)
TDS:Place("Hacker", -16.305583953857422, 0.6496182680130005, 1.2041912078857422)
TDS:Upgrade(11)
TDS:Upgrade(11)
TDS:Upgrade(11)
TDS:Upgrade(11)

-- [ Wave 26 ] --
TDS:Upgrade(6)

-- [ Wave 29 ] --
TDS:Upgrade(6)

-- [ Wave 30 ] --
TDS:Upgrade(9)
TDS:Upgrade(9)
TDS:Upgrade(10)
TDS:Upgrade(10)

-- [ Wave 31 ] --
TDS:Upgrade(10)

-- [ Wave 32 ] --
TDS:Ability(9, "Hologram Tower", true)
TDS:Upgrade(11, 2)
TDS:Upgrade(9, 2)

-- [ Wave 33 ] --
TDS:SetOption(7, "Track", "Red")

-- [ Wave 34 ] --
TDS:Ability(9, "Hologram Tower", {towerPosition = Vector3.new(-6.209444046020508, 6.520410537719727, -11.534478187561035), towerToClone = 6}, true)

TDS:WaitForWave(35)

-- [ Wave 35 ] --
TDS:Place("Mercenary Base", 5.058803558349609, 1.6160175800323486, -15.466404914855957)
TDS:Upgrade(12)
TDS:Upgrade(12)
TDS:Upgrade(12)
TDS:Upgrade(12)
TDS:Upgrade(12)
TDS:SetOption(12, "Unit 1", "Field Medic")
TDS:Upgrade(12)

-- [ Wave 36 ] --
TDS:Place("Mercenary Base", 9.767716407775879, 1.5135841369628906, -15.028864860534668)
TDS:Upgrade(13)
TDS:Upgrade(13)
TDS:Upgrade(13)
TDS:Upgrade(13)
TDS:Upgrade(13)
TDS:Upgrade(13)

-- [ Wave 38 ] --
TDS:SetOption(10, "Unit 1", "Riot Guard")
TDS:SetOption(10, "Unit 2", "Riot Guard")
TDS:SetOption(10, "Unit 3", "Riot Guard")
TDS:SetOption(12, "Unit 2", "Riot Guard")
TDS:SetOption(12, "Unit 3", "Riot Guard")
TDS:SetOption(13, "Unit 1", "Riot Guard")
TDS:SetOption(13, "Unit 2", "Riot Guard")
TDS:SetOption(13, "Unit 3", "Riot Guard")

-- [ Wave 39 ] --
TDS:Ability(9, "Hologram Tower", {towerPosition = Vector3.new(-6.499470233917236, 6.531238555908203, -10.483967781066895), towerToClone = 6}, true)
