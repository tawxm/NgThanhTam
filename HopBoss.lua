local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

print("[tawxm] Step 1: Services OK")

local ConfigFile = "tawxm_config.json"
local FOUR_HOURS = 4 * 3600
local CASTLE_POS = Vector3.new(-5060.4, 317.0, -3193.2)
local CASTLE_RADIUS = 1000
local CAKE_PRINCE_DOUGH_POS = Vector3.new(-2134.81, 70.46, -12400.38)
local CAKE_QUEEN_SLEIGH_DIST = 260
local CAKE_QUEEN_CUTSCENE_WAIT = 2.6
local HYDRA_PORTAL_POS = Vector3.new(5661.5, 1013.0, -334.9)
local WATERFALL_PORTAL_POS = Vector3.new(-5092.0, 314.5, -3155.0)
local YAMA_SHRINE_POS = Vector3.new(7527.0, 338.0, -2865.0)
local CURSED_SHIP_ENTER_POS = Vector3.new(-6501.80, 85.01, -123.81)
local CURSED_SHIP_EXIT_POS = Vector3.new(921.78, 125.54, 32843.11)

local Config = {
	AutoHop = false,
	HopTarget = "Dough King",
	HopDelay = 4,
	HopSearchTimeout = 4,

	AutoFarmTarget = false,
	AutoPirate = false,
	AutoBuyHakiColor = false,
	AutoYamaHop = false,
	AutoTushitaHop = false,
	AutoLoadScript = false,
	ScriptUrl = "",
	FastAttack = true,
	DoubleDamage = false,
	WeaponType = "Melee",
	HoverHeight = 14,
	GlideSpeed = 170,
	Range = 175,
	MaxHits = 24,
	BurstInterval = 0.015,
	GunInterval = 0.018,
	FruitInterval = 0.016,
	RescanInterval = 4.0,
	SendValidator2Extra = true,
	Validator2Cooldown = 0.06,
}

local BossList = {
	{ Name = "Dough King", Sea = "Sea 3" },
	{ Name = "Cake Prince", Sea = "Sea 3" },
	{ Name = "Cake Queen", Sea = "Sea 3" },
	{ Name = "Tyrant of the Skies", Sea = "Sea 3" },
	{ Name = "Soul Reaper", Sea = "Sea 3" },
	{ Name = "rip_indra True Form", Sea = "Sea 3" },
	{ Name = "Darkbeard", Sea = "Sea 2" },
	{ Name = "Cursed Captain", Sea = "Sea 2" },
}

local HopTargets = {
	"Dough King",
	"Cake Prince",
	"Cake Queen",
	"Tyrant of the Skies",
	"Soul Reaper",
	"rip_indra True Form",
	"Darkbeard",
	"Cursed Captain",
	"Pure Red",
	"Snow White",
	"Winter Sky",
	"FullMoon",
	"NearFullMoon",
	"Mirage",
	"Raid Castle",
	"Near4Hours",
}

local HakiColorTargets = {
	["Pure Red"] = true,
	["Snow White"] = true,
	["Winter Sky"] = true,
}

local EventTargets = {
	["FullMoon"] = true,
	["NearFullMoon"] = true,
	["Mirage"] = true,
	["Raid Castle"] = true,
	["Near4Hours"] = true,
}

local ApiTargetAliases = {
	["NearFullMoon"] = { "FullMoon" },
	["Pure Red"] = { "Pure Red", "PureRed", "Haki Color", "Aura Color" },
	["Snow White"] = { "Snow White", "SnowWhite", "Haki Color", "Aura Color" },
	["Winter Sky"] = { "Winter Sky", "WinterSky", "Haki Color", "Aura Color" },
	["Cake Prince"] = { "Cake Prince", "Cake Queen" },
	["Cake Queen"] = { "Cake Queen", "Cake Prince" },
	["rip_indra"] = { "rip_indra", "rip_indra True Form", "Rip Indra" },
	["rip_indra True Form"] = { "rip_indra True Form", "rip_indra", "Rip Indra" },
}

local BossTargets = {}
local BossSeaMap = {}
for _, b in ipairs(BossList) do
	BossTargets[b.Name] = true
	BossSeaMap[b.Name] = b.Sea
end
BossTargets["rip_indra"] = true
BossSeaMap["rip_indra"] = "Sea 3"

local CakeBossTargets = {
	["Cake Prince"] = true,
	["Cake Queen"] = true,
	["Dough King"] = true,
}

local SeaByPlaceId = {
	[2753915549] = "Sea 1",
	[4442272183] = "Sea 2",
	[7449423635] = "Sea 3",
}

local SeaTravelArgs = {
	["Sea 1"] = { "TravelMainland" },
	["Sea 2"] = { "TravelDressrosa" },
	["Sea 3"] = { "TravelZou" },
}

local function GetCurrentSea()
	if SeaByPlaceId[game.PlaceId] then return SeaByPlaceId[game.PlaceId] end
	local map = workspace:FindFirstChild("Map")
	if map then
		if map:FindFirstChild("Turtle") or map:FindFirstChild("TikiOutpost") or map:FindFirstChild("Castle on the Sea") then
			return "Sea 3"
		end
		if map:FindFirstChild("Dressrosa") or map:FindFirstChild("Cafe") or map:FindFirstChild("Swan") then
			return "Sea 2"
		end
		if map:FindFirstChild("Jungle") or map:FindFirstChild("MarineStarter") or map:FindFirstChild("Prison") then
			return "Sea 1"
		end
	end
	return "Unknown Sea"
end

local function SaveConfig()
	if type(writefile) == "function" then
		writefile(ConfigFile, HttpService:JSONEncode(Config))
	end
end

local function LoadConfig()
	if type(isfile) == "function" and type(readfile) == "function" and isfile(ConfigFile) then
		local raw = readfile(ConfigFile)
		if type(raw) == "string" and raw ~= "" then
			local decoded = HttpService:JSONDecode(raw)
			for k, v in pairs(decoded) do
				if Config[k] ~= nil and typeof(v) == typeof(Config[k]) then
					Config[k] = v
				end
			end
		end
	end
end

LoadConfig()
print("[tawxm] Step 2: Config OK")

local lastBusoToggle = 0
local function EnableArmamentHaki()
	local char = LocalPlayer.Character
	if not char then return end
	if char:FindFirstChild("HasBuso") then return end
	local now = os.clock()
	if (now - lastBusoToggle) < 1.5 then return end
	lastBusoToggle = now

	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	if commF and commF:IsA("RemoteFunction") then
		commF:InvokeServer("Buso")
	end
end

