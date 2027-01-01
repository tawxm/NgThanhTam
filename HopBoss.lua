local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = pcall(function() return game:GetService("VirtualInputManager") end) and game:GetService("VirtualInputManager") or nil

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local ConfigFile = "tawxm_config.json"
local FOUR_HOURS = 4 * 3600
local CASTLE_POS = Vector3.new(-5060.4, 317.0, -3193.2)
local CASTLE_RADIUS = 1000
local CAKE_PRINCE_DOUGH_POS = Vector3.new(-2134.81, 70.46, -12400.38)
local CAKE_QUEEN_SLEIGH_DIST = 420
local CAKE_QUEEN_TWEEN_DIRECT_DIST = 260
local CAKE_QUEEN_SPAWN_DELAY = 30
local CAKE_QUEEN_CUTSCENE_WAIT = 8
local HYDRA_PORTAL_POS = Vector3.new(5714.06, 19.27, 255.34)
local WATERFALL_PORTAL_POS = Vector3.new(-5092.0, 314.5, -3155.0)
local YAMA_SHRINE_POS = Vector3.new(7527.0, 338.0, -2865.0)
local CURSED_SHIP_ENTER_POS = Vector3.new(-6501.80, 85.01, -123.81)
local CURSED_SHIP_EXIT_POS = Vector3.new(921.78, 125.54, 32843.11)
local BLUE_GEAR_MESH_ID = "10153114969"

local ISLAND_PORTALS = {
	{ Name = "Castle", Pos = Vector3.new(-5092.0, 314.5, -3155.0) },
	{ Name = "Hydra", Pos = Vector3.new(5714.06, 19.27, 255.34) },
	{ Name = "Turtle", Pos = Vector3.new(-12462.0, 374.0, -7552.0) },
	{ Name = "Mansion", Pos = Vector3.new(-12550.0, 337.0, -7425.0) },
	{ Name = "Port", Pos = Vector3.new(-289.0, 43.0, 5580.0) },
	{ Name = "SeaOfTreats", Pos = Vector3.new(-2095.0, 70.0, -12395.0) },
	{ Name = "Cafe", Pos = Vector3.new(-382.0, 73.0, 290.0) },
	{ Name = "Jungle", Pos = Vector3.new(-1249.0, 12.0, 342.0) },
}

