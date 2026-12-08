local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")
local stats = game:GetService("Stats")

local orion = loadstring(game:HttpGet("https://raw.githubusercontent.com/Seven7-lua/Roblox/refs/heads/main/Librarys/Orion/Orion.lua"))()
local localPlayer = players.LocalPlayer

local rEvents = replicatedStorage:WaitForChild("rEvents")
local equipPetEvent = rEvents:WaitForChild("equipPetEvent")
local rebirthRemote = rEvents:WaitForChild("rebirthRemote")
local tradingEvent = rEvents:WaitForChild("tradingEvent")
local cPetShopRemote = rEvents:WaitForChild("cPetShopRemote")
local petEvolveEvent = rEvents:WaitForChild("petEvolveEvent")
local cPetShopFolder = replicatedStorage:WaitForChild("shared"):WaitForChild("runtime"):WaitForChild("cPetShopFolder")

local userThumbnail = players:GetUserThumbnailAsync(
	localPlayer.UserId,
	Enum.ThumbnailType.HeadShot,
	Enum.ThumbnailSize.Size420x420
)

orion.Themes.CyberNeon = {
	Main = Color3.fromRGB(15, 15, 22),
	Second = Color3.fromRGB(22, 22, 32),
	Stroke = Color3.fromRGB(120, 50, 255),
	Divider = Color3.fromRGB(45, 45, 65),
	Text = Color3.fromRGB(240, 240, 255),
	TextDark = Color3.fromRGB(140, 140, 170),
	Tab = Color3.fromRGB(28, 28, 42),
	TabSelected = Color3.fromRGB(120, 50, 255),
	Corner = UDim.new(0, 8),
}

local escanorHubWindow = orion:MakeWindow({
	Name = "BossKenzou Hub",
	SaveConfig = true,
	ConfigFolder = "BossKenzouConfig",
	IntroText = "BossKenzou Hub",
	IntroIcon = userThumbnail,
	Theme = "CyberNeon",
})

local function unequipAllPets()
	local petsFolder = localPlayer:FindFirstChild("petsFolder")
	if petsFolder then
		for _, folder in ipairs(petsFolder:GetChildren()) do
			if folder:IsA("Folder") then
				for _, pet in ipairs(folder:GetChildren()) do
					equipPetEvent:FireServer("unequipPet", pet)
				end
			end
		end
	end
	task.wait(0.1)
end

orion:MakeNotification({
	Name = "Loaded",
	Content = "User: " .. localPlayer.Name,
	Image = userThumbnail,
	Time = 4,
})

local function getTargetHeadOrTopPart(model)
	if not model then
		return nil
	end

	local headPart = model:FindFirstChild("Head", true)
		or model:FindFirstChild("HeadPart", true)
		or model:FindFirstChild("UpperHead", true)

	if headPart and headPart:IsA("BasePart") then
		return headPart
	end

	local highestY = -math.huge
	local highestPart = nil

	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Position.Y > highestY then
			highestPart = desc
			highestY = desc.Position.Y
		end
	end

	return highestPart
end

local function equipPetPack(petNames)
	unequipAllPets()
	local petsFolder = localPlayer:FindFirstChild("petsFolder")
	if not petsFolder then
		return
	end

	for _, folder in ipairs(petsFolder:GetChildren()) do
		if folder:IsA("Folder") then
			for _, pet in ipairs(folder:GetChildren()) do
				for _, targetName in ipairs(petNames) do
					if pet.Name == targetName then
						equipPetEvent:FireServer("equipPet", pet)
					end
				end
			end
		end
	end
end

local function isBossAttacking(bossModel)
	if not bossModel then
		return false
	end

	local controller = bossModel:FindFirstChildOfClass("Humanoid")
		or bossModel:FindFirstChildOfClass("AnimationController")

	if controller then
		local animator = controller:FindFirstChildOfClass("Animator")
		if animator then
			local tracks = animator:GetPlayingAnimationTracks()

			for _, track in ipairs(tracks) do
				local lowerName = track.Name:lower()
				if track.IsPlaying and track.TimePosition > 0 then
					if lowerName:find("skill")
						or lowerName:find("attack")
						or lowerName:find("cast")
						or lowerName:find("spell")
						or lowerName:find("ult") then
						return true
					end
				end
			end

			for _, track in ipairs(tracks) do
				local lowerName = track.Name:lower()
				if not (lowerName:find("idle") or lowerName:find("walk") or lowerName:find("run")) then
					return true
				end
			end
		end
	end

	local effectsFolder = bossModel:FindFirstChild("Skill")
		or bossModel:FindFirstChild("Effects")
		or bossModel:FindFirstChild("Casting")

	return effectsFolder ~= nil and #effectsFolder:GetChildren() > 0
