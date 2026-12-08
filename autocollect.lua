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
    return Globals.AutoOpenConsumableCrates == true
end

local function StartFastOpens()
    if Fast.Owner ~= owner then return false end
    if Fast.Connection and Fast.Connection.Connected then return true end
    Fast.Connection = RunService.Heartbeat:Connect(function()
        if Fast.Owner ~= owner then return end
        if not Globals.AutoOpenConsumableCrates and not (Globals.ClaimRewards and IsLobby()) then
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
    return Globals.AutoOpenConsumableCrates == true and Fast.Owner == owner
        and Fast.Connection ~= nil and Fast.Connection.Connected
end

function AutoCollect.StartCrates()
    if Globals.AutoOpenConsumableCrates ~= true then return false end
    local standalone = Globals.AutoOpenGradeCrates
    if type(standalone) == "table" then
        standalone.Enabled = false
        if standalone.Connection then standalone.Connection:Disconnect() end
    end
    return StartFastOpens()
end

function AutoCollect.Start()
    if not Globals.ClaimRewards or not IsLobby() then return false end
    StartFastOpens()
    if running then return false end

    running = true
    task.spawn(function()
        pcall(function()
            local network = ReplicatedStorage:WaitForChild("Network")
            if Globals.ClaimRewards then
                local playtimeRewards = network:WaitForChild("PlaytimeRewards")
                local claimReward = playtimeRewards:WaitForChild("RF:ClaimReward")
                for i = 1, 6 do
                    if not Globals.ClaimRewards then
                        break
                    end
                    claimReward:InvokeServer(i)
                    task.wait(0.2)
                end
            end

            if Globals.ClaimRewards then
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

local PathfindingService = game:GetService("PathfindingService")
local pickupsRunning = false

local function IsVoidCharm(obj)
    return math.abs(obj.Position.Y) > 999999
end

local function GetRoot()
    local char = Player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

function AutoCollect.IsPickupsRunning()
    return pickupsRunning
end

function AutoCollect.StartPickups()
    if pickupsRunning or not Globals.AutoPickups then return end
    pickupsRunning = true

    task.spawn(function()
        while Globals.AutoPickups do
            local folder = workspace:FindFirstChild("Pickups")
            local hrp = GetRoot()

            if folder and hrp then
                local char = hrp.Parent
                local humanoid = char and char:FindFirstChildOfClass("Humanoid")
                local function MoveToPos(TargetPos)
                    if not humanoid then
                        return false
                    end
                    local function MoveDirect(pos)
                        humanoid:MoveTo(pos)
                        local StartT = os.clock()
                        while os.clock() - StartT < 2 do
                            if not Globals.AutoPickups then
                                return false
                            end
                            if (hrp.Position - pos).Magnitude < 4 then
                                return true
                            end
                            task.wait(0.1)
                        end
                        return (hrp.Position - pos).Magnitude < 4
                    end
                    local path = PathfindingService:CreatePath({
                        AgentRadius = 2,
                        AgentHeight = 6,
                        AgentCanJump = true,
                        AgentJumpHeight = 7,
                        AgentMaxSlope = 45
                    })
                    local ok = pcall(function()
                        path:ComputeAsync(hrp.Position, TargetPos)
                    end)
                    if ok and path.Status == Enum.PathStatus.Success then
                        local waypoints = path:GetWaypoints()
                        local BlockedConn = nil
                        BlockedConn = path.Blocked:Connect(function()
                            if BlockedConn then
                                BlockedConn:Disconnect()
                            end
                            if Globals.AutoPickups then
                                task.spawn(function()
                                    MoveToPos(TargetPos)
                                end)
                            end
                        end)
                        for _, wp in ipairs(waypoints) do
                            if not Globals.AutoPickups then
                                if BlockedConn then
                                    BlockedConn:Disconnect()
                                end
                                return false
                            end
                            if wp.Action == Enum.PathWaypointAction.Jump then
                                humanoid.Jump = true
                            end
                            if not MoveDirect(wp.Position) then
                                if BlockedConn then
                                    BlockedConn:Disconnect()
                                end
                                return false
                            end
                        end
                        if BlockedConn then
                            BlockedConn:Disconnect()
                        end
                        return true
                    end
                    return MoveDirect(TargetPos)
                end

                for _, item in ipairs(folder:GetChildren()) do
                    if not Globals.AutoPickups then break end

                    if item:IsA("MeshPart") and (item.Name == "Bunz" or item.Name == "Lorebook" or item.Name == "SnowCharm" or item.Name == "Fragment") then
                        if not IsVoidCharm(item) then
                            if Globals.PickupMethod == "Instant" then
                                hrp.CFrame = item.CFrame * CFrame.new(0, 3, 0)
                                task.wait(0.2)
                                task.wait(0.3)
                            else
                                local TargetPos = item.Position + Vector3.new(0, 3, 0)
                                MoveToPos(TargetPos)
                                task.wait(0.2)
                                task.wait(0.3)
                            end
                        end
                    end
                end
            end

            task.wait(1)
        end

        pickupsRunning = false
    end)
    return true
end


return AutoCollect

