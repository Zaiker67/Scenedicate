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

local library = loadstring(game:HttpGet("https://codeberg.org/PRUEBACUENTAZEUS/GUI-libraries/raw/branch/main/M1887-Paid.lua", true))()

local window = library:AddWindow("NightFall Clan | Private Script", {
	main_color = Color3.fromRGB(0, 0, 0),
	min_size = Vector2.new(430, 540),
	can_resize = false,
})

player.Idled:Connect(function()
	virtualUser:CaptureController()
	virtualUser:ClickButton2(Vector2.new())
end)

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

paceLabel.TextSize = 15
averagePaceLabel.TextSize = 15

timeLabel.TextSize = 15
timeLabel.TextColor3 = Color3.fromRGB(255, 50, 50)

local rebirthsStatsLabel = rebirthTab:AddLabel("Rebirths: "..formatNumber(rebirthsStat.Value).." | Gained: 0")
rebirthsStatsLabel.TextSize = 15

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

    -- I-unequip muna ang lahat ng kasalukuyang naka-equip na pets
    for _, folder in ipairs(player.petsFolder:GetChildren()) do
        if folder:IsA("Folder") then
            for _, pet in ipairs(folder:GetChildren()) do
                replicatedStorage.rEvents.equipPetEvent:FireServer("unequipPet", pet)
            end
        end
    end

    task.wait(0.08)

    -- I-equip ang lahat ng tumutugmang pets mula sa kahit anong folder sa petsFolder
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
stopwatchLabel.TextSize = 15
stopwatchLabel.TextColor3 = Color3.fromRGB(255, 50, 50)

local projectedStrengthLabel = farmTab:AddLabel("Strength: /Hour | /Day | /Week")
projectedStrengthLabel.TextSize = 15
local averageStrengthLabel = farmTab:AddLabel("Average: /Hour | /Day | /Week")
averageStrengthLabel.TextSize = 15
farmTab:AddLabel("")
local projectedDurabilityLabel = farmTab:AddLabel("Dura: /Hour | /Day | /Week")
projectedDurabilityLabel.TextSize = 15
local averageDurabilityLabel = farmTab:AddLabel("Average: /Hour | /Day | /Week")
averageDurabilityLabel.TextSize = 15
farmTab:AddLabel("")

local strengthLabel = farmTab:AddLabel("Strength: " .. formatNumber(strengthStat.Value) .. " | Gained: 0")
strengthLabel.TextSize = 15
local durabilityLabel = farmTab:AddLabel("Durability: " .. formatNumber(durabilityStat.Value) .. " | Gained: 0")
durabilityLabel.TextSize = 15

