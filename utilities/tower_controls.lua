local TowerControls = {}

function TowerControls.New(context)
    local self = {Context = context, Entries = {}, Selected = {}, Busy = false}
    local byModel = setmetatable({}, {__mode = "k"})
    local usedIndices, nextIndex = {}, 0

    local function owned(model)
        if context.IsActive and not context.IsActive() then return nil end
        local rep = model and model.Parent and model:FindFirstChild("TowerReplicator")
        if rep and tonumber(rep:GetAttribute("OwnerId")) == context.Player.UserId then return rep end
    end

    function self:Refresh()
        local strategyIndices = {}
        local strategyTowers = {}
        if type(context.GetStrategyTowers) == "function" then
            local ok, towers = pcall(context.GetStrategyTowers)
            if ok and type(towers) == "table" then strategyTowers = towers end
        end
        for index, model in pairs(strategyTowers) do
            if type(index) == "number" and index >= 1 and index % 1 == 0 then
                strategyIndices[model] = index
                nextIndex = math.max(nextIndex, index)
            end
        end
        local entries, rows = {}, {}
        for _, model in ipairs(context.GetTowers()) do
            local rep = owned(model)
            if rep then
                local entry = byModel[model]
                if not entry then
                    local index = strategyIndices[model]
                    if not index or usedIndices[index] then
                        repeat nextIndex += 1 until not usedIndices[nextIndex]
                        index = nextIndex
                    end
                    usedIndices[index] = true
                    entry = {Key = tostring(index), Index = index, Tower = model}
                    byModel[model] = entry
                end
                entry.RawName = tostring(rep:GetAttribute("Name") or "Tower")
                entry.Level = tonumber(rep:GetAttribute("Upgrade")) or 0
                entry.Path = tonumber(rep:GetAttribute("Path")) or 0
                entry.Skin = rep:GetAttribute("Skin")
                entry.Label = string.format("#%d  %s   Lv.%d", entry.Index,
                    context.GetDisplayName and context.GetDisplayName(entry.RawName) or entry.RawName, entry.Level)
                entries[entry.Key] = entry
                table.insert(rows, {Name = entry.Key, Label = entry.Label, Tower = model, Index = entry.Index})
            end
        end
        table.sort(rows, function(a, b) return a.Index < b.Index end)
        self.Entries, self.Items = entries, rows
        local selected = {}
        for _, key in ipairs(self.Selected) do
            if entries[key] then table.insert(selected, key) end
        end
        self.Selected = selected
        return rows
    end

    function self:SetSelection(keys)
        local selected, seen = {}, {}
        for _, key in ipairs(keys or {}) do
            key = tostring(key)
            if self.Entries[key] and not seen[key] then
                seen[key] = true
                table.insert(selected, key)
            end
        end
        self.Selected = selected
    end

    function self:GetSelection()
        return table.clone(self.Selected)
    end

    function self:GetUpgradeInfo(key, preferredPath)
        local entry = self.Entries[tostring(key)]
        local rep = entry and owned(entry.Tower)
        if not rep then return {SkipReason = "Tower unavailable"} end
        local level = tonumber(rep:GetAttribute("Upgrade")) or 0
        local path = tonumber(rep:GetAttribute("Path")) or 0
        local ok, asset = pcall(context.GetAsset, rep:GetAttribute("Name"))
        local variants = ok and type(asset) == "table" and asset.Stats
        local stats = type(variants) == "table" and (variants[rep:GetAttribute("Skin")] or variants.Default)
        if type(stats) ~= "table" or type(stats.Upgrades) ~= "table" then
            return {SkipReason = "Upgrade data unavailable"}
        end
        local upgrade = stats.Upgrades[level + 1]
        if type(upgrade) ~= "table" then return {SkipReason = "Max level"} end
        local plan = {Tower = entry.Tower, Choices = {}}
        if upgrade.Cost == nil and upgrade.Title == nil and upgrade.Stats == nil then
            for id, option in pairs(upgrade) do
                if type(id) == "number" and type(option) == "table" then
                    table.insert(plan.Choices, {Id = id, Name = id == 1 and "Top" or id == 2 and "Bottom" or ("Path " .. id)})
                end
            end
            table.sort(plan.Choices, function(a, b) return a.Id < b.Id end)
            if #plan.Choices == 0 then return {SkipReason = "Upgrade data unavailable"} end
            plan.RequiresPath = path <= 0
            local chosen = path > 0 and path or tonumber(preferredPath)
            if not chosen then return plan end
            upgrade = upgrade[chosen]
            if type(upgrade) ~= "table" then return {SkipReason = "Path unavailable"} end
            plan.Path = chosen
            plan.RequiresPath = false
        elseif path > 0 then
            plan.Path = path
        end
        plan.Cost = tonumber(upgrade.Cost)
        return plan
    end

    function self:UpgradeSelected(preferredPath)
        if self.Busy then return {Busy = true} end
        self.Busy = true
        self:Refresh()
        local plans, report = {}, {Succeeded = 0, Failed = 0, Skipped = 0, RequiresPath = 0}
        for _, key in ipairs(self.Selected) do
            local plan = self:GetUpgradeInfo(key, preferredPath)
            if plan.RequiresPath then report.RequiresPath += 1 end
            table.insert(plans, {Key = key, Plan = plan})
        end
        if report.RequiresPath > 0 then self.Busy = false; return report end
        for _, item in ipairs(plans) do
            local plan = self:GetUpgradeInfo(item.Key, preferredPath)
            if plan.SkipReason or plan.RequiresPath then
                report.Skipped += 1
            else
                local ok, result = pcall(context.Request, "Upgrade", plan.Tower, plan.Path)
                if ok and (result == true or type(result) == "table" and result.Success == true) then
                    report.Succeeded += 1
                else report.Failed += 1 end
            end
        end
        self.Busy = false
        self:Refresh()
        return report
    end

    function self:SellSelected(keys)
        if self.Busy then return {Busy = true} end
        local targets = {}
        for _, key in ipairs(keys or self.Selected) do
            local entry = self.Entries[tostring(key)]
            if entry then table.insert(targets, entry.Tower) end
        end
        local report = {Succeeded = 0, Failed = 0, Skipped = 0}
        self.Busy = true
        for _, tower in ipairs(targets) do
            if owned(tower) then
                local ok, result = pcall(context.Request, "Sell", tower)
                if ok and (result == true or type(result) == "table" and result.Success == true) then
                    report.Succeeded += 1
                else report.Failed += 1 end
            else report.Skipped += 1 end
        end
        self.Busy = false
        self:Refresh()
        return report
    end

    return self
