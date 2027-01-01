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
local CAKE_QUEEN_SPAWN_DELAY = 30
local CAKE_QUEEN_CUTSCENE_WAIT = 8
local HYDRA_PORTAL_POS = Vector3.new(5714.06, 19.27, 255.34)
local YAMA_SHRINE_POS = Vector3.new(7527.0, 338.0, -2865.0)
local CURSED_SHIP_ENTER_POS = Vector3.new(-6501.80, 85.01, -123.81)
local CURSED_SHIP_EXIT_POS = Vector3.new(921.78, 125.54, 32843.11)
local BLUE_GEAR_MESH_ID = "10153114969"

local PortalGates = {
	SeaCastleToHydra   = Vector3.new(-5027.0, 317.0, -3206.7),
	HydraToSeaCastle   = Vector3.new(5650.9, 1015.7, -350.4),
	SeaCastleToMansion = Vector3.new(-5060.4, 317.0, -3193.2),
	MansionToSeaCastle = Vector3.new(-12463.6, 376.8, -7566.1),
	SeaCastleToTiki    = Vector3.new(-5096.1, 317.0, -3179.0),
	TikiToSeaCastle    = Vector3.new(-16798.4, 60.4, 290.1),
}

local ZoneAnchors = {
	SeaCastle     = Vector3.new(-5060.4, 317.0, -3193.2),
	Hydra         = Vector3.new(5650.9, 1015.7, -350.4),
	GreatTree     = Vector3.new(2800.0, 450.0, -6800.0),
	PortTown      = Vector3.new(-290.0, 45.0, 5500.0),
	Mansion       = Vector3.new(-12463.6, 376.8, -7566.1),
	Tiki          = Vector3.new(-16798.4, 60.4, 290.1),
	HauntedCastle = Vector3.new(-9500.0, 145.0, 6060.0),
	YamaShrine    = Vector3.new(7527.0, 338.0, -2865.0),
	CakeLand      = Vector3.new(-2134.81, 70.46, -12400.38),
}

local ELITE_SPAWN_POINTS = {
	Vector3.new(-5540.0, 314.0, -2960.0),
	Vector3.new(-5150.0, 315.0, -2890.0),
	Vector3.new(-4980.0, 317.0, -3420.0),
	Vector3.new(-5750.0, 315.0, -2450.0),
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
	HoverHeight = 6,
	GlideSpeed = 170,
	Range = 220,
	MaxHits = 32,
	BurstInterval = 0.012,
	GunInterval = 0.016,
	FruitInterval = 0.012,
	RescanInterval = 1.5,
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
	"Dough King", "Cake Prince", "Cake Queen", "Tyrant of the Skies",
	"Soul Reaper", "rip_indra True Form", "Darkbeard", "Cursed Captain",
	"Pure Red", "Snow White", "Winter Sky", "FullMoon",
	"NearFullMoon", "Mirage", "Raid Castle", "Near4Hours",
}

local HakiColorTargets = { ["Pure Red"] = true, ["Snow White"] = true, ["Winter Sky"] = true }
local EventTargets = { ["FullMoon"] = true, ["NearFullMoon"] = true, ["Mirage"] = true, ["Raid Castle"] = true, ["Near4Hours"] = true }

local ApiTargetAliases = {
	["NearFullMoon"] = { "FullMoon", "NearFullMoon" },
	["FullMoon"] = { "FullMoon" },
	["Mirage"] = { "Mirage", "MysticIsland", "Mirage Island" },
	["Raid Castle"] = { "Raid Castle", "Castle Raid", "Pirate Raid", "RaidCastle" },
	["Near4Hours"] = { "Near4Hours", "4Hours", "Chalice", "Fist" },
	["Pure Red"] = { "Pure Red", "PureRed", "Haki Color", "Aura Color" },
	["Snow White"] = { "Snow White", "SnowWhite", "Haki Color", "Aura Color" },
	["Winter Sky"] = { "Winter Sky", "WinterSky", "Haki Color", "Aura Color" },
	["Cake Prince"] = { "Cake Prince" },
	["Cake Queen"] = { "Cake Queen" },
	["Dough King"] = { "Dough King" },
	["Tyrant of the Skies"] = { "Tyrant of the Skies", "Tyrant", "Tiki Boss" },
	["Soul Reaper"] = { "Soul Reaper", "Reaper", "Hallow Scythe" },
	["Darkbeard"] = { "Darkbeard", "Blackbeard" },
	["Cursed Captain"] = { "Cursed Captain", "CursedShip", "Cursed Ship" },
	["rip_indra"] = { "rip_indra", "rip_indra True Form", "Rip Indra" },
	["rip_indra True Form"] = { "rip_indra True Form", "rip_indra", "Rip Indra" },
}

local BossTargets, BossSeaMap = {}, {}
for _, b in ipairs(BossList) do
	BossTargets[b.Name] = true
	BossSeaMap[b.Name] = b.Sea
end
BossTargets["rip_indra"] = true
BossSeaMap["rip_indra"] = "Sea 3"

local SeaByPlaceId = { [2753915549] = "Sea 1", [4442272183] = "Sea 2", [7449423635] = "Sea 3" }
local SeaTravelArgs = { ["Sea 1"] = { "TravelMainland" }, ["Sea 2"] = { "TravelDressrosa" }, ["Sea 3"] = { "TravelZou" } }

local function GetCommF()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	return (commF and commF:IsA("RemoteFunction")) and commF or nil
end

local function GetCommE()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commE = remotes and remotes:FindFirstChild("CommE")
	return (commE and commE:IsA("RemoteEvent")) and commE or nil
end

local function GetCurrentSea()
	if SeaByPlaceId[game.PlaceId] then return SeaByPlaceId[game.PlaceId] end
	local map = workspace:FindFirstChild("Map")
	if map then
		if map:FindFirstChild("Turtle") or map:FindFirstChild("TikiOutpost") or map:FindFirstChild("Castle on the Sea") then return "Sea 3" end
		if map:FindFirstChild("Dressrosa") or map:FindFirstChild("Cafe") or map:FindFirstChild("Swan") then return "Sea 2" end
		if map:FindFirstChild("Jungle") or map:FindFirstChild("MarineStarter") or map:FindFirstChild("Prison") then return "Sea 1" end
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
					if Config[k] ~= nil and typeof(v) == typeof(Config[k]) then Config[k] = v end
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
print("[tawxm] Step 2: Config OK")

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
	if Config.ScriptUrl ~= "" then return string.format("loadstring(game:HttpGet(%q))()", Config.ScriptUrl) end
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
	if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then SyncAutoLoadQueue() end
end)

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.8)
	EnableArmamentHaki()
end)
SyncAutoLoadQueue()

local joinServerClock = os.clock()
local busy, hopInFlight, hopAttemptedThisServer, seaTravelAttempted = false, false, false, false
local tried, lastJobId, lastHopTry, hopGeneration = {}, nil, 0, 0
local checkMissingSince, noServerRetryAt, forceFreshNextHop = nil, 0, true
local activeFightLabel, activeBuyLabel, questStatusLabel = nil, nil, nil
local activeCombatPart, activeCombatModel = nil, nil
local seaNoticeUntil, seaNoticeText, lastSeaTravelAt = 0, "", 0
local cakeDomainEntered, cakeDomainCooldownUntil = false, 0
local cakeQueenSleighCalled, cakeQueenCutsceneUntil = false, 0
local hopStatusOverride, hopStatusUntil = nil, 0
local tushitaPortalEntered, lastYamaPromptAt = false, 0
local lastGateFireAt = 0

local SetTopBarText = function(_) end
local SetTopBarWorking = function(_) end
local UpdateServerStatusTab = function() end
local FluentWindow = nil
local UI_Toggles = {}

local function SetToggleValue(key, val)
	Config[key] = val
	SaveConfig()
	local t = UI_Toggles[key]
	if t and t.SetValue then pcall(function() t:SetValue(val) end) end
end

local function SetTopBarStatus(txt, dur)
	hopStatusOverride = tostring(txt or "")
	hopStatusUntil = os.clock() + (dur or 5)
	SetTopBarText(hopStatusOverride)
end

local function IsAlive(inst) return typeof(inst) == "Instance" and inst.Parent ~= nil end

local function GetHRP(model)
	if not IsAlive(model) then return nil end
	return model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("UpperTorso")
		or model:FindFirstChild("Torso")
		or model:FindFirstChild("Head")
		or model.PrimaryPart
end

local cachedChar, cachedHum, cachedHrp = nil, nil, nil
local cachedParts, lastPartCacheAt = {}, 0

local function GetCharState()
	local char = LocalPlayer.Character
	if char ~= cachedChar then
		cachedChar = char
		cachedHum = char and char:FindFirstChildOfClass("Humanoid") or nil
		cachedHrp = char and GetHRP(char) or nil
		lastPartCacheAt = 0
	end
	if not IsAlive(cachedChar) or not cachedHum or not cachedHrp or cachedHum.Health <= 0 then return nil, nil, nil end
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
	for _, place in ipairs({ LocalPlayer.Character, GetBackpack() }) do
		if place then
			for _, t in ipairs(place:GetChildren()) do
				if t:IsA("Tool") and string.lower(t.Name):find(needle, 1, true) then return t end
			end
		end
	end
	return nil
end