local startTime = 0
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
                startTime = currentTime
                strengthHistory = {}
                durabilityHistory = {}
                
                if savedStrengthPerHour > 0 then
                    projectedStrengthLabel.Text = "Strength: " .. formatNumber(savedStrengthPerHour) .. "/Hour | " .. formatNumber(savedStrengthPerDay) .. "/Day | " .. formatNumber(savedStrengthPerWeek) .. "/Week"
                    projectedDurabilityLabel.Text = "Dura: " .. formatNumber(savedDurabilityPerHour) .. "/Hour | " .. formatNumber(savedDurabilityPerDay) .. "/Day | " .. formatNumber(savedDurabilityPerWeek) .. "/Week"
                    averageStrengthLabel.Text = "Average: " .. formatNumber(savedAvgStrengthPerHour) .. "/Hour | " .. formatNumber(savedAvgStrengthPerDay) .. "/Day | " .. formatNumber(savedAvgStrengthPerWeek) .. "/Week"
                    averageDurabilityLabel.Text = "Average: " .. formatNumber(savedAvgDurabilityPerHour) .. "/Hour | " .. formatNumber(savedAvgDurabilityPerDay) .. "/Day | " .. formatNumber(savedAvgDurabilityPerWeek) .. "/Week"
                end
            end
            
            local elapsedTime = pausedElapsedTime + (currentTime - startTime)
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

                local totalElapsed = pausedElapsedTime + (currentTime - startTime)
                if totalElapsed > 0 then
                    local avgStrengthPerSecond = (currentStrength - initialStrength) / totalElapsed
                    savedAvgStrengthPerHour = avgStrengthPerSecond * 3600
                    savedAvgStrengthPerDay = avgStrengthPerSecond * 86400
                    savedAvgStrengthPerWeek = avgStrengthPerSecond * 604800
                    averageStrengthLabel.Text = "Average: " .. formatNumber(savedAvgStrengthPerHour) .. "/Hour | " .. formatNumber(savedAvgStrengthPerDay) .. "/Day | " .. formatNumber(savedAvgStrengthPerWeek) .. "/Week"

                    local avgDurabilityPerSecond = (currentDurability - initialDurability) / totalElapsed
                    savedAvgDurabilityPerHour = avgDurabilityPerSecond * 3600
                    savedAvgDurabilityPerDay = avgDurabilityPerSecond * 86400
                    savedAvgDurabilityPerWeek = avgDurabilityPerSecond * 604800
                    averageDurabilityLabel.Text = "Average: " .. formatNumber(savedAvgDurabilityPerHour) .. "/Hour | " .. formatNumber(savedAvgDurabilityPerDay) .. "/Day | " .. formatNumber(savedAvgDurabilityPerWeek) .. "/Week"
                end
            end
        else
            if trackingStarted then
                trackingStarted = false
                pausedElapsedTime = pausedElapsedTime + (currentTime - startTime)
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
        task.spawn(startAutoRep)
    else 
        runFastRep = false
        task.cancel(startAutoRep)
    end
end)

local settingsTab = window:AddTab("     Misc     ")

settingsTab:AddLabel("------Misc 1------").TextSize = 27

local antiAFKSwitch = settingsTab:AddSwitch("Anti-AFK", function(state)
if state then
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

_G.afkGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))  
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

	local startTime = tick()  

	task.spawn(function()  
		while _G.afkGui and _G.afkGui.Parent do  
			local elapsed = tick() - startTime  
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

	_G.afkConnection = Players.LocalPlayer.Idled:Connect(function()  
		VirtualUser:Button2Down(Vector2.new(), workspace.CurrentCamera.CFrame)  
		task.wait(1)  
		VirtualUser:Button2Up(Vector2.new(), workspace.CurrentCamera.CFrame)  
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
    if Value then
        local playerName = game.Players.LocalPlayer.Name
        local rootPart = game.Workspace:FindFirstChild(playerName):FindFirstChild("HumanoidRootPart")
        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(100000, 0, 100000)
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.P = 1250
        bodyVelocity.Parent = rootPart
    else
        local playerName = game.Players.LocalPlayer.Name
        local rootPart = game.Workspace:FindFirstChild(playerName):FindFirstChild("HumanoidRootPart")
        local existingVelocity = rootPart:FindFirstChild("BodyVelocity")
        if existingVelocity and existingVelocity.MaxForce == Vector3.new(100000, 0, 100000) then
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
		bodyPosition.P = 100000
		bodyPosition.Parent = rootPart
	end
end

local function unlockPosition()
	local currentCharacter = player.Character
	if currentCharacter then
		local rootPart = currentCharacter:FindFirstChild("HumanoidRootPart")
		if rootPart then
			local existingPosition = rootPart:FindFirstChild("PositionLocker")
			if existingPosition then
				existingPosition:Destroy()
			end
		end
	end
	lockedPosition = nil
end

local lockPositionSwitch = settingsTab:AddSwitch("Lock Position", function(bool)
	posLocked = bool

	if bool then
		local currentRootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if currentRootPart then
			lockedPosition = currentRootPart.Position
		end
		lockPosition()
	else
		unlockPosition()
	end
end)

player.CharacterAdded:Connect(function(newCharacter)
	local rootPart = newCharacter:WaitForChild("HumanoidRootPart", 5)
	if posLocked and rootPart then
		lockedPosition = rootPart.Position
		lockPosition()
	end
end)

task.spawn(function()
	while true do
		if posLocked then
			lockPosition()
		end
		task.wait(0.1)
	end
end)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local autoLiftEnabled = false

----------------------------------------------------------------------
-- Script Toggles & Execution
----------------------------------------------------------------------

-- Free Auto Lift Toggle
settingsTab:AddSwitch("Auto Lift Gamepass", function(state)
    autoLiftEnabled = state
    localPlayer:SetAttribute("AutoLiftEnabled", autoLiftEnabled)
    
    pcall(function()
        local autoLiftRemote = ReplicatedStorage:FindFirstChild("rEvents") and ReplicatedStorage.rEvents:FindFirstChild("autoLiftEvent")
        if autoLiftRemote then
            autoLiftRemote:FireServer(autoLiftEnabled)
        end
    end)
end)

local blockRebirths = false
local namecallHook

namecallHook = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
	if blockRebirths and not checkcaller() and typeof(self) == "Instance" and self.Name == "rebirthRemote" then
		local method = getnamecallmethod()
		if method == "FireServer" or method == "InvokeServer" then
			local args = { ... }
			if args[1] == "rebirthRequest" then
				return nil
			end
		end
	end

	return namecallHook(self, ...)
end))

