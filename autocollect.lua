local Globals = getgenv()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = Player:WaitForChild("PlayerGui")

local AutoCollect = {}
local running = false

local function IsLobby()
    return game.PlaceId == 3260590327
end

function AutoCollect.IsRunning()
    return running
end

local RunService = game:GetService("RunService")
local Fast = Globals.AutoCollectFastOpenState
if type(Fast) ~= "table" or Fast.JobId ~= game.JobId then
    Fast = {JobId = game.JobId, Pending = {}, RetryAt = {}, InFlight = 0}
    Globals.AutoCollectFastOpenState = Fast
end
if Fast.Connection then Fast.Connection:Disconnect() end
local owner = {}
Fast.Owner = owner
local inventoryStore
local grades = {"High Grade", "Mid Grade", "Low Grade"}
local cursor = 0

local function FastOpenEnabled(index)
    if index == 4 then return Globals.ClaimRewards == true and IsLobby() end
    return Globals.AutoOpenConsumableCrates == true and IsLobby()
end

local function StartFastOpens()
    if not IsLobby() then return false end
    if Fast.Owner ~= owner then return false end
    if Fast.Connection and Fast.Connection.Connected then return true end
    Fast.Connection = RunService.Heartbeat:Connect(function()
        if Fast.Owner ~= owner then return end
        if not IsLobby() or (not Globals.AutoOpenConsumableCrates and not Globals.ClaimRewards) then
            Fast.Connection:Disconnect()
            return
        end
        if Fast.InFlight >= 64 then return end
        local stock = {}
        if Globals.AutoOpenConsumableCrates then
            if not inventoryStore then
                local ok, store = pcall(function()
                    return require(ReplicatedStorage.Client.Interfaces.Stores.Shared.InventoryStore)
                end)
                if ok and type(store) == "table" and type(store.getState) == "function" then
                    inventoryStore = store
                end
            end
            if inventoryStore then
                local ok, state = pcall(inventoryStore.getState)
                if ok and type(state) == "table" and type(state.crates) == "table" then
                    stock = state.crates
                end
            end
        end
        local network = ReplicatedStorage:FindFirstChild("Network")
        local dailySpin = network and network:FindFirstChild("DailySpin")
        local spinRemote = dailySpin and dailySpin:FindFirstChild("RF:RedeemSpin")
        local tickets = Player:FindFirstChild("SpinTickets")
        local crateRemote = ReplicatedStorage:FindFirstChild("RemoteFunction")
        local counts = {
            tonumber(stock[grades[1]]) or 0,
            tonumber(stock[grades[2]]) or 0,
            tonumber(stock[grades[3]]) or 0,
            tonumber(tickets and tickets.Value) or 0
        }
        while Fast.Owner == owner and Fast.InFlight < 64 do
            local selected
            for _ = 1, 4 do
                cursor = cursor % 4 + 1
                if FastOpenEnabled(cursor) and counts[cursor] > (Fast.Pending[cursor] or 0)
                    and os.clock() >= (Fast.RetryAt[cursor] or 0)
                    and (cursor == 4 and spinRemote or cursor ~= 4 and crateRemote) then
                    selected = cursor
                    break
                end
            end
            if not selected then break end
            local index = selected
            local remote = index == 4 and spinRemote or crateRemote
            counts[index] -= 1
            Fast.Pending[index] = (Fast.Pending[index] or 0) + 1
            Fast.InFlight += 1
            task.spawn(function()
                local ok, result = pcall(function()
                    if index == 4 then return remote:InvokeServer() end
                    return remote:InvokeServer("Inventory", "Open", "Crate", grades[index])
                end)
                Fast.Pending[index] -= 1
                Fast.InFlight -= 1
                if not ok or result == false then Fast.RetryAt[index] = os.clock() + 1 end
            end)
        end
    end)
    return true
end

function AutoCollect.IsCratesRunning()
    return Globals.AutoOpenConsumableCrates == true and IsLobby() and Fast.Owner == owner
        and Fast.Connection ~= nil and Fast.Connection.Connected
end