end

local function findBossModel(bossIndex)
	local events = workspace:FindFirstChild("Events")
	local bossArena = events and events:FindFirstChild("BossArena")
	if not bossArena then
		return nil
	end

	local bossName = "Boss" .. tostring(bossIndex)
	local directBoss = bossArena:FindFirstChild(bossName)
	if directBoss and directBoss:IsA("Model") then
		return directBoss
	end

	for _, desc in ipairs(bossArena:GetDescendants()) do
		if desc:IsA("Model") and desc.Name == bossName then
			return desc
		end
	end

	return nil
end

local autoBoss = false
local dodgeDistance = 35
local attackDistance = 1

task.spawn(function()
	while true do
		if autoBoss then
			local foundAnyBoss = false

			for i = 1, 5 do
				if not autoBoss then
					break
				end

				local bossModel = findBossModel(i)
				if bossModel then
					foundAnyBoss = true
					local character = localPlayer.Character
					local rootPart = character and character:FindFirstChild("HumanoidRootPart")
					local targetPart = getTargetHeadOrTopPart(bossModel)

					if rootPart and targetPart then
						if isBossAttacking(bossModel) then
							rootPart.CFrame = targetPart.CFrame * CFrame.new(0, 10, dodgeDistance)
						else
							rootPart.CFrame = targetPart.CFrame * CFrame.new(0, 0, attackDistance)
						end
					end

					task.wait(0.05)
				end
			end

			if not foundAnyBoss then
				task.wait(0.5)
			end
		else
			task.wait(0.1)
		end
	end
end)

local mainTab = escanorHubWindow:MakeTab({ Name = "Main", Icon = "rbxassetid://7733801239" })
local farmingTab = escanorHubWindow:MakeTab({ Name = "Farming", Icon = "rbxassetid://7733674079" })
local worldBossTab = escanorHubWindow:MakeTab({ Name = "World Boss", Icon = "rbxassetid://7733674079" })
local giveawayTab = escanorHubWindow:MakeTab({ Name = "Giveaway", Icon = "rbxassetid://7733801239" })
local settingsTab = escanorHubWindow:MakeTab({ Name = "Settings", Icon = "rbxassetid://7734053495" })

mainTab:AddSection({ Name = "User Info" })
mainTab:AddLabel("Display Name: " .. localPlayer.DisplayName)
mainTab:AddLabel("Username: " .. localPlayer.Name)
mainTab:AddLabel("Account Age: " .. localPlayer.AccountAge .. " days")

mainTab:AddSection({ Name = "Protections" })

local antiFlingConn

mainTab:AddToggle({
	Name = "Anti-Fling & Knockback",
	Default = false,
	Callback = function(enabled)
		if antiFlingConn then
			antiFlingConn:Disconnect()
			antiFlingConn = nil
		end

		if enabled then
			antiFlingConn = runService.Heartbeat:Connect(function()
				local character = localPlayer.Character
				local rootPart = character and character:FindFirstChild("HumanoidRootPart")

				if rootPart then
					if rootPart.Velocity.Magnitude > 30 then
						rootPart.Velocity = Vector3.zero
					end
					if rootPart.RotVelocity.Magnitude > 30 then
						rootPart.RotVelocity = Vector3.zero
					end
				end

				for _, otherPlayer in ipairs(players:GetPlayers()) do
					if otherPlayer ~= localPlayer and otherPlayer.Character then
						for _, part in ipairs(otherPlayer.Character:GetChildren()) do
							if part:IsA("BasePart") then
								part.CanCollide = false
							end
						end
					end
				end
			end)
		end
	end,
})

mainTab:AddButton({
	Name = "Copy Discord Link",
	Callback = function()
		setclipboard("https://discord.gg/nolimit")
		orion:MakeNotification({ Name = "Success", Content = "Copied link.", Time = 3 })
	end,
})

farmingTab:AddSection({ Name = "Auto Strength & Punch" })

local fastStrength = false

farmingTab:AddToggle({
	Name = "Fast Strength",
	Default = false,
	Callback = function(enabled)
		fastStrength = enabled

		if enabled then
			task.spawn(function()
				while fastStrength do
					local muscleEvent = localPlayer:FindFirstChild("muscleEvent")
					if muscleEvent then
						for _ = 1, 10 do
							muscleEvent:FireServer("rep")
						end
					end
					task.wait()
				end
			end)
		end
	end,
})

_G.autoPunchActive = false