settingsTab:AddSwitch("Block Rebirths", function(state)
	blockRebirths = state
end)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local tradingEvent = ReplicatedStorage:WaitForChild("rEvents"):WaitForChild("tradingEvent")

settingsTab:AddSwitch("Block Trades", function(state)
	if state then
		tradingEvent:FireServer("disableTrading")
	else
		tradingEvent:FireServer("enableTrading")
	end
end)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local blockedFrames = {
	"strengthFrame",
	"durabilityFrame",
	"agilityFrame",
	"evilKarmaFrame",
	"goodKarmaFrame",
}

local blockedSet = {}
for _, name in ipairs(blockedFrames) do
	blockedSet[name] = true
end

local activeConnections = {}
local watchedGuis = {}

local function clearConnections()
	for _, conn in ipairs(activeConnections) do
		if conn and conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(activeConnections)
	table.clear(watchedGuis)
end

local function bindGuiObject(guiObj)
	if not guiObj:IsA("GuiObject") or not blockedSet[guiObj.Name] then
		return
	end
	if watchedGuis[guiObj] then
		return
	end
	watchedGuis[guiObj] = true

	guiObj.Visible = false

	-- Re-hide immediately if a game LocalScript sets Visible back to true
	local propConn = guiObj:GetPropertyChangedSignal("Visible"):Connect(function()
		if guiObj.Visible == true then
			guiObj.Visible = false
		end
	end)
	table.insert(activeConnections, propConn)
end

local function scanContainer(root)
	for _, obj in ipairs(root:GetDescendants()) do
		bindGuiObject(obj)
	end

	local addedConn = root.DescendantAdded:Connect(function(descendant)
		bindGuiObject(descendant)
	end)
	table.insert(activeConnections, addedConn)
end

local function setBlockedFramesVisible(isVisible)
	for guiObj in pairs(watchedGuis) do
		if guiObj and guiObj.Parent then
			guiObj.Visible = isVisible
		end
	end
end

local frameSwitch = settingsTab:AddSwitch("Hide All Frames (Fixed)", function(bool)
	clearConnections()

	if bool then
		-- Scan PlayerGui (and ReplicatedStorage as a fallback if templates live there)
		scanContainer(playerGui)
		scanContainer(ReplicatedStorage)
		setBlockedFramesVisible(false)
	else
		-- Restore visibility for tracked frames and re-scan once if needed
		for _, obj in ipairs(playerGui:GetDescendants()) do
			if obj:IsA("GuiObject") and blockedSet[obj.Name] then
				obj.Visible = true
			end
		end
	end
end)

frameSwitch:Set(false)

local lighting = game:GetService("Lighting")

-- Tabla para registrar los tiempos disponibles
local timeOptions = {
    "Morning",
    "Noon",
    "Afternoon",
    "Sunset",
    "Night",
    "Midnight",
    "Dawn",
    "Early Morning"
}