function AutoCollect.StartCrates()
    if Globals.AutoOpenConsumableCrates ~= true or not IsLobby() then return false end
    local standalone = Globals.AutoOpenGradeCrates
    if type(standalone) == "table" then
        standalone.Enabled = false
        if standalone.Connection then standalone.Connection:Disconnect() end
    end
    return StartFastOpens()
end

local QuestClaims = Globals.AutoCollectQuestClaimState
if type(QuestClaims) ~= "table" or QuestClaims.JobId ~= game.JobId then
    QuestClaims = {JobId = game.JobId, Pending = {}, RetryAt = {}, InFlight = 0}
    Globals.AutoCollectQuestClaimState = QuestClaims
end
if QuestClaims.Connection then QuestClaims.Connection:Disconnect() end
local questOwner = {}
QuestClaims.Owner = questOwner
local questStore, questAdapter

function AutoCollect.IsQuestsRunning()
    return Globals.AutoClaimQuest == true and IsLobby() and QuestClaims.Owner == questOwner
        and QuestClaims.Connection ~= nil and QuestClaims.Connection.Connected
end

function AutoCollect.StartQuests()
    if Globals.AutoClaimQuest ~= true or not IsLobby() or QuestClaims.Owner ~= questOwner then return false end
    if QuestClaims.Connection and QuestClaims.Connection.Connected then return true end
    local nextScan = 0
    QuestClaims.Connection = RunService.Heartbeat:Connect(function()
        if QuestClaims.Owner ~= questOwner then return end
        if Globals.AutoClaimQuest ~= true or not IsLobby() then
            QuestClaims.Connection:Disconnect()
            return
        end
        if os.clock() < nextScan then return end
        nextScan = os.clock() + 1
        if not questStore or not questAdapter then
            local ok, store, adapter = pcall(function()
                return require(ReplicatedStorage.Client.Interfaces.Stores.Shared.QuestStore),
                    require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
            end)
            if not ok or type(store) ~= "table" or type(store.getState) ~= "function"
                or type(adapter) ~= "table" or type(adapter.isClaimable) ~= "function" then return end
            questStore, questAdapter = store, adapter
        end
        local network = ReplicatedStorage:FindFirstChild("Network")
        local quests = network and network:FindFirstChild("Quests")
        local claim = quests and quests:FindFirstChild("RF:ClaimQuest")
        if not claim then return end
        local ok, snapshot = pcall(questStore.getState)
        local state = ok and type(snapshot) == "table" and snapshot.State
        if type(state) ~= "table" or type(state.groups) ~= "table" then return end
        for _, records in pairs(state.groups) do
            if type(records) == "table" then
                for _, record in pairs(records) do
                    if QuestClaims.InFlight >= 4 or Globals.AutoClaimQuest ~= true or not IsLobby() then return end
                    local id = type(record) == "table" and record.id
                    if type(id) == "string" and not QuestClaims.Pending[id]
                        and os.clock() >= (QuestClaims.RetryAt[id] or 0) then
                        local valid, ready = pcall(questAdapter.isClaimable, record)
                        if valid and ready then
                            QuestClaims.Pending[id] = true
                            QuestClaims.InFlight += 1
                            task.spawn(function()
                                pcall(function() claim:InvokeServer(id) end)
                                QuestClaims.Pending[id] = nil
                                QuestClaims.InFlight -= 1
                                QuestClaims.RetryAt[id] = os.clock() + 5
                            end)
                        end
                    end
                end
            end
        end
    end)
    return true
end

function AutoCollect.Start()
    if not Globals.ClaimRewards or not IsLobby() then return false end
    StartFastOpens()
    if running then return false end

    running = true
    task.spawn(function()
        pcall(function()
            local network = ReplicatedStorage:WaitForChild("Network")
            if Globals.ClaimRewards and IsLobby() then
                local playtimeRewards = network:WaitForChild("PlaytimeRewards")
                local claimReward = playtimeRewards:WaitForChild("RF:ClaimReward")
                for i = 1, 6 do
                    if not Globals.ClaimRewards or not IsLobby() then
                        break
                    end
                    claimReward:InvokeServer(i)
                    task.wait(0.2)
                end
            end

            if Globals.ClaimRewards and IsLobby() then
                local dailySpin = network:FindFirstChild("DailySpin")
                local redeemReward = dailySpin and dailySpin:FindFirstChild("RF:RedeemReward")
                if redeemReward then
                    redeemReward:InvokeServer()
                end
            end
        end)
        running = false
    end)
    return true