local function QueueScriptOnTeleport(code)
	if type(code) ~= "string" or code == "" then return end
	local q = (typeof(queue_on_teleport) == "function" and queue_on_teleport)
		or (typeof(syn) == "table" and typeof(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
		or (typeof(fluxus) == "table" and typeof(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
	if q then q(code) end
end

local function BuildAutoLoadPayload()
	if Config.ScriptUrl ~= "" then
		return string.format("loadstring(game:HttpGet(%q))()", Config.ScriptUrl)
	end
	if type(isfile) == "function" and type(readfile) == "function" and isfile("tawxm.lua") then
		return readfile("tawxm.lua")
	end
	return nil
end

local function SyncAutoLoadQueue()
	if not Config.AutoLoadScript then return end
	local payload = BuildAutoLoadPayload()
	if payload then QueueScriptOnTeleport(payload) end
end

LocalPlayer.OnTeleport:Connect(function(state)
	if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
		SyncAutoLoadQueue()
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.8)
	EnableArmamentHaki()
end)

SyncAutoLoadQueue()

-- Hop single-shot guard
local busy = false
local hopInFlight = false
local hopAttemptedThisServer = false
local seaTravelAttempted = false
local tried = {}
local lastJobId = nil
local lastHopTry = 0
local hopGeneration = 0
local checkMissingSince = nil
local noServerRetryAt = 0
local forceFreshNextHop = false
local activeFightLabel = nil
local activeBuyLabel = nil
local questStatusLabel = nil
local seaNoticeUntil = 0
local seaNoticeText = ""
local lastSeaTravelAt = 0
local cakeDomainEntered = false
local cakeDomainCooldownUntil = 0
local cakeQueenSleighDone = false
local cakeQueenCutsceneUntil = 0
local hopStatusOverride = nil
local hopStatusUntil = 0

local SetTopBarText = function(_) end
local SetTopBarWorking = function(_) end
local UpdateServerStatusTab = function() end
local FluentWindow = nil
local UI_Toggles = {}

local function SetToggleValue(key, val)
	Config[key] = val
	SaveConfig()
	local t = UI_Toggles[key]
	if t and t.SetValue then
		t:SetValue(val)
	end
end

local function SetTopBarStatus(txt, dur)
	hopStatusOverride = tostring(txt or "")
	hopStatusUntil = os.clock() + (dur or 5)
	SetTopBarText(hopStatusOverride)
end

local function IsAlive(inst)
	return typeof(inst) == "Instance" and inst.Parent ~= nil
end

local function GetHRP(model)
	if not IsAlive(model) then return nil end
	return model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("UpperTorso")
		or model:FindFirstChild("Torso")
		or model.PrimaryPart
end

local cachedChar, cachedHum, cachedHrp = nil, nil, nil
local cachedParts = {}
local lastPartCacheAt = 0

local function GetCharState()
	local char = LocalPlayer.Character
	if char ~= cachedChar then
		cachedChar = char
		cachedHum = char and char:FindFirstChildOfClass("Humanoid") or nil
		cachedHrp = char and GetHRP(char) or nil
		lastPartCacheAt = 0
	end
	if not IsAlive(cachedChar) or not cachedHum or not cachedHrp or cachedHum.Health <= 0 then
		return nil, nil, nil
	end
	local now = os.clock()
	if (now - lastPartCacheAt) > 1.5 then
		lastPartCacheAt = now
		table.clear(cachedParts)
		for _, d in ipairs(cachedChar:GetChildren()) do
			if d:IsA("BasePart") then table.insert(cachedParts, d) end
		end
	end
	return cachedChar, cachedHum, cachedHrp
end

local function SetNoClipCached()
	for i = 1, #cachedParts do
		local p = cachedParts[i]
		if IsAlive(p) then p.CanCollide = false end
	end
end

local function GetBackpack()
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:FindFirstChild("Backpack")
	return IsAlive(bp) and bp or nil
end

-- Inventory sword check via LoadItem (restore previous sword)
local inventorySwordState = {
	hasYama = false,
	hasTushita = false,
	checking = false,
	at = 0,
}

local function FindSwordTool(name)
	local bp = GetBackpack()
	local char = LocalPlayer.Character
	return (bp and bp:FindFirstChild(name)) or (char and char:FindFirstChild(name))
end

local function CheckInventoryYamaTushita(force)
	local now = os.clock()
	if not force and (now - inventorySwordState.at) < 30 then
		return inventorySwordState.hasYama, inventorySwordState.hasTushita
	end
	if inventorySwordState.checking then
		return inventorySwordState.hasYama, inventorySwordState.hasTushita
	end

	local char, hum = GetCharState()
	if not char or not hum then
		return inventorySwordState.hasYama, inventorySwordState.hasTushita
	end

	inventorySwordState.checking = true
	SetTopBarStatus("Checking Yama / Tushita...", 6)

	local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
	local bp = GetBackpack()

	local oldSword = nil
	for _, place in ipairs({ bp, char }) do
		if place then
			for _, tool in ipairs(place:GetChildren()) do
				if tool:IsA("Tool") and tool.ToolTip == "Sword" then
					oldSword = tool.Name
				end
			end
		end
	end
	local held = char:FindFirstChildOfClass("Tool")
	local heldName = held and held.Name

	local hasYama = FindSwordTool("Yama") ~= nil
	local hasTushita = FindSwordTool("Tushita") ~= nil

	for _, name in ipairs({ "Yama", "Tushita" }) do
		if FindSwordTool(name) then
			if name == "Yama" then hasYama = true else hasTushita = true end
		else
			pcall(function() remote:InvokeServer("LoadItem", name) end)
			task.wait(2)
			local found = FindSwordTool(name) ~= nil
			if name == "Yama" then hasYama = found else hasTushita = found end
			print(name, found and "FOUND" or "NOT FOUND")
		end
	end

	if oldSword then
		pcall(function() remote:InvokeServer("LoadItem", oldSword) end)
		task.wait(2)
	end

	local curChar, curHum = GetCharState()
	if curChar and curHum then
		curHum:UnequipTools()
		local tool = heldName and FindSwordTool(heldName)
		if tool then
			curHum:EquipTool(tool)
		end
	end
	print("Previous sword:", oldSword or "none")
	print("Yama:", hasYama, "| Tushita:", hasTushita)

	inventorySwordState.hasYama = hasYama
	inventorySwordState.hasTushita = hasTushita
	inventorySwordState.checking = false
	inventorySwordState.at = os.clock()
	return hasYama, hasTushita
end

local swordCache = {}
local function HasSword(swordName)
	local needle = string.lower(swordName)
	if needle == "yama" then
		local hasYama = CheckInventoryYamaTushita(false)
		if hasYama then return true end
	elseif needle == "tushita" then
		local _, hasTushita = CheckInventoryYamaTushita(false)
		if hasTushita then return true end
	end

	if FindSwordTool(swordName) then return true end

	local now = os.clock()
	local entry = swordCache[needle]
	if entry and (now - entry.at) < 4 then
		return entry.val
	end

	local found = false
	local starterPack = game:FindService("StarterPack")
	if starterPack then
		for _, t in ipairs(starterPack:GetChildren()) do
			if t:IsA("Tool") and string.lower(t.Name):find(needle, 1, true) then
				found = true
				break
			end
		end
	end

	swordCache[needle] = { val = found, at = now }
	return found
end

local function TeleportDirectToPos(pos, lookAtPos)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp or not pos then return false end
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	if lookAtPos then
		hrp.CFrame = CFrame.lookAt(pos, lookAtPos)
	else
		hrp.CFrame = CFrame.new(pos)
	end
	return true
end

local function IsCutsceneActive()
	local cam = workspace.CurrentCamera
	return cam and cam.CameraType == Enum.CameraType.Scriptable
end

local function EnterCakeDomainIfNeeded(bossName, targetPos, bossAlive)
	local _, _, hrp = GetCharState()
	if not hrp then return false end
	local now = os.clock()

	if bossName == "Cake Prince" or bossName == "Dough King" then
		local distToPortal = (hrp.Position - CAKE_PRINCE_DOUGH_POS).Magnitude
		local distToBoss = targetPos and (hrp.Position - targetPos).Magnitude or math.huge
		if distToBoss <= 180 or cakeDomainEntered then
			return false
		end
		if distToPortal > 120 and now >= cakeDomainCooldownUntil then
			cakeDomainEntered = true
			cakeDomainCooldownUntil = now + 15
			TeleportDirectToPos(CAKE_PRINCE_DOUGH_POS, targetPos)
			questStatusLabel = "TP 1x -> " .. bossName
			SetTopBarText(questStatusLabel)
			return true
		end
		return false
	end

	if bossName == "Cake Queen" then
		if now < cakeQueenCutsceneUntil or IsCutsceneActive() then
			questStatusLabel = "Waiting Sleigh Cutscene..."
			SetTopBarText(questStatusLabel)
			return true
		end
		if bossAlive and targetPos and (hrp.Position - targetPos).Magnitude > CAKE_QUEEN_SLEIGH_DIST and not cakeQueenSleighDone then
			cakeQueenSleighDone = true
			cakeQueenCutsceneUntil = now + CAKE_QUEEN_CUTSCENE_WAIT
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local sleigh = remotes and remotes:FindFirstChild("ChristmasSleigh")
			if sleigh and sleigh:IsA("RemoteEvent") then
				sleigh:FireServer("Call")
			end
			questStatusLabel = "Calling Sleigh..."
			SetTopBarText(questStatusLabel)
			return true
		end
	end

	return false
end

local function IsInsideCursedShip()
	local _, _, hrp = GetCharState()
	if not hrp then return false end
	return hrp.Position.Z > 25000
end

local function GetMoonState()
	local isFull = false
	local minsLeft = nil

	local m = string.lower(tostring(Lighting.MoonTextureId or ""))
	if m:find("9709149431", 1, true) or m:find("full", 1, true) then isFull = true end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		local sm = string.lower(tostring(sky.MoonTextureId or ""))
		if sm:find("9709149431", 1, true) or sm:find("full", 1, true) then isFull = true end
	end
	if workspace:GetAttribute("FullMoon") == true or Lighting:GetAttribute("FullMoon") == true then
		isFull = true
	end
	for _, key in ipairs({ "MoonMinutes", "FullMoonMinutes", "TimeToFullMoon", "MoonTimer" }) do
		local v = workspace:GetAttribute(key) or Lighting:GetAttribute(key)
		if type(v) == "number" and v >= 0 then
			minsLeft = v
			break
		end
	end
	if not minsLeft then
		local folder = ReplicatedStorage:FindFirstChild("MoonState") or Lighting:FindFirstChild("MoonState")
		local val = folder and (folder:FindFirstChild("MinutesLeft") or folder:FindFirstChild("Timer"))
		if val and val:IsA("ValueBase") and type(val.Value) == "number" then
			minsLeft = val.Value
		end
	end

	return isFull, minsLeft
end

local function GetMoonPercent()
	local isFull = GetMoonState()
	if isFull then return 100 end
	local mins = Lighting:GetMinutesAfterMidnight() or 0
	local phase = math.floor((mins / 1440) * 4) % 4
	local map = { [0] = 0, [1] = 25, [2] = 50, [3] = 75 }
	return map[phase] or 0
end

local function HasMirageIsland()
	local map = workspace:FindFirstChild("Map")
	if not map then return false end
	for _, name in ipairs({ "MysticIsland", "MirageIsland", "Mirage" }) do
		if map:FindFirstChild(name) then return true end
	end
	return false
end

-- Server Browser & Fist/Chalice prediction
local serverBrowserCache = {
	info = nil,
	at = 0,
	scanning = false,
}

local function GetServerBrowserInfo()
	local now = os.clock()
	if serverBrowserCache.info and (now - serverBrowserCache.at) < 30 then
		return serverBrowserCache.info
	end
	if serverBrowserCache.scanning then
		return serverBrowserCache.info
	end
	serverBrowserCache.scanning = true

	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if browser and browser:IsA("RemoteFunction") then
		for page = 1, 20 do
			local ok, list = pcall(function()
				return browser:InvokeServer(page)
			end)
			local info = ok and type(list) == "table" and list[game.JobId]
			if type(info) == "table" then
				serverBrowserCache.info = info
				break
			end
		end
	end

	serverBrowserCache.at = os.clock()
	serverBrowserCache.scanning = false
	return serverBrowserCache.info
end

local function GetAttributeAgeOffset()
	local offset = 0
	for _, obj in ipairs({ workspace, ReplicatedStorage, Lighting }) do
		for key, value in pairs(obj:GetAttributes()) do
			local lk = string.lower(tostring(key))
			if type(value) == "number" and value > 0 then
				if lk:find("chalice", 1, true) or lk:find("fist", 1, true) or lk:find("serverage", 1, true) or lk:find("uptime", 1, true) then
					offset = math.max(offset, value % FOUR_HOURS)
				end
			end
		end
	end
	return offset
end

local function GetServerEpochSec()
	local dist = tonumber(workspace.DistributedGameTime) or 0
	local info = GetServerBrowserInfo()
	local browserAge = 0
	if type(info) == "table" then
		for k, v in pairs(info) do
			local lk = string.lower(tostring(k))
			if type(v) == "number" and v > 0 and (lk:find("age", 1, true) or lk:find("time", 1, true) or lk:find("uptime", 1, true)) then
				browserAge = math.max(browserAge, v)
			end
		end
	end
	local attrOffset = GetAttributeAgeOffset()
	local base = math.max(dist, browserAge, attrOffset)
	if base > 0 then
		return math.floor(base)
	end
	local serverNow = workspace:GetServerTimeNow()
	if type(serverNow) == "number" and serverNow > 0 then return math.floor(serverNow) end
	return math.floor(os.time())
end

local function CheckEventOrNpcPresent(targetName)
	local isFull, minsLeft = GetMoonState()
	if targetName == "FullMoon" then
		if isFull then return true, "Full Moon 100%" end
		if minsLeft and minsLeft >= 1 and minsLeft <= 5 then
			return true, string.format("Full Moon %dm", math.floor(minsLeft))
		end
		return false, nil
	elseif targetName == "NearFullMoon" then
		if isFull then return true, "Full Moon 100%" end
		if minsLeft and minsLeft >= 1 and minsLeft <= 10 then
			return true, string.format("Near Full Moon %dm", math.floor(minsLeft))
		end
		return false, nil
	elseif targetName == "Mirage" then
		if HasMirageIsland() then return true, "Mirage Island" end
		return false, nil
	elseif targetName == "Raid Castle" then
		local enemies = workspace:FindFirstChild("Enemies")
		if IsAlive(enemies) then
			for _, m in ipairs(enemies:GetChildren()) do
				local hum = m:FindFirstChildOfClass("Humanoid")
				local hrp = m:FindFirstChild("HumanoidRootPart")
				if hum and hrp and hum.Health > 0 and (hrp.Position - CASTLE_POS).Magnitude < CASTLE_RADIUS then
					return true, "Raid Castle"
				end
			end
		end
		return false, nil
	elseif targetName == "Near4Hours" then
		local ep = GetServerEpochSec()
		local rem = FOUR_HOURS - (ep % FOUR_HOURS)
		if rem <= 600 then return true, "Near 4 Hours" end
		return false, nil
	end
	return false, nil
end

local TopHudLabel = nil
do
	local parentGui = LocalPlayer:WaitForChild("PlayerGui")
	local old = parentGui:FindFirstChild("TawxmTopBar")
	if old then old:Destroy() end

	local sg = Instance.new("ScreenGui")
	sg.Name = "TawxmTopBar"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 999
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Parent = parentGui

	local frame = Instance.new("Frame")
	frame.Name = "Pill"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 8)
	frame.Size = UDim2.fromOffset(250, 28)
	frame.BackgroundColor3 = Color3.fromRGB(10, 18, 30)
	frame.BackgroundTransparency = 0.08
	frame.Visible = true
	frame.Parent = sg

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = frame

	local pillStroke = Instance.new("UIStroke")
	pillStroke.Thickness = 2.0
	pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	pillStroke.Color = Color3.fromRGB(255, 255, 255)
	pillStroke.Parent = frame

	local idleGrad = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 119, 255)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(0, 229, 255)),
		ColorSequenceKeypoint.new(0.70, Color3.fromRGB(14, 165, 233)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 119, 255)),
	})
	local workingGrad = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(202, 138, 4)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(250, 204, 21)),
		ColorSequenceKeypoint.new(0.70, Color3.fromRGB(254, 240, 138)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(202, 138, 4)),
	})

	local pillGrad = Instance.new("UIGradient")
	pillGrad.Color = idleGrad
	pillGrad.Parent = pillStroke

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(7, 7)
	dot.Position = UDim2.new(0, 9, 0.5, -3.5)
	dot.BackgroundColor3 = Color3.fromRGB(120, 125, 135)
	dot.BorderSizePixel = 0
	dot.Parent = frame
	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = dot

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -24, 1, 0)
	lbl.Position = UDim2.new(0, 21, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.TextColor3 = Color3.fromRGB(224, 242, 254)
	lbl.Text = "tawxm"
	lbl.Parent = frame
	TopHudLabel = lbl

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Name = "TawxmToggleBtn"
	toggleBtn.AnchorPoint = Vector2.new(0, 0.5)
	toggleBtn.Position = UDim2.new(0, 12, 0.5, 0)
	toggleBtn.Size = UDim2.fromOffset(40, 40)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(8, 20, 36)
	toggleBtn.AutoButtonColor = false
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.TextSize = 11
	toggleBtn.TextColor3 = Color3.fromRGB(186, 230, 253)
	toggleBtn.Text = "UI"
	toggleBtn.Parent = sg

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(1, 0)
	btnCorner.Parent = toggleBtn

	local btnStroke = Instance.new("UIStroke")
	btnStroke.Thickness = 2.2
	btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	btnStroke.Color = Color3.fromRGB(255, 255, 255)
	btnStroke.Parent = toggleBtn

	local borderGrad = Instance.new("UIGradient")
	borderGrad.Color = idleGrad
	borderGrad.Parent = btnStroke

	local isWorkingState = false
	task.spawn(function()
		local rot = 0
		while sg.Parent do
			local speed = isWorkingState and 11 or 5
			rot = (rot + speed) % 360
			borderGrad.Rotation = rot
			pillGrad.Rotation = (rot + 180) % 360
			task.wait(0.03)
		end
	end)

	SetTopBarWorking = function(working)
		isWorkingState = working == true
		if isWorkingState then
			dot.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
			pillGrad.Color = workingGrad
			borderGrad.Color = workingGrad
			lbl.TextColor3 = Color3.fromRGB(254, 249, 195)
		else
			dot.BackgroundColor3 = Color3.fromRGB(120, 125, 135)
			pillGrad.Color = idleGrad
			borderGrad.Color = idleGrad
			lbl.TextColor3 = Color3.fromRGB(224, 242, 254)
		end
	end

	toggleBtn.Activated:Connect(function()
		if FluentWindow and FluentWindow.Minimize then
			FluentWindow:Minimize()
		end
	end)
end

SetTopBarText = function(txt)
	if TopHudLabel then
		TopHudLabel.Text = tostring(txt or "tawxm")
	end
end

print("[tawxm] Step 3: HUD OK")

local toolClassCache = setmetatable({}, { __mode = "k" })
local fruitRemoteCache = setmetatable({}, { __mode = "k" })

local FRUIT_KW = { "fruit", "kitsune", "leopard", "dough", "dragon", "buddha", "magma", "light", "ice", "flame", "quake", "venom", "shadow", "control", "spirit", "mammoth", "trex", "portal", "rumble", "sound", "blizzard", "gas", "yeti", "gravity", "phoenix" }
local GUN_KW = { "gun", "rifle", "pistol", "bow", "musket", "kabucha", "guitar", "slingshot", "flintlock", "cannon", "acidum", "serpent" }
local SWORD_KW = { "sword", "katana", "blade", "cutlass", "sabre", "saber", "cdk", "ttk", "yama", "tushita", "rengoku", "spikey", "buddy", "midnight", "anchor", "hallow", "pole" }
local MELEE_KW = { "combat", "black leg", "electro", "water kung fu", "dragon claw", "superhuman", "death step", "sharkman", "electric claw", "dragon talon", "godhuman", "sanguine" }

local function HasAny(s, list)
	for i = 1, #list do
		if s:find(list[i], 1, true) then return true end
	end
	return false
end

local function FindLeftClickRemote(tool)
	if IsAlive(tool) and tool:IsA("Tool") then
		local c = fruitRemoteCache[tool]
		if IsAlive(c) and c:IsA("RemoteEvent") then return c end
		local direct = tool:FindFirstChild("LeftClickRemote")
		if direct and direct:IsA("RemoteEvent") then
			fruitRemoteCache[tool] = direct
			return direct
		end
		for _, d in ipairs(tool:GetDescendants()) do
			if d:IsA("RemoteEvent") and string.lower(d.Name):find("leftclick", 1, true) then
				fruitRemoteCache[tool] = d
				return d
			end
		end
	end
	return nil
end

local function ClassifyTool(tool)
	if not IsAlive(tool) or not tool:IsA("Tool") then return nil end
	local cached = toolClassCache[tool]
	if cached then return cached end

	local tip = string.lower(tostring(tool.ToolTip or ""))
	local name = string.lower(tostring(tool.Name or ""))
	local kind

	if tip ~= "" then
		if tip:find("fruit", 1, true) then kind = "Fruit"
		elseif tip:find("melee", 1, true) or tip:find("fighting", 1, true) then kind = "Melee"
		elseif tip:find("sword", 1, true) then kind = "Sword"
		elseif tip:find("gun", 1, true) then kind = "Gun" end
	end

	if not kind then
		if HasAny(name, FRUIT_KW) then kind = "Fruit"
		elseif HasAny(name, GUN_KW) then kind = "Gun"
		elseif HasAny(name, SWORD_KW) then kind = "Sword"
		elseif HasAny(name, MELEE_KW) then kind = "Melee"
		elseif FindLeftClickRemote(tool) then kind = "Fruit"
		else kind = "Melee" end
	end

	toolClassCache[tool] = kind
	return kind
end

local function FindTool(wantedType)
	local char = LocalPlayer.Character
	if IsAlive(char) then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") and ClassifyTool(t) == wantedType then return t end
		end
	end
	local bp = GetBackpack()
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") and ClassifyTool(t) == wantedType then return t end
		end
	end
	return nil
end

local lastEquipTry = 0
local function EquipSpecificTool(tool)
	local char, hum = GetCharState()
	if not char or not hum or not IsAlive(tool) then return nil end
	if tool.Parent ~= char then
		local now = os.clock()
		if (now - lastEquipTry) >= 0.25 then
			lastEquipTry = now
			hum:EquipTool(tool)
			if tool.Parent ~= char then
				tool.Parent = char
			end
		end
	end
	return tool
end

local function EquipToolByName(name)
	local needle = string.lower(tostring(name or ""))
	if needle == "" then return nil end
	local char = LocalPlayer.Character
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") and string.lower(t.Name):find(needle, 1, true) then return t end
		end
	end
	local bp = GetBackpack()
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") and string.lower(t.Name):find(needle, 1, true) then
				return EquipSpecificTool(t)
			end
		end
	end
	return nil
end

local function EnsureWeaponEquipped()
	local char, hum = GetCharState()
	if not char or not hum then return nil end
	local current = char:FindFirstChildOfClass("Tool")
	if current and ClassifyTool(current) == Config.WeaponType then
		return current
	end
	local wanted = FindTool(Config.WeaponType)
	if wanted then
		return EquipSpecificTool(wanted)
	end
	return current
end

local function StageFruitEquipped(fruitTool)
	local char = LocalPlayer.Character
	if not IsAlive(char) or not IsAlive(fruitTool) then return end
	if fruitTool.Parent ~= char then
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local commF = remotes and remotes:FindFirstChild("CommF_")
		if commF and commF:IsA("RemoteFunction") then
			commF:InvokeServer("EquipFruit", fruitTool.Name)
		end
	end
end

local remAttack, remHit, remShootGun, remVal2 = nil, nil, nil, nil
local lastRemoteScan = 0

local function ScanRemotesOnce()
	local now = os.clock()
	if (now - lastRemoteScan) < Config.RescanInterval and (remAttack or remHit or remShootGun) then
		return
	end
	lastRemoteScan = now

	local net = ReplicatedStorage:FindFirstChild("Modules")
	net = net and net:FindFirstChild("Net")
	if net then
		for _, obj in ipairs(net:GetChildren()) do
			if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
				local n = string.lower(obj.Name)
				if obj:IsA("RemoteEvent") and n:find("registerattack", 1, true) then remAttack = obj
				elseif obj:IsA("RemoteEvent") and n:find("registerhit", 1, true) then remHit = obj
				elseif obj:IsA("RemoteEvent") and n:find("shootgun", 1, true) then remShootGun = obj
				elseif n:find("validator2", 1, true) then remVal2 = obj end
			end
		end
	end
end

local lockedBossPart = nil

local function IsBossTarget(name)
	return BossTargets[name] == true
end

local function IsHakiColorTarget(name)
	return HakiColorTargets[name] == true
end

local function IsEventTarget(name)
	return EventTargets[name] == true
end

local lastCakeSpawnerCheck = 0
local cachedCakeSpawnerText = "Unknown"

local function GetCakePrinceSpawnerStatus()
	local now = os.clock()
	if (now - lastCakeSpawnerCheck) < 1.5 then
		return cachedCakeSpawnerText
	end
	lastCakeSpawnerCheck = now

	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	if not (commF and commF:IsA("RemoteFunction")) then
		return cachedCakeSpawnerText
	end

	local kq = commF:InvokeServer("CakePrinceSpawner")
	if kq == nil then return cachedCakeSpawnerText end

	local raw = tostring(kq)
	local left = tonumber(raw:match("%d+"))
	cachedCakeSpawnerText = left and (tostring(left) .. " mobs left") or raw
	return cachedCakeSpawnerText
end

local function FindLiveBoss(bossName)
	if not bossName or bossName == "" then return nil, false, nil end
	local aliases = ApiTargetAliases[bossName] or { bossName }
	local enemies = workspace:FindFirstChild("Enemies")

	for _, candidate in ipairs(aliases) do
		local boss = (enemies and enemies:FindFirstChild(candidate))
			or ReplicatedStorage:FindFirstChild(candidate)
		if not boss then
			local needle = string.lower(candidate)
			if enemies then
				for _, obj in ipairs(enemies:GetChildren()) do
					if obj:IsA("Model") and string.lower(obj.Name):find(needle, 1, true) then
						boss = obj
						break
					end
				end
			end
			if not boss then
				for _, obj in ipairs(ReplicatedStorage:GetChildren()) do
					if obj:IsA("Model") and string.lower(obj.Name):find(needle, 1, true) then
						boss = obj
						break
					end
				end
			end
		end
		local humanoid = boss and boss:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			local hrp = GetHRP(boss)
			if hrp then return hrp, true, boss end
		end
	end
	return nil, false, nil
end

local function IsModelAlive(part)
	if not IsAlive(part) or not part:IsA("BasePart") then return false end
	local model = part:FindFirstAncestorOfClass("Model")
	if not model or not IsAlive(model) then return false end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	return true
end

local function FindBaristaNpc()
	local RS = ReplicatedStorage
	for _, name in ipairs({ "Barista Cousin", "Barista" }) do
		local npc
		for _, loc in ipairs({ workspace:FindFirstChild("NPCs"), RS:FindFirstChild("NPCs") }) do
			if loc then
				npc = npc or loc:FindFirstChild(name)
			end
		end
		if npc then
			local pos = npc:GetPivot().Position
			if typeof(pos) == "Vector3" then
				return name, pos
			end
		end
	end
	return nil, nil
end

local function NormalizeColorName(s)
	s = string.lower(tostring(s or ""))
	s = s:gsub("[%s_%-]", "")
	return s
end

local function DealerMatchesTarget(targetColor)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	if not (commF and commF:IsA("RemoteFunction")) then return false, nil end

	local res = table.pack(commF:InvokeServer("ColorsDealer", "1"))
	if not res or res.n == 0 then return false, nil end

	local wanted = NormalizeColorName(targetColor)
	local detected = {}

	local function collect(v)
		local tv = typeof(v)
		if tv == "string" then
			table.insert(detected, v)
		elseif tv == "table" then
			for k, x in pairs(v) do
				if typeof(k) == "string" then table.insert(detected, k) end
				collect(x)
			end
		end
	end

	for i = 1, res.n do
		collect(res[i])
	end

	for _, item in ipairs(detected) do
		local norm = NormalizeColorName(item)
		if norm ~= "" and (norm == wanted or norm:find(wanted, 1, true)) then
			return true, item
		end
	end

	return false, table.concat(detected, ", ")
end

local lastBuyInvoke = 0
local lastDealerCheck = 0
local boughtHakiSession = {}

local function StepGlideToPos(pos, label, dt)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return false end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)

	questStatusLabel = tostring(label or "Moving")
	SetTopBarText(questStatusLabel)

	local targetPos = pos + Vector3.new(0, 3, 0)
	local delta = targetPos - hrp.Position
	local dist = delta.Magnitude
	if dist <= 6 then
		SetNoClipCached()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		return true
	end

	local maxStep = Config.GlideSpeed * realDt
	local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(nextPos, pos)
	return false