-- Dropdown
timeDropdown = settingsTab:AddDropdown("Time Changer", function(selection)
    -- Reset antes de aplicar
    lighting.Brightness = 2
    lighting.FogEnd = 100000
    lighting.Ambient = Color3.fromRGB(127,127,127)

    if selection == "Morning" then
        lighting.ClockTime = 6
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(200, 200, 255)
    elseif selection == "Noon" then
        lighting.ClockTime = 12
        lighting.Brightness = 3
        lighting.Ambient = Color3.fromRGB(255, 255, 255)
    elseif selection == "Afternoon" then
        lighting.ClockTime = 16
        lighting.Brightness = 2.5
        lighting.Ambient = Color3.fromRGB(255, 220, 180)
    elseif selection == "Sunset" then
        lighting.ClockTime = 18
        lighting.Brightness = 2
        lighting.Ambient = Color3.fromRGB(255, 150, 100)
        lighting.FogEnd = 500
    elseif selection == "Nigth" then
        lighting.ClockTime = 20
        lighting.Brightness = 1.5
        lighting.Ambient = Color3.fromRGB(100, 100, 150)
        lighting.FogEnd = 800
    elseif selection == "Midnight" then
        lighting.ClockTime = 0
        lighting.Brightness = 1
        lighting.Ambient = Color3.fromRGB(50, 50, 100)
        lighting.FogEnd = 400
    elseif selection == "Dawn" then
        lighting.ClockTime = 4
        lighting.Brightness = 1.8
        lighting.Ambient = Color3.fromRGB(180, 180, 220)
    elseif selection == "Early Morning" then
        lighting.ClockTime = 2
        lighting.Brightness = 1.2
        lighting.Ambient = Color3.fromRGB(100, 120, 180)
    end
end)

-- Agregar opciones al dropdown dinÃ¡micamente
for _, option in ipairs(timeOptions) do
    timeDropdown:Add(option)
end
    
local PlayerData = {
    Backpack = player:WaitForChild("Backpack")
}

settingsTab:AddLabel("------Misc 2------").TextSize = 27

local ProteinEggLabel = settingsTab:AddLabel("Protein Eggs Owned: 0")
ProteinEggLabel.TextSize = 20

task.spawn(function()
	while true do
		local proteinEggCount = 0
		local tropicalShakeCount = 0
		if PlayerData.Backpack then
			for _, item in ipairs(PlayerData.Backpack:GetChildren()) do
				if item.Name == "Protein Egg" then proteinEggCount = proteinEggCount + 1
				elseif item.Name == "Tropical Shake" then tropicalShakeCount = tropicalShakeCount + 1 end
			end
		end
		ProteinEggLabel.Text = "Protein Eggs: " .. proteinEggCount
		task.wait(7.5)
	end
end)

local ProteinEggBoostLabel = settingsTab:AddLabel("Protein Egg Boost: 00:00")
ProteinEggBoostLabel.TextSize = 20

local function formatTime(seconds)
    local m = math.floor(seconds / 60)
    local s = seconds % 60
    return string.format("%02d:%02d", m, s)
end

task.spawn(function()
    while true do
        local boostTimersFolder = game.Players.LocalPlayer:FindFirstChild("boostTimersFolder")
        if boostTimersFolder then
            local boost = boostTimersFolder:FindFirstChild("Protein Egg")
            if boost and boost:IsA("IntValue") then
                local seconds = boost.Value
                ProteinEggBoostLabel.Text = "Protein Egg Timer: " .. formatTime(seconds)
            else
                ProteinEggBoostLabel.Text = "Protein Egg Timer: 00:00"
            end
        else
            ProteinEggBoostLabel.Text = "Protein Egg Timer: 00:00"
        end
        task.wait(0.5)
    end
end)

local function useEggs()
    local boost = game.Players.LocalPlayer.boostTimersFolder:FindFirstChild("Protein Egg")
    if boost and boost:IsA("IntValue") then
        local seconds = boost.Value
        if seconds >= 5 then
            return
        end
    end
    
    local tool = player.Character:FindFirstChild("Protein Egg") or player.Backpack:FindFirstChild("Protein Egg")
    if tool then
        muscleEvent:FireServer("proteinEgg", tool)
    end
