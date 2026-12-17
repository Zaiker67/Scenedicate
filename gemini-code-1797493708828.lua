local function useEggs()
    local boostTimersFolder = player:FindFirstChild("boostTimersFolder")
    local boost = boostTimersFolder and boostTimersFolder:FindFirstChild("Protein Egg")
    if boost and boost:IsA("IntValue") and boost.Value >= 5 then
        return
    end

    local character = player.Character
    local backpack = player:FindFirstChild("Backpack")
    local tool = (character and character:FindFirstChild("Protein Egg")) or (backpack and backpack:FindFirstChild("Protein Egg"))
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
    local character = player.Character
    local backpack = player:FindFirstChild("Backpack")
    local tool = (character and character:FindFirstChild("Tropical Shake")) or (backpack and backpack:FindFirstChild("Tropical Shake"))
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
        return replicatedStorage.rEvents.openFortuneWheelRemote:InvokeServer(
            "openFortuneWheel",
            "Fortune Wheel"
        )
    end))
end

local spinWheelSwitch = settingsTab:AddSwitch("Spin Fortune Wheel", function(bool)
    _G.AutoSpinWheel = bool

    if bool then
        task.spawn(function()
            settingsTab.rspin = replicatedStorage.rEvents.openFortuneWheelRemote
            settingsTab.chances = replicatedStorage.shared.catalogs.fortuneWheelChances["Fortune Wheel"]

            while _G.AutoSpinWheel do
                settingsTab.rspin:InvokeServer("openFortuneWheel", settingsTab.chances)
                task.wait(1)
            end
        end)
    end
end)

local MAX_EQUIP_SLOTS = 12
local equipRunId = 0

local statPetDropdown = settingsTab:AddDropdown("Perk Pet Equip", function(text)
	if type(text) ~= "string" or text == "" then
		return
	end

	equipRunId += 1
	local currentRun = equipRunId

	local petsFolder = player and player:FindFirstChild("petsFolder")
	local rEvents = replicatedStorage:FindFirstChild("rEvents")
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

local function teleportToMachine(cframe)
    local currentCharacter = player.Character
    local rootPart = currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return
    end
    rootPart.CFrame = cframe
    task.wait(0.2)
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    task.wait(0.05)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end

settings2Tab:AddButton("Zero Degrees Bar Lift 1", function()
    teleportToMachine(CFrame.new(-5374.87, 43.50, 10321.76))
end)

settings2Tab:AddButton("Zero Degrees Squat 1", function()
    teleportToMachine(CFrame.new(-5304.28, 43.50, 11121.20))
end)

settings2Tab:AddButton("Zero Degrees Squat 2", function()
    teleportToMachine(CFrame.new(-5099.28, 43.50, 11096.20))
end)

settings2Tab:AddLabel("")

settings2Tab:AddLabel("Important Things").TextSize = 20

settings2Tab:AddButton("Anti Lag", function()
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled = false
        end
    end

    lighting.GlobalShadows = false
    lighting.FogEnd = 9e9
    lighting.Brightness = 0

    settings().Rendering.QualityLevel = 1

    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("Decal") or v:IsA("Texture") then
            v.Transparency = 1
        elseif v:IsA("BasePart") and not v:IsA("MeshPart") then
            v.Material = Enum.Material.SmoothPlastic
            if not (v.Parent and (v.Parent:FindFirstChild("Humanoid") or (v.Parent.Parent and v.Parent.Parent:FindFirstChild("Humanoid")))) then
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
    local playerGui = player:WaitForChild("PlayerGui")

    for _, gui in pairs(playerGui:GetChildren()) do
        if gui:IsA("ScreenGui") and gui.Name ~= "AntiAFKGui" and not gui.Name:find("NightFall") then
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
                task.wait(5)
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
local ownerLabel = infoTab:AddLabel("Owner: SherylJesslyn")
ownerLabel.TextSize = 20

task.spawn(function()
    while task.wait() do
        local hue = tick() % 5 / 5
        ownerLabel.TextColor3 = Color3.fromHSV(hue, 0.8, 1)
    end
end)

local leaderLabel = infoTab:AddLabel("MainLeader: NF_eyuns")
leaderLabel.TextSize = 20
createSeparator()

task.spawn(function()
    while task.wait() do
        local hue = tick() % 5 / 5
        leaderLabel.TextColor3 = Color3.fromHSV(hue, 0.8, 1)
    end
end)

infoTab:AddLabel("My TikTok Account: its_jesslyn").TextSize = 15
createSeparator()

-- [[ TIKTOK SECTION ]]
infoTab:AddLabel("MY OFFICIAL TIKTOK ACCOUNT")
local tiktokBtn = infoTab:AddButton("COPY TIKTOK LINK", function()
    local link = "https://www.tiktok.com/@ashzx6"

    if setclipboard then
        setclipboard(link)
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Link Copied!";
            Text = "Pa follow sa tiktok! Labyu.";
            Icon = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=79497477420812";
            Duration = 5;
        })
    else
        game:GetService("TestService"):Message("Clipboard not supported.")
    end
end)

-- [[ FOOTER SECTION - THE "ON TOP" ANIMATION ]]
local wLabel = infoTab:AddLabel("NightFall On Top")
wLabel.TextSize = 35
wLabel.Font = Enum.Font.Arcade

task.spawn(function()
    local baseSize = 35
    while task.wait(0.05) do
        local hue = tick() % 3 / 3
        wLabel.TextColor3 = Color3.fromHSV(hue, 1, 1)

        local pulse = math.sin(tick() * 5) * 3
        wLabel.TextSize = baseSize + pulse
    end
end)