local ITEM_IDS = { [135] = "Yama", [1202] = "Yama", [136] = "Tushita", [1203] = "Tushita", [555] = "Mirror Fractal" }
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
	if rf and rf:IsA("RemoteFunction") then ok, values = pcall(function() return rf:InvokeServer() end) end
	local items = {}
	if ok and type(values) == "table" then
		for _, v in pairs(values) do
			local name = type(v) == "table" and ITEM_IDS[v.ItemId] or nil
			if name then
				items[name] = items[name] or {}
				if v.Key == "IsOwned" then items[name].IsOwned = (items[name].IsOwned == true) or (v.Value == true)
				else items[name][v.Key] = v.Value end
			end
		end
		itemValuesCache.data = items; itemValuesCache.ok = true
	else
		itemValuesCache.ok = false
	end
	itemValuesCache.at = os.clock(); itemValuesCache.fetching = false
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
					if type(name) == "string" and WANTED_GC_ITEMS[name] and (rawget(t, "Count") or rawget(t, "Mastery")) then
						found[string.lower(name)] = true
					end
				end
			end
		end
		gcCache.items = found; gcCache.at = os.clock(); gcCache.scanning = false
	end)
	return gcCache.items
end

local function HasItemFromRemote(itemName, force)
	local items, ok = RefreshItemValues(force)
	if ok and items[itemName] and items[itemName].IsOwned == true then return true end
	if FindToolAnywhere(itemName) then return true end
	return ScanGCItems(false)[string.lower(tostring(itemName or ""))] == true
end

local function TeleportDirectToPos(pos, lookAtPos)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp or not pos then return false end
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = lookAtPos and CFrame.lookAt(pos, lookAtPos) or CFrame.new(pos)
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
			cakeDomainEntered = true; cakeDomainCooldownUntil = now + 15
			TeleportDirectToPos(CAKE_PRINCE_DOUGH_POS, targetPos)
			questStatusLabel = "TP 1x -> " .. bossName; SetTopBarText(questStatusLabel)
			return true
		end
		return false
	end
	if bossName == "Cake Queen" then
		if not bossAlive or not targetPos then return false end
		local distToBoss = (hrp.Position - targetPos).Magnitude
		if cakeQueenSleighCalled and (now < cakeQueenCutsceneUntil or IsCutsceneActive()) then
			questStatusLabel = "Cutscene " .. tostring(math.max(0, math.ceil(cakeQueenCutsceneUntil - now))) .. "s"
			SetTopBarText(questStatusLabel); return true
		end
		if distToBoss > CAKE_QUEEN_SLEIGH_DIST and not cakeQueenSleighCalled then
			local elapsed = now - joinServerClock
			if elapsed < CAKE_QUEEN_SPAWN_DELAY then
				questStatusLabel = "Tween wait " .. tostring(math.max(0, math.ceil(CAKE_QUEEN_SPAWN_DELAY - elapsed))) .. "s"
				SetTopBarText(questStatusLabel); SetNoClipCached()
				hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
				return true
			end
			cakeQueenSleighCalled = true; cakeQueenCutsceneUntil = now + CAKE_QUEEN_CUTSCENE_WAIT
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local sleigh = remotes and remotes:FindFirstChild("ChristmasSleigh")
			if sleigh and sleigh:IsA("RemoteEvent") then pcall(function() sleigh:FireServer("Call") end) end
			questStatusLabel = "Sleigh called (8s)"; SetTopBarText(questStatusLabel); return true
		end
	end
	return false
end

local function IsInsideCursedShip()
	local _, _, hrp = GetCharState()
	return hrp and hrp.Position.Z > 25000
end

local function DetectCurrentZone(pos)
	local bestZone, bestDist = "SeaCastle", math.huge
	for zone, anchor in pairs(ZoneAnchors) do
		local d = (pos - anchor).Magnitude
		if d < bestDist then bestDist = d; bestZone = zone end
	end
	if (pos - CAKE_PRINCE_DOUGH_POS).Magnitude < 2200 then return "CakeLand" end
	if (pos - YAMA_SHRINE_POS).Magnitude < 1800 then return "Hydra" end
	return bestZone
end

local function InferDestinationZone(targetPos, hint)
	local h = string.lower(tostring(hint or ""))
	if h:find("cake", 1, true) or h:find("dough", 1, true) or h:find("sleigh", 1, true) then return "CakeLand" end
	if h:find("port", 1, true) or h:find("great tree", 1, true) or h:find("hydra", 1, true) or h:find("yama", 1, true) or h:find("tushita", 1, true) then return "Hydra" end
	if h:find("tiki", 1, true) or h:find("haunted", 1, true) then return "Tiki" end
	if h:find("mansion", 1, true) then return "Mansion" end
	return DetectCurrentZone(targetPos)
end

local function GetReturnGateToSeaCastle(zone)
	if zone == "Hydra" or zone == "GreatTree" or zone == "PortTown" then return PortalGates.HydraToSeaCastle, "Gate Hydra -> SeaCastle"
	elseif zone == "Mansion" then return PortalGates.MansionToSeaCastle, "Gate Mansion -> SeaCastle"
	elseif zone == "Tiki" or zone == "HauntedCastle" then return PortalGates.TikiToSeaCastle, "Gate Tiki -> SeaCastle" end
	return nil, nil
end

local function GetOutboundGateFromSeaCastle(destZone)
	if destZone == "Hydra" or destZone == "GreatTree" or destZone == "PortTown" then return PortalGates.SeaCastleToHydra, "Gate SeaCastle -> Hydra"
	elseif destZone == "Mansion" then return PortalGates.SeaCastleToMansion, "Gate SeaCastle -> Mansion"
	elseif destZone == "Tiki" or destZone == "HauntedCastle" then return PortalGates.SeaCastleToTiki, "Gate SeaCastle -> Tiki" end
	return nil, nil
end

local function TryTriggerPortalPrompt(gatePos)
	local now = os.clock()
	if (now - lastGateFireAt) < 2.2 then return end
	lastGateFireAt = now
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and (d.Position - gatePos).Magnitude <= 45 then
			for _, child in ipairs(d:GetDescendants()) do
				if child:IsA("ProximityPrompt") and typeof(fireproximityprompt) == "function" then pcall(fireproximityprompt, child)
				elseif child:IsA("ClickDetector") and typeof(fireclickdetector) == "function" then pcall(fireclickdetector, child) end
			end
		end
	end
end

local function GetMoonState()
	local isFull, minsLeft = false, nil
	local m = string.lower(tostring(Lighting.MoonTextureId or ""))
	if m:find("9709149431", 1, true) or m:find("full", 1, true) then isFull = true end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		local sm = string.lower(tostring(sky.MoonTextureId or ""))
		if sm:find("9709149431", 1, true) or sm:find("full", 1, true) then isFull = true end
	end
	if workspace:GetAttribute("FullMoon") == true or Lighting:GetAttribute("FullMoon") == true then isFull = true end
	for _, key in ipairs({ "MoonMinutes", "FullMoonMinutes", "TimeToFullMoon", "MoonTimer" }) do
		local v = workspace:GetAttribute(key) or Lighting:GetAttribute(key)
		if type(v) == "number" and v >= 0 then minsLeft = v; break end
	end
	return isFull, minsLeft
end

local function GetMoonPercent()
	if GetMoonState() then return 100 end
	local mins = Lighting:GetMinutesAfterMidnight() or 0
	local phase = math.floor((mins / 1440) * 4) % 4
	return ({ [0] = 0, [1] = 25, [2] = 50, [3] = 75 })[phase] or 0
end

local function FindMirageIsland()
	local map = workspace:FindFirstChild("Map")
	local origin = workspace:FindFirstChild("_WorldOrigin")
	local locations = origin and origin:FindFirstChild("Locations")
	return (map and map:FindFirstChild("MysticIsland")) or (locations and locations:FindFirstChild("Mirage Island"))
end

local function GetMirageHighestPos(island)
	if not island then return nil end
	local bestPos = island:GetPivot().Position + Vector3.new(0, 60, 0)
	local bestY = bestPos.Y
	for _, p in ipairs(island:GetDescendants()) do
		if p:IsA("BasePart") and p.Position.Y > bestY then bestY = p.Position.Y; bestPos = p.Position + Vector3.new(0, 6, 0) end
	end
	return bestPos
end

local function FindBlueGear(island)
	if not island then return nil end
	for _, v in ipairs(island:GetDescendants()) do
		if v:IsA("MeshPart") and string.find(tostring(v.MeshId or ""), BLUE_GEAR_MESH_ID, 1, true) and v.Transparency < 1 then return v end
	end
	return nil
end

local leverState = { checkedAt = 0, pulled = false, lastMirageCheck = 0, hasMirage = false, arrivedAt = 0, v3Fired = false, forceFirstPersonDone = false }

local function CheckTempleDoorPulled(force)
	local now = os.clock()
	if not force and (now - leverState.checkedAt) < 15 then return leverState.pulled end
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
	LocalPlayer.CameraMaxZoomDistance = 0.5; LocalPlayer.CameraMinZoomDistance = 0.5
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
	return d > 0 and math.floor(d) or math.max(0, math.floor(os.clock() - joinServerClock))
end