end

local running1 = false

task.spawn(function()
    while true do
        if running1 then
            useEggs()
            task.wait(1800)
        else
            task.wait(1)
        end
    end
end)

local autoEggSwitch = settingsTab:AddSwitch("Auto Egg", function(state)
    running1 = state
    if state then
        useEggs()
    end
end)

local function useShakes()
    local tool = player.Character:FindFirstChild("Tropical Shake") or player.Backpack:FindFirstChild("Tropical Shake")
    if tool then
        muscleEvent:FireServer("tropicalShake", tool)
    end
end

local running2 = false

task.spawn(function()
    while true do
        if running2 then
            useShakes()
            task.wait(450)
        else
            task.wait(1)
        end
    end
end)

local autoShakeSwitch = settingsTab:AddSwitch("Auto Shake", function(state)
    running2 = state
    if state then
        useShakes()
    end
end)

settingsTab.spinFortuneWheel = function()
    settingsTab.spinResult = table.pack(pcall(function()
        return game:GetService("ReplicatedStorage").rEvents.openFortuneWheelRemote:InvokeServer(
            "openFortuneWheel",
            "Fortune Wheel"
        )
    end))
end

local spinWheelSwitch = settingsTab:AddSwitch("Spin Fortune Wheel", function(bool)
    _G.AutoSpinWheel = bool
    
    if bool then
        task.spawn(function()
            settingsTab.rspin = game:GetService("ReplicatedStorage").rEvents.openFortuneWheelRemote
            settingsTab.chances = game:GetService("ReplicatedStorage").shared.catalogs.fortuneWheelChances["Fortune Wheel"]
            
            while _G.AutoSpinWheel do
                settingsTab.rspin:InvokeServer("openFortuneWheel", settingsTab.chances)
                task.wait(1)
            end
        end)
    end
end)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MAX_EQUIP_SLOTS = 12
local equipRunId = 0