local Config = {
	AutoHop = false,
	HopTarget = "Dough King",
	HopDelay = 4,
	HopSearchTimeout = 5,
	AutoFarmTarget = false,
	AutoPirate = false,
	AutoBuyHakiColor = false,
	AutoYamaHop = false,
	AutoTushitaHop = false,
	AutoPullLever = false,
	AutoLoadScript = false,
	ScriptUrl = "",
	FastAttack = true,
	DoubleDamage = false,
	WeaponType = "Melee",
	HoverHeight = 14,
	GlideSpeed = 170,
	Range = 185,
	MaxHits = 32,
	BurstInterval = 0.008,
	GunInterval = 0.012,
	FruitInterval = 0.008,
	GunReloadWait = 0.15,
	RescanInterval = 1.0,
	SendValidator2Extra = true,
	Validator2Cooldown = 0.06,
	FallbackClickCooldown = 0.08,
	UseIslandPortals = true,
	PortalMinDist = 1800,
	AutoEquipWhenFarming = true,
	UseRenderStepped = false,
	AutoMastery = false,
	MasterySlot = "Z",
	MasteryCooldown = 1.2,
	MasteryHealthPercent = 30,
	DebugGun = false,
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
	["NearFullMoon"] = { "FullMoon", "NearFullMoon" },
	["FullMoon"] = { "FullMoon" },
	["Mirage"] = { "Mirage", "MysticIsland", "Mirage Island" },
	["Raid Castle"] = { "Raid Castle", "Castle Raid", "Pirate Raid", "RaidCastle" },
	["Near4Hours"] = { "Near4Hours", "4Hours", "Chalice", "Fist" },
	["Pure Red"] = { "Pure Red", "PureRed", "Haki Color", "Aura Color" },
	["Snow White"] = { "Snow White", "SnowWhite", "Haki Color", "Aura Color" },
	["Winter Sky"] = { "Winter Sky", "WinterSky", "Haki Color", "Aura Color" },
	["Cake Prince"] = { "Cake Prince", "Cake Queen", "Dough King" },
	["Cake Queen"] = { "Cake Queen", "Cake Prince", "Dough King" },
	["Dough King"] = { "Dough King", "Cake Prince" },
	["Tyrant of the Skies"] = { "Tyrant of the Skies", "Tyrant", "Tiki Boss" },
	["Soul Reaper"] = { "Soul Reaper", "Reaper", "Hallow Scythe" },
	["Darkbeard"] = { "Darkbeard", "Blackbeard" },
	["Cursed Captain"] = { "Cursed Captain", "CursedShip", "Cursed Ship" },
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

local function GetCommF()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	if commF and commF:IsA("RemoteFunction") then return commF end
	return nil
end

local function GetCommE()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commE = remotes and remotes:FindFirstChild("CommE")
	if commE and commE:IsA("RemoteEvent") then return commE end
	return nil
end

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
		pcall(function() writefile(ConfigFile, HttpService:JSONEncode(Config)) end)
	end
end

local function LoadConfig()
	if type(isfile) == "function" and type(readfile) == "function" and isfile(ConfigFile) then
		local ok, raw = pcall(readfile, ConfigFile)
		if ok and type(raw) == "string" and raw ~= "" then
			local okDec, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
			if okDec and type(decoded) == "table" then
				for k, v in pairs(decoded) do
					if Config[k] ~= nil and typeof(v) == typeof(Config[k]) then
						Config[k] = v
					end
				end
			end
		end
	end
	Config.AutoHop = false
	Config.AutoYamaHop = false
	Config.AutoTushitaHop = false
	Config.AutoPullLever = false
end

LoadConfig()

local lastBusoToggle = 0
local function EnableArmamentHaki()
	local char = LocalPlayer.Character
	if not char or char:FindFirstChild("HasBuso") then return end
	local now = os.clock()
	if (now - lastBusoToggle) < 1.5 then return end
	lastBusoToggle = now
	local commF = GetCommF()
	if commF then pcall(function() commF:InvokeServer("Buso") end) end
end

local function QueueScriptOnTeleport(code)
	if type(code) ~= "string" or code == "" then return end
	local q = (typeof(queue_on_teleport) == "function" and queue_on_teleport)
		or (typeof(syn) == "table" and typeof(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
		or (typeof(fluxus) == "table" and typeof(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
	if q then pcall(q, code) end
end

local function BuildAutoLoadPayload()
	if Config.ScriptUrl ~= "" then
		return string.format("loadstring(game:HttpGet(%q))()", Config.ScriptUrl)
	end
	if type(isfile) == "function" and type(readfile) == "function" and isfile("tawxm.lua") then
		local ok, src = pcall(readfile, "tawxm.lua")
		if ok then return src end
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

local joinServerClock = os.clock()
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
local cakeQueenSleighCalled = false
local cakeQueenCutsceneUntil = 0
local hopStatusOverride = nil
local hopStatusUntil = 0
local tushitaPortalEntered = false
local lastPortalPromptAt = 0
local lastPortalUseAt = 0

local SetTopBarText = function(_) end
local SetTopBarWorking = function(_) end
local UpdateServerStatusTab = function() end
local LunaWindow = nil
local UI_Toggles = {}
local UI_Controls = {}

local function SetToggleValue(key, val)
	Config[key] = val
	SaveConfig()
	local t = UI_Toggles[key]
	if t and t.Set then pcall(function() t:Set(val) end)
	elseif t and t.SetValue then pcall(function() t:SetValue(val) end) end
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
		or model:FindFirstChild("Head")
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

local function FindToolAnywhere(name)
	local needle = string.lower(tostring(name or ""))
	if needle == "" then return nil end
	local bp = GetBackpack()
	local char = LocalPlayer.Character
	for _, place in ipairs({ char, bp }) do
		if place then
			for _, t in ipairs(place:GetChildren()) do
				if t:IsA("Tool") and string.lower(t.Name):find(needle, 1, true) then
					return t
				end
			end
		end
	end
	return nil
end

local ITEM_IDS = {
	[135] = "Yama", [1202] = "Yama",
	[136] = "Tushita", [1203] = "Tushita",
	[555] = "Mirror Fractal",
}

local itemValuesCache = { data = {}, ok = false, at = 0, fetching = false }
local gcCache = { items = {}, at = 0, scanning = false }
local WANTED_GC_ITEMS = { ["Mirror Fractal"] = true, Yama = true, Tushita = true }

local function RefreshItemValues(force)
	local now = os.clock()
	if itemValuesCache.fetching then return itemValuesCache.data, itemValuesCache.ok end
	if not force and (now - itemValuesCache.at) < 10 and next(itemValuesCache.data) ~= nil then
		return itemValuesCache.data, itemValuesCache.ok
	end
	itemValuesCache.fetching = true

	local net = ReplicatedStorage:FindFirstChild("Modules")
	net = net and net:FindFirstChild("Net")
	local rf = net and net:FindFirstChild("RF/GetAllItemValues")

	local ok, values = false, nil
	if rf and rf:IsA("RemoteFunction") then
		ok, values = pcall(function() return rf:InvokeServer() end)
	end

	local items = {}
	if ok and type(values) == "table" then
		for _, v in pairs(values) do
			local name = type(v) == "table" and ITEM_IDS[v.ItemId] or nil
			if name then
				items[name] = items[name] or {}
				if v.Key == "IsOwned" then
					items[name].IsOwned = (items[name].IsOwned == true) or (v.Value == true)
				else
					items[name][v.Key] = v.Value
				end
			end
		end
		itemValuesCache.data = items
		itemValuesCache.ok = true
	else
		itemValuesCache.ok = false
	end

	itemValuesCache.at = os.clock()
	itemValuesCache.fetching = false
	return itemValuesCache.data, itemValuesCache.ok
end

local function ScanGCItems(force)
	local now = os.clock()
	if gcCache.scanning then return gcCache.items end
	if not force and (now - gcCache.at) < 12 then return gcCache.items end
	if type(getgc) ~= "function" then return gcCache.items end
	gcCache.scanning = true
	task.spawn(function()
		local found = {}
		local ok, list = pcall(getgc, true)
		if ok and type(list) == "table" then
			for _, t in ipairs(list) do
				if type(t) == "table" then
					local name = rawget(t, "Name")
					if type(name) == "string" and WANTED_GC_ITEMS[name]
						and (rawget(t, "Count") or rawget(t, "Mastery")) then
						found[string.lower(name)] = true
					end
				end
			end
		end
		gcCache.items = found
		gcCache.at = os.clock()
		gcCache.scanning = false
	end)
	return gcCache.items
end

local function HasItemFromRemote(itemName, force)
	local items, ok = RefreshItemValues(force)
	if ok and items[itemName] and items[itemName].IsOwned == true then
		return true
	end
	if FindToolAnywhere(itemName) then
		return true
	end
	local gcItems = ScanGCItems(false)
	return gcItems[string.lower(tostring(itemName or ""))] == true
end

local function TeleportDirectToPos(pos, lookAtPos)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp or not pos then return false end
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = lookAtPos and CFrame.lookAt(pos, lookAtPos) or CFrame.new(pos)
	return true
end

local function TryFirePortalAt(pos)
	local now = os.clock()
	if (now - lastPortalPromptAt) < 2.0 then return false end
	lastPortalPromptAt = now
	local fired = false
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and (d.Position - pos).Magnitude <= 55 then
			for _, child in ipairs(d:GetDescendants()) do
				if child:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
					pcall(fireproximityprompt, child)
					fired = true
				elseif child:IsA("ClickDetector") and type(fireclickdetector) == "function" then
					pcall(fireclickdetector, child)
					fired = true
				end
			end
		end
	end
	return fired
end

local function FindNearestIslandPortal(fromPos, targetPos)
	local bestPortal, bestTargetDist = nil, math.huge
	for _, p in ipairs(ISLAND_PORTALS) do
		local dTarget = (p.Pos - targetPos).Magnitude
		local dSelf = (p.Pos - fromPos).Magnitude
		if dTarget < bestTargetDist and (dTarget + 350) < (fromPos - targetPos).Magnitude and dSelf > 120 then
			bestTargetDist = dTarget
			bestPortal = p
		end
	end
	return bestPortal
end

local function TrySmartPortalTravel(targetPos, label, dt)
	if not Config.UseIslandPortals or not targetPos then return false end
	local _, _, hrp = GetCharState()
	if not hrp then return false end
	local distToTarget = (hrp.Position - targetPos).Magnitude
	if distToTarget < Config.PortalMinDist then return false end

	local portal = FindNearestIslandPortal(hrp.Position, targetPos)
	if not portal then return false end

	local distToPortal = (hrp.Position - portal.Pos).Magnitude
	if distToPortal > 14 then
		local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
		questStatusLabel = (label or "Portal") .. " -> " .. portal.Name
		SetTopBarText(questStatusLabel)
		SetNoClipCached()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		local delta = portal.Pos - hrp.Position
		local maxStep = Config.GlideSpeed * realDt
		local nextPos = distToPortal > maxStep and (hrp.Position + delta.Unit * maxStep) or portal.Pos
		hrp.CFrame = CFrame.lookAt(nextPos, portal.Pos)
		return true
	end

	local now = os.clock()
	if (now - lastPortalUseAt) >= 4.0 then
		lastPortalUseAt = now
		TryFirePortalAt(portal.Pos)
		local commF = GetCommF()
		if commF then
			pcall(function() commF:InvokeServer("requestEntrance", portal.Pos) end)
		end
	end
	questStatusLabel = "Using portal " .. portal.Name
	SetTopBarText(questStatusLabel)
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
		if distToBoss <= 180 or cakeDomainEntered then return false end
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
		if not bossAlive or not targetPos then return false end
		local distToBoss = (hrp.Position - targetPos).Magnitude
		if distToBoss <= CAKE_QUEEN_TWEEN_DIRECT_DIST then
			return false
		end
		if cakeQueenSleighCalled and (now < cakeQueenCutsceneUntil or IsCutsceneActive()) then
			local leftCut = math.max(0, math.ceil(cakeQueenCutsceneUntil - now))
			questStatusLabel = "Cutscene " .. tostring(leftCut) .. "s"
			SetTopBarText(questStatusLabel)
			return true
		end
		if distToBoss > CAKE_QUEEN_SLEIGH_DIST and not cakeQueenSleighCalled then
			local elapsed = now - joinServerClock
			if elapsed < CAKE_QUEEN_SPAWN_DELAY then
				local leftSpawn = math.max(0, math.ceil(CAKE_QUEEN_SPAWN_DELAY - elapsed))
				questStatusLabel = "Tween wait " .. tostring(leftSpawn) .. "s"
				SetTopBarText(questStatusLabel)
				SetNoClipCached()
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
				return true
			end
			cakeQueenSleighCalled = true
			cakeQueenCutsceneUntil = now + CAKE_QUEEN_CUTSCENE_WAIT
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local sleigh = remotes and remotes:FindFirstChild("ChristmasSleigh")
			if sleigh and sleigh:IsA("RemoteEvent") then
				pcall(function() sleigh:FireServer("Call") end)
			end
			questStatusLabel = "Sleigh called (8s)"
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
		if type(v) == "number" and v >= 0 then minsLeft = v; break end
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

local function FindMirageIsland()
	local map = workspace:FindFirstChild("Map")
	local origin = workspace:FindFirstChild("_WorldOrigin")
	local locations = origin and origin:FindFirstChild("Locations")
	return (map and map:FindFirstChild("MysticIsland"))
		or (locations and locations:FindFirstChild("Mirage Island"))
end

local function GetMirageHighestPos(island)
	if not island then return nil end
	local bestPos = island:GetPivot().Position + Vector3.new(0, 60, 0)
	local bestY = bestPos.Y
	for _, p in ipairs(island:GetDescendants()) do
		if p:IsA("BasePart") and p.Position.Y > bestY then
			bestY = p.Position.Y
			bestPos = p.Position + Vector3.new(0, 6, 0)
		end
	end
	return bestPos
end

local function FindBlueGear(island)
	if not island then return nil end
	for _, v in ipairs(island:GetDescendants()) do
		if v:IsA("MeshPart") and string.find(tostring(v.MeshId or ""), BLUE_GEAR_MESH_ID, 1, true) and v.Transparency < 1 then
			return v
		end
	end
	return nil
end

local leverState = {
	checkedAt = 0,
	pulled = false,
	lastMirageCheck = 0,
	hasMirage = false,
	arrivedAt = 0,
	v3Fired = false,
	forceFirstPersonDone = false,
}

local function CheckTempleDoorPulled(force)
	local now = os.clock()
	if not force and (now - leverState.checkedAt) < 15 then
		return leverState.pulled
	end
	leverState.checkedAt = now
	local commF = GetCommF()
	if commF then
		local ok, res = pcall(function() return commF:InvokeServer("CheckTempleDoor") end)
		if ok then leverState.pulled = (res == true) end
	end
	return leverState.pulled
end

local function ForceFirstPersonAndAimMoon()
	LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	LocalPlayer.CameraMaxZoomDistance = 0.5
	LocalPlayer.CameraMinZoomDistance = 0.5
	local cam = workspace.CurrentCamera
	local _, _, hrp = GetCharState()
	if cam and hrp then
		local moonDir = Lighting:GetMoonDirection()
		if typeof(moonDir) == "Vector3" and moonDir.Magnitude > 0.01 then
			local eye = hrp.Position + Vector3.new(0, 1.6, 0)
			cam.CameraType = Enum.CameraType.Custom
			cam.CFrame = CFrame.lookAt(eye, eye + moonDir.Unit * 500)
		end
	end
end

local function GetServerUptimeSec()
	local d = tonumber(workspace.DistributedGameTime) or 0
	if d > 0 then return math.floor(d) end
	return math.max(0, math.floor(os.clock() - joinServerClock))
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
		local m = FindMirageIsland()
		return m ~= nil, m ~= nil and "Mirage Island" or nil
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
		local rem = FOUR_HOURS - (GetServerUptimeSec() % FOUR_HOURS)
		return rem <= 600, rem <= 600 and "Near 4 Hours" or nil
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
	frame.Size = UDim2.fromOffset(240, 26)
	frame.BackgroundColor3 = Color3.fromRGB(10, 18, 30)
	frame.BackgroundTransparency = 0.08
	frame.Parent = sg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 13)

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
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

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
	toggleBtn.Size = UDim2.fromOffset(38, 38)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(8, 20, 36)
	toggleBtn.AutoButtonColor = false
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.TextSize = 11
	toggleBtn.TextColor3 = Color3.fromRGB(186, 230, 253)
	toggleBtn.Text = "UI"
	toggleBtn.Parent = sg
	Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)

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
		if LunaWindow then
			if LunaWindow.Toggle then pcall(function() LunaWindow:Toggle() end)
			elseif LunaWindow.Minimize then pcall(function() LunaWindow:Minimize() end)
			elseif LunaWindow.Visible ~= nil then LunaWindow.Visible = not LunaWindow.Visible end
		end
	end)
end

SetTopBarText = function(txt)
	if TopHudLabel then TopHudLabel.Text = tostring(txt or "tawxm") end
end

local toolClassCache = setmetatable({}, { __mode = "k" })
local fruitRemoteCache = setmetatable({}, { __mode = "k" })
local FRUIT_KW = { "fruit", "blox fruit", "kitsune", "leopard", "dough", "dragon", "buddha", "magma", "light", "ice", "flame", "quake", "venom", "shadow", "control", "spirit", "mammoth", "trex", "portal", "rumble", "sound", "blizzard", "gas", "yeti", "gravity", "phoenix", "beast" }
local GUN_KW = { "gun", "rifle", "pistol", "bow", "musket", "kabucha", "guitar", "slingshot", "flintlock", "cannon", "acidum", "serpent" }
local SWORD_KW = { "sword", "katana", "blade", "cutlass", "sabre", "saber", "cdk", "ttk", "yama", "tushita", "rengoku", "spikey", "buddy", "midnight", "anchor", "hallow", "pole", "bisento", "scythe", "trident", "jitte", "shark saw", "fox lamp", "canvander", "wando", "shisui", "saddi" }
local MELEE_KW = { "combat", "black leg", "electro", "water kung fu", "dragon claw", "superhuman", "death step", "sharkman", "electric claw", "dragon talon", "godhuman", "sanguine", "blood", "huyết" }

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
		if direct and direct:IsA("RemoteEvent") then fruitRemoteCache[tool] = direct; return direct end
		for _, d in ipairs(tool:GetDescendants()) do
			if d:IsA("RemoteEvent") and string.lower(d.Name):find("leftclick", 1, true) then
				fruitRemoteCache[tool] = d; return d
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
		if (now - lastEquipTry) >= 0.22 then
			lastEquipTry = now
			local ok = pcall(function() hum:EquipTool(tool) end)
			if not ok or tool.Parent ~= char then pcall(function() tool.Parent = char end) end
		end
	end
	return tool
end

local function EquipToolByName(name)
	local tool = FindToolAnywhere(name)
	return tool and EquipSpecificTool(tool) or nil
end

local function EnsureWeaponEquipped()
	local char, hum = GetCharState()
	if not char or not hum then return nil end
	local current = char:FindFirstChildOfClass("Tool")
	if current and ClassifyTool(current) == Config.WeaponType then return current end
	local wanted = FindTool(Config.WeaponType)
	return wanted and EquipSpecificTool(wanted) or current
end

local function StageFruitEquipped(fruitTool)
	local char = LocalPlayer.Character
	if not IsAlive(char) or not IsAlive(fruitTool) or fruitTool.Parent == char then return end
	local commF = GetCommF()
	if commF then pcall(function() commF:InvokeServer("EquipFruit", fruitTool.Name) end) end
end

local remAttack, remHit, remShootGun, remVal2 = nil, nil, nil, nil
local lastRemoteScan = 0
local lastGunLogAt = 0

local function LogGun(msg)
	if not Config.DebugGun then return end
	local now = os.clock()
	if (now - lastGunLogAt) < 1.2 then return end
	lastGunLogAt = now
	pcall(print, "[AttackEngine-Gun]", msg)
end

local function ScanRemotesOnce(force)
	local now = os.clock()
	if not force and (now - lastRemoteScan) < Config.RescanInterval and (remAttack or remHit or remShootGun) then
		return
	end
	lastRemoteScan = now
	remAttack, remHit, remShootGun, remVal2 = nil, nil, nil, nil

	local function scanContainer(container)
		if not container then return end
		for _, obj in ipairs(container:GetDescendants()) do
			if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
				local n = string.lower(obj.Name)
				local p = string.lower(obj:GetFullName())
				if n:find("registerattack", 1, true) then
					remAttack = obj
				elseif n:find("registerhit", 1, true) then
					remHit = obj
				elseif p:find("shootgunevent", 1, true) or n == "shootgunevent" or n:find("shootgun", 1, true) then
					remShootGun = obj
				elseif n:find("validator2", 1, true) then
					remVal2 = obj
				end
			end
		end
	end

	local net = ReplicatedStorage:FindFirstChild("Modules")
	net = net and net:FindFirstChild("Net")
	scanContainer(net)
	if not remAttack or not remHit or not remShootGun then
		scanContainer(ReplicatedStorage:FindFirstChild("Remotes"))
	end
end

local function FireOrInvokeRemote(rem, ...)
	if not IsAlive(rem) then return false end
	local args = { ... }
	if rem:IsA("RemoteEvent") then
		return pcall(function() rem:FireServer(table.unpack(args)) end)
	elseif rem:IsA("RemoteFunction") then
		return pcall(function() rem:InvokeServer(table.unpack(args)) end)
	end
	return false
end

local lockedBossPart = nil
local function IsBossTarget(name) return BossTargets[name] == true end
local function IsHakiColorTarget(name) return HakiColorTargets[name] == true end
local function IsEventTarget(name) return EventTargets[name] == true end

local lastCakeSpawnerCheck = 0
local cachedCakeSpawnerText = "Unknown"
local function GetCakePrinceSpawnerStatus()
	local now = os.clock()
	if (now - lastCakeSpawnerCheck) < 2.5 then return cachedCakeSpawnerText end
	lastCakeSpawnerCheck = now
	local commF = GetCommF()
	if not commF then return cachedCakeSpawnerText end
	local ok, result = pcall(function() return commF:InvokeServer("CakePrinceSpawner") end)
	if not ok or result == nil then return cachedCakeSpawnerText end
	local raw = tostring(result)
	local mobsLeft = tonumber(raw:match("%d+"))
	cachedCakeSpawnerText = mobsLeft ~= nil and ("mobsLeft: " .. tostring(mobsLeft)) or raw
	return cachedCakeSpawnerText
end

local function FindLiveBoss(bossName)
	if not bossName or bossName == "" then return nil, false, nil end
	local aliases = ApiTargetAliases[bossName] or { bossName }
	local enemies = workspace:FindFirstChild("Enemies")
	for _, candidate in ipairs(aliases) do
		local boss = (enemies and enemies:FindFirstChild(candidate)) or ReplicatedStorage:FindFirstChild(candidate)
		if not boss then
			local needle = string.lower(candidate)
			if enemies then
				for _, obj in ipairs(enemies:GetChildren()) do
					if obj:IsA("Model") and string.lower(obj.Name):find(needle, 1, true) then boss = obj; break end
				end
			end
			if not boss then
				for _, obj in ipairs(ReplicatedStorage:GetChildren()) do
					if obj:IsA("Model") and string.lower(obj.Name):find(needle, 1, true) then boss = obj; break end
				end
			end
		end
		local hum = boss and boss:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			local hrp = GetHRP(boss)
			if hrp then return hrp, true, boss end
		end
	end
	return nil, false, nil
end

local function IsModelAlive(part)
	if not IsAlive(part) or not part:IsA("BasePart") then return false end
	local model = part:FindFirstAncestorOfClass("Model")
	local hum = model and model:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function FindBaristaNpc()
	for _, name in ipairs({ "Barista Cousin", "Barista" }) do
		local npc
		for _, loc in ipairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
			if loc then npc = npc or loc:FindFirstChild(name) end
		end
		if npc then
			local pos = npc:GetPivot().Position
			if typeof(pos) == "Vector3" then return name, pos end
		end
	end
	return nil, nil
end

local function NormalizeColorName(s) return string.lower(tostring(s or "")):gsub("[%s_%-]", "") end

local function DealerMatchesTarget(targetColor)
	local commF = GetCommF()
	if not commF then return false, nil end
	local ok, res = pcall(function() return table.pack(commF:InvokeServer("ColorsDealer", "1")) end)
	if not ok or not res or res.n == 0 then return false, nil end
	local wanted = NormalizeColorName(targetColor)
	local detected = {}
	local function collect(v)
		local tv = typeof(v)
		if tv == "string" then table.insert(detected, v)
		elseif tv == "table" then
			for k, x in pairs(v) do
				if typeof(k) == "string" then table.insert(detected, k) end
				collect(x)
			end
		end
	end
	for i = 1, res.n do collect(res[i]) end
	for _, item in ipairs(detected) do
		local norm = NormalizeColorName(item)
		if norm ~= "" and (norm == wanted or norm:find(wanted, 1, true)) then return true, item end
	end
	return false, table.concat(detected, ", ")
end

local lastBuyInvoke, lastDealerCheck = 0, 0
local boughtHakiSession = {}

local function StepGlideToPos(pos, label, dt)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return false end
	if TrySmartPortalTravel(pos, label, dt) then return false end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	questStatusLabel = tostring(label or "Moving")
	SetTopBarText(questStatusLabel)
	local targetPos = pos + Vector3.new(0, 3, 0)
	local delta = targetPos - hrp.Position
	local dist = delta.Magnitude
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	if dist <= 8 then return true end
	local maxStep = Config.GlideSpeed * realDt
	local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
	hrp.CFrame = CFrame.lookAt(nextPos, pos)
	return false
end

local function StepApproachExactPos(pos, label, dt)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return false end
	if TrySmartPortalTravel(pos, label, dt) then return false end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	questStatusLabel = tostring(label or "Moving")
	SetTopBarText(questStatusLabel)
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	local delta = pos - hrp.Position
	local dist = delta.Magnitude
	if dist <= 2.5 then hrp.CFrame = CFrame.new(pos); return true end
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

	if TrySmartPortalTravel(targetPart.Position, activeFightLabel, dt) then return end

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
	if not npcPos then activeBuyLabel = "Haki: Wait Barista"; SetTopBarText(activeBuyLabel); return end
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end
	if TrySmartPortalTravel(npcPos, "Buy " .. colorName, dt) then return end
	local now = os.clock()
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	local targetPos = npcPos + Vector3.new(0, 4, 0)
	local delta = targetPos - hrp.Position
	activeBuyLabel = "Buy " .. colorName
	SetTopBarText(activeBuyLabel)
	if delta.Magnitude > 7 then
		local maxStep = Config.GlideSpeed * realDt
		local nextPos = delta.Magnitude > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
		SetNoClipCached()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = CFrame.lookAt(nextPos, npcPos)
		return
	end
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
	local commF = GetCommF()
	if commF then
		pcall(function() commF:InvokeServer("ColorsDealer", "2") end)
		boughtHakiSession[colorName] = true
		activeBuyLabel = "Bought " .. colorName
		SetTopBarText(activeBuyLabel)
	end
end

local function TravelToSea(requiredSea)
	local args = SeaTravelArgs[requiredSea]
	if not args or seaTravelAttempted then return false end
	local now = os.clock()
	if (now - lastSeaTravelAt) < 12 then return true end
	lastSeaTravelAt = now
	seaTravelAttempted = true
	local msg = "Teleport to " .. requiredSea
	seaNoticeText = msg; seaNoticeUntil = now + 10
	SetTopBarText(msg)
	SyncAutoLoadQueue()
	task.spawn(function()
		local commF = GetCommF()
		if commF then pcall(function() commF:InvokeServer(table.unpack(args)) end) end
	end)
	return true
end

local function CanAutoSeaTravel(targetName, immediate)
	if immediate == true then return true end
	if Config.AutoHop == true and Config.HopTarget == targetName then return true end
	return false
end

local function CheckBossSeaMismatch(targetName, immediate)
	if not IsBossTarget(targetName) then return false end
	local requiredSea = BossSeaMap[targetName]
	if not requiredSea then return false end
	local currentSea = GetCurrentSea()
	if currentSea ~= "Unknown Sea" and currentSea ~= requiredSea then
		if CanAutoSeaTravel(targetName, immediate) then
			TravelToSea(requiredSea)
			return true
		end
	end
	return false
end

local function NormalizeServerEntry(s)
	if type(s) ~= "table" then return nil end
	local jobId = s.jobid or s.jobId or s.id or s.guid
	if type(jobId) ~= "string" or jobId == "" or jobId == game.JobId then return nil end
	local placeId = tonumber(s.placeid or s.placeId or s.rootPlaceId)
	local playersCount = tonumber(s.Players or s.players or s.playing)
	local maxPlayers = tonumber(s.maxPlayers or s.maxplayer) or 12
	local entryName = tostring(s.name or s.boss or s.target or s.event or "")
	return {
		jobId = jobId,
		placeId = placeId,
		players = playersCount,
		maxPlayers = maxPlayers,
		name = entryName,
	}
end

local function EntryMatchesTarget(entryName, targetName, apiName)
	local e = string.lower(entryName or "")
	local t = string.lower(targetName or "")
	local a = string.lower(apiName or "")
	if e == "" then return true end
	if e == a or e == t then return true end
	if a ~= "" and e:find(a, 1, true) then return true end

	if IsHakiColorTarget(targetName) then
		return e:find(t, 1, true) or e:find("haki", 1, true) or e:find("aura", 1, true) or e:find("color", 1, true)
	end
	if CakeBossTargets[targetName] then
		return e:find("cake", 1, true) or e:find("dough", 1, true)
	end
	if t:find("indra", 1, true) or a:find("indra", 1, true) then
		return e:find("indra", 1, true)
	end
	if t:find("tyrant", 1, true) then
		return e:find("tyrant", 1, true) or e:find("tiki", 1, true)
	end
	if t:find("reaper", 1, true) then
		return e:find("reaper", 1, true) or e:find("soul", 1, true)
	end
	if t:find("darkbeard", 1, true) then
		return e:find("darkbeard", 1, true) or e:find("beard", 1, true)
	end
	if t:find("cursed", 1, true) then
		return e:find("cursed", 1, true) or e:find("ship", 1, true)
	end
	if t:find("raid", 1, true) then
		return e:find("raid", 1, true) or e:find("castle", 1, true) or e:find("pirate", 1, true)
	end
	if t:find("moon", 1, true) then
		return e:find("moon", 1, true)
	end
	if t:find("4hours", 1, true) or t:find("chalice", 1, true) then
		return e:find("4h", 1, true) or e:find("hour", 1, true) or e:find("chalice", 1, true) or e:find("fist", 1, true)
	end
	return false
end

local function FetchRobloxFallbackServer()
	local cursor = ""
	for _ = 1, 2 do
		local url = string.format(
			"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
			game.PlaceId,
			cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or ""
		)
		local okGet, raw = pcall(function() return game:HttpGet(url) end)
		if not okGet or type(raw) ~= "string" or raw == "" then break end
		local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if not okDec or type(data) ~= "table" or type(data.data) ~= "table" then break end

		for _, s in ipairs(data.data) do
			local id = s.id
			local playing = tonumber(s.playing) or 12
			local maxPlayers = tonumber(s.maxPlayers) or 12
			if type(id) == "string" and id ~= game.JobId and playing < maxPlayers and not tried[id] then
				return id
			end
		end
		cursor = type(data.nextPageCursor) == "string" and data.nextPageCursor or ""
		if cursor == "" then break end
	end
	return nil
end

local function FetchServer(targetName, forceFresh)
	local aliases = ApiTargetAliases[targetName] or { targetName }
	local candidates = {}

	for _, apiName in ipairs(aliases) do
		local url = "https://raw.banana-hub.xyz/api/data/recent?name=" .. HttpService:UrlEncode(apiName)
		if forceFresh then
			url = url .. "&_t=" .. tostring(math.floor(os.clock())) .. "_" .. tostring(math.random(100, 999))
		end
		local okGet, raw = pcall(function() return game:HttpGet(url) end)
		if okGet and type(raw) == "string" and raw ~= "" then
			local okDec, result = pcall(function() return HttpService:JSONDecode(raw) end)
			local list = (okDec and type(result) == "table") and (type(result.data) == "table" and result.data or result) or nil
			if type(list) == "table" then
				for _, rawEntry in ipairs(list) do
					local s = NormalizeServerEntry(rawEntry)
					if s then
						local samePlace = (not s.placeId) or (s.placeId == 0) or (s.placeId == game.PlaceId)
						local notFull = (not s.players) or (s.players < s.maxPlayers)
						if samePlace and notFull and EntryMatchesTarget(s.name, targetName, apiName) then
							table.insert(candidates, s.jobId)
						end
					end
				end
			end
		end
	end

	for _, jobId in ipairs(candidates) do
		if not tried[jobId] then
			return jobId
		end
	end

	if #candidates > 0 then
		for _, jobId in ipairs(candidates) do
			tried[jobId] = nil
		end
		return candidates[1]
	end

	return FetchRobloxFallbackServer()
end

local function SkipFailedJobAndHop(reason)
	if lastJobId and lastJobId ~= "" then tried[lastJobId] = true end
	busy = false; hopInFlight = false; hopAttemptedThisServer = false
	hopGeneration = hopGeneration + 1
	SetTopBarStatus(reason or "Hop failed, wait...", 4)
end

local function HopToServer(targetName, immediate)
	if not immediate and not Config.AutoHop then return false end
	if immediate then
		hopAttemptedThisServer = false; hopInFlight = false; busy = false
		hopGeneration = hopGeneration + 1
	end
	if hopInFlight or busy then return false end
	if not immediate and hopAttemptedThisServer then return false end
	if CheckBossSeaMismatch(targetName, immediate) then return false end
	if IsEventTarget(targetName) then
		local okEvt, evtLabel = CheckEventOrNpcPresent(targetName)
		if okEvt then SetTopBarText(evtLabel or targetName); return false end
	end
	if IsBossTarget(targetName) then
		local _, isAlive = FindLiveBoss(targetName)
		if isAlive then SetTopBarText("Boss alive -> Fight " .. targetName); return false end
	end

	SyncAutoLoadQueue()
	hopAttemptedThisServer = true; hopInFlight = true; busy = true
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

	if myGen ~= hopGeneration then hopInFlight = false; busy = false; return false end
	if not jobId then
		SetTopBarStatus("No server (" .. targetName .. ")", 6)
		noServerRetryAt = os.clock() + 8; forceFreshNextHop = true
		table.clear(tried)
		hopAttemptedThisServer = false; hopInFlight = false; busy = false
		return false
	end

	lastJobId = jobId; tried[jobId] = true
	SetTopBarStatus("Hop to " .. tostring(jobId), 12)
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if browser and browser:IsA("RemoteFunction") then
		pcall(function() browser:InvokeServer("teleport", jobId) end)
	else
		pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer) end)
	end

	task.delay(12, function()
		if hopInFlight and myGen == hopGeneration then SkipFailedJobAndHop("Hop timeout") end
	end)
	return true