end

local function StepApproachExactPos(pos, label, dt)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return false end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)

	questStatusLabel = tostring(label or "Moving")
	SetTopBarText(questStatusLabel)

	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	local delta = pos - hrp.Position
	local dist = delta.Magnitude
	if dist <= 2.5 then
		hrp.CFrame = CFrame.new(pos)
		return true
	end

	local maxStep = Config.GlideSpeed * realDt
	local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or pos
	hrp.CFrame = CFrame.lookAt(nextPos, pos)
	return false
end

local function StepExitCursedShipIfNeeded(dt)
	if not IsInsideCursedShip() then return false end
	return not StepGlideToPos(CURSED_SHIP_EXIT_POS, "Exit Cursed Ship", dt)
end

local function StepFollowTarget(targetPart, label, dt)
	if not IsModelAlive(targetPart) then return end
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)

	activeFightLabel = tostring(label or "Boss")
	SetTopBarText(activeFightLabel)

	local cleanBoss = activeFightLabel:gsub("^Fight Boss ", "")
	local lowerBoss = string.lower(cleanBoss)
	if lowerBoss:find("cake prince", 1, true) or lowerBoss:find("dough king", 1, true) then
		if EnterCakeDomainIfNeeded(cleanBoss, targetPart.Position, true) then return end
	elseif lowerBoss:find("cake queen", 1, true) then
		if EnterCakeDomainIfNeeded("Cake Queen", targetPart.Position, true) then return end
	elseif lowerBoss:find("cursed captain", 1, true) and not IsInsideCursedShip() then
		StepApproachExactPos(CURSED_SHIP_ENTER_POS, "Enter Cursed Ship", dt)
		return
	end

	local targetPos = targetPart.Position + Vector3.new(0, Config.HoverHeight, 0)
	local delta = targetPos - hrp.Position
	local dist = delta.Magnitude
	local maxStep = Config.GlideSpeed * realDt
	local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos

	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(nextPos, targetPart.Position)
