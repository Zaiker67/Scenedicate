local players = game:GetService("Players")
local player = players.LocalPlayer

local VirtualInputManager = game:GetService("VirtualInputManager")
local replicatedStorage = game:GetService("ReplicatedStorage")
local muscleEvent = player:WaitForChild("muscleEvent")
local leaderstats = player:WaitForChild("leaderstats")
local rebirthsStat = leaderstats:WaitForChild("Rebirths")
local displayName = player.DisplayName
local virtualUser = game:GetService("VirtualUser")
local lighting = game:GetService("Lighting")

local library = loadstring(game:HttpGet("https://raw.githubusercontent.com/DEV-Code5yndicate/Graphical-User-Interface/refs/heads/main/NightFall-UI", true))()

local window = library:AddWindow("NightFall Clan | Private Script", {
	main_color = Color3.fromRGB(0, 0, 0),
	min_size = Vector2.new(430, 540),
	can_resize = false,
})

local function deleteAds()
	for _, portal in pairs(game:GetDescendants()) do
		if portal.Name == "RobloxForwardPortals" then
			portal:Destroy()
		end
	end
	if _G.ads then
		_G.ads:Disconnect()
	end

	_G.ads = game.DescendantAdded:Connect(function(descendant)
		if descendant.Name == "RobloxForwardPortals" then
			descendant:Destroy()
		end
	end)
end
deleteAds()

local rebirthTab = window:AddTab("   Fast Rebirth  ")

local function formatNumber(num)
    if num >= 1e15 then return string.format("%.2fQa", num/1e15) end
    if num >= 1e12 then return string.format("%.2fT", num/1e12) end
    if num >= 1e9 then return string.format("%.2fB", num/1e9) end
    if num >= 1e6 then return string.format("%.2fM", num/1e6) end
    if num >= 1e3 then return string.format("%.2fK", num/1e3) end
    return string.format("%.0f", num)
end

local isRunning = false
local startTime = 0
local totalElapsed = 0
local initialRebirths = rebirthsStat.Value
local lastPaceUpdate = 0

local serverLabel = rebirthTab:AddLabel("Statistics:")
serverLabel.TextSize = 20
local timeLabel = rebirthTab:AddLabel("0d 0h 0m 0s - Inactive")
local paceLabel = rebirthTab:AddLabel("Rebirth Pace: /Hour | /Day | /Week")
local averagePaceLabel = rebirthTab:AddLabel("Average Rebirth Pace: /Hour | /Day | /Week")

paceLabel.TextSize = 20
averagePaceLabel.TextSize = 20

timeLabel.TextSize = 20
timeLabel.TextColor3 = Color3.fromRGB(255, 50, 50)

local rebirthsStatsLabel = rebirthTab:AddLabel("Rebirths: "..formatNumber(rebirthsStat.Value).." | Gained: 0")
rebirthsStatsLabel.TextSize = 20

local lastRebirthTime = tick()
local lastRebirthValue = rebirthsStat.Value

local function updateRebirthsLabel()
    local gained = rebirthsStat.Value - initialRebirths
    rebirthsStatsLabel.Text = string.format("Rebirths: %s | Gained: %s", 
                                           formatNumber(rebirthsStat.Value),
                                           formatNumber(gained))
end

local function updateUI(forceUpdate)
    local currentTime = tick()
    local elapsed = isRunning and (currentTime - startTime + totalElapsed) or totalElapsed
    
    local days = math.floor(elapsed / 86400)
    local hours = math.floor((elapsed % 86400) / 3600)
    local minutes = math.floor((elapsed % 3600) / 60)
    local seconds = math.floor(elapsed % 60)
    
    local statusText = isRunning and "Rebirthing" or (elapsed > 0 and "Rebirthing Paused" or "Fast Reb Inactive")
    timeLabel.Text = string.format("%dd %dh %dm %ds - %s", days, hours, minutes, seconds, statusText)
    
    if isRunning then
        timeLabel.TextColor3 = Color3.fromRGB(50, 255, 50)
    elseif elapsed > 0 then
        timeLabel.TextColor3 = Color3.fromRGB(255, 165, 0)
    else
        timeLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
    end
end