end

TeleportService.TeleportInitFailed:Connect(function(who)
	if who == LocalPlayer and hopInFlight then SkipFailedJobAndHop("Hop failed") end
end)

GuiService.ErrorMessageChanged:Connect(function(msg)
	if hopInFlight and type(msg) == "string" and msg ~= "" then SkipFailedJobAndHop("Hop error") end
end)

local lastAtk, lastFruit, lastGun, lastVal2, lastFallbackClick, lastSkillAt = 0, 0, 0, 0, 0, 0
local gunReloadUntil = 0
local targetModels, targetParts = {}, {}

local function CollectNearbyEnemies(hrp)
	table.clear(targetModels)
	table.clear(targetParts)
	local enemies = workspace:FindFirstChild("Enemies")
	if not enemies then return targetModels, targetParts end
	local r2 = Config.Range * Config.Range
	local hp = hrp.Position
	for _, m in ipairs(enemies:GetChildren()) do
		if m:IsA("Model") then
			local mh = m:FindFirstChildOfClass("Humanoid")
			local mp = GetHRP(m)
			if mh and mp and mh.Health > 0 then
				local d = mp.Position - hp
				if (d.X * d.X + d.Y * d.Y + d.Z * d.Z) <= r2 then
					table.insert(targetModels, m); table.insert(targetParts, mp)
					if #targetParts >= Config.MaxHits then break end
				end
			end
		end
	end
	return targetModels, targetParts