local function CheckEventOrNpcPresent(targetName)
	local isFull, minsLeft = GetMoonState()
	if targetName == "FullMoon" then
		if isFull then return true, "Full Moon 100%" end
		if minsLeft and minsLeft >= 1 and minsLeft <= 5 then return true, string.format("Full Moon %dm", math.floor(minsLeft)) end
		return false, nil
	elseif targetName == "NearFullMoon" then
		if isFull then return true, "Full Moon 100%" end
		if minsLeft and minsLeft >= 1 and minsLeft <= 10 then return true, string.format("Near Full Moon %dm", math.floor(minsLeft)) end
		return false, nil
	elseif targetName == "Mirage" then
		local m = FindMirageIsland()
		return m ~= nil, m ~= nil and "Mirage Island" or nil
	elseif targetName == "Raid Castle" then
		local enemies = workspace:FindFirstChild("Enemies")
		if IsAlive(enemies) then
			for _, m in ipairs(enemies:GetChildren()) do
				local hum, hrp = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
				if hum and hrp and hum.Health > 0 and (hrp.Position - CASTLE_POS).Magnitude < CASTLE_RADIUS then return true, "Raid Castle" end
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
	sg.Name = "TawxmTopBar"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 999; sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; sg.Parent = parentGui
	local frame = Instance.new("Frame")
	frame.Name = "Pill"; frame.AnchorPoint = Vector2.new(0.5, 0); frame.Position = UDim2.new(0.5, 0, 0, 8); frame.Size = UDim2.fromOffset(240, 26)
	frame.BackgroundColor3 = Color3.fromRGB(10, 18, 30); frame.BackgroundTransparency = 0.08; frame.Parent = sg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 13)
	local pillStroke = Instance.new("UIStroke"); pillStroke.Thickness = 2.0; pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; pillStroke.Color = Color3.fromRGB(255, 255, 255); pillStroke.Parent = frame
	local idleGrad = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 119, 255)), ColorSequenceKeypoint.new(0.35, Color3.fromRGB(0, 229, 255)), ColorSequenceKeypoint.new(0.7, Color3.fromRGB(14, 165, 233)), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 119, 255)) })
	local workingGrad = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(202, 138, 4)), ColorSequenceKeypoint.new(0.35, Color3.fromRGB(250, 204, 21)), ColorSequenceKeypoint.new(0.7, Color3.fromRGB(254, 240, 138)), ColorSequenceKeypoint.new(1, Color3.fromRGB(202, 138, 4)) })
	local pillGrad = Instance.new("UIGradient"); pillGrad.Color = idleGrad; pillGrad.Parent = pillStroke
	local dot = Instance.new("Frame"); dot.Size = UDim2.fromOffset(7, 7); dot.Position = UDim2.new(0, 9, 0.5, -3.5); dot.BackgroundColor3 = Color3.fromRGB(120, 125, 135); dot.BorderSizePixel = 0; dot.Parent = frame
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -24, 1, 0); lbl.Position = UDim2.new(0, 21, 0, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 10; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextTruncate = Enum.TextTruncate.AtEnd; lbl.TextColor3 = Color3.fromRGB(224, 242, 254); lbl.Text = "tawxm"; lbl.Parent = frame
	TopHudLabel = lbl
	local toggleBtn = Instance.new("TextButton"); toggleBtn.Name = "TawxmToggleBtn"; toggleBtn.AnchorPoint = Vector2.new(0, 0.5); toggleBtn.Position = UDim2.new(0, 12, 0.5, 0); toggleBtn.Size = UDim2.fromOffset(38, 38); toggleBtn.BackgroundColor3 = Color3.fromRGB(8, 20, 36); toggleBtn.AutoButtonColor = false; toggleBtn.Font = Enum.Font.GothamBold; toggleBtn.TextSize = 11; toggleBtn.TextColor3 = Color3.fromRGB(186, 230, 253); toggleBtn.Text = "UI"; toggleBtn.Parent = sg
	Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)
	local btnStroke = Instance.new("UIStroke"); btnStroke.Thickness = 2.2; btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; btnStroke.Color = Color3.fromRGB(255, 255, 255); btnStroke.Parent = toggleBtn
	local borderGrad = Instance.new("UIGradient"); borderGrad.Color = idleGrad; borderGrad.Parent = btnStroke
	local isWorkingState = false
	task.spawn(function()
		local rot = 0
		while sg.Parent do
			rot = (rot + (isWorkingState and 11 or 5)) % 360
			borderGrad.Rotation = rot; pillGrad.Rotation = (rot + 180) % 360
			task.wait(0.03)
		end
	end)
	SetTopBarWorking = function(working)
		isWorkingState = working == true
		dot.BackgroundColor3 = isWorkingState and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(120, 125, 135)
		pillGrad.Color = isWorkingState and workingGrad or idleGrad
		borderGrad.Color = isWorkingState and workingGrad or idleGrad
		lbl.TextColor3 = isWorkingState and Color3.fromRGB(254, 249, 195) or Color3.fromRGB(224, 242, 254)
	end
	toggleBtn.Activated:Connect(function()
		if FluentWindow and FluentWindow.Minimize then pcall(function() FluentWindow:Minimize() end) end
	end)
end
SetTopBarText = function(txt) if TopHudLabel then TopHudLabel.Text = tostring(txt or "tawxm") end end
print("[tawxm] Step 3: HUD OK")

local toolClassCache = setmetatable({}, { __mode = "k" })
local fruitRemoteCache = setmetatable({}, { __mode = "k" })
local FRUIT_KW = { "fruit", "kitsune", "leopard", "dough", "dragon", "buddha", "magma", "light", "ice", "flame", "quake", "venom", "shadow", "control", "spirit", "mammoth", "trex", "portal", "rumble", "sound", "blizzard", "gas", "yeti", "gravity", "phoenix", "blox fruit", "beast" }
local GUN_KW = { "gun", "rifle", "pistol", "bow", "musket", "kabucha", "guitar", "slingshot", "flintlock", "cannon", "acidum", "serpent" }
local SWORD_KW = { "sword", "katana", "blade", "cutlass", "sabre", "saber", "cdk", "ttk", "yama", "tushita", "rengoku", "spikey", "buddy", "midnight", "anchor", "hallow", "pole" }
local MELEE_KW = { "combat", "black leg", "electro", "water kung fu", "dragon claw", "superhuman", "death step", "sharkman", "electric claw", "dragon talon", "godhuman", "sanguine" }

local function HasAny(s, list)
	for i = 1, #list do if s:find(list[i], 1, true) then return true end end
	return false
end

local function FindLeftClickRemote(tool)
	if IsAlive(tool) and tool:IsA("Tool") then
		local c = fruitRemoteCache[tool]
		if IsAlive(c) and c:IsA("RemoteEvent") then return c end
		local direct = tool:FindFirstChild("LeftClickRemote")
		if direct and direct:IsA("RemoteEvent") then fruitRemoteCache[tool] = direct; return direct end
		for _, d in ipairs(tool:GetDescendants()) do
			if d:IsA("RemoteEvent") and string.lower(d.Name):find("leftclick", 1, true) then fruitRemoteCache[tool] = d; return d end
		end
	end
	return nil
end

local function ClassifyTool(tool)
	if not IsAlive(tool) or not tool:IsA("Tool") then return nil end
	local cached = toolClassCache[tool]
	if cached then return cached end
	local tip, name = string.lower(tostring(tool.ToolTip or "")), string.lower(tostring(tool.Name or ""))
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
	for _, place in ipairs({ LocalPlayer.Character, GetBackpack() }) do
		if IsAlive(place) then
			for _, t in ipairs(place:GetChildren()) do
				if t:IsA("Tool") and ClassifyTool(t) == wantedType then return t end
			end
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
		if (now - lastEquipTry) >= 0.2 then
			lastEquipTry = now
			hum:EquipTool(tool)
			if tool.Parent ~= char then tool.Parent = char end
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
	local wanted = FindTool(Config.WeaponType) or FindTool("Melee") or FindTool("Sword")
	return wanted and EquipSpecificTool(wanted) or current
end

local function StageFruitEquipped(fruitTool)
	local char = LocalPlayer.Character
	if not IsAlive(char) or not IsAlive(fruitTool) or fruitTool.Parent == char then return end
	local commF = GetCommF()
	if commF then pcall(function() commF:InvokeServer("EquipFruit", fruitTool.Name) end) end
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
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	questStatusLabel = tostring(label or "Moving"); SetTopBarText(questStatusLabel)
	local targetPos = pos + Vector3.new(0, 3, 0)
	local delta = targetPos - hrp.Position
	local dist = delta.Magnitude
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	if dist <= 8 then return true end
	local maxStep = Config.GlideSpeed * realDt
	local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
	hrp.CFrame = CFrame.lookAt(nextPos, pos)
	return false
end

local function StepApproachExactPos(pos, label, dt)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return false end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	questStatusLabel = tostring(label or "Moving"); SetTopBarText(questStatusLabel)
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	local delta = pos - hrp.Position
	local dist = delta.Magnitude
	if dist <= 2.5 then hrp.CFrame = CFrame.new(pos); return true end
	local maxStep = Config.GlideSpeed * realDt
	local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or pos
	hrp.CFrame = CFrame.lookAt(nextPos, pos)
	return false
end

