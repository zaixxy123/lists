-- Auto Progress TDS Strategy API
-- Upload this file to:
--   zaixxy123/lists/apis/tds.lua
--
-- Only the TDS: strategy methods live here.
-- Main-script helpers/state are passed in through Context.

return function(Context)
    if type(Context) ~= "table" then
        warn("[TDS API] Missing context")
        return nil
    end

    local TDS = Context.TDS

    if type(TDS) ~= "table" then
        warn("[TDS API] Missing TDS table")
        return nil
    end
    TDS.APIName = "apis/tds.lua"

    local plr = Context.plr
    local rf = Context.rf
    local ReplicatedStorage = Context.ReplicatedStorage

    local ProtectedNoop = Context.ProtectedNoop
    local IsStrategyRuntimeEnabled = Context.IsStrategyRuntimeEnabled
    local GetDirectGameStateReplicator = Context.GetDirectGameStateReplicator
    local DirectResponseOK = Context.DirectResponseOK
    local DirectSetLoadout = Context.DirectSetLoadout
    local DirectSelectMap = Context.DirectSelectMap
    local StartDirectSelectiveSkip = Context.StartDirectSelectiveSkip
    local StartDirectAutoSkip = Context.StartDirectAutoSkip
    local DirectReady = Context.DirectReady
    local DirectUpgradeTower = Context.DirectUpgradeTower
    local DirectSellTower = Context.DirectSellTower
    local DirectWaitForWave = Context.DirectWaitForWave
    local DirectSetTarget = Context.DirectSetTarget

    local MarketplaceService = game:GetService("MarketplaceService")
    local VIP_GAMEPASS_ID = 10518590

    local RuntimeGlobals = getgenv()
    RuntimeGlobals.VIPVoteSkipVersionTDS =
        (tonumber(RuntimeGlobals.VIPVoteSkipVersionTDS) or 0) + 1
    local VIPVoteSkipVersion = RuntimeGlobals.VIPVoteSkipVersionTDS
    local VIPVoteSkipController = {}
    local VIPVoteSkipKind = "tds"

    local HasVIP = Context.HasVIP
    local vipCheckError
    if HasVIP == nil then
        local ok, result = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, plr.UserId, VIP_GAMEPASS_ID)
        HasVIP = ok and result == true
        if not ok then
            vipCheckError = result
        end
    end
    TDS.HasVIP = HasVIP


    RuntimeGlobals.API1EquippedWatchVersion =
        (tonumber(RuntimeGlobals.API1EquippedWatchVersion) or 0) + 1

    -- The main script owns tower automation. Keep old strategy headers compatible
    -- without starting workers or overriding the user's Automation toggles.
    TDS.AutomationOwner = "MainScript"
    function TDS:AutoChain() return true end
    function TDS:AutoDJ() return true end
    function TDS:AutoNecro() return true end

    local VoteSkipWaves = {}
    local VoteSkipAll = false
    local VIPVoteSkipMatch
    local VIPVoteSkipWorkerRunning = false
    local NormalVoteSkipWorkerRunning = false
    local ClearVIPVoteSkip

    function TDS:ResetIndex()
        self.PlacedTowers = {}
        self.placed_towers = self.PlacedTowers
        self.StackCounts = {}
        self.AutoMercenaryEnabled = true
        self.MercenaryPlacement = {Dist = 195, PathName = 1}

        table.clear(VoteSkipWaves)
        ClearVIPVoteSkip("ResetIndex cleared request")
    end

    function TDS:Place(towerName, x, y, z, ...)
        local args = {...}
        local isStacking =
            args[#args] == true
            or args[#args] == "stack"
    
        local position = Vector3.new(x, y, z)
    
        if isStacking then
            local baseY = tonumber(y) or 0
    
            
            
            if math.abs(baseY) < 0.001 then
                local rayParams = RaycastParams.new()
                rayParams.FilterType = Enum.RaycastFilterType.Exclude
    
                local ignore = {}
                local towersFolder = workspace:FindFirstChild("Towers")
    
                if towersFolder then
                    table.insert(ignore, towersFolder)
                end
    
                if plr.Character then
                    table.insert(ignore, plr.Character)
                end
    
                rayParams.FilterDescendantsInstances = ignore
    
                local hit = workspace:Raycast(
                    Vector3.new(x, 250, z),
                    Vector3.new(0, -1000, 0),
                    rayParams
                )
    
                if not hit then
                    ProtectedNoop("[STACKER] No surface found:", towerName, x, y, z)
                    return false
                end
    
                baseY = hit.Position.Y
            end
    
            local stackKey = string.format("%.5f|%.5f", tonumber(x) or 0, tonumber(z) or 0)
            local stackNumber = (self.StackCounts[stackKey] or 0) + 1
            self.StackCounts[stackKey] = stackNumber
    
            position = Vector3.new(
                x,
                baseY + 25,
                z
            )
        end
    
        local towersFolder = workspace:WaitForChild("Towers")
    
        local existing = {}
    
        for _, tower in ipairs(towersFolder:GetChildren()) do
            local owner = tower:FindFirstChild("Owner")
    
            if owner and owner.Value == plr.UserId then
                existing[tower] = true
            end
        end
    
        
        while IsStrategyRuntimeEnabled() do
            local gameStateReplicator = GetDirectGameStateReplicator()
    
            if gameStateReplicator
                and gameStateReplicator:GetAttribute("GameOver") == true then
                return false
            end
    
            local ok, result = pcall(function()
                if isStacking then
                    return rf:InvokeServer(
                        "Troops",
                        "Place",
                        {
                            Rotation = CFrame.new(),
                            Position = position
                        },
                        towerName
                    )
                end
    
                return rf:InvokeServer(
                    "Troops",
                    "Place",
                    {
                        Rotation = CFrame.new(),
                        Position = position
                    },
                    towerName,
                    (table.unpack or unpack)(args)
                )
            end)
    
            if ok and DirectResponseOK(result) then
                break
            end
    
            task.wait(0.25)
        end
    
        if not IsStrategyRuntimeEnabled() then
            return false
        end
    
        local newTower
    
        repeat
            local gameStateReplicator = GetDirectGameStateReplicator()
    
            if gameStateReplicator
                and gameStateReplicator:GetAttribute("GameOver") == true then
                return false
            end
    
            for _, tower in ipairs(towersFolder:GetChildren()) do
                if not existing[tower] then
                    local owner = tower:FindFirstChild("Owner")
    
                    if owner and owner.Value == plr.UserId then
                        newTower = tower
                        break
                    end
                end
            end
    
            if not newTower then
                task.wait(0.05)
            end
        until newTower
    
        table.insert(TDS.PlacedTowers, newTower)
        return #TDS.PlacedTowers
    end
    
    TDS.AutoMercenaryEnabled = true
    TDS.MercenaryPlacement = {Dist = 195, PathName = 1}

    function TDS:SetAutoMercenary(enabled)
        self.AutoMercenaryEnabled = enabled ~= false
        return self.AutoMercenaryEnabled
    end

    function TDS:AutoMercenary(dist, pathName)
        self:SetAutoMercenary(true)
        return self:Mercenary(dist, pathName)
    end

    function TDS:Loadout(...)
        return DirectSetLoadout(...)
    end

    local function BuildMatchmakingPayload(difficulty, eventDifficulty, night)
        difficulty = tostring(difficulty or "")
        local cleanQuery = string.lower(difficulty):gsub("%s+", ""):gsub("[%-_]", "")
        local explicitMode = eventDifficulty ~= nil or night ~= nil
        if explicitMode then
            if cleanQuery == "" or type(eventDifficulty) ~= "string" then return nil end
            if night ~= nil and (type(night) ~= "number" or night < 1 or night % 1 ~= 0) then
                return nil
            end
        end

        local mmFolder = ReplicatedStorage:FindFirstChild("Client")
            and ReplicatedStorage.Client:FindFirstChild("Interfaces")
            and ReplicatedStorage.Client.Interfaces:FindFirstChild("Lobby")
            and ReplicatedStorage.Client.Interfaces.Lobby:FindFirstChild("Components")
            and ReplicatedStorage.Client.Interfaces.Lobby.Components:FindFirstChild("NewMatchmaking")

        if not mmFolder then
            if explicitMode then
                return {
                    count = 1,
                    mode = difficulty:lower(),
                    difficulty = eventDifficulty ~= "" and eventDifficulty or nil,
                    night = night,
                }
            end
            return { count = 1, mode = "survival", difficulty = difficulty ~= "" and difficulty or nil }
        end

        local MatchmakingModel = require(mmFolder.MatchmakingModel)
        local TrialDataMod = mmFolder:FindFirstChild("MatchmakingTrialData")

        -- 1. Gather all registered game modes from MatchmakingModel
        local allEntries = {}
        for _, modes in pairs(MatchmakingModel.MODE_GROUPS) do
            for _, entry in ipairs(modes) do
                table.insert(allEntries, entry)
            end
        end

        -- 2. Include live rotating Trial safely WITHOUT calling UI asset loaders
        if TrialDataMod then
            local ok, TD = pcall(require, TrialDataMod)
            if ok and type(TD) == "table" then
                local rotOk, rot = pcall(TD.getCurrentRotation)
                local trialName = (rotOk and type(rot) == "table" and rot.trialName) or "Trial"
                table.insert(allEntries, {
                    id = "trial",
                    title = trialName,
                    tag = "Trial",
                    queue = {
                        mode = "Trials",
                        requirements = {
                            maxPartySize = 4,
                            minLevel = 40
                        }
                    }
                })
            end
        end

        -- Explicit event strategies must never fall through to a different mode.
        if explicitMode then
            local match
            for _, entry in ipairs(allEntries) do
                local q = entry.queue or {}
                if (q.mode or ""):lower() == difficulty:lower()
                    and (q.difficulty or ""):lower() == eventDifficulty:lower()
                    and (night == nil or tonumber(q.night) == night) then
                    if match and match.night ~= q.night then
                        warn("[TDS API] Multiple nights match this event. Specify the night in TDS:Mode.")
                        return nil
                    end
                    match = q
                end
            end
            if not match then
                warn("[TDS API] No matching event queue for " .. difficulty)
                return nil
            end
            return { count = 1, mode = match.mode, difficulty = match.difficulty, night = match.night }
        end

        -- 3. Exact & Normalized Match
        for _, entry in ipairs(allEntries) do
            local q = entry.queue or {}
            local id = string.lower(entry.id or ""):gsub("%s+", ""):gsub("[%-_]", "")
            local title = string.lower(entry.title or ""):gsub("%s+", ""):gsub("[%-_]", "")
            local diff = string.lower(q.difficulty or ""):gsub("%s+", ""):gsub("[%-_]", "")
            local mode = string.lower(q.mode or ""):gsub("%s+", ""):gsub("[%-_]", "")
            local tag = string.lower(entry.tag or ""):gsub("%s+", ""):gsub("[%-_]", "")

            if diff == cleanQuery or title == cleanQuery or id == cleanQuery or mode == cleanQuery or tag == cleanQuery then
                return {
                    count = 1,
                    mode = q.mode,
                    difficulty = q.difficulty,
                    night = q.night
                }
            end
        end

        -- 4. Fuzzy Substring Match (handles "Badlands", "PollutedWasteland", "Act4", etc.)
        for _, entry in ipairs(allEntries) do
            local q = entry.queue or {}
            local id = string.lower(entry.id or ""):gsub("%s+", ""):gsub("[%-_]", "")
            local title = string.lower(entry.title or ""):gsub("%s+", ""):gsub("[%-_]", "")
            local diff = string.lower(q.difficulty or ""):gsub("%s+", ""):gsub("[%-_]", "")

            if string.find(id, cleanQuery, 1, true) or string.find(title, cleanQuery, 1, true)
                or string.find(cleanQuery, id, 1, true) or string.find(cleanQuery, title, 1, true)
                or (diff ~= "" and string.find(diff, cleanQuery, 1, true)) then
                return {
                    count = 1,
                    mode = q.mode,
                    difficulty = q.difficulty,
                    night = q.night
                }
            end
        end

        -- 5. Safe Fallback
        return {
            count = 1,
            mode = "survival",
            difficulty = difficulty ~= "" and difficulty or nil
        }
    end

    local Act4PuzzleScheduled = false
    
    local function ScheduleAct4Puzzle()
        if Act4PuzzleScheduled or game.PlaceId == LOBBY_PLACE_ID then
            return
        end
    
        Act4PuzzleScheduled = true
        task.spawn(function()
            local stateReplicators = ReplicatedStorage:WaitForChild("StateReplicators", 30)
            local state = stateReplicators and stateReplicators:WaitForChild("GameStateReplicator", 30)
            if not state then
                warn("[API1] Act4 puzzle: game state not found")
                return
            end
    
            while state.Parent
                and state:GetAttribute("GameStarted") ~= true
                and state:GetAttribute("GameOver") ~= true
                and TDS.SavedDifficulty == "Act4"
                and RuntimeGlobals.AutoStrategyEnabled == true do
                task.wait(0.2)
            end
    
            if not state.Parent or state:GetAttribute("GameStarted") ~= true
                or state:GetAttribute("GameOver") == true
                or TDS.SavedDifficulty ~= "Act4"
                or RuntimeGlobals.AutoStrategyEnabled ~= true then
                return
            end
    
            local globals = getgenv()
            if type(globals._MoonPuzzleCleanup) == "function" then return end
    
            local ok, err = pcall(function()
                local source = game:HttpGet(
                    "https://raw.githubusercontent.com/zaixxy123/lists/refs/heads/main/puzzle.lua"
                )
                local chunk, compileError = loadstring(source)
                if not chunk then error(compileError) end
                chunk()
            end)
    
            if not ok then
                warn("[API1] Failed to load Act4 puzzle:", err)
            end
        end)
    end
    
    function TDS:Mode(difficulty, eventDifficulty, night)
        difficulty =
            tostring(
                difficulty or ""
            )

        if difficulty == "Hardcore Easy" then difficulty = "Hardcore" end

        self.SavedDifficulty =
            difficulty

        self.SavedMatchmaking =
            BuildMatchmakingPayload(
                difficulty, eventDifficulty, night
            )
        if not self.SavedMatchmaking then return false end

        if RuntimeGlobals.AutoStrategyEnabled == true then
            RuntimeGlobals.AutoStrategyMode = difficulty
            if difficulty == "Act4" then ScheduleAct4Puzzle() end
            if difficulty == "" then return false end
            if game.PlaceId ~= 3260590327 then return true end
            while RuntimeGlobals.AutoStrategyEnabled == true do
                local ok, result = pcall(function()
                    return rf:InvokeServer("Multiplayer", "v2:start", table.clone(self.SavedMatchmaking))
                end)
                if ok and DirectResponseOK(result) then return true end
                if game.PlaceId ~= 3260590327 then return true end
                task.wait(.5)
            end
            return false
        end

        if difficulty ~= "Trial" then
            return true
        end

        local playerGui =
            plr:FindFirstChild("PlayerGui")

        local lobbyHud =
            playerGui
            and playerGui:FindFirstChild(
                "ReactLobbyHud"
            )

        local hotbar =
            playerGui
            and playerGui:FindFirstChild(
                "ReactUniversalHotbar"
            )

        if not lobbyHud
            and hotbar then

            return false
        end

        local ok, result =
            pcall(function()
                return rf:InvokeServer(
                    "Multiplayer",
                    "v2:start",
                    table.clone(
                        self.SavedMatchmaking
                    )
                )
            end)

        return ok
            and result ~= false
    end

    function TDS:GameInfo(mapName, modifiers)
        mapName = tostring(mapName or "")
        if RuntimeGlobals.AutoStrategyEnabled == true then
            if self.SavedDifficulty == "Trial" then return true end
            if game.PlaceId == 3260590327 then return false end
            local playerGui = plr:FindFirstChild("PlayerGui")
            if playerGui and not playerGui:WaitForChild("ReactGameIntermission", 30) then return false end
            if type(Context.SelectAutoStrategyMap) == "function" then
                local selected, rematching = Context.SelectAutoStrategyMap(mapName, self.SavedMatchmaking)
                if rematching then
                    while RuntimeGlobals.AutoStrategyEnabled == true do task.wait(1) end
                    return false
                end
                if not selected then return false end
                mapName = selected
            end
        end
        if type(modifiers) == "table" then

            local votes = {}

            -- Supports both:
            -- {"HiddenEnemies", "Fog"}
            -- {HiddenEnemies = true, Fog = true, Glass = false}
            for key, value in pairs(modifiers) do
                if type(key) == "number" then
                    if value ~= nil and value ~= false then
                        votes[tostring(value)] = true
                    end
                elseif value == true then
                    votes[tostring(key)] = true
                end
            end

            pcall(function()
                ReplicatedStorage
                    :WaitForChild("Network")
                    :WaitForChild("Modifiers")
                    :WaitForChild(
                        "RF:BulkVoteModifiers"
                    )
                    :InvokeServer(votes)
            end)
        end

        return DirectSelectMap(
            tostring(mapName)
        )
    end

    local lastVIPSkipTrace = {}

    local function TraceVIPSkip(event, message)
        if RuntimeGlobals.TDSVIPSkipDebug == true and lastVIPSkipTrace[event] ~= message then
            lastVIPSkipTrace[event] = message
            print(("[VIP Auto Skip %s %s] %s %s"):format(
                VIPVoteSkipKind, VIPVoteSkipVersion, event, message
            ))
        end
    end

    local function FindAutoSkipButton(settings)
        local window = settings and settings:FindFirstChild("window")
        local scroll = window and window:FindFirstChild("scrollingFrame")
        local category = scroll and scroll:FindFirstChild("Unknown")
        local setting = category and category:FindFirstChild("Auto Skip")
        local button = setting and setting:FindFirstChild("button")
        local toggle = button and button:FindFirstChild("toggle")
        local imageButton = toggle and toggle:FindFirstChild("imageButton")
        return imageButton and imageButton:IsA("GuiButton") and imageButton or nil
    end

    local function GetAutoSkipButton()
        local playerGui = plr:FindFirstChild("PlayerGui")
        if not playerGui then
            return nil, "PlayerGui missing"
        end

        local button = FindAutoSkipButton(playerGui:FindFirstChild("ReactUniversalSettings"))
        if button then
            return button, "ReactUniversalSettings"
        end

        local universal = playerGui:FindFirstChild("ReactUniversal")
        button = FindAutoSkipButton(universal and universal:FindFirstChild("Settings"))
        return button, button and "ReactUniversal.Settings" or "Auto Skip button missing"
    end

    local function ReadAutoSkip(button)
        local label = button and button:FindFirstChild("contentText")
        if not label or not (label:IsA("TextLabel") or label:IsA("TextButton")) then
            return nil, "contentText missing"
        end

        local text = label.ContentText or label.Text
        local state = text:match("^%s*(.-)%s*$"):lower()
        if state == "enabled" then
            return true, text
        elseif state == "disabled" then
            return false, text
        end
        return nil, text
    end

    local function RunAutoSkipConnections(connections)
        local called = false
        local lastError
        for _, connection in ipairs(connections) do
            local ok, err = pcall(function()
                connection.Function()
            end)
            called = called or ok
            if not ok then
                lastError = err
            end
        end
        return called, lastError
    end

    local function SetAutoSkip(enabled)
        local button, path = GetAutoSkipButton()
        if not button then
            TraceVIPSkip("ui", path)
            return
        end

        local current, label = ReadAutoSkip(button)
        TraceVIPSkip("ui", path .. " / " .. label)
        if current == nil or current == enabled then
            return
        end

        -- A click toggles the value. Let one click settle even if the API reloads.
        local now = os.clock()
        if now - (RuntimeGlobals.TDSVIPSkipLastClickAt or -math.huge) < 0.5 then
            return
        end
        RuntimeGlobals.TDSVIPSkipLastClickAt = now

        local ok, clicked, reason = pcall(function()
            if type(getconnections) ~= "function" then
                return false, "getconnections unavailable"
            end
            local down = getconnections(button.MouseButton1Down)
            local up = getconnections(button.MouseButton1Up)
            if type(down) ~= "table" or type(up) ~= "table" or #down == 0 or #up == 0 then
                return false, "MouseButton1Down or MouseButton1Up has no connections"
            end

            local downCalled, downError = RunAutoSkipConnections(down)
            task.wait(0.05)
            local upCalled, upError = RunAutoSkipConnections(up)
            return downCalled and upCalled, downError or upError
        end)

        task.wait(0.15)
        local currentButton = GetAutoSkipButton()
        local observed = ReadAutoSkip(currentButton)
        TraceVIPSkip("toggle", ("requested=%s observed=%s callbacks=%s error=%s"):format(
            tostring(enabled), tostring(observed), tostring(ok and clicked),
            tostring(if ok then reason else clicked)
        ))
    end

    TraceVIPSkip("vip", ("ownsPass=%s error=%s"):format(tostring(HasVIP), tostring(vipCheckError)))

    local function GetTopGameDisplayFrame()
        local playerGui = plr:FindFirstChild("PlayerGui")
        local gui = playerGui and playerGui:FindFirstChild("ReactGameTopGameDisplay")
        return gui and gui:FindFirstChild("Frame")
    end

    local function GetCurrentWaveNoWait()
        local frame = GetTopGameDisplayFrame()
        local wave = frame and frame:FindFirstChild("wave")
        local container = wave and wave:FindFirstChild("container")
        local value = container and container:FindFirstChild("value")

        if not value then
            return nil
        end

        return tonumber(tostring(value.Text):match("(%d+)"))
    end

    local function GetNormalVoteButton(visibleOnly)
        local playerGui = plr:FindFirstChild("PlayerGui")
        local voteGui = playerGui and playerGui:FindFirstChild("ReactOverridesVote")
        local frameObject = voteGui and voteGui:FindFirstChild("Frame")
        local votes = frameObject and frameObject:FindFirstChild("votes")
        local button = votes and votes:FindFirstChild("vote")

        if visibleOnly and not (button and voteGui.Enabled and frameObject.Visible and votes.Visible and button.Visible) then
            return nil
        end
        return button
    end

    local function GetVoteReplicator()
        local stateReplicators = ReplicatedStorage:FindFirstChild("StateReplicators")
        return stateReplicators and stateReplicators:FindFirstChild("VoteReplicator")
    end

    local function IsCutsceneSkipVoteActive()
        local vote = GetVoteReplicator()
        if vote and vote:GetAttribute("Enabled") == true then
            local title = tostring(vote:GetAttribute("Title") or ""):lower()
            if title ~= "" then
                return title:find("skip cutscene", 1, true) ~= nil
            end
        end
        local button = GetNormalVoteButton(true)
        local prompt = button and button:FindFirstChild("prompt")
        return prompt and prompt.Visible and (prompt:IsA("TextLabel") or prompt:IsA("TextButton"))
            and prompt.Text:lower():find("skip cutscene", 1, true) ~= nil
    end

    -- Share the worker version with apis2 so only the latest API votes.
    RuntimeGlobals.TDSCutsceneSkipVersion = (tonumber(RuntimeGlobals.TDSCutsceneSkipVersion) or 0) + 1
    local cutsceneSkipVersion = RuntimeGlobals.TDSCutsceneSkipVersion
    if game.PlaceId ~= 3260590327 then
        task.spawn(function()
            local nextVoteAt = 0
            while RuntimeGlobals.TDSCutsceneSkipVersion == cutsceneSkipVersion do
                if IsCutsceneSkipVoteActive() then
                    if os.clock() >= nextVoteAt then
                        nextVoteAt = os.clock() + 2
                        pcall(function()
                            rf:InvokeServer("Voting", "Skip")
                        end)
                    end
                else
                    nextVoteAt = 0
                end
                task.wait(0.2)
            end
        end)
    end

    local function CanNormalVoteSkip()
        local voteReplicator = GetVoteReplicator()

        if voteReplicator
            and voteReplicator:GetAttribute("Enabled") == true
            and voteReplicator:GetAttribute("Title") == "Skip?" then

            return true
        end

        local voteButton = GetNormalVoteButton()

        return voteButton ~= nil
            and voteButton.Position == UDim2.new(0.5, 0, 0.5, 0)
    end

    ClearVIPVoteSkip = function(reason)
        VoteSkipAll = false
        VIPVoteSkipMatch = nil
        if RuntimeGlobals.VIPVoteSkipOwner == VIPVoteSkipController then
            RuntimeGlobals.VIPVoteSkipOwner = nil
            RuntimeGlobals.VIPVoteSkipOwnerKind = nil
            TraceVIPSkip("request", reason)
        end
    end

    local function UpdateVIPAutoSkip(ownsRequest)
        local rep = GetDirectGameStateReplicator()
        if not rep then
            TraceVIPSkip("state", "GameStateReplicator missing")
            return
        end

        local started = rep:GetAttribute("GameStarted")
        local gameOver = rep:GetAttribute("GameOver") == true
        if ownsRequest and VIPVoteSkipMatch
            and (rep ~= VIPVoteSkipMatch or gameOver or started == false) then
            table.clear(VoteSkipWaves)
            ClearVIPVoteSkip("previous match ended")
            ownsRequest = false
        end

        if ownsRequest and started == true and not gameOver then
            VIPVoteSkipMatch = rep
        end

        -- Main Auto Skip is an explicit all-wave preference and takes priority.
        if RuntimeGlobals.ManualAutoSkip == true and started == true and not gameOver then
            return
        end

        local desired, wave
        if started == false then
            desired = false
        elseif started == true and not gameOver and ownsRequest then
            if VoteSkipAll then
                desired = true
            else
                wave = GetCurrentWaveNoWait()
                desired = VoteSkipWaves[math.max(wave or 1, 1)] == true
            end
        end

        if RuntimeGlobals.TDSVIPSkipDebug == true then
            TraceVIPSkip("state", ("GameStarted=%s GameOver=%s ownsRequest=%s wave=%s desired=%s"):format(
                tostring(started), tostring(gameOver), tostring(ownsRequest), tostring(wave), tostring(desired)
            ))
        end
        if desired ~= nil then
            SetAutoSkip(desired)
        end
    end

    local function StartVIPVoteSkip()
        if VIPVoteSkipWorkerRunning or game.PlaceId == 3260590327 then
            return
        end

        VIPVoteSkipWorkerRunning = true
        task.spawn(function()
            while game.PlaceId ~= 3260590327 do
                local owner = RuntimeGlobals.VIPVoteSkipOwner
                local ownsRequest = owner == VIPVoteSkipController
                local latest = RuntimeGlobals.VIPVoteSkipVersionTDS == VIPVoteSkipVersion
                -- Keep the API that received the request alive through other installs.
                if not ownsRequest and not latest then
                    break
                end
                if ownsRequest or (owner == nil and IsStrategyRuntimeEnabled()) then
                    UpdateVIPAutoSkip(ownsRequest)
                end
                task.wait(0.1)
            end
            VIPVoteSkipWorkerRunning = false
        end)
    end

    local function RecordVIPVoteSkip(request)
        RuntimeGlobals.VIPVoteSkipOwner = VIPVoteSkipController
        RuntimeGlobals.VIPVoteSkipOwnerKind = VIPVoteSkipKind
        TraceVIPSkip("request", request)
        StartVIPVoteSkip()
    end

    local function StartNormalVoteSkip()
        if NormalVoteSkipWorkerRunning then
            return
        end

        NormalVoteSkipWorkerRunning = true

        task.spawn(function()
            while IsStrategyRuntimeEnabled() do
                local gameStateReplicator = GetDirectGameStateReplicator()

                if not gameStateReplicator
                    or gameStateReplicator:GetAttribute("GameOver") == true then

                    task.wait(0.2)
                    continue
                end

                local currentWave = GetCurrentWaveNoWait()

                if RuntimeGlobals.ManualAutoSkip ~= true and currentWave and VoteSkipWaves[currentWave] then
                    if CanNormalVoteSkip() then
                        pcall(function()
                            rf:InvokeServer("Voting", "Skip")
                        end)

                        task.wait(0.2)
                    else
                        task.wait(0.1)
                    end
                else
                    task.wait(0.1)
                end
            end

            NormalVoteSkipWorkerRunning = false
        end)
    end

    function TDS:VoteSkip(startWave, endWave)
        if startWave == nil and endWave == nil then
            VoteSkipAll = true

            if HasVIP then
                RecordVIPVoteSkip("all waves")
            else
                StartDirectAutoSkip()
            end

            return true
        end

        startWave = tonumber(startWave)

        if not startWave then
            return false
        end

        if endWave == nil then
            endWave = startWave
        else
            endWave = tonumber(endWave)

            if not endWave then
                return false
            end
        end

        startWave = math.floor(startWave)
        endWave = math.floor(endWave)

        if endWave < startWave then
            startWave, endWave = endWave, startWave
        end

        for wave = startWave, endWave do
            VoteSkipWaves[wave] = true
        end

        if HasVIP then
            RecordVIPVoteSkip(("waves %d through %d"):format(startWave, endWave))
        else
            StartNormalVoteSkip()
        end

        return true
    end

    function TDS:Ready()
        return DirectReady()
    end

    function TDS:Upgrade(index, path)
        return DirectUpgradeTower(
            tonumber(index),
            tonumber(path) or 1
        )
    end

    function TDS:UpgradeTimes(index, count, path)
        index = tonumber(index)
        count =
            math.max(
                math.floor(
                    tonumber(count) or 0
                ),
                0
            )
        path = tonumber(path) or 1

        if not index then
            return false
        end

        for _ = 1, count do
            if not DirectUpgradeTower(
                index,
                path
            ) then
                return false
            end

            task.wait(0.15)
        end

        return true
    end

    function TDS:Sell(index)
        return DirectSellTower(
            tonumber(index)
        )
    end

    function TDS:SellAll(reqWave)
        local targetWave = tonumber(reqWave)
        if reqWave ~= nil and targetWave == nil then
            return false
        end

        local placedTowers = self.PlacedTowers

        task.spawn(function()
            if targetWave ~= nil and not DirectWaitForWave(targetWave) then
                return
            end

            if self.PlacedTowers ~= placedTowers then
                return
            end

            -- Snapshot the current towers without shifting strategy indices.
            local towersCopy = table.clone(placedTowers)
            for index, tower in ipairs(towersCopy) do
                if not IsStrategyRuntimeEnabled()
                    or self.PlacedTowers ~= placedTowers then
                    return
                end

                if tower and tower.Parent and placedTowers[index] == tower then
                    DirectSellTower(index)
                end
            end
        end)

        return true
    end

    function TDS:UnlockTimeScale(targetSpeed)
        local playerGui = plr:FindFirstChild("PlayerGui")
        local hotbar = playerGui and playerGui:FindFirstChild("ReactUniversalHotbar")
        local frame = hotbar and hotbar:FindFirstChild("Frame")
        local timescale = frame and frame:FindFirstChild("timescale")

        if not timescale or not timescale.Visible then
            return false
        end

        local lock = timescale:FindFirstChild("Lock")

        if lock and lock.Visible then
            local tickets = plr:FindFirstChild("TimescaleTickets")

            if not tickets or tickets.Value < 1 then
                return false
            end

            local ok, result = pcall(function()
                return rf:InvokeServer("TicketsManager", "UnlockTimeScale")
            end)

            if not ok or result == false then
                return false
            end

            local deadline = os.clock() + 6

            while lock.Parent and lock.Visible and os.clock() < deadline do
                task.wait(0.1)
            end

            if lock.Parent and lock.Visible then
                return false
            end
        end

        if targetSpeed ~= nil then
            return self:TimeScale(targetSpeed)
        end

        return true
    end

    function TDS:TimeScale(val)
        local target = tonumber(val)
        local validSpeeds = {0, 0.5, 1, 1.5, 2}
        local valid = false

        for _, speed in ipairs(validSpeeds) do
            if speed == target then
                valid = true
                break
            end
        end

        if not valid then
            return false
        end

        local playerGui = plr:FindFirstChild("PlayerGui")
        local hotbar = playerGui and playerGui:FindFirstChild("ReactUniversalHotbar")
        local frame = hotbar and hotbar:FindFirstChild("Frame")
        local timescale = frame and frame:FindFirstChild("timescale")
        local speedLabel = timescale and timescale:FindFirstChild("Speed")

        if not timescale or not timescale.Visible or not speedLabel then
            return false
        end

        local lock = timescale:FindFirstChild("Lock")
        local unlockDeadline = os.clock() + 6

        while lock and lock.Parent and lock.Visible and os.clock() < unlockDeadline do
            task.wait(0.1)
        end

        if lock and lock.Parent and lock.Visible then
            return false
        end

        local function currentSpeed()
            return tonumber(tostring(speedLabel.Text):match("x%s*([%d%.]+)"))
        end

        for _ = 1, #validSpeeds do
            local before = currentSpeed()

            if before == target then
                return true
            end

            if before == nil then
                return false
            end

            local ok, result = pcall(function()
                return rf:InvokeServer("TicketsManager", "CycleTimeScale")
            end)

            if not ok or result == false then
                return false
            end

            local deadline = os.clock() + 3
            local after = currentSpeed()

            while (after == nil or after == before) and os.clock() < deadline do
                task.wait(0.05)
                after = currentSpeed()
            end

            if after == nil or after == before then
                return false
            end

            task.wait(0.2)

            if currentSpeed() == target then
                return true
            end
        end

        return currentSpeed() == target
    end

    local function ParseWaveTimer(timer)
        if type(timer) ~= "string" then
            return nil
        end

        local minutes, seconds = timer:match("^(%d%d):([0-5]%d)$")
        if minutes then
            return tonumber(minutes) * 60 + tonumber(seconds)
        end
    end

    local function GetWaveTimerText()
        local frame = GetTopGameDisplayFrame()
        local timer = frame and frame:FindFirstChild("waveTimer")
        local container = timer and timer:FindFirstChild("container")
        local label = container and container:FindFirstChild("value")
        return label and label.Text
    end

    function TDS:WaitForWave(wave, timer)
        local target = tonumber(wave) or 0
        if timer == nil then
            return DirectWaitForWave(target)
        end

        local targetSeconds = ParseWaveTimer(timer)
        if targetSeconds == nil then
            return false
        end

        while IsStrategyRuntimeEnabled() do
            local currentWave = GetCurrentWaveNoWait()
            if currentWave and currentWave > target then
                return false
            end

            if currentWave == target then
                local remaining = ParseWaveTimer(GetWaveTimerText())
                if remaining and remaining <= targetSeconds then
                    return true
                end
            end

            task.wait(0.25)
        end

        return false
    end

    function TDS:SetTarget(index, targetType)
        return DirectSetTarget(
            tonumber(index),
            targetType
        )
    end

    function TDS:SetOption(index, name, value)
        local tower =
            TDS.PlacedTowers[
                tonumber(index)
            ]

        if not tower
            or not tower.Parent then

            return false
        end

        while IsStrategyRuntimeEnabled() do
            local ok, result =
                pcall(function()
                    return rf:InvokeServer(
                        "Troops",
                        "Option",
                        "Set",
                        {
                            Troop = tower,
                            Name = name,
                            Value = value
                        }
                    )
                end)

            if ok
                and DirectResponseOK(
                    result
                ) then

                return true
            end

            local rep =
                GetDirectGameStateReplicator()

            if rep
                and rep:GetAttribute(
                    "GameOver"
                ) == true then

                return false
            end

            task.wait(0.25)
        end

        return false
    end

    function TDS:StackPosition(x, y, z, offset)
        return Vector3.new(
            tonumber(x) or 0,
            (tonumber(y) or 0)
                + (
                    tonumber(offset)
                    or 0
                ) * 3.5,
            tonumber(z) or 0
        )
    end

    -- Legacy strategy placement settings are consumed by the main worker.
    function TDS:Mercenary(dist, pathName)
        local placement = self.MercenaryPlacement
        placement.Dist = tonumber(dist) or placement.Dist
        placement.PathName = tonumber(pathName) or placement.PathName
        return true
    end

    function TDS:Ability(index, abilityName, data, loop)
        index =
            tonumber(index)
    
        if type(data) == "boolean" then
            loop = data
            data = nil
        end
    
        data =
            type(data) == "table"
            and data
            or nil
    
        local function Activate()
            while IsStrategyRuntimeEnabled() do
                local tower =
                    TDS.PlacedTowers[
                        index
                    ]
    
                if not tower
                    or not tower.Parent then
    
                    return false
                end
    
                local payload =
                    data
                    and table.clone(data)
                    or nil
    
                if payload then
                    if type(
                        payload.towerToClone
                    ) == "number" then
    
                        payload.towerToClone =
                            TDS.PlacedTowers[
                                payload.towerToClone
                            ]
                    end
    
                    if type(
                        payload.towerTarget
                    ) == "number" then
    
                        payload.towerTarget =
                            TDS.PlacedTowers[
                                payload.towerTarget
                            ]
                    end
    
                    if type(
                        payload.towerPosition
                    ) == "table"
                        and #payload.towerPosition > 0 then
    
                        payload.towerPosition =
                            payload.towerPosition[
                                math.random(
                                    #payload.towerPosition
                                )
                            ]
                    end
                end
    
                local ok, result =
                    pcall(function()
                        return rf:InvokeServer(
                            "Troops",
                            "Abilities",
                            "Activate",
                            {
                                Troop = tower,
                                Name = abilityName,
                                Data = payload
                            }
                        )
                    end)
    
                if ok
                    and DirectResponseOK(result) then
    
                    return true
                end
    
                task.wait(0.25)
            end
    
            return false
        end
    
        if loop == true then
            local active = true
    
            task.spawn(function()
                while active
                    and IsStrategyRuntimeEnabled() do
    
                    Activate()
                    task.wait(1)
                end
            end)
    
            return function()
                active = false
            end
        end
    
        return Activate()
    end
    
    function TDS:LoopAbility(index, abilityName, data)
        return TDS:Ability(
            index,
            abilityName,
            data,
            true
        )
    end
    



    shared.TDSTable = TDS
    shared["TDS_Table"] = TDS

    function TDS:MedicSelect(medicIndex, targetIndex)
        local medic = self.PlacedTowers[tonumber(medicIndex)]
        local target = self.PlacedTowers[tonumber(targetIndex)]

        if not medic or not medic.Parent
            or not target or not target.Parent then
            return false
        end

        local ok, result = pcall(function()
            return rf:InvokeServer(
                "Troops",
                "TowerServerEvent",
                "ToggleSelectedTower",
                medic,
                target
            )
        end)

        return ok and result ~= false
    end

    local MedicChainAPI

    function TDS:MedicChain(...)
        if not MedicChainAPI then
            local loaded = loadstring(game:HttpGet(
                "https://raw.githubusercontent.com/Ceepizz/rya/refs/heads/main/api"
            ))()

            if type(loaded) == "table"
                and type(loaded.MedicChain) == "function" then

                MedicChainAPI = loaded.MedicChain

            elseif type(loaded) == "function" then
                MedicChainAPI = loaded

            else
                warn("[MedicChain] Failed to load API")
                return false
            end
        end

        return MedicChainAPI(self, ...)
    end

    return TDS
end