end

local function GetAmmoCount(char, tool)
	for _, key in ipairs({ "Ammo", "CurrentAmmo", "Magazine", "Clip", "Bullets" }) do
		local v = tool:FindFirstChild(key)
		if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
		local attr = tool:GetAttribute(key)
		if type(attr) == "number" then return attr end
	end
	for _, c in ipairs(char:GetChildren()) do
		if string.lower(c.Name) == "ammo" and (c:IsA("IntValue") or c:IsA("NumberValue")) then return c.Value end
	end
	return nil
end

local function ValidateGun(char, hum, hrp, tool, target, now)
	if not char or not hum or not hrp or hum.Health <= 0 or hum.Sit then return false, "char_invalid" end
	if not IsAlive(tool) or not tool:IsA("Tool") or tool.Parent ~= char then return false, "tool_not_equipped" end
	if tool:GetAttribute("Reloading") == true or tool:GetAttribute("IsReloading") == true or tool:GetAttribute("Cooldown") == true then
		return false, "tool_busy"
	end
	for _, c in ipairs(char:GetChildren()) do
		local cn = string.lower(c.Name)
		if cn == "reloading" or cn == "isreloading" or cn == "noammo" then
			return false, "char_reloading"
		end
	end
	local ammoCount = GetAmmoCount(char, tool)
	if ammoCount ~= nil and ammoCount <= 0 then return false, "no_ammo" end
	if not IsAlive(target) or not target:IsA("BasePart") then return false, "no_target" end
	local mHum = target.Parent and target.Parent:FindFirstChildOfClass("Humanoid")
	if not mHum or mHum.Health <= 0 then return false, "target_dead" end
	if (target.Position - hrp.Position).Magnitude > Config.Range then return false, "out_of_range" end
	if now < gunReloadUntil then return false, "reload_wait" end
	return true, ammoCount