local statPetDropdown = settingsTab:AddDropdown("Perk Pet Equip", function(text)
	if type(text) ~= "string" or text == "" then
		return
	end

	equipRunId += 1
	local currentRun = equipRunId

	local localPlayer = Players.LocalPlayer
	local petsFolder = localPlayer and localPlayer:FindFirstChild("petsFolder")
	local rEvents = ReplicatedStorage:FindFirstChild("rEvents")
	local equipPetEvent = rEvents and rEvents:FindFirstChild("equipPetEvent")

	if not petsFolder or not equipPetEvent then
		return
	end

	-- Unequip currently owned pets across all pet subfolders
	for _, folder in ipairs(petsFolder:GetChildren()) do
		if equipRunId ~= currentRun then
			return
		end
		if folder:IsA("Folder") then
			for _, pet in ipairs(folder:GetChildren()) do
				equipPetEvent:FireServer("unequipPet", pet)
			end
		end
	end

	task.wait(0.2)
	if equipRunId ~= currentRun then
		return
	end

	-- Collect matching pets across all subfolders (not just Unique)
	local petsToEquip = {}
	for _, folder in ipairs(petsFolder:GetChildren()) do
		if folder:IsA("Folder") then
			for _, pet in ipairs(folder:GetChildren()) do
				if pet.Name == text then
					table.insert(petsToEquip, pet)
				end
			end
		end
	end

	-- Equip up to MAX_EQUIP_SLOTS matching pets
	local countToEquip = math.min(MAX_EQUIP_SLOTS, #petsToEquip)
	for i = 1, countToEquip do
		if equipRunId ~= currentRun then
			return
		end
		equipPetEvent:FireServer("equipPet", petsToEquip[i])
		task.wait(0.1)
	end
end)

statPetDropdown:Add("Swift Samurai")
statPetDropdown:Add("Omega Overlord")
statPetDropdown:Add("Inferno Drake")
statPetDropdown:Add("Titanium Hydra")
statPetDropdown:Add("Eclipse Devourer")
statPetDropdown:Add("Tribal Overlord")

local settings2Tab = window:AddTab("   MiscV2   ")

settings2Tab:AddLabel("Machines").TextSize = 20

local char = player.Character or player.CharacterAdded:wait()
local hrp = char:WaitForChild("HumanoidRootPart")

settings2Tab:AddButton("Zero Degrees Bar Lift 1",function()
    hrp.CFrame = CFrame.new(-5374.87, 43.50, 10321.76)
    task.wait(0.2)
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    task.wait(0.05)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end)

settings2Tab:AddButton("Zero Degrees Squat 1",function()
    hrp.CFrame = CFrame.new(-5304.28, 43.50, 11121.20)
    task.wait(0.2)
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    task.wait(0.05)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end)

settings2Tab:AddButton("Zero Degrees Squat 2",function()
    hrp.CFrame = CFrame.new(-5099.28, 43.50, 11096.20)
    task.wait(0.2)
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    task.wait(0.05)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end)

settings2Tab:AddLabel("")

settings2Tab:AddLabel("Auto Equip Best Rep Pets").TextSize = 20

function unequipPets()
    for _, folder in pairs(lp.player.petsFolder:GetChildren()) do
        if folder:IsA("Folder") then
            for _, pet in pairs(folder:GetChildren()) do
                services.replicatedstorage.rEvents.equipPetEvent:FireServer("unequipPet", pet)
            end
        end
    end
    task.wait(0.1)
end

function equipPetsByName(name)
    unequipPets()
    task.wait(0.01)
    for _, pet in pairs(lp.player.petsFolder.Unique:GetChildren()) do
        if pet.Name == name then
            services.replicatedstorage.rEvents.equipPetEvent:FireServer("equipPet", pet)
        end
    end
end

settings2Tab:AddButton("Equip Best Rep Pets", function()
    equipBestFarmingPets()
end)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local localPlayer = Players.LocalPlayer
local equipPetEvent = ReplicatedStorage:WaitForChild("rEvents"):WaitForChild("equipPetEvent")

local function getPetsFolder()
	if not localPlayer then
		return nil
	end
	return localPlayer:FindFirstChild("petsFolder")
end

local function isPetEquipped(pet)
	if pet:GetAttribute("Equipped") == true or pet:GetAttribute("IsEquipped") == true then
		return true
	end
	local equippedVal = pet:FindFirstChild("Equipped") or pet:FindFirstChild("IsEquipped")
	if equippedVal and equippedVal:IsA("BoolValue") then
		return equippedVal.Value
	end
	-- If your game doesn't expose an equipped state on the pet instance, return true
	-- so unequipPets() still fires for every pet as before.
	return true
end

local function buildNameSet(names)
	local nameSet = {}
	if type(names) == "string" and names ~= "" then
		nameSet[names] = true
		return nameSet
	elseif type(names) == "table" then
		for _, petName in ipairs(names) do
			if type(petName) == "string" and petName ~= "" then
				nameSet[petName] = true
			end
		end
	end
	return nameSet
end

function unequipPets()
	local petsFolder = getPetsFolder()
	if not petsFolder then
		return
	end

	for _, folder in ipairs(petsFolder:GetChildren()) do
		if folder:IsA("Folder") then
			for _, pet in ipairs(folder:GetChildren()) do
				if isPetEquipped(pet) then
					equipPetEvent:FireServer("unequipPet", pet)
				end
			end
		end
	end

	task.wait(0.1)
end

function equipPetsByName(names)
	local targetNames = buildNameSet(names)
	if next(targetNames) == nil then
		return
	end

	local petsFolder = getPetsFolder()
	if not petsFolder then
		return
	end

	unequipPets()
	task.wait(0.05)

	for _, folder in ipairs(petsFolder:GetChildren()) do
		if folder:IsA("Folder") then
			for _, pet in ipairs(folder:GetChildren()) do
				if targetNames[pet.Name] then
					equipPetEvent:FireServer("equipPet", pet)
				end
			end
		end
	end
end

function equipBestFarmingPets()
	equipPetsByName({
		"Swift Samurai",
		"Omega Overlord",
	})
end

settings2Tab:AddButton("Equip Best Rep Pets", function()
	equipBestFarmingPets()
end)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local equipPetEvent = (services and services.replicatedstorage and services.replicatedstorage.rEvents and services.replicatedstorage.rEvents.equipPetEvent)
    or ReplicatedStorage:WaitForChild("rEvents"):WaitForChild("equipPetEvent")

local function getPetsFolder()
    if not LocalPlayer then
        return nil
    end
    return LocalPlayer:FindFirstChild("petsFolder")
end

local function isPetEquipped(pet)
    if pet:GetAttribute("Equipped") == true or pet:GetAttribute("IsEquipped") == true then
        return true
    end
    local equippedVal = pet:FindFirstChild("Equipped") or pet:FindFirstChild("IsEquipped")
    if equippedVal and equippedVal:IsA("BoolValue") then
        return equippedVal.Value
    end
    return false
end

function unequipPets()
    local petsFolder = getPetsFolder()
    if not petsFolder then
        return
    end

    for _, folder in ipairs(petsFolder:GetChildren()) do
        if folder:IsA("Folder") then
            for _, pet in ipairs(folder:GetChildren()) do
                if isPetEquipped(pet) then
                    equipPetEvent:FireServer("unequipPet", pet)
                end
            end
        end
    end

    task.wait(0.1)
end

function equipPetsByName(names)
    local targetNames = {}
    if type(names) == "string" and names ~= "" then
        targetNames[names] = true
    elseif type(names) == "table" then
        for _, name in ipairs(names) do
            if type(name) == "string" and name ~= "" then
                targetNames[name] = true
            end
        end
    else
        return
    end

    local petsFolder = getPetsFolder()
    if not petsFolder then
        return
    end

    unequipPets()
    task.wait(0.05)

    for _, folder in ipairs(petsFolder:GetChildren()) do
        if folder:IsA("Folder") then
            for _, pet in ipairs(folder:GetChildren()) do
                if targetNames[pet.Name] then
                    equipPetEvent:FireServer("equipPet", pet)
                end
            end
        end
    end
end

function equipBestRebirthPets()
    equipPetsByName({
        "Tribal Overlord",
        "Titanium Hydra",
    })
end

settings2Tab:AddButton("Equip Best Rebirth Pets", function()
    equipBestRebirthPets()
end)

settings2Tab:AddLabel("")

settings2Tab:AddLabel("Important Things").TextSize = 20

settings2Tab:AddButton("Anti Lag", function()
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled = false
        end
    end
 
    local lighting = game:GetService("Lighting")
    lighting.GlobalShadows = false
    lighting.FogEnd = 9e9
    lighting.Brightness = 0
 
    settings().Rendering.QualityLevel = 1
 
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("Decal") or v:IsA("Texture") then
            v.Transparency = 1
        elseif v:IsA("BasePart") and not v:IsA("MeshPart") then
            v.Material = Enum.Material.SmoothPlastic
            if v.Parent and (v.Parent:FindFirstChild("Humanoid") or v.Parent.Parent:FindFirstChild("Humanoid")) then
            else
                v.Reflectance = 0
            end
        end
    end
 
    for _, v in pairs(lighting:GetChildren()) do
        if v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") or v:IsA("DepthOfFieldEffect") then
            v.Enabled = false
        end
    end
 
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Anti Lag!",
        Text = "Anti Lag Applied!",
        Duration = 5
    })