end

local function StepAutoBuyHakiColor(dt)
	activeBuyLabel = nil
	if not Config.AutoBuyHakiColor then return end
	local colorName = Config.HopTarget
	if not IsHakiColorTarget(colorName) then return end
	if boughtHakiSession[colorName] then
		activeBuyLabel = "Bought " .. colorName
		SetTopBarText(activeBuyLabel)
		return
	end

	local _, npcPos = FindBaristaNpc()
	if not npcPos then
		activeBuyLabel = "Haki: Wait Barista"
		SetTopBarText(activeBuyLabel)
		return
	end

	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end

	local now = os.clock()
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	local targetPos = npcPos + Vector3.new(0, 4, 0)
	local delta = targetPos - hrp.Position
	local dist = delta.Magnitude

	activeBuyLabel = "Buy " .. colorName
	SetTopBarText(activeBuyLabel)

	if dist > 7 then
		local maxStep = Config.GlideSpeed * realDt
		local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
		SetNoClipCached()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = CFrame.lookAt(nextPos, npcPos)
		return
	end

	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	if (now - lastDealerCheck) < 2.5 then return end
	lastDealerCheck = now

	local matched, info = DealerMatchesTarget(colorName)
	if not matched then
		activeBuyLabel = (info and info ~= "") and ("Dealer: " .. tostring(info)) or ("Haki: No " .. colorName)
		SetTopBarText(activeBuyLabel)
		return
	end

	if (now - lastBuyInvoke) < 2 then return end
	lastBuyInvoke = now

	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	if commF and commF:IsA("RemoteFunction") then
		local out = commF:InvokeServer("ColorsDealer", "2")
		print("[ColorsDealer 2]", colorName, out)
		boughtHakiSession[colorName] = true
		activeBuyLabel = "Bought " .. colorName
		SetTopBarText(activeBuyLabel)
	end