local paceHistoryHour = {}
local paceHistoryDay = {}
local paceHistoryWeek = {}

local maxHistoryLength = 20

local rebirthCount = 0
local savedPaceHour = 0
local savedPaceDay = 0
local savedPaceWeek = 0
local savedAvgHour = 0
local savedAvgDay = 0
local savedAvgWeek = 0

local function calculatePaceOnRebirth()
    rebirthCount = rebirthCount + 1
    if rebirthCount < 2 then
        lastRebirthTime = tick()
        lastRebirthValue = rebirthsStat.Value
        return
    end

    if not isRunning then
        return
    end

    local now = tick()
    local gained = rebirthsStat.Value - lastRebirthValue

    if gained > 0 then
        local avgTimePerRebirth = (now - lastRebirthTime) / gained
        local paceHour = 3600 / avgTimePerRebirth
        local paceDay = 86400 / avgTimePerRebirth
        local paceWeek = 604800 / avgTimePerRebirth

        savedPaceHour = paceHour
        savedPaceDay = paceDay
        savedPaceWeek = paceWeek

        paceLabel.Text = string.format("Pace: %s / Hour | %s / Day | %s / Week",
            formatNumber(paceHour), formatNumber(paceDay), formatNumber(paceWeek))

        table.insert(paceHistoryHour, paceHour)
        table.insert(paceHistoryDay, paceDay)
        table.insert(paceHistoryWeek, paceWeek)

        if #paceHistoryHour > maxHistoryLength then
            table.remove(paceHistoryHour, 1)
            table.remove(paceHistoryDay, 1)
            table.remove(paceHistoryWeek, 1)
        end

        local function average(tbl)
            local sum = 0
            for _, v in ipairs(tbl) do
                sum = sum + v
            end
            return #tbl > 0 and (sum / #tbl) or 0
        end

        local avgHour = average(paceHistoryHour)
        local avgDay = average(paceHistoryDay)
        local avgWeek = average(paceHistoryWeek)

        savedAvgHour = avgHour
        savedAvgDay = avgDay
        savedAvgWeek = avgWeek

        averagePaceLabel.Text = string.format("Average Pace: %s / Hour | %s / Day | %s / Week",
            formatNumber(avgHour), formatNumber(avgDay), formatNumber(avgWeek))

        lastRebirthTime = now
        lastRebirthValue = rebirthsStat.Value
    end
end

rebirthsStat:GetPropertyChangedSignal("Value"):Connect(function()
    calculatePaceOnRebirth()
    updateRebirthsLabel()
end)

local REP_PETS = {
    "Swift Samurai",
    "Omega Overlord",
	"Inferno Drake",
}

local REBIRTH_PETS = {
    "Tribal Overlord",
    "Titanium Hydra",
	"Eclipse Devourer",
}

local function isInList(name, list)
    for _, targetName in ipairs(list) do
        if name == targetName then
            return true
        end
    end
    return false
end

local function managePets(petNames)
    local targetList = type(petNames) == "table" and petNames or { petNames }

    for _, folder in ipairs(player.petsFolder:GetChildren()) do
        if folder:IsA("Folder") then
            for _, pet in ipairs(folder:GetChildren()) do
                replicatedStorage.rEvents.equipPetEvent:FireServer("unequipPet", pet)
            end
        end
    end

    task.wait(0.08)

    for _, folder in ipairs(player.petsFolder:GetChildren()) do
        if folder:IsA("Folder") then
            for _, pet in ipairs(folder:GetChildren()) do
                if isInList(pet.Name, targetList) then
                    replicatedStorage.rEvents.equipPetEvent:FireServer("equipPet", pet)
                end
            end
        end
    end
end

local function doRebirth()
    local rebirths = rebirthsStat.Value
    local strengthTarget = 5000 + (rebirths * 2550)

    while isRunning and player.leaderstats.Strength.Value < strengthTarget do
        local reps = player.MembershipType == Enum.MembershipType.Premium and 12 or 20
        for _ = 1, reps do
            muscleEvent:FireServer("rep")
        end
        task.wait(0.02)
    end

    if isRunning and player.leaderstats.Strength.Value >= strengthTarget then
        managePets(REBIRTH_PETS)
        task.wait(0.15)

        local before = rebirthsStat.Value
        repeat
            replicatedStorage.rEvents.rebirthRemote:InvokeServer("rebirthRequest")
            task.wait(0.05)
        until rebirthsStat.Value > before or not isRunning
    end