end)

settings2Tab:AddButton("Full Optimizer", function()
    local player = game.Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local lighting = game:GetService("Lighting")

    for _, gui in pairs(playerGui:GetChildren()) do
        if gui:IsA("ScreenGui") then
            gui:Destroy()
        end
    end

    local function darkenSky()
        for _, v in pairs(lighting:GetChildren()) do
            if v:IsA("Sky") then
                v:Destroy()
            end
        end

        local darkSky = Instance.new("Sky")
        darkSky.Name = "DarkSky"
        darkSky.SkyboxBk = "rbxassetid://0"
        darkSky.SkyboxDn = "rbxassetid://0"
        darkSky.SkyboxFt = "rbxassetid://0"
        darkSky.SkyboxLf = "rbxassetid://0"
        darkSky.SkyboxRt = "rbxassetid://0"
        darkSky.SkyboxUp = "rbxassetid://0"
        darkSky.Parent = lighting

        lighting.Brightness = 0
        lighting.ClockTime = 0
        lighting.TimeOfDay = "00:00:00"
        lighting.OutdoorAmbient = Color3.new(0, 0, 0)
        lighting.Ambient = Color3.new(0, 0, 0)
        lighting.FogColor = Color3.new(0, 0, 0)
        lighting.FogEnd = 100

        task.spawn(function()
            while true do
                wait(5)
                if not lighting:FindFirstChild("DarkSky") then
                    darkSky:Clone().Parent = lighting
                end
                lighting.Brightness = 0
                lighting.ClockTime = 0
                lighting.OutdoorAmbient = Color3.new(0, 0, 0)
                lighting.Ambient = Color3.new(0, 0, 0)
                lighting.FogColor = Color3.new(0, 0, 0)
                lighting.FogEnd = 100
            end
        end)
    end

    local function removeParticleEffects()
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") then
                obj:Destroy()
            end
        end
    end

    local function removeLightSources()
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
                obj:Destroy()
            end
        end
    end

    removeParticleEffects()
    removeLightSources()
    darkenSky()
end)