local function RouteViaPortalIfFaster(targetPos, label, dt, hint)
	local _, _, hrp = GetCharState()
	if not hrp or not targetPos then return false end
	local destZone = InferDestinationZone(targetPos, hint)
	if destZone == "CakeLand" then
		local distCake = (hrp.Position - CAKE_PRINCE_DOUGH_POS).Magnitude
		if distCake > 260 and (hrp.Position - targetPos).Magnitude > 260 then
			if StepGlideToPos(CAKE_PRINCE_DOUGH_POS, "Sleigh/Domain -> CakeLand", dt) then
				local remotes = ReplicatedStorage:FindFirstChild("Remotes")
				local sleigh = remotes and remotes:FindFirstChild("ChristmasSleigh")
				if sleigh and sleigh:IsA("RemoteEvent") then pcall(function() sleigh:FireServer("Call") end) end
			end
			return true
		end
		return false
	end
	local curZone = DetectCurrentZone(hrp.Position)
	local directDist = (hrp.Position - targetPos).Magnitude
	if directDist < 1600 then return false end
	if curZone ~= "SeaCastle" and curZone ~= destZone then
		local retGate, retLabel = GetReturnGateToSeaCastle(curZone)
		if retGate and (hrp.Position - retGate).Magnitude < directDist * 0.85 then
			if StepGlideToPos(retGate, retLabel, dt) then TryTriggerPortalPrompt(retGate) end
			return true
		end
	end
	if curZone == "SeaCastle" then
		local outGate, outLabel = GetOutboundGateFromSeaCastle(destZone)
		if outGate and (hrp.Position - outGate).Magnitude < directDist * 0.85 then
			if StepGlideToPos(outGate, outLabel, dt) then TryTriggerPortalPrompt(outGate) end
			return true
		end
	end
	return false
end

local function StepExitCursedShipIfNeeded(dt)
	if not IsInsideCursedShip() then return false end
	return not StepGlideToPos(CURSED_SHIP_EXIT_POS, "Exit Cursed Ship", dt)
end

local function StepFollowTarget(targetPart, label, dt, model)
	if not IsModelAlive(targetPart) then return end
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)

	activeCombatPart = targetPart
	activeCombatModel = model or targetPart:FindFirstAncestorOfClass("Model")
	activeFightLabel = tostring(label or "Boss"); SetTopBarText(activeFightLabel)

	local cleanBoss = activeFightLabel:gsub("^Fight Boss ", "")
	local lowerBoss = string.lower(cleanBoss)
	if lowerBoss:find("cake prince", 1, true) or lowerBoss:find("dough king", 1, true) then
		if EnterCakeDomainIfNeeded(cleanBoss, targetPart.Position, true) then return end
	elseif lowerBoss:find("cake queen", 1, true) then
		if EnterCakeDomainIfNeeded("Cake Queen", targetPart.Position, true) then return end
	elseif lowerBoss:find("cursed captain", 1, true) and not IsInsideCursedShip() then
		StepApproachExactPos(CURSED_SHIP_ENTER_POS, "Enter Cursed Ship", dt); return
	elseif RouteViaPortalIfFaster(targetPart.Position, activeFightLabel, dt, cleanBoss) then
		return
	end

	local hoverY = math.clamp(Config.HoverHeight, 3, 14)
	local targetPos = targetPart.Position + Vector3.new(0, hoverY, 0)
	local delta = targetPos - hrp.Position
	local dist = delta.Magnitude
	local maxStep = Config.GlideSpeed * realDt
	local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(nextPos, targetPart.Position)
end

local function StepAutoBuyHakiColor(dt)
	activeBuyLabel = nil
	if not Config.AutoBuyHakiColor then return end
	local colorName = Config.HopTarget
	if not IsHakiColorTarget(colorName) then return end
	if boughtHakiSession[colorName] then activeBuyLabel = "Bought " .. colorName; SetTopBarText(activeBuyLabel); return end
	local _, npcPos = FindBaristaNpc()
	if not npcPos then activeBuyLabel = "Haki: Wait Barista"; SetTopBarText(activeBuyLabel); return end
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end
	local now, realDt = os.clock(), math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	local targetPos = npcPos + Vector3.new(0, 4, 0)
	local delta = targetPos - hrp.Position
	activeBuyLabel = "Buy " .. colorName; SetTopBarText(activeBuyLabel)
	if delta.Magnitude > 7 then
		local maxStep = Config.GlideSpeed * realDt
		local nextPos = delta.Magnitude > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
		SetNoClipCached(); hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = CFrame.lookAt(nextPos, npcPos); return
	end
	if (now - lastDealerCheck) < 2.5 then return end
	lastDealerCheck = now
	local matched, info = DealerMatchesTarget(colorName)
	if not matched then
		activeBuyLabel = (info and info ~= "") and ("Dealer: " .. tostring(info)) or ("Haki: No " .. colorName)
		SetTopBarText(activeBuyLabel); return
	end
	if (now - lastBuyInvoke) < 2 then return end
	lastBuyInvoke = now
	local commF = GetCommF()
	if commF then
		local ok, out = pcall(function() return commF:InvokeServer("ColorsDealer", "2") end)
		print("[ColorsDealer 2]", colorName, ok and out or "err")
		boughtHakiSession[colorName] = true; activeBuyLabel = "Bought " .. colorName; SetTopBarText(activeBuyLabel)
	end
end

local function TravelToSea(requiredSea)
	local args = SeaTravelArgs[requiredSea]
	if not args or seaTravelAttempted then return false end
	local now = os.clock()
	if (now - lastSeaTravelAt) < 12 then return true end
	lastSeaTravelAt = now; seaTravelAttempted = true
	local msg = "Teleport to " .. requiredSea
	seaNoticeText = msg; seaNoticeUntil = now + 10; SetTopBarText(msg); SyncAutoLoadQueue()
	task.spawn(function()
		local commF = GetCommF()
		if commF then pcall(function() commF:InvokeServer(table.unpack(args)) end) end
	end)
	return true
end

local function CanAutoSeaTravel(targetName, immediate)
	return immediate == true or (Config.AutoHop == true and Config.HopTarget == targetName)
end

local function CheckBossSeaMismatch(targetName, immediate)
	if not IsBossTarget(targetName) then return false end
	local requiredSea = BossSeaMap[targetName]
	if not requiredSea then return false end
	local currentSea = GetCurrentSea()
	if currentSea ~= "Unknown Sea" and currentSea ~= requiredSea and CanAutoSeaTravel(targetName, immediate) then
		TravelToSea(requiredSea); return true
	end
	return false
end

local function NormalizeServerEntry(s)
	if type(s) ~= "table" then return nil end
	local jobId = s.jobid or s.jobId or s.id or s.guid
	if type(jobId) ~= "string" or jobId == "" or jobId == game.JobId then return nil end
	return {
		jobId = jobId,
		placeId = tonumber(s.placeid or s.placeId or s.rootPlaceId),
		players = tonumber(s.Players or s.players or s.playing),
		maxPlayers = tonumber(s.maxPlayers or s.maxplayer) or 12,
		name = tostring(s.name or s.boss or s.target or s.event or ""),
	}
end

local function EntryMatchesTarget(entryName, targetName, apiName)
	local e, t, a = string.lower(entryName or ""), string.lower(targetName or ""), string.lower(apiName or "")
	if e == "" then return false end
	if targetName == "Cake Prince" then return e:find("cake prince", 1, true) ~= nil and not e:find("queen", 1, true) end
	if targetName == "Cake Queen" then return e:find("cake queen", 1, true) ~= nil end
	if targetName == "Dough King" then return e:find("dough king", 1, true) ~= nil end
	if e == a or e == t or (a ~= "" and e:find(a, 1, true)) then return true end
	if IsHakiColorTarget(targetName) then return e:find(t, 1, true) or e:find("haki", 1, true) or e:find("aura", 1, true) or e:find("color", 1, true) end
	if t:find("indra", 1, true) or a:find("indra", 1, true) then return e:find("indra", 1, true) end
	if t:find("tyrant", 1, true) then return e:find("tyrant", 1, true) or e:find("tiki", 1, true) end
	if t:find("reaper", 1, true) then return e:find("reaper", 1, true) or e:find("soul", 1, true) end
	if t:find("darkbeard", 1, true) then return e:find("darkbeard", 1, true) or e:find("beard", 1, true) end
	if t:find("cursed", 1, true) then return e:find("cursed", 1, true) or e:find("ship", 1, true) end
	if t:find("raid", 1, true) then return e:find("raid", 1, true) or e:find("castle", 1, true) or e:find("pirate", 1, true) end
	if t:find("moon", 1, true) then return e:find("moon", 1, true) end
	if t:find("4hours", 1, true) or t:find("chalice", 1, true) then return e:find("4h", 1, true) or e:find("hour", 1, true) or e:find("chalice", 1, true) or e:find("fist", 1, true) end
	return false
end