end

local function TravelToSea(requiredSea)
	local args = SeaTravelArgs[requiredSea]
	if not args then return false end
	if seaTravelAttempted then return true end
	local now = os.clock()
	if (now - lastSeaTravelAt) < 12 then return true end
	lastSeaTravelAt = now
	seaTravelAttempted = true

	local msg = "Teleport to " .. requiredSea
	seaNoticeText = msg
	seaNoticeUntil = now + 10
	SetTopBarText(msg)

	SyncAutoLoadQueue()
	task.spawn(function()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local commF = remotes and remotes:FindFirstChild("CommF_")
		if commF and commF:IsA("RemoteFunction") then
			commF:InvokeServer(table.unpack(args))
		end
	end)
	return true
end

local function CheckBossSeaMismatch(targetName)
	if not IsBossTarget(targetName) then return false end
	local requiredSea = BossSeaMap[targetName]
	if not requiredSea then return false end
	local currentSea = GetCurrentSea()
	if currentSea ~= "Unknown Sea" and currentSea ~= requiredSea then
		TravelToSea(requiredSea)
		return true
	end
	return false
end

local function FetchServer(targetName, forceFresh)
	local aliases = ApiTargetAliases[targetName] or { targetName }
	for _, apiName in ipairs(aliases) do
		local url = "https://raw.banana-hub.xyz/api/data/recent?name=" .. HttpService:UrlEncode(apiName)
		if forceFresh then url = url .. "&_t=" .. tostring(math.floor(os.clock())) .. "_" .. tostring(math.random(100, 999)) end
		local result = HttpService:JSONDecode(game:HttpGet(url))
		if type(result) == "table" and type(result.data) == "table" then
			for _, s in ipairs(result.data) do
				local age = s.createdAt and (DateTime.now().UnixTimestamp - DateTime.fromIsoDate(s.createdAt).UnixTimestamp) or math.huge
				local placeId = tonumber(s.placeid or s.placeId)
				local jobId = s.jobid or s.jobId
				local playersCount = tonumber(s.Players or s.players) or 12
				local entryName = tostring(s.name or "")
				local matchesName = (entryName == apiName)
					or (IsHakiColorTarget(targetName) and (
						entryName:lower():find(targetName:lower(), 1, true)
						or entryName:lower():find("haki", 1, true)
						or entryName:lower():find("aura", 1, true)
					))
					or (CakeBossTargets[targetName] and (
						entryName:lower():find("cake", 1, true)
						or entryName:lower():find("dough king", 1, true)
					))
					or ((targetName:lower():find("indra", 1, true) or apiName:lower():find("indra", 1, true)) and (
						entryName:lower():find("rip_indra", 1, true)
						or entryName:lower():find("rip indra", 1, true)
					))
				if matchesName and placeId == game.PlaceId and playersCount < 12
					and age < 600 and jobId and jobId ~= game.JobId and not tried[jobId] then
					return jobId
				end
			end
		end
	end
	return nil
end

local function SkipFailedJobAndHop(reason)
	if lastJobId and lastJobId ~= "" then
		tried[lastJobId] = true
	end
	busy = false
	hopInFlight = false
	hopGeneration = hopGeneration + 1
	SetTopBarStatus(reason or "Hop failed, wait...", 4)
end

local function HopToServer(targetName, immediate)
	if immediate then
		hopAttemptedThisServer = false
		hopInFlight = false
		busy = false
		hopGeneration = hopGeneration + 1
	end
	if hopInFlight or busy then return false end
	if not immediate and hopAttemptedThisServer then return false end

	if CheckBossSeaMismatch(targetName) then
		return false
	end

	if IsEventTarget(targetName) then
		local okEvt, evtLabel = CheckEventOrNpcPresent(targetName)
		if okEvt then
			SetTopBarText(evtLabel or targetName)
			return false
		end
	end

	if IsBossTarget(targetName) then
		local _, isAlive = FindLiveBoss(targetName)
		if isAlive then
			SetTopBarText("Boss alive -> Fight " .. targetName)
			return false
		end
	end

	SyncAutoLoadQueue()

	hopAttemptedThisServer = true
	hopInFlight = true
	busy = true
	hopGeneration = hopGeneration + 1
	local myGen = hopGeneration
	local useFresh = forceFreshNextHop
	forceFreshNextHop = false

	SetTopBarStatus("Finding " .. targetName .. "...", 6)
	local deadline = os.clock() + Config.HopSearchTimeout
	local attempt, jobId = 0, nil

	while os.clock() < deadline and myGen == hopGeneration do
		attempt = attempt + 1
		jobId = FetchServer(targetName, useFresh or attempt > 1)
		if jobId then break end
		task.wait(1)
	end

	if myGen ~= hopGeneration then
		hopInFlight = false
		busy = false
		return false
	end

	if not jobId then
		SetTopBarStatus("No server (" .. targetName .. ")", 6)
		noServerRetryAt = os.clock() + 8
		forceFreshNextHop = true
		table.clear(tried)
		hopInFlight = false
		busy = false
		return false
	end

	lastJobId = jobId
	tried[jobId] = true
	SetTopBarStatus("Hop to " .. tostring(jobId), 12)
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if browser and browser:IsA("RemoteFunction") then
		browser:InvokeServer("teleport", jobId)
	else
		TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer)
	end

	task.delay(12, function()
		if hopInFlight and myGen == hopGeneration then
			SkipFailedJobAndHop("Hop timeout")
		end
	end)
	return true