end

local function fastRebirthLoop()
    while isRunning do
        managePets(REP_PETS)
        doRebirth()
        task.wait(0.25)
    end
end

rebirthTab:AddLabel("")
rebirthTab:AddLabel("Rebirthing:").TextSize = 20

rebirthTab:AddSwitch("Fast Rebirth", function(state)
    isRunning = state
    
    if state then
        startTime = tick()
        if savedPaceHour > 0 then
            paceLabel.Text = string.format("Pace: %s / Hour | %s / Day | %s / Week",
                formatNumber(savedPaceHour), formatNumber(savedPaceDay), formatNumber(savedPaceWeek))
            averagePaceLabel.Text = string.format("Average Pace: %s / Hour | %s / Day | %s / Week",
                formatNumber(savedAvgHour), formatNumber(savedAvgDay), formatNumber(savedAvgWeek))
        end
        task.spawn(fastRebirthLoop)
    else
        totalElapsed = totalElapsed + (tick() - startTime)
        updateUI(true)
    end
end)

task.spawn(function()
    while true do
        updateUI(false)
        task.wait(0.1)
    end
end)

local farmTab = window:AddTab("   Fast Farm  ")

local strengthStat = leaderstats:WaitForChild("Strength")
local durabilityStat = player:WaitForChild("Durability")

farmTab:AddLabel("Statistics:").TextSize = 20
local stopwatchLabel = farmTab:AddLabel("0d 0h 0m 0s - Fast Rep Inactive")
stopwatchLabel.TextSize = 20
stopwatchLabel.TextColor3 = Color3.fromRGB(255, 50, 50)

local projectedStrengthLabel = farmTab:AddLabel("Strength: /Hour | /Day | /Week")
projectedStrengthLabel.TextSize = 20
local averageStrengthLabel = farmTab:AddLabel("Average: /Hour | /Day | /Week")
averageStrengthLabel.TextSize = 20
farmTab:AddLabel("")
local projectedDurabilityLabel = farmTab:AddLabel("Dura: /Hour | /Day | /Week")
projectedDurabilityLabel.TextSize = 20
local averageDurabilityLabel = farmTab:AddLabel("Average: /Hour | /Day | /Week")
averageDurabilityLabel.TextSize = 20
farmTab:AddLabel("")

local strengthLabel = farmTab:AddLabel("Strength: " .. formatNumber(strengthStat.Value) .. " | Gained: 0")
strengthLabel.TextSize = 20
local durabilityLabel = farmTab:AddLabel("Durability: " .. formatNumber(durabilityStat.Value) .. " | Gained: 0")
durabilityLabel.TextSize = 20

local farmStartTime = 0
local pausedElapsedTime = 0
local lastPauseTime = 0

local runFastRep = false
local trackingStarted = false

local strengthHistory = {}
local durabilityHistory = {}
local calculationInterval = 10

local initialStrength = strengthStat.Value
local initialDurability = durabilityStat.Value

local savedStrengthPerHour = 0
local savedStrengthPerDay = 0
local savedStrengthPerWeek = 0
local savedDurabilityPerHour = 0
local savedDurabilityPerDay = 0
local savedDurabilityPerWeek = 0

local savedAvgStrengthPerHour = 0
local savedAvgStrengthPerDay = 0
local savedAvgStrengthPerWeek = 0
local savedAvgDurabilityPerHour = 0
local savedAvgDurabilityPerDay = 0
local savedAvgDurabilityPerWeek = 0