end

local PathfindingService = game:GetService("PathfindingService")
local pickupsRunning = false

-- The game supplies the current drops in workspace.Pickups.
local function GetPickupPart(item)
    if item:IsA("BasePart") then
        return item
    end
    if item:IsA("Model") then
        return item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function GetNearestPickup(folder, root, attempted)
    local nearest, distance = nil, math.huge
    for _, item in ipairs(folder:GetChildren()) do
        local part = item.Parent == folder and GetPickupPart(item)
        if part and part.Parent and math.abs(part.Position.Y) < 999999 and not attempted[part] then
            local d = (root.Position - part.Position).Magnitude
            if d < distance then
                nearest, distance = part, d
            end
        end
    end
    return nearest
end

local function GetRoot()
    local char = Player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

function AutoCollect.IsPickupsRunning()
    return pickupsRunning
end

local function WalkToPickup(root, folder, part)
    local humanoid = root.Parent:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    local path = PathfindingService:CreatePath({
        AgentRadius = 2,
        AgentHeight = 6,
        AgentCanJump = true,
        AgentJumpHeight = 7,
        AgentMaxSlope = 45
    })
    local ok = pcall(function()
        path:ComputeAsync(root.Position, part.Position)
    end)
    local waypoints = ok and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or {}
    local index = 1
    local deadline = os.clock() + 2
    local moving = true
    local step = "AutoCollectPickupMovement"
    -- Apply movement after the default controller has processed this frame's input.
    RunService:BindToRenderStep(step, Enum.RenderPriority.Input.Value + 1, function()
        if not moving or not Globals.AutoPickups or Globals.PickupMethod == "Instant"
            or not root.Parent or humanoid.Health <= 0 or not part:IsDescendantOf(folder)
            or math.abs(part.Position.Y) >= 999999
            or os.clock() >= deadline then
            moving = false
            return
        end

        local waypoint = waypoints[index]
        local position = waypoint and waypoint.Position or part.Position
        local delta = position - root.Position
        local horizontal = Vector3.new(delta.X, 0, delta.Z)
        if horizontal.Magnitude < 1 then
            if not waypoint then
                moving = false
                return
            end
            index += 1
            deadline = os.clock() + 2
            return
        end
        if waypoint and waypoint.Action == Enum.PathWaypointAction.Jump and humanoid.FloorMaterial ~= Enum.Material.Air then
            humanoid.Jump = true
        end
        Player:Move(horizontal.Unit, false)
    end)
    while moving and os.clock() < deadline do
        RunService.Heartbeat:Wait()
    end
    RunService:UnbindFromRenderStep(step)
    if root.Parent then Player:Move(Vector3.zero, false) end
end

local function CollectNearest(attempted)
    local folder = workspace:FindFirstChild("Pickups")
    local root = GetRoot()
    if not folder or not root then return end
    local part = GetNearestPickup(folder, root, attempted)
    if not part then
        -- Retry persistent drops only after every current pickup has had a turn.
        table.clear(attempted)
        return
    end
    if not part:IsDescendantOf(folder) then return end

    attempted[part] = true
    if Globals.PickupMethod == "Instant" then
        local target = part.Position + Vector3.new(0, 3, 0)
        root.CFrame = CFrame.new(target) * root.CFrame.Rotation
    else
        WalkToPickup(root, folder, part)
    end
    -- Give the game time to remove the drop, then rescan the live folder.
    task.wait(0.5)
end

function AutoCollect.StartPickups()
    if pickupsRunning or not Globals.AutoPickups then return end
    pickupsRunning = true
    task.spawn(function()
        local attempted = setmetatable({}, { __mode = "k" })
        while Globals.AutoPickups do
            local ok, err = pcall(CollectNearest, attempted)
            if not ok then
                warn("[Auto Collect] Pickup failed:", err)
                task.wait(1)
            end
            task.wait(0.2)
        end
        pickupsRunning = false
    end)
    return true
end


return AutoCollect