end

TeleportService.TeleportInitFailed:Connect(function(who)
	if who == LocalPlayer and hopInFlight then
		SkipFailedJobAndHop("Hop failed")
	end
end)

GuiService.ErrorMessageChanged:Connect(function(msg)
	if hopInFlight and type(msg) == "string" and msg ~= "" then
		SkipFailedJobAndHop("Hop error")
	end
end)

-- Combat
local lastAtk, lastFruit, lastGun, lastVal2 = 0, 0, 0, 0

local function CollectNearbyEnemies(hrp)
	local enemies = workspace:FindFirstChild("Enemies")
	local models, parts = {}, {}
	if not enemies then return models, parts end
	local r2 = Config.Range * Config.Range
	local hp = hrp.Position
	for _, m in ipairs(enemies:GetChildren()) do
		if m:IsA("Model") then
			local mh = m:FindFirstChildOfClass("Humanoid")
			local mp = GetHRP(m)
			if mh and mp and mh.Health > 0 then
				local d = mp.Position - hp
				if (d.X * d.X + d.Y * d.Y + d.Z * d.Z) <= r2 then
					table.insert(models, m)
					table.insert(parts, mp)
					if #parts >= Config.MaxHits then break end
				end
			end
		end
	end
	return models, parts
end

local function FireMeleeRemoteM1(tool, target, models, parts, now)
	if not IsAlive(tool) or (now - lastAtk) < Config.BurstInterval then return end
	lastAtk = now
	ScanRemotesOnce()
	if IsAlive(remAttack) then remAttack:FireServer(Config.BurstInterval) end
	if IsAlive(remHit) and target then
		local extra = {}
		for i = 2, #parts do table.insert(extra, { models[i], parts[i] }) end
		remHit:FireServer(target, extra)
	end
end

local function FireFruitRemoteM1(tool, hrp, target, models, parts, now)
	if (now - lastFruit) < Config.FruitInterval then return end
	local lc = FindLeftClickRemote(tool)
	if not IsAlive(lc) then return end

	lastFruit = now
	ScanRemotesOnce()
	local dir = target and ((target.Position - hrp.Position).Magnitude > 0.001 and (target.Position - hrp.Position).Unit or hrp.CFrame.LookVector) or hrp.CFrame.LookVector
	for _ = 1, 2 do
		if target then
			lc:FireServer(dir, 1, target.Position)
			lc:FireServer(target.Position)
		else
			lc:FireServer(dir, 1)
		end
	end
	if IsAlive(remAttack) then remAttack:FireServer(Config.FruitInterval) end
	if IsAlive(remHit) and target then
		local extra = {}
		for i = 2, #parts do table.insert(extra, { models[i], parts[i] }) end
		remHit:FireServer(target, extra)
	end
end

local function FireGunRemoteFast(tool, target, parts, now)
	if (now - lastGun) < Config.GunInterval then return end
	lastGun = now
	ScanRemotesOnce()
	local token = tool:GetAttribute("Token") or tool:GetAttribute("ValidatorToken")
	if IsAlive(remShootGun) then
		if token ~= nil then remShootGun:FireServer(target.Position, parts, token)
		else remShootGun:FireServer(target.Position, parts) end
	end
	if Config.SendValidator2Extra and IsAlive(remVal2) and (now - lastVal2) >= Config.Validator2Cooldown then
		lastVal2 = now
		if remVal2:IsA("RemoteEvent") then remVal2:FireServer(tool, target.Position, token)
		elseif remVal2:IsA("RemoteFunction") then remVal2:InvokeServer(tool, target.Position, token) end
	end
end

local function AttackStep()
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end

	local models, parts = CollectNearbyEnemies(hrp)
	if #parts == 0 then return end
	local target = parts[1]
	local now = os.clock()

	if Config.DoubleDamage then
		local melee = FindTool("Melee")
		local fruit = FindTool("Fruit")
		if melee then EquipSpecificTool(melee) end
		if fruit then StageFruitEquipped(fruit) end

		if Config.FastAttack then
			if melee then FireMeleeRemoteM1(melee, target, models, parts, now) end
			if fruit then FireFruitRemoteM1(fruit, hrp, target, models, parts, now) end
		end
		return
	end

	local tool = EnsureWeaponEquipped()
	if not Config.FastAttack or not IsAlive(tool) then return end

	local kind = ClassifyTool(tool) or Config.WeaponType
	if kind == "Fruit" then
		FireFruitRemoteM1(tool, hrp, target, models, parts, now)
		return
	end
	if kind == "Gun" then
		FireGunRemoteFast(tool, target, parts, now)
		return
	end

	FireMeleeRemoteM1(tool, target, models, parts, now)
end

local function IsRaidActive()
	local enemies = workspace:FindFirstChild("Enemies")
	if not IsAlive(enemies) then return false, 0 end
	local count = 0
	for _, m in ipairs(enemies:GetChildren()) do
		local hum = m:FindFirstChildOfClass("Humanoid")
		local hrp = m:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 and (hrp.Position - CASTLE_POS).Magnitude < CASTLE_RADIUS then
			count = count + 1
		end
	end
	return count > 0, count
end

local function GetCastleRaidStatus()
	local enemies = workspace:FindFirstChild("Enemies")
	if not IsAlive(enemies) then return 0, nil, nil end
	local _, _, hrp = GetCharState()
	local refPos = hrp and hrp.Position or CASTLE_POS
	local count = 0
	local bestPart, bestName, bestDist = nil, nil, math.huge

	for _, m in ipairs(enemies:GetChildren()) do
		if m:IsA("Model") then
			local hum = m:FindFirstChildOfClass("Humanoid")
			local mp = m:FindFirstChild("HumanoidRootPart") or GetHRP(m)
			if hum and mp and hum.Health > 0 and (mp.Position - CASTLE_POS).Magnitude < CASTLE_RADIUS then
				count = count + 1
				local d = (mp.Position - refPos).Magnitude
				if d < bestDist then
					bestDist = d
					bestPart = mp
					bestName = m.Name
				end
			end
		end
	end
	return count, bestPart, bestName
end

local function CanRunAutoPirate()
	local sea = GetCurrentSea()
	if sea == "Sea 3" then return true end
	local raid = IsRaidActive()
	if raid then return true end
	local _, _, hrp = GetCharState()
	if hrp and (hrp.Position - CASTLE_POS).Magnitude < 2500 then return true end
	return sea == "Unknown Sea"
end

-- Yama & Tushita
local lastEliteProgressCheck = 0
local cachedEliteProgress = 0
local lastEliteQuestTry = 0

local function GetEliteProgress()
	local now = os.clock()
	if (now - lastEliteProgressCheck) < 2.0 then
		return cachedEliteProgress
	end
	lastEliteProgressCheck = now
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	if commF and commF:IsA("RemoteFunction") then
		local progress = commF:InvokeServer("EliteHunter", "Progress")
		if tonumber(progress) then
			cachedEliteProgress = tonumber(progress)
		end
	end
	return cachedEliteProgress
end

local ELITE_NAMES = { "diablo", "deandre", "urban" }
local function FindLiveElite()
	local enemies = workspace:FindFirstChild("Enemies")
	if not enemies then return nil, nil end
	for _, obj in ipairs(enemies:GetChildren()) do
		if obj:IsA("Model") then
			local lower = string.lower(obj.Name)
			for _, ename in ipairs(ELITE_NAMES) do
				if lower:find(ename, 1, true) then
					local hum = obj:FindFirstChildOfClass("Humanoid")
					local hrp = GetHRP(obj)
					if hum and hrp and hum.Health > 0 then
						return hrp, obj.Name
					end
				end
			end
		end
	end
	return nil, nil
end

local function AcceptEliteQuest()
	local now = os.clock()
	if (now - lastEliteQuestTry) < 5 then return end
	lastEliteQuestTry = now
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	if commF and commF:IsA("RemoteFunction") then
		commF:InvokeServer("EliteHunter")
	end
end

local function FindRipIndra()
	for _, name in ipairs({ "rip_indra True Form", "rip_indra" }) do
		local hrp, alive, model = FindLiveBoss(name)
		if alive and hrp then return hrp, model end
	end
	return nil, nil