local function FetchServer(targetName, forceFresh)
	local aliases = ApiTargetAliases[targetName] or { targetName }
	local candidates = {}
	local nonce = tostring(math.floor(os.clock() * 1000)) .. "_" .. tostring(math.random(1000, 9999))
	for _, apiName in ipairs(aliases) do
		local url = "https://raw.banana-hub.xyz/api/data/recent?name=" .. HttpService:UrlEncode(apiName) .. "&refresh=1&_t=" .. nonce
		local okGet, raw = pcall(function() return game:HttpGet(url, true) end)
		if not okGet then okGet, raw = pcall(function() return game:HttpGet(url) end) end
		if okGet and type(raw) == "string" and raw ~= "" then
			local okDec, result = pcall(function() return HttpService:JSONDecode(raw) end)
			local list = (okDec and type(result) == "table") and (type(result.data) == "table" and result.data or result) or nil
			if type(list) == "table" then
				for _, rawEntry in ipairs(list) do
					local s = NormalizeServerEntry(rawEntry)
					if s then
						local samePlace = (not s.placeId) or (s.placeId == 0) or (s.placeId == game.PlaceId)
						local notFull = (not s.players) or (s.players < s.maxPlayers)
						if samePlace and notFull and EntryMatchesTarget(s.name, targetName, apiName) then table.insert(candidates, s.jobId) end
					end
				end
			end
		end
	end
	for _, jobId in ipairs(candidates) do
		if not tried[jobId] then return jobId end
	end
	if #candidates > 0 then
		for _, jobId in ipairs(candidates) do tried[jobId] = nil end
		return candidates[1]
	end
	return nil
end

local function SkipFailedJobAndHop(reason)
	if lastJobId and lastJobId ~= "" then tried[lastJobId] = true end
	busy, hopInFlight, hopAttemptedThisServer = false, false, false
	hopGeneration = hopGeneration + 1
	SetTopBarStatus(reason or "Hop failed, wait...", 4)
end

local function HopToServer(targetName, immediate)
	if not immediate and not Config.AutoHop then return false end
	if immediate then hopAttemptedThisServer, hopInFlight, busy = false, false, false; hopGeneration = hopGeneration + 1 end
	if hopInFlight or busy or (not immediate and hopAttemptedThisServer) then return false end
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
	hopAttemptedThisServer, hopInFlight, busy = true, true, true
	hopGeneration = hopGeneration + 1
	local myGen = hopGeneration
	forceFreshNextHop = true
	SetTopBarStatus("Finding " .. targetName .. "...", 6)
	local deadline, jobId = os.clock() + Config.HopSearchTimeout, nil
	while os.clock() < deadline and myGen == hopGeneration do
		jobId = FetchServer(targetName, true)
		if jobId then break end
		task.wait(1)
	end
	if myGen ~= hopGeneration then hopInFlight, busy = false, false; return false end
	if not jobId then
		local waitSec = 5
		noServerRetryAt = os.clock() + waitSec; forceFreshNextHop = true; table.clear(tried)
		hopAttemptedThisServer, hopInFlight, busy = false, false, false
		task.spawn(function()
			for rem = waitSec, 1, -1 do
				if not Config.AutoHop and myGen ~= hopGeneration then break end
				if hopInFlight or busy then break end
				SetTopBarStatus("No server (" .. targetName .. ") - " .. tostring(rem) .. "s", 1.2)
				task.wait(1)
			end
		end)
		return false
	end
	lastJobId = jobId; tried[jobId] = true
	SetTopBarStatus("Hop to " .. tostring(jobId), 12)
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if browser and browser:IsA("RemoteFunction") then pcall(function() browser:InvokeServer("teleport", jobId) end)
	else pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer) end) end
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

-- =========================================================
-- AttackEngine (RegisterAttack / RegisterHit, no VirtualInput)
-- =========================================================
local AttackConfig = {
	Enabled = true,
	WeaponType = Config.WeaponType,
	AutoEquipWhenFarming = true,
	IsFarmingGetter = nil,
	ExtraTargetGetter = nil,
	BurstInterval = Config.BurstInterval,
	FruitInterval = Config.FruitInterval,
	GunInterval = Config.GunInterval,
	GunReloadWait = 0.15,
	Range = Config.Range,
	MaxHits = Config.MaxHits,
	RescanRemotesEvery = Config.RescanInterval,
	UseRenderStepped = false,
	AutoMastery = false,
	MasterySlot = "Z",
	MasteryCooldown = 1.2,
	MasteryHealthPercent = 30,
	DebugGun = false,
}

local AttackEngine = {}
local remAttack, remHit, remShootGun, remVal2 = nil, nil, nil, nil
local lastScanAt, lastBurstAt, lastFruitAt, lastGunAt, lastVal2At = 0, 0, 0, 0, 0
local gunReloadUntil, lastGunLogAt, lastSkillAt = 0, 0, 0
local connHeartbeat, connRender = nil, nil

local function LogGun(msg)
	if not AttackConfig.DebugGun then return end
	local now = os.clock()
	if (now - lastGunLogAt) < 1.2 then return end
	lastGunLogAt = now
	pcall(print, "[AttackEngine-Gun]", msg)
end

function AttackEngine.ClassifyTool(tool)
	if not tool then return "Melee" end
	local s = string.lower(tostring(tool.ToolTip or "") .. " " .. tostring(tool.Name or ""))
	if HasAny(s, FRUIT_KW) then return "Fruit" end
	if HasAny(s, GUN_KW) then return "Gun" end
	if HasAny(s, SWORD_KW) then return "Sword" end
	return "Melee"
end

function AttackEngine.AutoEquip()
	local char, hum = GetCharState()
	if not char or not hum then return nil end
	local current = char:FindFirstChildOfClass("Tool")
	if current and AttackEngine.ClassifyTool(current) == AttackConfig.WeaponType then return current end
	local bp = GetBackpack()
	if bp then
		for _, item in ipairs(bp:GetChildren()) do
			if item:IsA("Tool") and AttackEngine.ClassifyTool(item) == AttackConfig.WeaponType then
				EquipSpecificTool(item)
				return item
			end
		end
	end
	return current
end

function AttackEngine.ScanRemotes(force)
	local now = os.clock()
	if not force and (now - lastScanAt) < AttackConfig.RescanRemotesEvery then return end
	lastScanAt = now
	local foundAttack, foundHit, foundGun, foundVal2 = remAttack, remHit, remShootGun, remVal2
	pcall(function()
		local net = ReplicatedStorage:FindFirstChild("Modules")
		net = net and net:FindFirstChild("Net")
		local roots = net and { net, ReplicatedStorage:FindFirstChild("Remotes") } or { ReplicatedStorage:FindFirstChild("Remotes") }
		for _, root in ipairs(roots) do
			if root then
				for _, obj in ipairs(root:GetDescendants()) do
					if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
						local n = string.lower(obj.Name)
						local p = string.lower(obj:GetFullName())
						if obj:IsA("RemoteEvent") and string.find(n, "registerattack", 1, true) then foundAttack = obj
						elseif obj:IsA("RemoteEvent") and string.find(n, "registerhit", 1, true) then foundHit = obj
						elseif obj:IsA("RemoteEvent") and (string.find(p, "shootgunevent", 1, true) or n == "shootgunevent" or string.find(n, "shootgun", 1, true)) then foundGun = obj
						elseif string.find(n, "validator2", 1, true) then foundVal2 = obj end
					end
				end
			end
		end
	end)
	remAttack, remHit, remShootGun, remVal2 = foundAttack, foundHit, foundGun, foundVal2
end

local function ValidateGun(char, hum, hrp, tool, target, now)
	if not char or not hum or not hrp or hum.Health <= 0 or hum.Sit then return false, "char_invalid" end
	if not tool or not tool:IsA("Tool") or tool.Parent ~= char then return false, "tool_not_equipped" end
	if tool:GetAttribute("Reloading") == true or tool:GetAttribute("IsReloading") == true or tool:GetAttribute("Cooldown") == true then return false, "tool_busy" end
	for _, c in ipairs(char:GetChildren()) do
		local cn = string.lower(c.Name)
		if cn == "reloading" or cn == "isreloading" or cn == "noammo" then return false, "char_reloading" end
	end
	local ammoCount = nil
	for _, key in ipairs({ "Ammo", "CurrentAmmo", "Magazine", "Clip", "Bullets" }) do
		local v = tool:FindFirstChild(key)
		if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then ammoCount = v.Value; break end
		local attr = tool:GetAttribute(key)
		if type(attr) == "number" then ammoCount = attr; break end
	end
	if ammoCount ~= nil and ammoCount <= 0 then return false, "no_ammo" end
	if not target or not target:IsA("BasePart") or not target.Parent then return false, "no_target" end
	local mHum = target.Parent:FindFirstChildOfClass("Humanoid")
	if not mHum or mHum.Health <= 0 then return false, "target_dead" end
	if (target.Position - hrp.Position).Magnitude > AttackConfig.Range then return false, "out_of_range" end
	if now < gunReloadUntil then return false, "reload_wait" end
	return true, ammoCount
end

local function CollectTargets(originPos)
	local models, parts, seen = {}, {}, {}
	if AttackConfig.ExtraTargetGetter then
		local ok, extraPart, extraModel = pcall(AttackConfig.ExtraTargetGetter)
		if ok and extraPart and extraPart:IsA("BasePart") and extraPart.Parent then
			local m = extraModel or extraPart:FindFirstAncestorOfClass("Model")
			local h = m and m:FindFirstChildOfClass("Humanoid")
			if m and h and h.Health > 0 then
				seen[m] = true; table.insert(models, m); table.insert(parts, extraPart)
			end
		end
	end
	local enemies = workspace:FindFirstChild("Enemies")
	if not enemies then return models, parts end
	for _, mob in ipairs(enemies:GetChildren()) do
		if mob:IsA("Model") and not seen[mob] then
			local humM, hrpM = mob:FindFirstChildOfClass("Humanoid"), GetHRP(mob)
			if humM and hrpM and humM.Health > 0 and (hrpM.Position - originPos).Magnitude <= AttackConfig.Range then
				seen[mob] = true; table.insert(models, mob); table.insert(parts, hrpM)
				if #parts >= AttackConfig.MaxHits then break end
			end
		end
	end
	return models, parts