local function runAutoPunch()
	while _G.autoPunchActive do
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local backpack = localPlayer:FindFirstChild("Backpack")

		if character and humanoid and humanoid.Health > 0 then
			local punch = character:FindFirstChild("Punch")
				or (backpack and backpack:FindFirstChild("Punch"))

			if punch then
				if punch.Parent ~= character then
					humanoid:EquipTool(punch)
				end

				local attackTime = punch:FindFirstChild("attackTime")
				if attackTime then
					attackTime.Value = 0
				end

				punch:Activate()
			end
		end

		task.wait()
	end
end

farmingTab:AddToggle({
	Name = "Fast Punch",
	Default = false,
	Callback = function(enabled)
		_G.autoPunchActive = enabled

		if enabled then
			task.spawn(runAutoPunch)
		else
			local punch = localPlayer.Character and localPlayer.Character:FindFirstChild("Punch")
			local backpack = localPlayer:FindFirstChild("Backpack")
			if punch and backpack then
				punch.Parent = backpack
			end
		end
	end,
})

localPlayer.CharacterAdded:Connect(function(character)
	if _G.autoPunchActive then
		character:WaitForChild("Humanoid")
		task.wait(0.5)
		task.spawn(runAutoPunch)
	end
end)

farmingTab:AddSection({ Name = "Pet Equipper" })

farmingTab:AddButton({
	Name = "Equip Rep Pack",
	Callback = function()
		equipPetPack({ "Swift Samurai", "Rare Boss Pet" })
	end,
})

farmingTab:AddButton({
	Name = "Equip Rebirth Pack",
	Callback = function()
		equipPetPack({ "Tribal Overlord" })
	end,
})

farmingTab:AddButton({
	Name = "Equip Health Pack",
	Callback = function()
		equipPetPack({ "Mighty Monster" })
	end,
})

farmingTab:AddButton({
	Name = "Equip Damage Pack",
	Callback = function()
		equipPetPack({ "Wild Wizard" })
	end,
})

farmingTab:AddSection({ Name = "Auto Rebirth" })

local fastRebirth = false

local function getCurrentRebirths()
	local leaderstats = localPlayer:FindFirstChild("leaderstats")
	local rebirthsStat = leaderstats and leaderstats:FindFirstChild("Rebirths")
	return rebirthsStat and rebirthsStat.Value or 0
end

local function getCurrentStrength()
	local leaderstats = localPlayer:FindFirstChild("leaderstats")
	local strengthStat = leaderstats and leaderstats:FindFirstChild("Strength")
	return strengthStat and strengthStat.Value or 0
end

farmingTab:AddToggle({
	Name = "Fast Rebirth",
	Default = false,
	Callback = function(enabled)
		fastRebirth = enabled

		if enabled then
			task.spawn(function()
				while fastRebirth do
					local currentRebirths = getCurrentRebirths()
					local requiredStrength = 10000 + (5000 * currentRebirths)

					local ultimatesFolder = localPlayer:FindFirstChild("ultimatesFolder")
					local goldenRebirth = ultimatesFolder and ultimatesFolder:FindFirstChild("Golden Rebirth")
					if goldenRebirth then
						requiredStrength = math.floor(requiredStrength * (1 - goldenRebirth.Value * 0.1))
					end

					equipPetPack({ "Swift Samurai", "Rare Boss Pet" })

					while fastRebirth and getCurrentStrength() < requiredStrength do
						local muscleEvent = localPlayer:FindFirstChild("muscleEvent")
						if muscleEvent then
							for _ = 1, 10 do
								muscleEvent:FireServer("rep")
							end
						end
						task.wait()
					end

					if not fastRebirth then
						break
					end

					equipPetPack({ "Tribal Overlord" })
					task.wait(0.2)

					local rebirthsBefore = getCurrentRebirths()
					repeat
						rebirthRemote:InvokeServer("rebirthRequest")
						task.wait(0.1)
					until (not fastRebirth) or (getCurrentRebirths() > rebirthsBefore)

					task.wait()
				end
			end)
		end
	end,
})

worldBossTab:AddSection({ Name = "Boss Control" })

worldBossTab:AddToggle({
	Name = "Auto Boss",
	Default = false,
	Callback = function(enabled)
		autoBoss = enabled
	end,
})

worldBossTab:AddSlider({
	Name = "Attack Distance",
	Min = 0,
	Max = 10,
	Default = 1,
	Color = Color3.fromRGB(0, 255, 120),
	Increment = 0.5,
	ValueName = "Studs",
	Callback = function(value)
		attackDistance = value
	end,
})