task.spawn(function()
    local lastCalcTime = tick()
    while true do
        local currentTime = tick()
        local currentStrength = strengthStat.Value
        local currentDurability = durabilityStat.Value

        strengthLabel.Text = "Strength: " .. formatNumber(currentStrength) .. " | Gained: " .. formatNumber(currentStrength - initialStrength)
        durabilityLabel.Text = "Durability: " .. formatNumber(currentDurability) .. " | Gained: " .. formatNumber(currentDurability - initialDurability)

        if runFastRep then
            if not trackingStarted then
                trackingStarted = true
                farmStartTime = currentTime
                strengthHistory = {}
                durabilityHistory = {}
                
                if savedStrengthPerHour > 0 then
                    projectedStrengthLabel.Text = "Strength: " .. formatNumber(savedStrengthPerHour) .. "/Hour | " .. formatNumber(savedStrengthPerDay) .. "/Day | " .. formatNumber(savedStrengthPerWeek) .. "/Week"
                    projectedDurabilityLabel.Text = "Dura: " .. formatNumber(savedDurabilityPerHour) .. "/Hour | " .. formatNumber(savedDurabilityPerDay) .. "/Day | " .. formatNumber(savedDurabilityPerWeek) .. "/Week"
                    averageStrengthLabel.Text = "Average: " .. formatNumber(savedAvgStrengthPerHour) .. "/Hour | " .. formatNumber(savedAvgStrengthPerDay) .. "/Day | " .. formatNumber(savedAvgStrengthPerWeek) .. "/Week"
                    averageDurabilityLabel.Text = "Average: " .. formatNumber(savedAvgDurabilityPerHour) .. "/Hour | " .. formatNumber(savedAvgDurabilityPerDay) .. "/Day | " .. formatNumber(savedAvgDurabilityPerWeek) .. "/Week"
                end
            end
            
            local elapsedTime = pausedElapsedTime + (currentTime - farmStartTime)
            local days = math.floor(elapsedTime / (24 * 3600))
            local hours = math.floor((elapsedTime % (24 * 3600)) / 3600)
            local minutes = math.floor((elapsedTime % 3600) / 60)
            local seconds = math.floor(elapsedTime % 60)
            stopwatchLabel.Text = string.format("%dd %dh %dm %ds - Farming", days, hours, minutes, seconds)
            stopwatchLabel.TextColor3 = Color3.fromRGB(50, 255, 50)

            table.insert(strengthHistory, {time = currentTime, value = currentStrength})
            table.insert(durabilityHistory, {time = currentTime, value = currentDurability})

            while #strengthHistory > 0 and currentTime - strengthHistory[1].time > calculationInterval do
                table.remove(strengthHistory, 1)
            end
            while #durabilityHistory > 0 and currentTime - durabilityHistory[1].time > calculationInterval do
                table.remove(durabilityHistory, 1)
            end

            if currentTime - lastCalcTime >= calculationInterval then
                lastCalcTime = currentTime

                if #strengthHistory >= 2 then
                    local strengthDelta = strengthHistory[#strengthHistory].value - strengthHistory[1].value
                    local strengthPerSecond = strengthDelta / calculationInterval
                    savedStrengthPerHour = strengthPerSecond * 3600
                    savedStrengthPerDay = strengthPerSecond * 86400
                    savedStrengthPerWeek = strengthPerSecond * 604800
                    projectedStrengthLabel.Text = "Strength: " .. formatNumber(savedStrengthPerHour) .. "/Hour | " .. formatNumber(savedStrengthPerDay) .. "/Day | " .. formatNumber(savedStrengthPerWeek) .. "/Week"
                end

                if #durabilityHistory >= 2 then
                    local durabilityDelta = durabilityHistory[#durabilityHistory].value - durabilityHistory[1].value
                    local durabilityPerSecond = durabilityDelta / calculationInterval
                    savedDurabilityPerHour = durabilityPerSecond * 3600
                    savedDurabilityPerDay = durabilityPerSecond * 86400
                    savedDurabilityPerWeek = durabilityPerSecond * 604800
                    projectedDurabilityLabel.Text = "Dura: " .. formatNumber(savedDurabilityPerHour) .. "/Hour | " .. formatNumber(savedDurabilityPerDay) .. "/Day | " .. formatNumber(savedDurabilityPerWeek) .. "/Week"
                end

                local totalElapsedFarm = pausedElapsedTime + (currentTime - farmStartTime)
                if totalElapsedFarm > 0 then
                    local avgStrengthPerSecond = (currentStrength - initialStrength) / totalElapsedFarm
                    savedAvgStrengthPerHour = avgStrengthPerSecond * 3600
                    savedAvgStrengthPerDay = avgStrengthPerSecond * 86400
                    savedAvgStrengthPerWeek = avgStrengthPerSecond * 604800
                    averageStrengthLabel.Text = "Average: " .. formatNumber(savedAvgStrengthPerHour) .. "/Hour | " .. formatNumber(savedAvgStrengthPerDay) .. "/Day | " .. formatNumber(savedAvgStrengthPerWeek) .. "/Week"

                    local avgDurabilityPerSecond = (currentDurability - initialDurability) / totalElapsedFarm
                    savedAvgDurabilityPerHour = avgDurabilityPerSecond * 3600
                    savedAvgDurabilityPerDay = avgDurabilityPerSecond * 86400
                    savedAvgDurabilityPerWeek = avgDurabilityPerSecond * 604800
                    averageDurabilityLabel.Text = "Average: " .. formatNumber(savedAvgDurabilityPerHour) .. "/Hour | " .. formatNumber(savedAvgDurabilityPerDay) .. "/Day | " .. formatNumber(savedAvgDurabilityPerWeek) .. "/Week"
                end
            end
        else
            if trackingStarted then
                trackingStarted = false
                pausedElapsedTime = pausedElapsedTime + (currentTime - farmStartTime)
                local days = math.floor(pausedElapsedTime / (24 * 3600))
                local hours = math.floor((pausedElapsedTime % (24 * 3600)) / 3600)
                local minutes = math.floor((pausedElapsedTime % 3600) / 60)
                local seconds = math.floor(pausedElapsedTime % 60)
                
                if pausedElapsedTime > 0 then
                    stopwatchLabel.Text = string.format("%dd %dh %dm %ds - Farming Paused", days, hours, minutes, seconds)
                    stopwatchLabel.TextColor3 = Color3.fromRGB(255, 165, 0)
                else
                    stopwatchLabel.Text = "0d 0h 0m 0s - Fast Rep Inactive"
                    stopwatchLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
                end

                strengthHistory = {}
                durabilityHistory = {}
            end
        end

        task.wait(0.05)
    end
end)

farmTab:AddLabel("")
farmTab:AddLabel("Fast Farm:").TextSize = 20
local farmRunning = false
local repSpeed = 350
local pingControl = true
local repThread = nil

local networkStats = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]

local function getCurrentPing()
    return networkStats:GetValue()
end

local function getAdaptiveSpeed(ping)
    if ping < 80 then
        return 500
    elseif ping < 150 then
        return 300
    elseif ping < 250 then
        return 100
    else
        return 50
    end
end

farmTab.AddTextBox(farmTab, "Recommended Speed: 20-40", function(inputText)
    local speedValue = tonumber(inputText)
    if speedValue then
        repSpeed = math.clamp(math.floor(speedValue), 1, 1000)
    end
end)

farmTab.AddSwitch(farmTab, "Controlled Speed", function(isEnabled)
    pingControl = isEnabled
end):Set(true)

local function startAutoRep()
    local lastPingUpdate = time()
    local currentPing = getCurrentPing()
    while farmRunning do
        if time() - lastPingUpdate > 0.5 then
            currentPing = getCurrentPing()
            lastPingUpdate = time()
        end
        local repsToFire = pingControl and getAdaptiveSpeed(currentPing) or repSpeed
        local delayBetweenBatches = math.clamp(currentPing / 2500, 0.001, 0.1)
        for repCount = 1, math.min(repsToFire, repSpeed) do
            muscleEvent:FireServer("rep")
            if repCount % 500 == 0 then
                task.wait(0)
            end
        end
        task.wait(delayBetweenBatches)
    end
end

farmTab.AddSwitch(farmTab, "Fast Rep", function(isEnabled)
    farmRunning = isEnabled
    if farmRunning then
        runFastRep = true
        repThread = task.spawn(startAutoRep)
    else
        runFastRep = false
        if repThread then
            task.cancel(repThread)
            repThread = nil
        end
    end
end)

local settingsTab = window:AddTab("     Misc     ")

settingsTab:AddLabel("------Misc 1------").TextSize = 27

local antiAFKSwitch = settingsTab:AddSwitch("Anti-AFK", function(state)
    if state then
        _G.afkGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))  
        _G.afkGui.Name = "AntiAFKGui"  
        _G.afkGui.ResetOnSpawn = false  

        local title = Instance.new("TextLabel", _G.afkGui)  
        title.Size = UDim2.new(0, 200, 0, 50)  
        title.Position = UDim2.new(0.5, -100, 0, -50)  
        title.Text = "ANTI AFK"  
        title.TextColor3 = Color3.fromRGB(50, 255, 50)  
        title.Font = Enum.Font.GothamBold  
        title.TextSize = 20  
        title.BackgroundTransparency = 1  
        title.TextTransparency = 1  

        local timer = Instance.new("TextLabel", _G.afkGui)  
        timer.Size = UDim2.new(0, 200, 0, 30)  
        timer.Position = UDim2.new(0.5, -100, 0, -20)  
        timer.Text = "00:00:00"  
        timer.TextColor3 = Color3.fromRGB(255, 255, 255)  
        timer.Font = Enum.Font.GothamBold  
        timer.TextSize = 18  
        timer.BackgroundTransparency = 1  
        timer.TextTransparency = 1  

        local afkStartTime = tick()  

        task.spawn(function()  
            while _G.afkGui and _G.afkGui.Parent do  
                local elapsed = tick() - afkStartTime  
                local h = math.floor(elapsed / 3600)  
                local m = math.floor((elapsed % 3600) / 60)  
                local s = math.floor(elapsed % 60)  
                timer.Text = string.format("%02d:%02d:%02d", h, m, s)  
                task.wait(1)  
            end  
        end)  

        task.spawn(function()  
            while _G.afkGui and _G.afkGui.Parent do  
                for i = 0, 1, 0.02 do  
                    title.TextTransparency = 1 - i  
                    timer.TextTransparency = 1 - i  
                    task.wait(0.015)  
                end  
                task.wait(1.5)  
                for i = 0, 1, 0.02 do  
                    title.TextTransparency = i  
                    timer.TextTransparency = i  
                    task.wait(0.015)  
                end  
                task.wait(1)  
            end  
        end)  

        _G.afkConnection = player.Idled:Connect(function()  
            virtualUser:CaptureController()
            virtualUser:Button2Down(Vector2.new(), workspace.CurrentCamera.CFrame)  
            task.wait(1)  
            virtualUser:Button2Up(Vector2.new(), workspace.CurrentCamera.CFrame)  
        end)  
    else  
        if _G.afkConnection then  
            _G.afkConnection:Disconnect()  
            _G.afkConnection = nil  
        end  
        if _G.afkGui then  
            _G.afkGui:Destroy()  
            _G.afkGui = nil  
        end  
    end