end

local function TryMasterySkill(hum, tool, targetPos, now)
	if not Config.AutoMastery or not IsAlive(tool) or not targetPos then return end
	if (now - lastSkillAt) < Config.MasteryCooldown then return end
	if not hum or hum.MaxHealth <= 0 or (hum.Health / hum.MaxHealth) * 100 < Config.MasteryHealthPercent then return end
	lastSkillAt = now
	local rem = ReplicatedStorage:FindFirstChild("Remotes")
	local skillEv = rem and rem:FindFirstChild("SkillEvent")
	if skillEv and skillEv:IsA("RemoteEvent") then
		pcall(function() skillEv:FireServer(Config.MasterySlot, targetPos) end)
	end
end

local function BuildHitExtra(models, parts)
	local extra = {}
	for i = 2, #parts do
		table.insert(extra, { models[i], parts[i] })
	end
	return extra
end

local function TryFallbackClick(tool, now)
	if (now - lastFallbackClick) < Config.FallbackClickCooldown then return false end
	lastFallbackClick = now
	if type(mouse1click) == "function" then
		return pcall(mouse1click)
	end
	if VirtualInputManager then
		local ok = pcall(function()
			VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
			VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
		end)
		if ok then return true end
	end
	return IsAlive(tool) and pcall(function() tool:Activate() end) or false
end

local function FireMeleeOrSwordRemoteM1(tool, target, models, parts, now)
	if not IsAlive(tool) or (now - lastAtk) < Config.BurstInterval then return end
	lastAtk = now
	ScanRemotesOnce(not remAttack and not remHit)

	local sent = false
	if IsAlive(remAttack) then
		sent = FireOrInvokeRemote(remAttack, Config.BurstInterval) or sent
	end
	if IsAlive(remHit) and target then
		sent = FireOrInvokeRemote(remHit, target, BuildHitExtra(models, parts)) or sent
	end
	if not sent then
		local lc = FindLeftClickRemote(tool)
		if lc then
			pcall(function() lc:FireServer(target and target.Position or Vector3.zero, 1) end)
		else
			TryFallbackClick(tool, now)
		end
	end
end

local function FireFruitRemoteM1(tool, hrp, target, models, parts, now)
	if (now - lastFruit) < Config.FruitInterval then return end
	lastFruit = now
	ScanRemotesOnce(not remAttack and not remHit)
	local lc = FindLeftClickRemote(tool)
	local dir = target and ((target.Position - hrp.Position).Magnitude > 0.001 and (target.Position - hrp.Position).Unit or hrp.CFrame.LookVector) or hrp.CFrame.LookVector
	if IsAlive(lc) then
		for _ = 1, 2 do
			if target then
				pcall(function() lc:FireServer(dir, 1, target.Position); lc:FireServer(target.Position) end)
			else
				pcall(function() lc:FireServer(dir, 1) end)
			end
		end
	else
		TryFallbackClick(tool, now)
	end
	if IsAlive(remAttack) then FireOrInvokeRemote(remAttack, Config.FruitInterval) end
	if IsAlive(remHit) and target then
		FireOrInvokeRemote(remHit, target, BuildHitExtra(models, parts))
	end
end

local function FireGunRemoteFast(char, hum, hrp, tool, target, parts, now)
	if (now - lastGun) < Config.GunInterval then return end
	local okValid, ammoOrReason = ValidateGun(char, hum, hrp, tool, target, now)
	if not okValid then
		LogGun("Blocked: " .. tostring(ammoOrReason))
		if ammoOrReason == "no_ammo" or ammoOrReason == "char_reloading" then
			gunReloadUntil = now + Config.GunReloadWait
		end
		return
	end
	lastGun = now
	ScanRemotesOnce(not remShootGun)
	local token = tool:GetAttribute("Token") or tool:GetAttribute("ValidatorToken")
	local sent = false
	if IsAlive(remShootGun) then
		if token ~= nil then
			sent = FireOrInvokeRemote(remShootGun, target.Position, parts, token) or sent
		else
			sent = FireOrInvokeRemote(remShootGun, target.Position, parts) or sent
		end
	end
	if not sent then
		sent = TryFallbackClick(tool, now)
		LogGun(sent and "Fallback click" or "Click failed")
	else
		LogGun("Fired ShootGunEvent | ammo=" .. tostring(ammoOrReason))
	end
	if Config.SendValidator2Extra and IsAlive(remVal2) and (now - lastVal2) >= Config.Validator2Cooldown then
		lastVal2 = now
		FireOrInvokeRemote(remVal2, tool, target.Position, token)
	end
	if type(ammoOrReason) == "number" and ammoOrReason <= 1 then
		gunReloadUntil = now + Config.GunReloadWait
	end
end

local function IsFarmingActive()
	return Config.AutoFarmTarget or Config.AutoPirate or Config.AutoYamaHop or Config.AutoTushitaHop or Config.AutoPullLever
end

local function AttackStep()
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end
	local models, parts = CollectNearbyEnemies(hrp)
	if #parts == 0 then return end
	local target, now = parts[1], os.clock()
	if Config.DoubleDamage then
		local melee, fruit = FindTool("Melee"), FindTool("Fruit")
		if melee then EquipSpecificTool(melee) end
		if fruit then StageFruitEquipped(fruit) end
		if Config.FastAttack then
			if melee then FireMeleeOrSwordRemoteM1(melee, target, models, parts, now) end
			if fruit then FireFruitRemoteM1(fruit, hrp, target, models, parts, now) end
		end
		return
	end
	local tool = (IsFarmingActive() and Config.AutoEquipWhenFarming) and EnsureWeaponEquipped() or char:FindFirstChildOfClass("Tool")
	if not Config.FastAttack or not IsAlive(tool) then return end
	TryMasterySkill(hum, tool, target.Position, now)
	local kind = ClassifyTool(tool) or Config.WeaponType
	if kind == "Fruit" then
		FireFruitRemoteM1(tool, hrp, target, models, parts, now)
	elseif kind == "Gun" then
		FireGunRemoteFast(char, hum, hrp, tool, target, parts, now)
	else
		FireMeleeOrSwordRemoteM1(tool, target, models, parts, now)
	end
end

local function IsRaidActive()
	local enemies = workspace:FindFirstChild("Enemies")
	if not IsAlive(enemies) then return false, 0 end
	local count = 0
	for _, m in ipairs(enemies:GetChildren()) do
		local hum = m:FindFirstChildOfClass("Humanoid")
		local hrp = m:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 and (hrp.Position - CASTLE_POS).Magnitude < CASTLE_RADIUS then count = count + 1 end
	end
	return count > 0, count