end

function TowerControls.Mount(context)
    local tab = context.Tab
    assert(type(tab.MultiSelectDropdown) == "function" and type(tab.ActionRow) == "function",
        "Tower Controls requires the current UI library")
    local globals = context.Globals or getgenv()
    if globals.MiscTowerControls and globals.MiscTowerControls.Destroy then
        globals.MiscTowerControls:Destroy()
    end
    local destroyed = false
    local rs = context.ReplicatedStorage
    local assets = {}
    context.GetTowers = context.GetTowers or function()
        local folder = workspace:FindFirstChild("Towers")
        return folder and folder:GetChildren() or {}
    end
    context.GetAsset = context.GetAsset or function(name)
        if assets[name] then return assets[name] end
        local content = rs:FindFirstChild("Content")
        local towers = content and content:FindFirstChild("Tower")
        local folder = towers and towers:FindFirstChild(name)
        local module = folder and folder:FindFirstChild("Stats")
        if not module then return nil end
        local asset = require(module)
        assets[name] = asset
        return asset
    end
    context.GetDisplayName = context.GetDisplayName or function(name)
        return name:gsub("^Evolved", ""):gsub("(%l)(%u)", "%1 %2")
    end
    context.Request = context.Request or function(action, tower, path)
        local remote = rs:FindFirstChild("RemoteFunction")
        if not remote then return false end
        if action == "Sell" then return remote:InvokeServer("Troops", "Sell", {Troop = tower}) end
        return remote:InvokeServer("Troops", "Upgrade", "Set", {Troop = tower, Path = path})
    end
    context.IsActive = function() return not destroyed end
    local controller = TowerControls.New(context)
    globals.MiscTowerControls = controller
    local now = context.Now or os.clock
    local selectedPath, pathNames, pathSignature, rowSignature
    local selector, pathDropdown, actions, confirmation
    local updateView
    local function clearConfirmation()
        confirmation = nil
        if actions then actions:SetButtonText(2, "Sell") end
    end
    local function selectionChanged(values)
        controller:SetSelection(values)
        selectedPath = nil
        clearConfirmation()
        if actions then actions:SetDesc(#controller.Selected .. " tower(s) selected.") end
        if updateView then updateView() end
    end

    tab:Section({Title = "Tower Controls"})
    selector = tab:MultiSelectDropdown({
        Title = "Select Towers", Categories = {}, Searchable = true,
        ShowSelectionActions = true, CompactSummary = true,
        MaxSelections = math.huge, Options = {}, Value = {}, Callback = selectionChanged
    })
    pathDropdown = tab:Dropdown({
        Title = "Upgrade Path", List = {"Choose path"}, Value = "Choose path",
        Callback = function(value)
            value = type(value) == "table" and value[1] or value
            selectedPath = pathNames and pathNames[value] or nil
        end
    })
    pathDropdown:SetVisible(false)
    local function showReport(verb, report)
        if report.Busy then return end
        if (report.RequiresPath or 0) > 0 then
            actions:SetDesc("Choose an upgrade path for the selected towers.")
        else
            actions:SetDesc(string.format("%s: %d succeeded, %d skipped, %d failed.", verb,
                report.Succeeded or 0, report.Skipped or 0, report.Failed or 0))
        end
    end
    local actionBusy = false
    local function runAction(callback)
        if destroyed or actionBusy or controller.Busy then return end
        actionBusy = true
        local ok = pcall(callback)
        actionBusy = false
        if not ok then
            controller.Busy = false
            actions:SetButtonText(1, "Upgrade")
            actions:SetButtonText(2, "Sell")
            actions:SetDesc("Action failed. Try again.")
        end
    end
    actions = tab:ActionRow({
        Title = "Selected Tower Actions", Desc = "Select towers to upgrade or sell.",
        Buttons = {
            {Text = "Upgrade", Callback = function()
                return runAction(function()
                if destroyed or controller.Busy then return end
                clearConfirmation()
                updateView()
                if #controller.Selected == 0 then actions:SetDesc("Select at least one tower."); return end
                actions:SetButtonText(1, "Upgrading...")
                local report = controller:UpgradeSelected(selectedPath)
                actions:SetButtonText(1, "Upgrade")
                updateView()
                showReport("Upgrade", report)
                end)
            end},
            {Text = "Sell", Callback = function()
                return runAction(function()
                if destroyed or controller.Busy then return end
                updateView()
                if #controller.Selected == 0 then actions:SetDesc("Select at least one tower."); return end
                local signature = table.concat(controller.Selected, ",")
                if confirmation and confirmation.Signature == signature and now() <= confirmation.Expires then
                    local targets = confirmation.Keys
                    clearConfirmation()
                    actions:SetButtonText(2, "Selling...")
                    local report = controller:SellSelected(targets)
                    actions:SetButtonText(2, "Sell")
                    updateView()
                    showReport("Sell", report)
                else
                    confirmation = {Keys = controller:GetSelection(), Signature = signature, Expires = now() + 10}
                    actions:SetButtonText(2, "Confirm Sell")
                    actions:SetDesc("Sell " .. #controller.Selected .. " selected tower(s)? Click Confirm Sell.")
                end
                end)
            end}
        }
    })

    updateView = function()
        if destroyed then return end
        local items = controller:Refresh()
        local labels = {}
        for _, item in ipairs(items) do table.insert(labels, item.Name .. ":" .. item.Label) end
        local signature = table.concat(labels, "|")
        if signature ~= rowSignature then
            rowSignature = signature
            selector:Refresh(items)
        end
        if table.concat(selector:GetValue(), ",") ~= table.concat(controller.Selected, ",") then
            selector:SetValue(controller:GetSelection())
        end
        local choices = {}
        for _, key in ipairs(controller.Selected) do
            local plan = controller:GetUpgradeInfo(key)
            if plan.RequiresPath then
                for _, choice in ipairs(plan.Choices) do choices[choice.Id] = choice.Name end
            end
        end
        local ids = {}
        for id in pairs(choices) do table.insert(ids, id) end
        table.sort(ids)
        local names = {"Choose path"}
        pathNames = {}
        for _, id in ipairs(ids) do table.insert(names, choices[id]); pathNames[choices[id]] = id end
        local pathKey = table.concat(names, ",")
        if pathKey ~= pathSignature then
            pathSignature = pathKey
            pathDropdown:Refresh(names)
        end
        if not choices[selectedPath] then selectedPath = nil end
        pathDropdown:SetValue(selectedPath and choices[selectedPath] or "Choose path")
        pathDropdown:SetVisible(#ids > 0)
        if confirmation and (now() > confirmation.Expires
            or confirmation.Signature ~= table.concat(controller.Selected, ",")) then
            clearConfirmation()
            actions:SetDesc("Select towers to upgrade or sell.")
        end
        return items
    end
    controller.UpdateView = updateView
    controller.Selector = selector
    function controller:Destroy()
        destroyed = true
        if globals.MiscTowerControls == self then globals.MiscTowerControls = nil end
    end
    updateView()
    if context.AutoRefresh ~= false then
        task.spawn(function()
            local window = context.Window
            while not destroyed and window and window.Instance and window.Instance.Parent do
                task.wait(.5)
                updateView()
            end
            controller:Destroy()
        end)
    end
    return controller
end

return TowerControls