end

local function TryMasterySkill(hum, tool, targetPos, now)
	if not AttackConfig.AutoMastery or not tool or not targetPos then return end
	if (now - lastSkillAt) < AttackConfig.MasteryCooldown then return end
	if not hum or hum.MaxHealth <= 0 or (hum.Health / hum.MaxHealth) * 100 < AttackConfig.MasteryHealthPercent then return end
	lastSkillAt = now
	local rem = ReplicatedStorage:FindFirstChild("Remotes")
	local skillEv = rem and rem:FindFirstChild("SkillEvent")
	if skillEv and skillEv:IsA("RemoteEvent") then pcall(function() skillEv:FireServer(AttackConfig.MasterySlot, targetPos) end) end
end

local function FireRegisterAttackPair(dtVal, target, models, parts)
	if remAttack and remAttack.Parent then pcall(function() remAttack:FireServer(dtVal) end) end
	if remHit and remHit.Parent and target then
		local extra = {}
		for i = 2, #parts do table.insert(extra, { models[i], parts[i] }) end
		pcall(function() remHit:FireServer(target, extra) end)
	end
end

function AttackEngine.Step()
	AttackConfig.Enabled = Config.FastAttack == true
	AttackConfig.WeaponType = Config.WeaponType
	AttackConfig.Range = Config.Range
	AttackConfig.MaxHits = Config.MaxHits
	AttackConfig.BurstInterval = Config.BurstInterval
	AttackConfig.FruitInterval = Config.FruitInterval
	AttackConfig.GunInterval = Config.GunInterval
	AttackConfig.RescanRemotesEvery = Config.RescanInterval

	if not AttackConfig.Enabled then return end
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end

	local isFarming = AttackConfig.IsFarmingGetter and AttackConfig.IsFarmingGetter() or false
	local tool = (isFarming and AttackConfig.AutoEquipWhenFarming) and AttackEngine.AutoEquip() or char:FindFirstChildOfClass("Tool")
	if not tool then return end

	EnableArmamentHaki()
	local kind = AttackEngine.ClassifyTool(tool)
	local models, parts = CollectTargets(hrp.Position)
	local now = os.clock()
	local target = parts[1]
	local dir = target
		and ((target.Position - hrp.Position).Magnitude > 0.001 and (target.Position - hrp.Position).Unit or Vector3.new(0, 0, 1))
		or hrp.CFrame.LookVector

	if target then TryMasterySkill(hum, tool, target.Position, now) end
	AttackEngine.ScanRemotes(false)

	if kind == "Fruit" then
		if (now - lastFruitAt) < AttackConfig.FruitInterval then return end
		lastFruitAt = now
		local lc = FindLeftClickRemote(tool)
		if lc then
			pcall(function() lc:FireServer(dir, 1); if target then lc:FireServer(target.Position) end end)
		else
			pcall(function() tool:Activate() end)
		end
		if target then FireRegisterAttackPair(AttackConfig.FruitInterval, target, models, parts) end
		return
	end

	if #parts == 0 then return end

	if kind == "Gun" then
		if (now - lastGunAt) < AttackConfig.GunInterval then return end
		local okValid, ammoOrReason = ValidateGun(char, hum, hrp, tool, target, now)
		if not okValid then
			LogGun("Blocked: " .. tostring(ammoOrReason))
			if ammoOrReason == "no_ammo" or ammoOrReason == "char_reloading" then gunReloadUntil = now + AttackConfig.GunReloadWait end
			return
		end
		lastGunAt = now
		local token = tool:GetAttribute("Token") or tool:GetAttribute("ValidatorToken")
		local sent = false
		if remShootGun and remShootGun.Parent then
			sent = pcall(function()
				if token ~= nil then remShootGun:FireServer(target.Position, parts, token)
				else remShootGun:FireServer(target.Position, parts) end
			end)
		end
		if Config.SendValidator2Extra and remVal2 and remVal2.Parent and (now - lastVal2At) >= Config.Validator2Cooldown then
			lastVal2At = now
			pcall(function()
				if remVal2:IsA("RemoteEvent") then remVal2:FireServer(tool, target.Position, token)
				elseif remVal2:IsA("RemoteFunction") then remVal2:InvokeServer(tool, target.Position, token) end
			end)
		end
		if sent then LogGun("Fired ShootGunEvent | ammo=" .. tostring(ammoOrReason))
		else pcall(function() tool:Activate() end) end
		if type(ammoOrReason) == "number" and ammoOrReason <= 1 then gunReloadUntil = now + AttackConfig.GunReloadWait end
		return
	end

	local lc = FindLeftClickRemote(tool)
	pcall(function() if lc then lc:FireServer(dir, 1) else tool:Activate() end end)
	FireRegisterAttackPair(AttackConfig.BurstInterval, target, models, parts)
end

local function OnTick()
	if not AttackConfig.Enabled then return end
	local now = os.clock()
	if (now - lastBurstAt) < AttackConfig.BurstInterval then return end
	lastBurstAt = now
	pcall(AttackEngine.Step)
end

function AttackEngine.Start()
	AttackEngine.Stop()
	AttackEngine.ScanRemotes(true)
	if AttackConfig.UseRenderStepped then connRender = RunService.RenderStepped:Connect(OnTick)
	else connHeartbeat = RunService.Heartbeat:Connect(OnTick) end
end

function AttackEngine.Stop()
	if connHeartbeat then connHeartbeat:Disconnect(); connHeartbeat = nil end
	if connRender then connRender:Disconnect(); connRender = nil end
end

AttackConfig.IsFarmingGetter = function()
	return Config.AutoYamaHop or Config.AutoTushitaHop or Config.AutoFarmTarget or Config.AutoPirate
end
AttackConfig.ExtraTargetGetter = function()
	return activeCombatPart, activeCombatModel
end
AttackEngine.Start()

-- =========================================================
-- Elite / Yama / Tushita / Pull Lever
-- =========================================================
local function IsRaidActive()
	local enemies = workspace:FindFirstChild("Enemies")
	if not IsAlive(enemies) then return false, 0 end
	local count = 0
	for _, m in ipairs(enemies:GetChildren()) do
		local hum, hrp = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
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
			local hum, mp = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart") or GetHRP(m)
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
local lastEliteCheckAt, lastEliteQuestClaimAt = 0, 0
local cachedEliteProgress, cachedEliteQuestText, cachedEliteTargetName = 0, "", nil
local eliteSpawnCursor = 1

local function ParseEliteNameFromQuest(questText)
	local lower = string.lower(tostring(questText or ""))
	if lower == "" then return nil end
	for _, ename in ipairs(ELITE_NAMES) do
		if lower:find(string.lower(ename), 1, true) then return ename end
	end
	return nil
end

local function RefreshEliteState(force)
	local now = os.clock()
	if not force and (now - lastEliteCheckAt) < 2.0 then
		return cachedEliteProgress, cachedEliteTargetName, cachedEliteQuestText
	end
	lastEliteCheckAt = now
	local commF = GetCommF()
	if commF then
		local okP, pRes = pcall(function() return commF:InvokeServer("EliteHunter", "Progress") end)
		if okP and tonumber(pRes) then cachedEliteProgress = tonumber(pRes) end
		local okQ, qRes = pcall(function() return commF:InvokeServer("EliteHunter") end)
		if okQ and qRes ~= nil then
			cachedEliteQuestText = tostring(qRes)
			local parsed = ParseEliteNameFromQuest(cachedEliteQuestText)
			if parsed then cachedEliteTargetName = parsed
			elseif cachedEliteQuestText == "" or string.lower(cachedEliteQuestText):find("no", 1, true) then
				if (now - lastEliteQuestClaimAt) >= 4 then
					lastEliteQuestClaimAt = now
					pcall(function() commF:InvokeServer("EliteHunter") end)
				end
			end
		end
	end
	return cachedEliteProgress, cachedEliteTargetName, cachedEliteQuestText
end

local function FindLiveElite(wantedName)
	local searchRoots = { workspace:FindFirstChild("Enemies"), ReplicatedStorage }
	local wantedLower = wantedName and string.lower(tostring(wantedName)) or nil
	for _, root in ipairs(searchRoots) do
		if root and wantedLower and wantedLower ~= "" then
			for _, obj in ipairs(root:GetChildren()) do
				if obj:IsA("Model") and string.lower(obj.Name):find(wantedLower, 1, true) then
					local hum, hrp = obj:FindFirstChildOfClass("Humanoid"), GetHRP(obj)
					if hum and hrp and hum.Health > 0 then return hrp, obj.Name, root, obj end
				end
			end
		end
	end
	for _, root in ipairs(searchRoots) do
		if root then
			for _, obj in ipairs(root:GetChildren()) do
				if obj:IsA("Model") then
					local lower = string.lower(obj.Name)
					for _, ename in ipairs(ELITE_NAMES) do
						if lower:find(string.lower(ename), 1, true) then
							local hum, hrp = obj:FindFirstChildOfClass("Humanoid"), GetHRP(obj)
							if hum and hrp and hum.Health > 0 then return hrp, obj.Name, root, obj end
						end
					end
				end
			end
		end
	end
	return nil, nil, nil, nil