end

local function GetCastleRaidStatus()
	local enemies = workspace:FindFirstChild("Enemies")
	if not IsAlive(enemies) then return 0, nil, nil end
	local _, _, hrp = GetCharState()
	local refPos = hrp and hrp.Position or CASTLE_POS
	local count, bestPart, bestName, bestDist = 0, nil, nil, math.huge
	for _, m in ipairs(enemies:GetChildren()) do
		if m:IsA("Model") then
			local hum = m:FindFirstChildOfClass("Humanoid")
			local mp = m:FindFirstChild("HumanoidRootPart") or GetHRP(m)
			if hum and mp and hum.Health > 0 and (mp.Position - CASTLE_POS).Magnitude < CASTLE_RADIUS then
				count = count + 1
				local d = (mp.Position - refPos).Magnitude
				if d < bestDist then bestDist = d; bestPart = mp; bestName = m.Name end
			end
		end
	end
	return count, bestPart, bestName
end

local function CanRunAutoPirate()
	local sea = GetCurrentSea()
	if sea == "Sea 3" or sea == "Unknown Sea" then return true end
	if IsRaidActive() then return true end
	local _, _, hrp = GetCharState()
	return hrp and (hrp.Position - CASTLE_POS).Magnitude < 2500
end

local ELITE_NAMES = { "Diablo", "Deandre", "Urban" }
local lastEliteCheckAt = 0
local cachedEliteProgress = 0
local cachedEliteQuestText = ""
local cachedEliteTargetName = nil

local function ParseEliteNameFromQuest(questText)
	local lower = string.lower(tostring(questText or ""))
	if lower == "" then return nil end
	for _, ename in ipairs(ELITE_NAMES) do
		if lower:find(string.lower(ename), 1, true) then
			return ename
		end
	end
	return nil
end

local function RefreshEliteState(force)
	local now = os.clock()
	if not force and (now - lastEliteCheckAt) < 2.5 then
		return cachedEliteProgress, cachedEliteTargetName, cachedEliteQuestText
	end
	lastEliteCheckAt = now

	local commF = GetCommF()
	if commF then
		local okQ, qRes = pcall(function() return commF:InvokeServer("EliteHunter") end)
		if okQ and qRes ~= nil then
			cachedEliteQuestText = tostring(qRes)
			local parsed = ParseEliteNameFromQuest(cachedEliteQuestText)
			if parsed then cachedEliteTargetName = parsed end
		end
		local okP, pRes = pcall(function() return commF:InvokeServer("EliteHunter", "Progress") end)
		if okP and tonumber(pRes) then cachedEliteProgress = tonumber(pRes) end
	end
	return cachedEliteProgress, cachedEliteTargetName, cachedEliteQuestText
end

local function FindLiveElite(wantedName)
	local enemies = workspace:FindFirstChild("Enemies")
	if not enemies then return nil, nil end
	local wantedLower = wantedName and string.lower(tostring(wantedName)) or nil
	if wantedLower and wantedLower ~= "" then
		for _, obj in ipairs(enemies:GetChildren()) do
			if obj:IsA("Model") and string.lower(obj.Name):find(wantedLower, 1, true) then
				local hum, hrp = obj:FindFirstChildOfClass("Humanoid"), GetHRP(obj)
				if hum and hrp and hum.Health > 0 then return hrp, obj.Name end
			end
		end
	end
	for _, obj in ipairs(enemies:GetChildren()) do
		if obj:IsA("Model") then
			local lower = string.lower(obj.Name)
			for _, ename in ipairs(ELITE_NAMES) do
				if lower:find(string.lower(ename), 1, true) then
					local hum, hrp = obj:FindFirstChildOfClass("Humanoid"), GetHRP(obj)
					if hum and hrp and hum.Health > 0 then return hrp, obj.Name end
				end
			end
		end
	end
	return nil, nil
end

local function FindRipIndra()
	for _, name in ipairs({ "rip_indra True Form", "rip_indra" }) do
		local hrp, alive, model = FindLiveBoss(name)
		if alive and hrp then return hrp, model end
	end
	return nil, nil
end

local function GetQuestTorches()
	local turtle = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Turtle")
	local qt = turtle and turtle:FindFirstChild("QuestTorches")
	if not qt then return {} end
	local list = {}
	for i = 1, 5 do
		local t = qt:FindFirstChild("Torch" .. tostring(i))
		if t then table.insert(list, t) end
	end
	return list
end

local function GetTorchPos(torch)
	if not torch then return nil end
	if torch:IsA("BasePart") then return torch.Position end
	if torch:IsA("Model") then return torch:GetPivot().Position end
	local p = torch:FindFirstChildWhichIsA("BasePart", true)
	return p and p.Position or nil
end

local function IsTorchLit(torch)
	if not torch then return true end
	if torch:GetAttribute("Lit") == true or torch:GetAttribute("Active") == true then return true end
	for _, d in ipairs(torch:GetDescendants()) do
		if (d:IsA("Fire") or d:IsA("PointLight")) and d.Enabled then return true end
	end
	return false
end

local function StepAutoYamaHop(dt)
	if not Config.AutoYamaHop then return end
	if HasItemFromRemote("Yama", false) then
		questStatusLabel = "You already have Yama"
		SetTopBarText(questStatusLabel)
		SetToggleValue("AutoYamaHop", false)
		return
	end
	local progress, eliteTargetName = RefreshEliteState(false)
	if progress >= 30 then
		questStatusLabel = "Get Yama (" .. tostring(progress) .. "/30)"
		if StepGlideToPos(YAMA_SHRINE_POS, questStatusLabel, dt) then
			local commF = GetCommF()
			if commF then pcall(function() commF:InvokeServer("Loadouts") end) end
		end
		return
	end
	local elitePart, eliteName = FindLiveElite(eliteTargetName)
	if elitePart then
		EnsureWeaponEquipped()
		StepFollowTarget(elitePart, "Elite " .. tostring(eliteName) .. " (" .. tostring(progress) .. "/30)", dt)
		return
	end
	questStatusLabel = eliteTargetName and ("Wait " .. eliteTargetName .. " (" .. tostring(progress) .. "/30)")
		or ("Elite " .. tostring(progress) .. "/30 (enable Auto Hop)")
	SetTopBarText(questStatusLabel)
end

local function StepAutoTushitaHop(dt)
	if not Config.AutoTushitaHop then return end
	if HasItemFromRemote("Tushita", false) then
		questStatusLabel = "You already have Tushita"
		SetTopBarText(questStatusLabel)
		SetToggleValue("AutoTushitaHop", false)
		return
	end
	local ripPart = FindRipIndra()
	if not ripPart then
		questStatusLabel = "No rip_indra (enable Auto Hop)"
		SetTopBarText(questStatusLabel)
		return
	end
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end

	local hasTorch = FindToolAnywhere("Torch") ~= nil
	if not hasTorch and not tushitaPortalEntered then
		local portalPos = (hrp.Position - CASTLE_POS).Magnitude < 350 and WATERFALL_PORTAL_POS or HYDRA_PORTAL_POS
		if StepApproachExactPos(portalPos, "Enter Tushita Portal", dt) then
			TryFirePortalAt(portalPos)
			tushitaPortalEntered = true
		end
		return
	end

	local torches = GetQuestTorches()
	local nextTorchPos, nextTorchIdx
	for i, t in ipairs(torches) do
		if not IsTorchLit(t) then nextTorchPos, nextTorchIdx = GetTorchPos(t), i; break end
	end
	if not nextTorchPos then questStatusLabel = "Tushita torches lit"; SetTopBarText(questStatusLabel); return end
	EquipToolByName("Torch")
	if StepGlideToPos(nextTorchPos, "Torch " .. tostring(nextTorchIdx) .. "/5", dt) then
		local qt = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Turtle") and workspace.Map.Turtle:FindFirstChild("QuestTorches")
		if qt then
			for _, d in ipairs(qt:GetDescendants()) do
				if d:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then pcall(fireproximityprompt, d)
				elseif d:IsA("ClickDetector") and type(fireclickdetector) == "function" then pcall(fireclickdetector, d) end
			end
		end
	end
end

local function StepAutoPullLever(dt)
	if not Config.AutoPullLever then return end
	if not HasItemFromRemote("Mirror Fractal", false) then
		questStatusLabel = "You dont have Mirror Fractal"
		SetTopBarText(questStatusLabel)
		SetToggleValue("AutoPullLever", false)
		return
	end
	if CheckTempleDoorPulled(false) then
		questStatusLabel = "you already pull lever"
		SetTopBarText(questStatusLabel)
		SetToggleValue("AutoPullLever", false)
		return
	end
	local now = os.clock()
	if (now - leverState.lastMirageCheck) >= 5 then
		leverState.lastMirageCheck = now
		leverState.hasMirage = FindMirageIsland() ~= nil
	end
	local island = FindMirageIsland()
	if not island then
		questStatusLabel = "No mirage (5s check)"
		SetTopBarText(questStatusLabel)
		return
	end
	local gear = FindBlueGear(island)
	if gear then
		StepGlideToPos(gear.Position, "Tween to blue gear", dt)
		return
	end
	local highPos = GetMirageHighestPos(island)
	local reached = StepGlideToPos(highPos, "Tween to mirage", dt)
	if not reached then
		leverState.arrivedAt = 0
		leverState.v3Fired = false
		return
	end
	if not leverState.forceFirstPersonDone then
		leverState.forceFirstPersonDone = true
		leverState.arrivedAt = now
	end
	ForceFirstPersonAndAimMoon()
	questStatusLabel = "Look Moon + Enblade V3"
	SetTopBarText(questStatusLabel)
	if not leverState.v3Fired and (now - leverState.arrivedAt) >= 3 then
		leverState.v3Fired = true
		local commE = GetCommE()
		if commE then pcall(function() commE:FireServer("ActivateAbility") end) end
	end
