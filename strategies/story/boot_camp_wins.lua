return function(Context)
    local Globals = Context.Globals
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
    local root = "https://raw.githubusercontent.com/zaixxy123/lists/refs/heads/main/"
    local running = false
    local matchmakingStarted = false
    local generation = 0
    local worker

    local function active(token)
        return running and generation == token and Globals.AutoFarmWinsEnabled == true
    end

    local function setStatus(text)
        Globals.AutoFarmWinsStatus = text
        Context.SetStatus(text)
    end

    local function matchmake(token)
        setStatus("Auto Farm Wins - Matchmaking Boot Camp...")
        local remote = ReplicatedStorage:WaitForChild("RemoteFunction")
        while active(token) do
            local ok, result = pcall(function()
                return remote:InvokeServer("Multiplayer", "v2:start", {
                    mode = "story",
                    count = 1,
                    story = {chapter = 0, mission = 1}
                })
            end)
            if ok and result ~= false then
                matchmakingStarted = true
                return true
            end
            task.wait(3)
        end
        return false
    end

    local function runMatch(token, rep, replicators)
        local playerGui = player:WaitForChild("PlayerGui")
        local remote = ReplicatedStorage:WaitForChild("RemoteFunction")
        local Network = require(ReplicatedStorage.Shared.Modules.Network)
        local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
        local finished = false

        local function advanceDialog()
            local dialog = playerGui:FindFirstChild("ReactOverridesDialog")
            local frame = dialog and dialog:FindFirstChild("Frame")
            local content = frame and frame:FindFirstChild("content")
            local label = content and content:FindFirstChild("dialogRichText")
            if not label then return end
            local text = tostring(label.Text):gsub("<.->", ""):gsub("%s+", " "):lower()
            text = text:match("^%s*(.-)%s*$")
            if text == "" or text == "start by placing a scout." or text == "select the sniper tower." then
                return
            end
            local connections = getconnections(content.InputBegan)
            local connection = connections and connections[1]
            local manager = connection and connection.Function and getupvalues(connection.Function)[1]
            if type(manager) ~= "table" or type(manager._listeners) ~= "table" then return end
            for _, listener in pairs(manager._listeners) do
                if type(listener) == "function" then
                    for _, constant in ipairs(getconstants(listener)) do
                        if constant == "MouseButton1" then
                            listener(content, {UserInputType = Enum.UserInputType.MouseButton1})
                            return
                        end
                    end
                end
            end
        end

        task.spawn(function()
            local lastDialogClick = -math.huge
            while active(token) and not finished and rep.Parent and rep:GetAttribute("GameOver") ~= true do
                pcall(function()
                    if GameState.Replicator:Get("TutorialReadyPrompt") == true then
                        Network.Channel("TutorialReady"):FireServer("Ready")
                    end
                    local vote = replicators:FindFirstChild("VoteReplicator")
                    local title = vote and vote:GetAttribute("Title")
                    if vote and vote:GetAttribute("Enabled") == true and (title == "Ready?" or title == "Skip?") then
                        remote:InvokeServer("Voting", "Skip")
                    end
                end)
                if os.clock() - lastDialogClick >= 0.75 then
                    pcall(advanceDialog)
                    lastDialogClick = os.clock()
                end
                task.wait(0.25)
            end
        end)

        setStatus("Auto Farm Wins - Boot Camp")
        local ok, err = pcall(function()
            local TDS
            if type(Context.GetTDS) == "function" then
                TDS = Context.GetTDS()
            else
                TDS = loadstring(game:HttpGet(root .. "apis2"))()
            end
            if not active(token) then return end
            local strategy = game:HttpGet(root .. "strategies/story/boot_camp.lua")
            if not active(token) then return end
            assert(loadstring("local TDS = ...\n" .. strategy))(TDS)
        end)
        if not ok then warn("[Auto Farm Wins] Boot Camp strategy failed:", err) end
        while active(token) and rep.Parent and rep:GetAttribute("GameOver") ~= true do
            task.wait(0.25)
        end
        finished = true
    end

    local Controller = {}
    function Controller.Start()
        if running or matchmakingStarted then return true end
        generation += 1
        local token = generation
        running = true
        worker = task.spawn(function()
            local ok, err = pcall(function()
                if game.PlaceId == 3260590327 then
                    matchmake(token)
                    return
                end
                local replicators = ReplicatedStorage:WaitForChild("StateReplicators")
                local rep = replicators:WaitForChild("GameStateReplicator")
                while active(token) and rep.Parent and rep:GetAttribute("Difficulty") == nil do
                    task.wait(0.1)
                end
                if not active(token) then return end
                if rep:GetAttribute("Difficulty") == "Chapter0Mission1" and rep:GetAttribute("GameOver") ~= true then
                    runMatch(token, rep, replicators)
                else
                    while active(token) and rep.Parent and rep:GetAttribute("GameOver") ~= true do
                        task.wait(0.25)
                    end
                end
                task.wait(3)
                if not active(token) then return end
                if Globals.AutoFarmTransitionTarget ~= nil then
                    Context.HandleModeSwitch()
                    return
                end
                matchmake(token)
            end)
            if generation == token then running = false end
            if not ok then
                setStatus("Auto Farm Wins - Error")
                warn("[Auto Farm Wins]", err)
            end
        end)
        return true
    end

    function Controller.Stop()
        generation += 1
        running = false
        matchmakingStarted = false
        if worker then pcall(task.cancel, worker) end
        worker = nil
        return true
    end

    function Controller.IsRunning()
        return running
    end
    return Controller
end