local infoTab = window:AddTab("  Credits  ")
infoTab:Show()
-- [[ DESIGN SETTINGS ]]
local function createSeparator()
    infoTab:AddLabel("━━━━━━━━━━━━━━━━━━━━━━━━━━")
end

infoTab:AddLabel("Only NF Clan can access this script").TextSize = 18
createSeparator()

-- [[ DEV CREDITS WITH RAINBOW EFFECT ]]
local devLabel = infoTab:AddLabel("Owner: SherylJesslyn")
devLabel.TextSize = 20

-- Rainbow Script for Owner Label
task.spawn(function()
    while task.wait() do
        local hue = tick() % 5 / 5 -- Bilis ng rainbow (5 seconds cycle)
        devLabel.TextColor3 = Color3.fromHSV(hue, 0.8, 1)
    end
end)

-- [[ DEV CREDITS WITH RAINBOW EFFECT ]]
local devLabel = infoTab:AddLabel("MainLeader: NF_eyuns")
devLabel.TextSize = 20
createSeparator()

-- Rainbow Script for Owner Label
task.spawn(function()
    while task.wait() do
        local hue = tick() % 5 / 5 -- Bilis ng rainbow (5 seconds cycle)
        devLabel.TextColor3 = Color3.fromHSV(hue, 0.8, 1)
    end
end)

infoTab:AddLabel("My TikTok Account: its_jesslyn 🫶").TextSize = 15
createSeparator()

-- [[ TIKTOK SECTION ]]
infoTab:AddLabel("MY OFFICIAL TIKTOK ACCOUNT")
local tiktokBtn = infoTab:AddButton("COPY TIKTOK LINK", function()
    local link = "https://www.tiktok.com/@ashzx6"
    
    if setclipboard then
        setclipboard(link)
        -- Fancy Notification
        game.StarterGui:SetCore("SendNotification", {
            Title = "Link Copied!";
            Text = "Pa follow sa tiktok! Labyu.";
            Icon = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=79956122844756"; -- Success Icon
            Duration = 5;
        })
    else
        game:GetService("TestService"):Message("Clipboard not supported.")
    end
end)

-- [[ FOOTER SECTION - THE "ON TOP" ANIMATION ]]
local wLabel = infoTab:AddLabel("NightFall OnTop")
wLabel.TextSize = 10
wLabel.Font = Enum.Font.Arcade

-- Pulse & Rainbow Animation for the Footer
task.spawn(function()
    local baseSize = 35
    while task.wait(0.05) do
        -- Rainbow effect
        local hue = tick() % 3 / 3
        wLabel.TextColor3 = Color3.fromHSV(hue, 1, 1)
        
        -- Pulsing effect (Lalaki at liliit ng konti)
        local pulse = math.sin(tick() * 5) * 3
        wLabel.TextSize = baseSize + pulse
    end
end)