end

local function FormatHMS(sec)
	sec = math.max(0, math.floor(sec or 0))
	return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
end

local function SetLunaText(ctrl, txt)
	if not ctrl then return end
	if type(ctrl.Set) == "function" then pcall(function() ctrl:Set(txt) end)
	elseif type(ctrl.SetContent) == "function" then pcall(function() ctrl:SetContent(txt) end)
	elseif type(ctrl.SetDesc) == "function" then pcall(function() ctrl:SetDesc(txt) end) end
end

local function CreateFallbackUI()
	local pg = LocalPlayer:WaitForChild("PlayerGui")
	local old = pg:FindFirstChild("TawxmFallbackUI")
	if old then old:Destroy() end
	local sg = Instance.new("ScreenGui")
	sg.Name = "TawxmFallbackUI"
	sg.ResetOnSpawn = false
	sg.Parent = pg
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(210, 120)
	frame.Position = UDim2.new(0, 16, 0.5, -60)
	frame.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
	frame.Active = true
	frame.Draggable = true
	frame.Parent = sg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
	local function Btn(txt, y, fn)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, -16, 0, 28)
		b.Position = UDim2.new(0, 8, 0, y)
		b.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.Text = txt
		b.Parent = frame
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		b.MouseButton1Click:Connect(function() fn(b) end)
	end
	Btn("AutoFarm: OFF", 10, function(b) Config.AutoFarmTarget = not Config.AutoFarmTarget; b.Text = "AutoFarm: " .. (Config.AutoFarmTarget and "ON" or "OFF") end)
	Btn("FastAttack: " .. (Config.FastAttack and "ON" or "OFF"), 44, function(b) Config.FastAttack = not Config.FastAttack; b.Text = "FastAttack: " .. (Config.FastAttack and "ON" or "OFF") end)
	Btn("Hop Now", 78, function() task.spawn(function() HopToServer(Config.HopTarget, true) end) end)
end

local function AddTabSafe(win, title, icon)
	local ok, tab = pcall(function() return win:Tab({ Title = title, Icon = icon }) end)
	if ok and tab then return tab end
	ok, tab = pcall(function() return win:AddTab({ Title = title, Icon = icon }) end)
	if ok and tab then return tab end
	return win:Tab(title)
end

local function AddSectionSafe(tab, title)
	if type(tab.Section) == "function" then
		local ok, s = pcall(function() return tab:Section(title) end)
		if ok and s then return s end
	end
	if type(tab.AddSection) == "function" then
		local ok, s = pcall(function() return tab:AddSection(title) end)
		if ok and s then return s end
	end
	return tab
end

local function AddParagraphSafe(parent, title, content)
	local opts = { Title = title, Content = content }
	for _, fnName in ipairs({ "Paragraph", "AddParagraph", "Label", "AddLabel" }) do
		if type(parent[fnName]) == "function" then
			local ok, ctrl = pcall(function() return parent[fnName](parent, opts) end)
			if ok and ctrl then return ctrl end
		end
	end
	return nil
end

local function AddToggleSafe(parent, key, title, defaultVal, cb)
	local opts = {
		Title = title,
		Default = defaultVal,
		Value = defaultVal,
		Callback = function(v)
			local val = (v == true)
			Config[key] = val
			SaveConfig()
			if cb then cb(val) end
		end,
	}
	local ctrl = nil
	for _, fnName in ipairs({ "Toggle", "AddToggle" }) do
		if type(parent[fnName]) == "function" then
			local ok, c = pcall(function() return parent[fnName](parent, opts) end)
			if ok and c then ctrl = c; break end
		end
	end
	if ctrl then UI_Toggles[key] = ctrl end
	return ctrl
end

local function AddDropdownSafe(parent, title, values, defaultVal, cb)
	local opts = {
		Title = title,
		Values = values,
		Options = values,
		Default = defaultVal,
		Value = defaultVal,
		Multi = false,
		Callback = function(v)
			local val = type(v) == "table" and v[1] or v
			if val ~= nil then cb(val) end
		end,
	}
	for _, fnName in ipairs({ "Dropdown", "AddDropdown" }) do
		if type(parent[fnName]) == "function" then
			local ok, c = pcall(function() return parent[fnName](parent, opts) end)
			if ok and c then return c end
		end
	end
	return nil
end

local function AddSliderSafe(parent, title, minV, maxV, defaultVal, cb)
	local opts = {
		Title = title,
		Min = minV,
		Max = maxV,
		Default = defaultVal,
		Value = defaultVal,
		Rounding = 0,
		Callback = function(v)
			local val = tonumber(type(v) == "table" and v.Value or v) or defaultVal
			cb(val)
		end,
	}
	for _, fnName in ipairs({ "Slider", "AddSlider" }) do
		if type(parent[fnName]) == "function" then
			local ok, c = pcall(function() return parent[fnName](parent, opts) end)
			if ok and c then return c end
		end
	end
	return nil
end

local function AddInputSafe(parent, title, defaultVal, placeholder, cb)
	local opts = {
		Title = title,
		Default = defaultVal,
		Value = defaultVal,
		Placeholder = placeholder,
		Finished = true,
		Callback = function(v)
			cb(tostring(v or ""))
		end,
	}
	for _, fnName in ipairs({ "Input", "AddInput", "Textbox", "AddTextbox" }) do
		if type(parent[fnName]) == "function" then
			local ok, c = pcall(function() return parent[fnName](parent, opts) end)
			if ok and c then return c end
		end
	end
	return nil
end

local function AddButtonSafe(parent, title, cb)
	local opts = { Title = title, Callback = cb }
	for _, fnName in ipairs({ "Button", "AddButton" }) do
		if type(parent[fnName]) == "function" then
			local ok, c = pcall(function() return parent[fnName](parent, opts) end)
			if ok and c then return c end
		end
	end
	return nil
end