end

local function GetQuestTorches()
	local map = workspace:FindFirstChild("Map")
	local turtle = map and map:FindFirstChild("Turtle")
	local questTorches = turtle and turtle:FindFirstChild("QuestTorches")
	if not questTorches then return {} end
	local list = {}
	for i = 1, 5 do
		local t = questTorches:FindFirstChild("Torch" .. tostring(i))
		if t then table.insert(list, t) end
	end
	return list
end

local function GetTorchPos(torch)
	if not torch then return nil end
	if torch:IsA("BasePart") then return torch.Position end
	if torch:IsA("Model") then
		return torch:GetPivot().Position
	end
	local p = torch:FindFirstChildWhichIsA("BasePart", true)
	return p and p.Position or nil
end

local function IsTorchLit(torch)
	if not torch then return true end
	if torch:GetAttribute("Lit") == true or torch:GetAttribute("Active") == true then return true end
	for _, d in ipairs(torch:GetDescendants()) do
		if d:IsA("Fire") or d:IsA("PointLight") then
			if d.Enabled then return true end
		end
	end
	return false
end

local function StepAutoYamaHop(dt)
	if HasSword("Yama") then
		questStatusLabel = "You already have Yama"
		SetTopBarText(questStatusLabel)
		SetToggleValue("AutoYamaHop", false)
		return
	end

	local progress = GetEliteProgress()
	if progress >= 30 then
		questStatusLabel = "Get Yama (" .. tostring(progress) .. "/30)"
		local reached = StepGlideToPos(YAMA_SHRINE_POS, questStatusLabel, dt)
		if reached then
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local commF = remotes and remotes:FindFirstChild("CommF_")
			if commF and commF:IsA("RemoteFunction") then
				commF:InvokeServer("Loadouts")
			end
		end
		return
	end

	local elitePart, eliteName = FindLiveElite()
	if elitePart then
		AcceptEliteQuest()
		EnsureWeaponEquipped()
		StepFollowTarget(elitePart, "Elite " .. tostring(eliteName), dt)
		return
	end

	questStatusLabel = "Elite " .. tostring(progress) .. "/30 - Hop"
	SetTopBarText(questStatusLabel)
	if not hopInFlight and not hopAttemptedThisServer and os.clock() >= noServerRetryAt then
		task.spawn(function()
			forceFreshNextHop = true
			HopToServer("Dough King", false)
		end)
	end
end