end

local function GetNextEliteSpawnPoint()
	local _, _, hrp = GetCharState()
	local pos = ELITE_SPAWN_POINTS[eliteSpawnCursor] or CASTLE_POS
	if hrp and (hrp.Position - pos).Magnitude < 35 then
		eliteSpawnCursor = (eliteSpawnCursor % #ELITE_SPAWN_POINTS) + 1
		pos = ELITE_SPAWN_POINTS[eliteSpawnCursor]
	end
	return pos
end

local function TryPullYamaShrine()
	local now = os.clock()
	if (now - lastYamaPromptAt) < 1.5 then return end
	lastYamaPromptAt = now
	local map = workspace:FindFirstChild("Map")
	local searchRoot = (map and map:FindFirstChild("Turtle")) or workspace
	for _, d in ipairs(searchRoot:GetDescendants()) do
		if d:IsA("BasePart") and (d.Position - YAMA_SHRINE_POS).Magnitude <= 80 then
			for _, child in ipairs(d:GetDescendants()) do
				if child:IsA("ProximityPrompt") and typeof(fireproximityprompt) == "function" then pcall(fireproximityprompt, child)
				elseif child:IsA("ClickDetector") and typeof(fireclickdetector) == "function" then pcall(fireclickdetector, child) end
			end
		end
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
		questStatusLabel = "You already have Yama"; SetTopBarText(questStatusLabel); SetToggleValue("AutoYamaHop", false); return
	end
	local progress, eliteTargetName = RefreshEliteState(false)
	if progress >= 30 then
		questStatusLabel = "Pull Yama (" .. tostring(progress) .. "/30)"
		if RouteViaPortalIfFaster(YAMA_SHRINE_POS, questStatusLabel, dt, "YamaShrine") then return end
		if StepGlideToPos(YAMA_SHRINE_POS, questStatusLabel, dt) then TryPullYamaShrine() end
		return
	end
	local elitePart, eliteName, sourceRoot, eliteModel = FindLiveElite(eliteTargetName)
	if elitePart then
		EnsureWeaponEquipped()
		if sourceRoot ~= workspace:FindFirstChild("Enemies") then
			StepGlideToPos(elitePart.Position + Vector3.new(0, Config.HoverHeight, 0), "Locate " .. tostring(eliteName), dt)
		else
			StepFollowTarget(elitePart, "Elite " .. tostring(eliteName) .. " (" .. tostring(progress) .. "/30)", dt, eliteModel)
		end
		return
	end
	local scanPos = GetNextEliteSpawnPoint()
	local label = eliteTargetName and ("Scan " .. eliteTargetName .. " (" .. tostring(progress) .. "/30)") or ("Scan Elite (" .. tostring(progress) .. "/30)")
	StepGlideToPos(scanPos, label, dt)
	if Config.AutoHop and not hopInFlight and not hopAttemptedThisServer and os.clock() >= noServerRetryAt and (os.clock() - lastHopTry) >= Config.HopDelay then
		lastHopTry = os.clock()
		task.spawn(function() HopToServer(eliteTargetName or "Elite", false) end)
	end
end

local function StepAutoTushitaHop(dt)
	if not Config.AutoTushitaHop then return end
	if HasItemFromRemote("Tushita", false) then
		questStatusLabel = "You already have Tushita"; SetTopBarText(questStatusLabel); SetToggleValue("AutoTushitaHop", false); return
	end
	local ripPart = FindRipIndra()
	if not ripPart then questStatusLabel = "No rip_indra (enable Auto Hop)"; SetTopBarText(questStatusLabel); return end
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end
	if FindToolAnywhere("Torch") == nil and not tushitaPortalEntered then
		if RouteViaPortalIfFaster(HYDRA_PORTAL_POS, "Enter Tushita Portal", dt, "Tushita") then return end
		if StepApproachExactPos(HYDRA_PORTAL_POS, "Enter Tushita Portal", dt) then tushitaPortalEntered = true end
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
				if d:IsA("ProximityPrompt") then pcall(fireproximityprompt, d)
				elseif d:IsA("ClickDetector") then pcall(fireclickdetector, d) end
			end
		end
	end
end

local function StepAutoPullLever(dt)
	if not Config.AutoPullLever then return end
	if not HasItemFromRemote("Mirror Fractal", false) then
		questStatusLabel = "You dont have Mirror Fractal"; SetTopBarText(questStatusLabel); SetToggleValue("AutoPullLever", false); return
	end
	if CheckTempleDoorPulled(false) then
		questStatusLabel = "you already pull lever"; SetTopBarText(questStatusLabel); SetToggleValue("AutoPullLever", false); return
	end
	local now = os.clock()
	if (now - leverState.lastMirageCheck) >= 5 then leverState.lastMirageCheck = now; leverState.hasMirage = FindMirageIsland() ~= nil end
	local island = FindMirageIsland()
	if not island then questStatusLabel = "No mirage (5s check)"; SetTopBarText(questStatusLabel); return end
	local gear = FindBlueGear(island)
	if gear then StepGlideToPos(gear.Position, "Tween to blue gear", dt); return end
	local reached = StepGlideToPos(GetMirageHighestPos(island), "Tween to mirage", dt)
	if not reached then leverState.arrivedAt = 0; leverState.v3Fired = false; return end
	if not leverState.forceFirstPersonDone then leverState.forceFirstPersonDone = true; leverState.arrivedAt = now end
	ForceFirstPersonAndAimMoon()
	questStatusLabel = "Look Moon + Enblade V3"; SetTopBarText(questStatusLabel)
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

local fluentSrc = game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua")
print("[tawxm] Step 4: Fluent bytes =", #fluentSrc)
local Fluent = loadstring(fluentSrc)()
print("[tawxm] Step 5: Fluent loaded")

local MoonPara, TimePara, KeyChalicePara, RaidPara, PlayersPara, CakeMobPara
local function SafeSetPara(para, txt)
	if not para then return end
	if para.SetDesc then pcall(function() para:SetDesc(txt) end)
	elseif para.SetContent then pcall(function() para:SetContent(txt) end) end
end

FluentWindow = Fluent:CreateWindow({
	Title = "tawxm", SubTitle = "Fluent", TabWidth = 105, Size = UDim2.fromOffset(440, 290),
	Acrylic = false, Theme = "Dark", MinimizeKey = Enum.KeyCode.LeftControl,
})

local Tabs = {
	Status = FluentWindow:AddTab({ Title = "Server Status", Icon = "activity" }),
	Hop = FluentWindow:AddTab({ Title = "Auto Hop", Icon = "globe" }),
	Farm = FluentWindow:AddTab({ Title = "Farm", Icon = "swords" }),
	Setting = FluentWindow:AddTab({ Title = "Setting", Icon = "settings" }),
}

MoonPara = Tabs.Status:AddParagraph({ Title = "Moon", Content = "0%" })
TimePara = Tabs.Status:AddParagraph({ Title = "Server Uptime", Content = "00:00:00" })
KeyChalicePara = Tabs.Status:AddParagraph({ Title = "Fist / Chalice Prediction", Content = "04:00:00" })
RaidPara = Tabs.Status:AddParagraph({ Title = "Raid Castle", Content = "None" })
CakeMobPara = Tabs.Status:AddParagraph({ Title = "Cake Prince Spawner", Content = "Unknown" })
PlayersPara = Tabs.Status:AddParagraph({ Title = "Players", Content = tostring(#Players:GetPlayers()) .. "/12" })

UpdateServerStatusTab = function()
	local up = GetServerUptimeSec()
	local rem4h = FOUR_HOURS - (up % FOUR_HOURS)
	if rem4h >= FOUR_HOURS then rem4h = 0 end
	local raid, mobCount = IsRaidActive()
	SafeSetPara(MoonPara, tostring(GetMoonPercent()) .. "%")
	SafeSetPara(TimePara, FormatHMS(up))
	SafeSetPara(KeyChalicePara, FormatHMS(rem4h))
	SafeSetPara(RaidPara, raid and ("Active: " .. tostring(mobCount) .. " mobs") or "No raid")
	SafeSetPara(CakeMobPara, GetCakePrinceSpawnerStatus())
	SafeSetPara(PlayersPara, tostring(#Players:GetPlayers()) .. "/12")
end

Players.PlayerAdded:Connect(UpdateServerStatusTab)
Players.PlayerRemoving:Connect(UpdateServerStatusTab)

Tabs.Hop:AddDropdown("HopTarget", {
	Title = "Hop Target", Values = HopTargets, Multi = false, Default = Config.HopTarget,
	Callback = function(v)
		Config.HopTarget = v; lockedBossPart = nil; cakeDomainEntered = false; cakeQueenSleighCalled = false
		checkMissingSince = nil; noServerRetryAt = 0; hopAttemptedThisServer = false; lastDealerCheck = 0; SaveConfig()
	end,
})
UI_Toggles.AutoHop = Tabs.Hop:AddToggle("AutoHop", {
	Title = "Auto Hop", Default = Config.AutoHop,
	Callback = function(v)
		Config.AutoHop = v; checkMissingSince = nil; noServerRetryAt = 0; hopAttemptedThisServer = false
		SetTopBarWorking(v or hopInFlight); SaveConfig()
		if v then CheckBossSeaMismatch(Config.HopTarget, false) end
	end,
})
Tabs.Hop:AddButton({ Title = "Hop Now", Callback = function() task.spawn(function() HopToServer(Config.HopTarget, true) end) end })

UI_Toggles.AutoFarmTarget = Tabs.Farm:AddToggle("AutoFarmTarget", {
	Title = "Auto Farm Target", Default = Config.AutoFarmTarget,
	Callback = function(v) Config.AutoFarmTarget = v; if not v then lockedBossPart = nil; cakeDomainEntered = false; cakeQueenSleighCalled = false end; SaveConfig() end,
})
UI_Toggles.AutoPirate = Tabs.Farm:AddToggle("AutoPirate", {
	Title = "Auto Pirate", Default = Config.AutoPirate, Callback = function(v) Config.AutoPirate = v; SaveConfig() end,
})
UI_Toggles.AutoBuyHakiColor = Tabs.Farm:AddToggle("AutoBuyHakiColor", {
	Title = "Auto Buy Haki Color", Default = Config.AutoBuyHakiColor,
	Callback = function(v) Config.AutoBuyHakiColor = v; lastDealerCheck = 0; activeBuyLabel = v and ("Haki: Check " .. tostring(Config.HopTarget)) or nil; SetTopBarText(activeBuyLabel or "tawxm"); SaveConfig() end,
})
UI_Toggles.AutoYamaHop = Tabs.Farm:AddToggle("AutoYamaHop", {
	Title = "Auto Yama (Hop)", Default = Config.AutoYamaHop,
	Callback = function(v)
		Config.AutoYamaHop = v; lastEliteCheckAt = 0; lastEliteQuestClaimAt = 0; cachedEliteTargetName = nil; eliteSpawnCursor = 1; lastYamaPromptAt = 0; itemValuesCache.at = 0; hopAttemptedThisServer = false; SaveConfig()
		if v then task.spawn(function() if HasItemFromRemote("Yama", true) then SetTopBarText("You already have Yama"); SetToggleValue("AutoYamaHop", false) end end) end
	end,
})
UI_Toggles.AutoTushitaHop = Tabs.Farm:AddToggle("AutoTushitaHop", {
	Title = "Auto Tushita (Hop)", Default = Config.AutoTushitaHop,
	Callback = function(v)
		Config.AutoTushitaHop = v; tushitaPortalEntered = false; itemValuesCache.at = 0; hopAttemptedThisServer = false; SaveConfig()
		if v then task.spawn(function() if HasItemFromRemote("Tushita", true) then SetTopBarText("You already have Tushita"); SetToggleValue("AutoTushitaHop", false) end end) end
	end,
})
UI_Toggles.AutoPullLever = Tabs.Farm:AddToggle("AutoPullLever", {
	Title = "Auto Pull Lever", Default = Config.AutoPullLever,
	Callback = function(v)
		Config.AutoPullLever = v; leverState.checkedAt = 0; leverState.lastMirageCheck = 0; leverState.v3Fired = false; leverState.forceFirstPersonDone = false; itemValuesCache.at = 0; hopAttemptedThisServer = false; SaveConfig()
		if v then ScanGCItems(true); task.spawn(function()
			if not HasItemFromRemote("Mirror Fractal", true) then SetTopBarText("You dont have Mirror Fractal"); SetToggleValue("AutoPullLever", false)
			elseif CheckTempleDoorPulled(true) then SetTopBarText("you already pull lever"); SetToggleValue("AutoPullLever", false) end
		end) end
	end,
})

Tabs.Setting:AddToggle("AutoLoadScript", { Title = "Auto Load Script", Default = Config.AutoLoadScript, Callback = function(v) Config.AutoLoadScript = v; SaveConfig(); SyncAutoLoadQueue() end })
Tabs.Setting:AddInput("ScriptUrl", { Title = "Script URL", Default = Config.ScriptUrl, Placeholder = "https://...", Finished = true, Callback = function(v) Config.ScriptUrl = tostring(v or ""); SaveConfig(); SyncAutoLoadQueue() end })
Tabs.Setting:AddToggle("FastAttack", { Title = "Fast Attack", Default = Config.FastAttack, Callback = function(v) Config.FastAttack = v; AttackConfig.Enabled = v; SaveConfig() end })
Tabs.Setting:AddToggle("DoubleDamage", { Title = "Double Damage", Default = Config.DoubleDamage, Callback = function(v) Config.DoubleDamage = v; SaveConfig() end })
Tabs.Setting:AddDropdown("WeaponType", { Title = "Weapon", Values = { "Melee", "Sword", "Gun", "Fruit" }, Multi = false, Default = Config.WeaponType, Callback = function(v) Config.WeaponType = v; AttackConfig.WeaponType = v; SaveConfig(); EnsureWeaponEquipped() end })
Tabs.Setting:AddSlider("GlideSpeed", { Title = "Glide Speed", Min = 60, Max = 250, Default = Config.GlideSpeed, Rounding = 0, Callback = function(v) Config.GlideSpeed = tonumber(v) or Config.GlideSpeed; SaveConfig() end })

FluentWindow:SelectTab(1)
print("[tawxm] Step 6: UI Ready")

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.LeftControl and FluentWindow and FluentWindow.Minimize then pcall(function() FluentWindow:Minimize() end) end
end)

task.spawn(function()
	while true do
		task.wait(0.6)
		pcall(UpdateServerStatusTab)
		EnableArmamentHaki()
		local now, targetName = os.clock(), Config.HopTarget
		local isBoss, isEvent, isHaki = IsBossTarget(targetName), IsEventTarget(targetName), IsHakiColorTarget(targetName)
		local seaMismatch = (Config.AutoHop and isBoss) and CheckBossSeaMismatch(targetName, false) or false
		local _, isBossAlive = nil, false
		if not seaMismatch and isBoss then _, isBossAlive = FindLiveBoss(targetName) end
		local eventOk, eventLabel = false, nil
		if isEvent then eventOk, eventLabel = CheckEventOrNpcPresent(targetName) end
		SetTopBarWorking(Config.AutoHop == true or hopInFlight == true)
		local hasTargetHere = (isBoss and isBossAlive) or (isEvent and eventOk) or isHaki
		if hasTargetHere or not Config.AutoHop or seaMismatch then checkMissingSince = nil
		elseif not checkMissingSince then checkMissingSince = now end
		if not seaMismatch then
			if now < seaNoticeUntil and seaNoticeText ~= "" then SetTopBarText(seaNoticeText)
			elseif hopStatusOverride and now < hopStatusUntil then SetTopBarText(hopStatusOverride)
			elseif questStatusLabel then SetTopBarText(questStatusLabel)
			elseif activeBuyLabel then SetTopBarText(activeBuyLabel)
			elseif isBoss and isBossAlive then SetTopBarText("Fight Boss " .. tostring(targetName))
			elseif isEvent and eventOk then SetTopBarText(eventLabel or targetName)
			elseif Config.AutoHop and isHaki then
				if not hopInFlight and not hopAttemptedThisServer and now >= noServerRetryAt and (now - lastHopTry) >= Config.HopDelay then
					lastHopTry = now; task.spawn(function() HopToServer(targetName, false) end)
				end
			elseif Config.AutoHop and checkMissingSince then
				local remain = math.max(0, math.ceil(5 - (now - checkMissingSince)))
				if remain > 0 then SetTopBarText((isBoss and "Check boss " or "Check event ") .. tostring(remain) .. "s")
				elseif not hopInFlight and not hopAttemptedThisServer and now >= noServerRetryAt and (now - lastHopTry) >= Config.HopDelay then
					lastHopTry = now; task.spawn(function() HopToServer(targetName, false) end)
				end
			elseif Config.AutoFarmTarget and isBoss and not isBossAlive then SetTopBarText("Wait boss " .. targetName)
			elseif activeFightLabel then SetTopBarText(activeFightLabel)
			else SetTopBarText("tawxm") end
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	activeFightLabel, questStatusLabel, activeCombatPart, activeCombatModel = nil, nil, nil, nil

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
		EnsureWeaponEquipped()
		local bossPart, isBossAlive, bossModel = FindLiveBoss(Config.HopTarget)
		if isBossAlive and IsModelAlive(bossPart) then
			lockedBossPart = bossPart
			StepFollowTarget(lockedBossPart, "Fight Boss " .. tostring(Config.HopTarget), dt, bossModel)
		else lockedBossPart = nil end
	elseif Config.AutoPirate and CanRunAutoPirate() then
		if StepExitCursedShipIfNeeded(dt) then return end
		EnsureWeaponEquipped()
		local count, raidPart, raidName = GetCastleRaidStatus()
		if count > 0 and IsModelAlive(raidPart) then StepFollowTarget(raidPart, "Fight " .. tostring(raidName or "Raid castle"), dt) end
	elseif Config.AutoBuyHakiColor and IsHakiColorTarget(Config.HopTarget) then
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoBuyHakiColor(dt)
	else lockedBossPart, activeBuyLabel = nil, nil end
end)