worldBossTab:AddSlider({
	Name = "Dodge Distance",
	Min = 15,
	Max = 70,
	Default = 35,
	Color = Color3.fromRGB(255, 80, 80),
	Increment = 1,
	ValueName = "Studs",
	Callback = function(value)
		dodgeDistance = value
	end,
})

giveawayTab:AddSection({ Name = "Auto Shop & Trade" })

getgenv().AutoBuyPet = false
getgenv().AutoEvolvePet = false

giveawayTab:AddToggle({
	Name = "Auto Buy Apex Overlord",
	Default = false,
	Callback = function(enabled)
		getgenv().AutoBuyPet = enabled

		if enabled then
			task.spawn(function()
				while getgenv().AutoBuyPet do
					local apexOverlord = cPetShopFolder:FindFirstChild("Apex Overlord")
					if apexOverlord then
						for _ = 1, 10 do
							task.spawn(function()
								cPetShopRemote:InvokeServer(apexOverlord)
							end)
						end
					end
					task.wait(0.05)
				end
			end)
		end
	end,
})

giveawayTab:AddToggle({
	Name = "Auto Buy Tricefrost Hydra",
	Default = false,
	Callback = function(enabled)
		getgenv().AutoBuyPet = enabled

		if enabled then
			task.spawn(function()
				while getgenv().AutoBuyPet do
					local tricefrostHydra = cPetShopFolder:FindFirstChild("Tricefrost Hydra")
					if tricefrostHydra then
						for _ = 1, 10 do
							task.spawn(function()
								cPetShopRemote:InvokeServer(tricefrostHydra)
							end)
						end
					end
					task.wait(0.05)
				end
			end)
		end
	end,
})

giveawayTab:AddToggle({
	Name = "Auto Evolve Apex Overlord",
	Default = false,
	Callback = function(enabled)
		getgenv().AutoEvolvePet = enabled

		if enabled then
			task.spawn(function()
				while getgenv().AutoEvolvePet do
					pcall(function()
						petEvolveEvent:FireServer("evolvePet", "Apex Overlord")
					end)
					task.wait(1)
				end
			end)
		end
	end,
})

local autoAcceptTrades = false
local autoOfferApex = false

giveawayTab:AddToggle({
	Name = "Auto Accept Trades",
	Default = false,
	Callback = function(enabled)
		autoAcceptTrades = enabled

		if enabled then
			task.spawn(function()
				while autoAcceptTrades do
					for _, otherPlayer in ipairs(players:GetPlayers()) do
						if otherPlayer ~= localPlayer then
							tradingEvent:FireServer("requestAccepted", otherPlayer)
						end
					end
					task.wait(0.2)
				end
			end)
		end
	end,
})

giveawayTab:AddToggle({
	Name = "Auto Offer 6x Apex & Accept",
	Default = false,
	Callback = function(enabled)
		autoOfferApex = enabled

		if enabled then
			task.spawn(function()
				while autoOfferApex do
					local petsFolder = localPlayer:FindFirstChild("petsFolder")
					if petsFolder then
						local offeredCount = 0

						for _, folder in ipairs(petsFolder:GetChildren()) do
							if folder:IsA("Folder") then
								for _, pet in ipairs(folder:GetChildren()) do
									if pet.Name == "Apex Overlord" then
										offeredCount += 1
										task.spawn(function()
											tradingEvent:FireServer("offerItem", pet)
										end)

										if offeredCount >= 6 then
											break
										end
									end
								end
							end

							if offeredCount >= 6 then
								break
							end
						end

						task.spawn(function()
							tradingEvent:FireServer("acceptTrade")
						end)
					end

					task.wait(0.2)
				end
			end)
		end
	end,
})

settingsTab:AddSection({ Name = "Stats" })

local fpsLabel = settingsTab:AddLabel("FPS: ...")
local pingLabel = settingsTab:AddLabel("Ping: ...")

task.spawn(function()
	while task.wait(1) do
		local dt = task.wait()
		if dt and dt > 0 then
			fpsLabel:Set("FPS: " .. math.floor(1 / dt))
		end

		local serverStats = stats:FindFirstChild("Network")
			and stats.Network:FindFirstChild("ServerStatsItem")
		local dataPing = serverStats and serverStats:FindFirstChild("Data Ping")
		if dataPing then
			pingLabel:Set("Ping: " .. math.floor(dataPing:GetValue()) .. " ms")
		end
	end
end)

settingsTab:AddSection({ Name = "UI Controls" })
settingsTab:AddBind({ Name = "Toggle Keybind", Default = Enum.KeyCode.RightShift, NoUI = false })
settingsTab:AddButton({ Name = "Unload Script", Callback = function() orion:Destroy() end })

orion:Init()