local function StepAutoTushitaHop(dt)
	if HasSword("Tushita") then
		questStatusLabel = "You already have Tushita"
		SetTopBarText(questStatusLabel)
		SetToggleValue("AutoTushitaHop", false)
		return
	end

	local ripPart = FindRipIndra()
	if not ripPart then
		questStatusLabel = "Hop rip_indra"
		SetTopBarText(questStatusLabel)
		if not hopInFlight and not hopAttemptedThisServer and os.clock() >= noServerRetryAt then
			task.spawn(function()
				forceFreshNextHop = true
				HopToServer("rip_indra", false)
			end)
		end
		return
	end

	local torches = GetQuestTorches()
	local nextTorchPos = nil
	local nextTorchIdx = nil
	for i, t in ipairs(torches) do
		if not IsTorchLit(t) then
			nextTorchPos = GetTorchPos(t)
			nextTorchIdx = i
			break
		end
	end

	if not nextTorchPos then
		questStatusLabel = "Tushita torches lit"
		SetTopBarText(questStatusLabel)
		return
	end

	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end

	EquipToolByName("Torch")
	local reached = StepGlideToPos(nextTorchPos, "Torch " .. tostring(nextTorchIdx) .. "/5", dt)
	if not reached then
		local distHydra = (hrp.Position - HYDRA_PORTAL_POS).Magnitude
		if distHydra < 120 then
			StepGlideToPos(WATERFALL_PORTAL_POS, "Portal -> Turtle", dt)
		end
	else
		local map = workspace:FindFirstChild("Map")
		local turtle = map and map:FindFirstChild("Turtle")
		local questTorches = turtle and turtle:FindFirstChild("QuestTorches")
		if questTorches then
			for _, d in ipairs(questTorches:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					fireproximityprompt(d)
				elseif d:IsA("ClickDetector") then
					fireclickdetector(d)
				end
			end
		end
	end
end

local function FormatHMS(sec)
	sec = math.max(0, math.floor(sec or 0))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	return string.format("%02d:%02d:%02d", h, m, s)
end

local fluentSrc = game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua")
print("[tawxm] Step 4: Fluent bytes =", #fluentSrc)
local Fluent = loadstring(fluentSrc)()
print("[tawxm] Step 5: Fluent loaded")

local MoonPara, TimePara, KeyChalicePara, RaidPara, PlayersPara, CakeMobPara = nil, nil, nil, nil, nil, nil

local function SafeSetPara(para, txt)
	if not para then return end
	if para.SetDesc then para:SetDesc(txt)
	elseif para.SetContent then para:SetContent(txt) end
end

FluentWindow = Fluent:CreateWindow({
	Title = "tawxm",
	SubTitle = "Fluent",
	TabWidth = 115,
	Size = UDim2.fromOffset(470, 325),
	Acrylic = false,
	Theme = "Dark",
	MinimizeKey = Enum.KeyCode.LeftControl,
})

local Tabs = {
	Status = FluentWindow:AddTab({ Title = "Server Status", Icon = "activity" }),
	Hop = FluentWindow:AddTab({ Title = "Auto Hop", Icon = "globe" }),
	Farm = FluentWindow:AddTab({ Title = "Farm", Icon = "swords" }),
	Setting = FluentWindow:AddTab({ Title = "Setting", Icon = "settings" }),
}

MoonPara = Tabs.Status:AddParagraph({ Title = "Moon", Content = "0%" })
TimePara = Tabs.Status:AddParagraph({ Title = "Server Time", Content = "00:00:00" })
KeyChalicePara = Tabs.Status:AddParagraph({ Title = "Fist / Chalice Prediction", Content = "04:00:00" })
RaidPara = Tabs.Status:AddParagraph({ Title = "Raid Castle", Content = "None" })
CakeMobPara = Tabs.Status:AddParagraph({ Title = "Cake Prince Spawner", Content = "Unknown" })
PlayersPara = Tabs.Status:AddParagraph({ Title = "Players", Content = "0/12" })

UpdateServerStatusTab = function()
	local ep = GetServerEpochSec()
	local rem4h = FOUR_HOURS - (ep % FOUR_HOURS)
	if rem4h >= FOUR_HOURS then rem4h = 0 end
	local raid, mobCount = IsRaidActive()
	local cakeStatus = GetCakePrinceSpawnerStatus()
	SafeSetPara(MoonPara, tostring(GetMoonPercent()) .. "%")
	SafeSetPara(TimePara, FormatHMS(workspace.DistributedGameTime))
	SafeSetPara(KeyChalicePara, FormatHMS(rem4h))
	SafeSetPara(RaidPara, raid and ("Active: " .. tostring(mobCount) .. " mobs") or "No raid")
	SafeSetPara(CakeMobPara, cakeStatus)
	SafeSetPara(PlayersPara, tostring(#Players:GetPlayers()) .. "/12")
end

Tabs.Hop:AddDropdown("HopTarget", {
	Title = "Hop Target",
	Values = HopTargets,
	Multi = false,
	Default = Config.HopTarget,
	Callback = function(v)
		Config.HopTarget = v
		lockedBossPart = nil
		cakeDomainEntered = false
		cakeQueenSleighDone = false
		checkMissingSince = nil
		noServerRetryAt = 0
		hopAttemptedThisServer = false
		lastDealerCheck = 0
		SaveConfig()
		CheckBossSeaMismatch(v)
	end,
})
UI_Toggles.AutoHop = Tabs.Hop:AddToggle("AutoHop", {
	Title = "Auto Hop",
	Default = Config.AutoHop,
	Callback = function(v)
		Config.AutoHop = v
		checkMissingSince = nil
		noServerRetryAt = 0
		hopAttemptedThisServer = false
		SaveConfig()
		if v then CheckBossSeaMismatch(Config.HopTarget) end
	end,
})
Tabs.Hop:AddButton({
	Title = "Hop Now",
	Callback = function() task.spawn(function() HopToServer(Config.HopTarget, true) end) end,
})

UI_Toggles.AutoFarmTarget = Tabs.Farm:AddToggle("AutoFarmTarget", {
	Title = "Auto Farm Target",
	Default = Config.AutoFarmTarget,
	Callback = function(v)
		Config.AutoFarmTarget = v
		if not v then
			lockedBossPart = nil
			cakeDomainEntered = false
			cakeQueenSleighDone = false
		end
		SaveConfig()
	end,
})
UI_Toggles.AutoPirate = Tabs.Farm:AddToggle("AutoPirate", {
	Title = "Auto Pirate",
	Default = Config.AutoPirate,
	Callback = function(v)
		Config.AutoPirate = v
		SaveConfig()
	end,
})
UI_Toggles.AutoBuyHakiColor = Tabs.Farm:AddToggle("AutoBuyHakiColor", {
	Title = "Auto Buy Haki Color",
	Default = Config.AutoBuyHakiColor,
	Callback = function(v)
		Config.AutoBuyHakiColor = v
		lastDealerCheck = 0
		activeBuyLabel = v and ("Haki: Check " .. tostring(Config.HopTarget)) or nil
		SetTopBarText(activeBuyLabel or "tawxm")
		SaveConfig()
	end,
})
UI_Toggles.AutoYamaHop = Tabs.Farm:AddToggle("AutoYamaHop", {
	Title = "Auto Yama (Hop)",
	Default = Config.AutoYamaHop,
	Callback = function(v)
		Config.AutoYamaHop = v
		lastEliteProgressCheck = 0
		swordCache["yama"] = nil
		inventorySwordState.at = 0
		hopAttemptedThisServer = false
		SaveConfig()
		if v then
			task.spawn(function()
				if HasSword("Yama") then
					SetTopBarText("You already have Yama")
				end
			end)
		end
	end,
})
UI_Toggles.AutoTushitaHop = Tabs.Farm:AddToggle("AutoTushitaHop", {
	Title = "Auto Tushita (Hop)",
	Default = Config.AutoTushitaHop,
	Callback = function(v)
		Config.AutoTushitaHop = v
		swordCache["tushita"] = nil
		inventorySwordState.at = 0
		hopAttemptedThisServer = false
		SaveConfig()
		if v then
			task.spawn(function()
				if HasSword("Tushita") then
					SetTopBarText("You already have Tushita")
				end
			end)
		end
	end,
})
Tabs.Farm:AddButton({
	Title = "Check Yama / Tushita (LoadItem)",
	Callback = function()
		task.spawn(function()
			local hy, ht = CheckInventoryYamaTushita(true)
			SetTopBarStatus("Y:" .. (hy and "YES" or "NO") .. " | T:" .. (ht and "YES" or "NO"), 5)
		end)
	end,
})

Tabs.Setting:AddToggle("AutoLoadScript", {
	Title = "Auto Load Script",
	Default = Config.AutoLoadScript,
	Callback = function(v)
		Config.AutoLoadScript = v
		SaveConfig()
		SyncAutoLoadQueue()
	end,
})
Tabs.Setting:AddInput("ScriptUrl", {
	Title = "Script URL",
	Default = Config.ScriptUrl,
	Placeholder = "https://...",
	Finished = true,
	Callback = function(v)
		Config.ScriptUrl = tostring(v or "")
		SaveConfig()
		SyncAutoLoadQueue()
	end,
})
Tabs.Setting:AddToggle("FastAttack", {
	Title = "Fast Attack",
	Default = Config.FastAttack,
	Callback = function(v) Config.FastAttack = v; SaveConfig() end,
})
Tabs.Setting:AddToggle("DoubleDamage", {
	Title = "Double Damage",
	Default = Config.DoubleDamage,
	Callback = function(v) Config.DoubleDamage = v; SaveConfig() end,
})
Tabs.Setting:AddDropdown("WeaponType", {
	Title = "Weapon",
	Values = { "Melee", "Sword", "Gun", "Fruit" },
	Multi = false,
	Default = Config.WeaponType,
	Callback = function(v)
		Config.WeaponType = v
		SaveConfig()
		EnsureWeaponEquipped()
	end,
})
Tabs.Setting:AddSlider("GlideSpeed", {
	Title = "Glide Speed",
	Min = 60,
	Max = 250,
	Default = Config.GlideSpeed,
	Rounding = 0,
	Callback = function(v) Config.GlideSpeed = tonumber(v) or Config.GlideSpeed; SaveConfig() end,
})

FluentWindow:SelectTab(1)
print("[tawxm] Step 6: UI Ready")

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.LeftControl and FluentWindow and FluentWindow.Minimize then
		FluentWindow:Minimize()
	end
end)

task.spawn(function()
	while true do
		task.wait(0.5)
		UpdateServerStatusTab()
		EnableArmamentHaki()

		local now = os.clock()
		local targetName = Config.HopTarget
		local isBoss = IsBossTarget(targetName)
		local isEvent = IsEventTarget(targetName)
		local isHaki = IsHakiColorTarget(targetName)
		local seaMismatch = isBoss and CheckBossSeaMismatch(targetName) or false

		local bossPart, isBossAlive = nil, false
		if not seaMismatch and isBoss then
			bossPart, isBossAlive = FindLiveBoss(targetName)
		end

		local eventOk, eventLabel = false, nil
		if isEvent then
			eventOk, eventLabel = CheckEventOrNpcPresent(targetName)
		end

		local isWorking = Config.AutoHop or Config.AutoFarmTarget or Config.AutoPirate or Config.AutoBuyHakiColor or Config.AutoYamaHop or Config.AutoTushitaHop or hopInFlight or busy or inventorySwordState.checking or (activeFightLabel ~= nil) or (activeBuyLabel ~= nil) or (questStatusLabel ~= nil) or (hopStatusOverride and now < hopStatusUntil)
		SetTopBarWorking(isWorking)

		local hasTargetHere = (isBoss and isBossAlive) or (isEvent and eventOk) or isHaki
		if hasTargetHere or not Config.AutoHop or seaMismatch then
			checkMissingSince = nil
		elseif not checkMissingSince then
			checkMissingSince = now
		end

		if not seaMismatch then
			if now < seaNoticeUntil and seaNoticeText ~= "" then
				SetTopBarText(seaNoticeText)
			elseif inventorySwordState.checking then
				SetTopBarText("Checking Yama / Tushita...")
			elseif questStatusLabel then
				SetTopBarText(questStatusLabel)
			elseif hopStatusOverride and now < hopStatusUntil then
				SetTopBarText(hopStatusOverride)
			elseif activeBuyLabel then
				SetTopBarText(activeBuyLabel)
			elseif isBoss and isBossAlive then
				SetTopBarText("Fight Boss " .. tostring(targetName))
			elseif isEvent and eventOk then
				SetTopBarText(eventLabel or targetName)
			elseif Config.AutoHop and isHaki then
				if not hopInFlight and not hopAttemptedThisServer and now >= noServerRetryAt and (now - lastHopTry) >= Config.HopDelay then
					lastHopTry = now
					task.spawn(function() HopToServer(targetName, false) end)
				end
			elseif Config.AutoHop and checkMissingSince then
				local remain = math.max(0, math.ceil(5 - (now - checkMissingSince)))
				if remain > 0 then
					SetTopBarText((isBoss and "Check boss " or "Check event ") .. tostring(remain) .. "s")
				elseif not hopInFlight and not hopAttemptedThisServer and now >= noServerRetryAt and (now - lastHopTry) >= Config.HopDelay then
					lastHopTry = now
					task.spawn(function() HopToServer(targetName, false) end)
				end
			elseif Config.AutoFarmTarget and isBoss and not isBossAlive then
				SetTopBarText("Wait boss " .. targetName)
			elseif activeFightLabel then
				SetTopBarText(activeFightLabel)
			else
				SetTopBarText("tawxm")
			end
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	activeFightLabel = nil
	questStatusLabel = nil

	if Config.AutoYamaHop then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then
			TravelToSea("Sea 3")
			return
		end
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoYamaHop(dt)
	elseif Config.AutoTushitaHop then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then
			TravelToSea("Sea 3")
			return
		end
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoTushitaHop(dt)
	elseif Config.AutoFarmTarget and IsBossTarget(Config.HopTarget) then
		if CheckBossSeaMismatch(Config.HopTarget) then return end
		local isCursedCaptain = string.lower(tostring(Config.HopTarget)):find("cursed captain", 1, true) ~= nil
		if not isCursedCaptain and StepExitCursedShipIfNeeded(dt) then return end
		EnsureWeaponEquipped()
		local bossPart, isBossAlive = FindLiveBoss(Config.HopTarget)
		if isBossAlive and IsModelAlive(bossPart) then
			lockedBossPart = bossPart
			StepFollowTarget(lockedBossPart, "Fight Boss " .. tostring(Config.HopTarget), dt)
		else
			lockedBossPart = nil
		end
	elseif Config.AutoPirate and CanRunAutoPirate() then
		if StepExitCursedShipIfNeeded(dt) then return end
		EnsureWeaponEquipped()
		local count, raidPart, raidName = GetCastleRaidStatus()
		if count > 0 and IsModelAlive(raidPart) then
			StepFollowTarget(raidPart, "Fight " .. tostring(raidName or "Raid castle"), dt)
		end
	elseif Config.AutoBuyHakiColor and IsHakiColorTarget(Config.HopTarget) then
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoBuyHakiColor(dt)
	else
		lockedBossPart = nil
		activeBuyLabel = nil
	end

	AttackStep()
end)