local function CreateLunaUI()
	local okFetch, src = pcall(function()
		return game:HttpGet("https://raw.githubusercontent.com/454244513/Lunar/main/examples/ui-demo.lua")
	end)
	if not okFetch or type(src) ~= "string" or #src < 50 then
		return false
	end
	local okLoad, lib = pcall(function() return loadstring(src)() end)
	if not okLoad or type(lib) ~= "table" then
		return false
	end

	local win = nil
	if lib.CreateWindow then
		pcall(function() win = lib:CreateWindow({ Title = "tawxm", SubTitle = "Luna", Size = UDim2.fromOffset(480, 320) }) end)
	elseif lib.Window then
		pcall(function() win = lib:Window({ Title = "tawxm", SubTitle = "Luna" }) end)
	elseif lib.Tab then
		win = lib
	end
	if not win then return false end
	LunaWindow = win

	local statusTab = AddTabSafe(win, "Server Status", "activity")
	local hopTab = AddTabSafe(win, "Auto Hop", "globe")
	local farmTab = AddTabSafe(win, "Farm", "swords")
	local settingTab = AddTabSafe(win, "Setting", "settings")

	local statusSec = AddSectionSafe(statusTab, "Status")
	UI_Controls.Moon = AddParagraphSafe(statusSec, "Moon", "0%")
	UI_Controls.Time = AddParagraphSafe(statusSec, "Server Uptime", "00:00:00")
	UI_Controls.Chalice = AddParagraphSafe(statusSec, "Fist / Chalice Prediction", "04:00:00")
	UI_Controls.Raid = AddParagraphSafe(statusSec, "Raid Castle", "None")
	UI_Controls.Cake = AddParagraphSafe(statusSec, "Cake Prince Spawner", "Unknown")
	UI_Controls.Players = AddParagraphSafe(statusSec, "Players", tostring(#Players:GetPlayers()) .. "/12")

	UpdateServerStatusTab = function()
		local up = GetServerUptimeSec()
		local rem4h = FOUR_HOURS - (up % FOUR_HOURS)
		if rem4h >= FOUR_HOURS then rem4h = 0 end
		local raid, mobCount = IsRaidActive()
		SetLunaText(UI_Controls.Moon, tostring(GetMoonPercent()) .. "%")
		SetLunaText(UI_Controls.Time, FormatHMS(up))
		SetLunaText(UI_Controls.Chalice, FormatHMS(rem4h))
		SetLunaText(UI_Controls.Raid, raid and ("Active: " .. tostring(mobCount) .. " mobs") or "No raid")
		SetLunaText(UI_Controls.Cake, GetCakePrinceSpawnerStatus())
		SetLunaText(UI_Controls.Players, tostring(#Players:GetPlayers()) .. "/12")
	end

	Players.PlayerAdded:Connect(UpdateServerStatusTab)
	Players.PlayerRemoving:Connect(UpdateServerStatusTab)

	local hopSec = AddSectionSafe(hopTab, "Hopper")
	AddDropdownSafe(hopSec, "Hop Target", HopTargets, Config.HopTarget, function(v)
		Config.HopTarget = v
		lockedBossPart = nil; cakeDomainEntered = false; cakeQueenSleighCalled = false
		checkMissingSince = nil; noServerRetryAt = 0; hopAttemptedThisServer = false; lastDealerCheck = 0
		SaveConfig()
	end)
	AddToggleSafe(hopSec, "AutoHop", "Auto Hop", Config.AutoHop, function(v)
		checkMissingSince = nil; noServerRetryAt = 0; hopAttemptedThisServer = false
		SetTopBarWorking(v or hopInFlight)
		if v then CheckBossSeaMismatch(Config.HopTarget, false) end
	end)
	AddButtonSafe(hopSec, "Hop Now", function()
		task.spawn(function() HopToServer(Config.HopTarget, true) end)
	end)

	local farmSec = AddSectionSafe(farmTab, "Auto Farm")
	AddToggleSafe(farmSec, "AutoFarmTarget", "Auto Farm Target", Config.AutoFarmTarget, function(v)
		if not v then lockedBossPart = nil; cakeDomainEntered = false; cakeQueenSleighCalled = false end
	end)
	AddToggleSafe(farmSec, "AutoPirate", "Auto Pirate", Config.AutoPirate)
	AddToggleSafe(farmSec, "AutoBuyHakiColor", "Auto Buy Haki Color", Config.AutoBuyHakiColor, function(v)
		lastDealerCheck = 0
		activeBuyLabel = v and ("Haki: Check " .. tostring(Config.HopTarget)) or nil
		SetTopBarText(activeBuyLabel or "tawxm")
	end)
	AddToggleSafe(farmSec, "AutoYamaHop", "Auto Yama (Hop)", Config.AutoYamaHop, function(v)
		lastEliteCheckAt = 0; cachedEliteTargetName = nil; itemValuesCache.at = 0; hopAttemptedThisServer = false
		if v then
			task.spawn(function()
				if HasItemFromRemote("Yama", true) then
					SetTopBarText("You already have Yama"); SetToggleValue("AutoYamaHop", false)
				end
			end)
		end
	end)
	AddToggleSafe(farmSec, "AutoTushitaHop", "Auto Tushita (Hop)", Config.AutoTushitaHop, function(v)
		tushitaPortalEntered = false; itemValuesCache.at = 0; hopAttemptedThisServer = false
		if v then
			task.spawn(function()
				if HasItemFromRemote("Tushita", true) then
					SetTopBarText("You already have Tushita"); SetToggleValue("AutoTushitaHop", false)
				end
			end)
		end
	end)
	AddToggleSafe(farmSec, "AutoPullLever", "Auto Pull Lever", Config.AutoPullLever, function(v)
		leverState.checkedAt = 0; leverState.lastMirageCheck = 0; leverState.v3Fired = false; leverState.forceFirstPersonDone = false
		itemValuesCache.at = 0; hopAttemptedThisServer = false
		if v then
			ScanGCItems(true)
			task.spawn(function()
				if not HasItemFromRemote("Mirror Fractal", true) then
					SetTopBarText("You dont have Mirror Fractal"); SetToggleValue("AutoPullLever", false)
				elseif CheckTempleDoorPulled(true) then
					SetTopBarText("you already pull lever"); SetToggleValue("AutoPullLever", false)
				end
			end)
		end
	end)

	local setSec = AddSectionSafe(settingTab, "Combat & Movement")
	AddToggleSafe(setSec, "AutoLoadScript", "Auto Load Script", Config.AutoLoadScript, function() SyncAutoLoadQueue() end)
	AddInputSafe(setSec, "Script URL", Config.ScriptUrl, "https://...", function(v) Config.ScriptUrl = v; SaveConfig(); SyncAutoLoadQueue() end)
	AddToggleSafe(setSec, "UseIslandPortals", "Use Island Portals", Config.UseIslandPortals)
	AddToggleSafe(setSec, "FastAttack", "Fast Attack", Config.FastAttack)
	AddToggleSafe(setSec, "DoubleDamage", "Double Damage", Config.DoubleDamage)
	AddToggleSafe(setSec, "AutoEquipWhenFarming", "Auto Equip When Farming", Config.AutoEquipWhenFarming)
	AddToggleSafe(setSec, "AutoMastery", "Auto Mastery Skill", Config.AutoMastery)
	AddToggleSafe(setSec, "DebugGun", "Debug Gun", Config.DebugGun)
	AddDropdownSafe(setSec, "Weapon", { "Melee", "Sword", "Gun", "Fruit" }, Config.WeaponType, function(v)
		Config.WeaponType = v; SaveConfig(); EnsureWeaponEquipped()
	end)
	AddSliderSafe(setSec, "Glide Speed", 60, 250, Config.GlideSpeed, function(v) Config.GlideSpeed = v; SaveConfig() end)
	AddSliderSafe(setSec, "Attack Range", 50, 260, Config.Range, function(v) Config.Range = v; SaveConfig() end)
	return true
end

if not CreateLunaUI() then
	CreateFallbackUI()
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.LeftControl and LunaWindow then
		if LunaWindow.Toggle then pcall(function() LunaWindow:Toggle() end)
		elseif LunaWindow.Minimize then pcall(function() LunaWindow:Minimize() end)
		elseif LunaWindow.Visible ~= nil then LunaWindow.Visible = not LunaWindow.Visible end
	end
end)

task.spawn(function()
	while true do
		task.wait(0.6)
		pcall(UpdateServerStatusTab)
		EnableArmamentHaki()

		local now = os.clock()
		local targetName = Config.HopTarget
		local isBoss = IsBossTarget(targetName)
		local isEvent = IsEventTarget(targetName)
		local isHaki = IsHakiColorTarget(targetName)
		local seaMismatch = (Config.AutoHop and isBoss) and CheckBossSeaMismatch(targetName, false) or false

		local _, isBossAlive = nil, false
		if not seaMismatch and isBoss then _, isBossAlive = FindLiveBoss(targetName) end

		local eventOk, eventLabel = false, nil
		if isEvent then eventOk, eventLabel = CheckEventOrNpcPresent(targetName) end

		SetTopBarWorking(Config.AutoHop == true or hopInFlight == true)

		local hasTargetHere = (isBoss and isBossAlive) or (isEvent and eventOk) or isHaki
		if hasTargetHere or not Config.AutoHop or seaMismatch then
			checkMissingSince = nil
		elseif not checkMissingSince then
			checkMissingSince = now
		end

		if not seaMismatch then
			if now < seaNoticeUntil and seaNoticeText ~= "" then SetTopBarText(seaNoticeText)
			elseif questStatusLabel then SetTopBarText(questStatusLabel)
			elseif hopStatusOverride and now < hopStatusUntil then SetTopBarText(hopStatusOverride)
			elseif activeBuyLabel then SetTopBarText(activeBuyLabel)
			elseif isBoss and isBossAlive then SetTopBarText("Fight Boss " .. tostring(targetName))
			elseif isEvent and eventOk then SetTopBarText(eventLabel or targetName)
			elseif Config.AutoHop and isHaki then
				if not hopInFlight and not hopAttemptedThisServer and now >= noServerRetryAt and (now - lastHopTry) >= Config.HopDelay then
					lastHopTry = now; task.spawn(function() HopToServer(targetName, false) end)
				end
			elseif Config.AutoHop and checkMissingSince then
				local remain = math.max(0, math.ceil(5 - (now - checkMissingSince)))
				if remain > 0 then
					SetTopBarText((isBoss and "Check boss " or "Check event ") .. tostring(remain) .. "s")
				elseif not hopInFlight and not hopAttemptedThisServer and now >= noServerRetryAt and (now - lastHopTry) >= Config.HopDelay then
					lastHopTry = now; task.spawn(function() HopToServer(targetName, false) end)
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

local lastAttackTick = 0
local function OnCombatStep(dt)
	activeFightLabel = nil
	questStatusLabel = nil

	if Config.AutoPullLever then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then TravelToSea("Sea 3"); return end
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoPullLever(dt)
	elseif Config.AutoYamaHop then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then TravelToSea("Sea 3"); return end
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoYamaHop(dt)
	elseif Config.AutoTushitaHop then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then TravelToSea("Sea 3"); return end
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoTushitaHop(dt)
	elseif Config.AutoFarmTarget and IsBossTarget(Config.HopTarget) then
		local isCursedCaptain = string.lower(tostring(Config.HopTarget)):find("cursed captain", 1, true) ~= nil
		if not isCursedCaptain and StepExitCursedShipIfNeeded(dt) then return end
		if Config.AutoEquipWhenFarming then EnsureWeaponEquipped() end
		local bossPart, isBossAlive = FindLiveBoss(Config.HopTarget)
		if isBossAlive and IsModelAlive(bossPart) then
			lockedBossPart = bossPart
			StepFollowTarget(lockedBossPart, "Fight Boss " .. tostring(Config.HopTarget), dt)
		else
			lockedBossPart = nil
		end
	elseif Config.AutoPirate and CanRunAutoPirate() then
		if StepExitCursedShipIfNeeded(dt) then return end
		if Config.AutoEquipWhenFarming then EnsureWeaponEquipped() end
		local count, raidPart, raidName = GetCastleRaidStatus()
		if count > 0 and IsModelAlive(raidPart) then
			StepFollowTarget(raidPart, "Fight " .. tostring(raidName or "Raid castle"), dt)
		end
	elseif Config.AutoBuyHakiColor and IsHakiColorTarget(Config.HopTarget) then
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoBuyHakiColor(dt)
	else
		lockedBossPart = nil; activeBuyLabel = nil
	end

	local now = os.clock()
	if (now - lastAttackTick) >= Config.BurstInterval then
		lastAttackTick = now
		pcall(AttackStep)
	end
end

RunService.Heartbeat:Connect(function(dt)
	if not Config.UseRenderStepped then
		OnCombatStep(dt)
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if Config.UseRenderStepped then
		OnCombatStep(dt)
	end
end)