end):Set(true)

local antiKnockbackSwitch = settingsTab:AddSwitch("Anti Knockback", function(Value)
    local character = player.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return
    end

    if Value then
        if not rootPart:FindFirstChild("AntiKnockbackVelocity") then
            local bodyVelocity = Instance.new("BodyVelocity")
            bodyVelocity.Name = "AntiKnockbackVelocity"
            bodyVelocity.MaxForce = Vector3.new(100000, 0, 100000)
            bodyVelocity.Velocity = Vector3.new(0, 0, 0)
            bodyVelocity.P = 1250
            bodyVelocity.Parent = rootPart
        end
    else
        local existingVelocity = rootPart:FindFirstChild("AntiKnockbackVelocity")
        if existingVelocity then
            existingVelocity:Destroy()
        end
    end
end):Set(true)

local posLocked = false
local lockedPosition = nil

local function lockPosition()
	if not posLocked or not lockedPosition then
		return
	end

	local currentCharacter = player.Character
	if not currentCharacter then
		return
	end

	local rootPart = currentCharacter:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		return
	end

	local existingPosition = rootPart:FindFirstChild("PositionLocker")

	if existingPosition then
		existingPosition.Position = lockedPosition
	else
		local bodyPosition = Instance.new("BodyPosition")
		bodyPosition.Name = "PositionLocker"
		bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bodyPosition.Position = lockedPosition
		bodyPosition.P