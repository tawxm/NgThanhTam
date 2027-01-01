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
local CAKE_QUEEN_SLEIGH_DIST = 420
local CAKE_QUEEN_TWEEN_DIRECT_DIST = 260
local CAKE_QUEEN_SPAWN_DELAY = 30
local CAKE_QUEEN_CUTSCENE_WAIT = 8
local HYDRA_PORTAL_POS = Vector3.new(5714.06, 19.27, 255.34)
local WATERFALL_PORTAL_POS = Vector3.new(-5092.0, 314.5, -3155.0)
local YAMA_KATANA_POS = Vector3.new(5251.9, 18, 453.7)
local TUSHITA_DOOR_POS = Vector3.new(5148.0, 162.4, 910.5)
local TUSHITA_TORCHES = {
	Vector3.new(-10752, 417, -9366),
	Vector3.new(-11672, 334, -9474),
	Vector3.new(-12132, 521, -10655),
	Vector3.new(-13336, 486, -6985),
	Vector3.new(-13489, 332, -7925),
}
local CURSED_SHIP_ENTER_POS = Vector3.new(-6501.80, 85.01, -123.81)
local CURSED_SHIP_EXIT_POS = Vector3.new(921.78, 125.54, 32843.11)
local BLUE_GEAR_MESH_ID = "10153114969"
local ELITES = { "Diablo", "Deandre", "Urban" }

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
	HoverHeight = 8,
	GlideSpeed = 170,
	Range = 185,
	MaxHits = 32,
	BurstInterval = 0.08,
	GunInterval = 0.14,
	FruitInterval = 0.08,
	RescanInterval = 4.0,
	SendValidator2Extra = true,
	Validator2Cooldown = 0.06,
	UseIslandPortals = true,
	PortalMinDist = 1800,
}

local BossList = {
	{ Name = "Dough King", Sea = "Sea 3" },
	{ Name = "Cake Prince", Sea = "Sea 3" },
	{ Name = "Cake Queen", Sea = "Sea 3" },
	{ Name = "Tyrant of the Skies", Sea = "Sea 3" },
	{ Name = "Soul Reaper", Sea = "Sea 3" },
	{ Name = "rip_indra True Form", Sea = "Sea 3" },
	{ Name = "Longma", Sea = "Sea 3" },
	{ Name = "Darkbeard", Sea = "Sea 2" },
	{ Name = "Cursed Captain", Sea = "Sea 2" },
}

local HopTargets = {
	"Dough King", "Cake Prince", "Cake Queen", "Tyrant of the Skies", "Soul Reaper",
	"rip_indra True Form", "Longma", "Darkbeard", "Cursed Captain", "Pure Red", "Snow White",
	"Winter Sky", "FullMoon", "NearFullMoon", "Mirage", "Raid Castle", "Near4Hours",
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
	["Cake Prince"] = { "Cake Prince", "Cake Queen", "Dough King" },
	["Cake Queen"] = { "Cake Queen", "Cake Prince", "Dough King" },
	["Dough King"] = { "Dough King", "Cake Prince" },
	["Tyrant of the Skies"] = { "Tyrant of the Skies", "Tyrant", "Tiki Boss" },
	["Soul Reaper"] = { "Soul Reaper", "Reaper", "Hallow Scythe" },
	["Longma"] = { "Longma", "Tushita" },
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

local CakeBossTargets = { ["Cake Prince"] = true, ["Cake Queen"] = true, ["Dough King"] = true }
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

local function InvokeCommF(...)
	local commF = GetCommF()
	if not commF then return nil end
	local args = table.pack(...)
	local ok, res = pcall(function()
		return commF:InvokeServer(table.unpack(args, 1, args.n))
	end)
	return ok and res or nil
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
	InvokeCommF("Buso")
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
local checkMissingSince, noServerRetryAt, forceFreshNextHop = nil, 0, false
local activeFightLabel, activeBuyLabel, questStatusLabel = nil, nil, nil
local seaNoticeUntil, seaNoticeText, lastSeaTravelAt = 0, "", 0
local cakeDomainEntered, cakeDomainCooldownUntil = false, 0
local cakeQueenSleighCalled, cakeQueenCutsceneUntil = false, 0
local hopStatusOverride, hopStatusUntil = nil, 0
local lastPortalPromptAt, lastPortalUseAt = 0, 0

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

local function GetCharState()
	local char = LocalPlayer.Character
	if not IsAlive(char) then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = GetHRP(char)
	if not hum or not hrp or hum.Health <= 0 then return nil, nil, nil end
	return char, hum, hrp
end

local function SetNoClip(char)
	if not char then return end
	for _, p in ipairs(char:GetChildren()) do
		if p:IsA("BasePart") then p.CanCollide = false end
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
				if t:IsA("Tool") and string.lower(t.Name):find(needle, 1, true) then return t end
			end
		end
	end
	return nil
end

local function HasOwnedItem(itemName, itemIdA, itemIdB)
	if FindToolAnywhere(itemName) then return true end
	local net = ReplicatedStorage:FindFirstChild("Modules")
	net = net and net:FindFirstChild("Net")
	local rf = net and net:FindFirstChild("RF/GetAllItemValues")
	if rf and rf:IsA("RemoteFunction") then
		local ok, values = pcall(function() return rf:InvokeServer() end)
		if ok and type(values) == "table" then
			for _, v in pairs(values) do
				if type(v) == "table" and (v.ItemId == itemIdA or v.ItemId == itemIdB) and v.Key == "IsOwned" and v.Value == true then
					return true
				end
			end
		end
	end
	return false
end

local function TeleportDirectToPos(pos, lookAtPos)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp or not pos then return false end
	SetNoClip(char)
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
					pcall(fireproximityprompt, child); fired = true
				elseif child:IsA("ClickDetector") and type(fireclickdetector) == "function" then
					pcall(fireclickdetector, child); fired = true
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
			bestTargetDist = dTarget; bestPortal = p
		end
	end
	return bestPortal
end

local function TrySmartPortalTravel(targetPos, label, dt)
	if not Config.UseIslandPortals or not targetPos then return false end
	local char, _, hrp = GetCharState()
	if not hrp then return false end
	if (hrp.Position - targetPos).Magnitude < Config.PortalMinDist then return false end
	local portal = FindNearestIslandPortal(hrp.Position, targetPos)
	if not portal then return false end
	local distToPortal = (hrp.Position - portal.Pos).Magnitude
	if distToPortal > 14 then
		local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
		questStatusLabel = (label or "Portal") .. " -> " .. portal.Name
		SetTopBarText(questStatusLabel)
		SetNoClip(char)
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		local delta = portal.Pos - hrp.Position
		local maxStep = Config.GlideSpeed * realDt
		hrp.CFrame = CFrame.lookAt(distToPortal > maxStep and (hrp.Position + delta.Unit * maxStep) or portal.Pos, portal.Pos)
		return true
	end
	local now = os.clock()
	if (now - lastPortalUseAt) >= 4.0 then
		lastPortalUseAt = now
		TryFirePortalAt(portal.Pos)
		InvokeCommF("requestEntrance", portal.Pos)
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
		if distToBoss <= CAKE_QUEEN_TWEEN_DIRECT_DIST then return false end
		if cakeQueenSleighCalled and (now < cakeQueenCutsceneUntil or IsCutsceneActive()) then
			questStatusLabel = "Cutscene " .. tostring(math.max(0, math.ceil(cakeQueenCutsceneUntil - now))) .. "s"
			SetTopBarText(questStatusLabel); return true
		end
		if distToBoss > CAKE_QUEEN_SLEIGH_DIST and not cakeQueenSleighCalled then
			local elapsed = now - joinServerClock
			if elapsed < CAKE_QUEEN_SPAWN_DELAY then
				questStatusLabel = "Tween wait " .. tostring(math.max(0, math.ceil(CAKE_QUEEN_SPAWN_DELAY - elapsed))) .. "s"
				SetTopBarText(questStatusLabel)
				hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
				return true
			end
			cakeQueenSleighCalled = true; cakeQueenCutsceneUntil = now + CAKE_QUEEN_CUTSCENE_WAIT
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local sleigh = remotes and remotes:FindFirstChild("ChristmasSleigh")
			if sleigh and sleigh:IsA("RemoteEvent") then pcall(function() sleigh:FireServer("Call") end) end
			questStatusLabel = "Sleigh called (8s)"; SetTopBarText(questStatusLabel)
			return true
		end
	end
	return false
end

local function IsInsideCursedShip()
	local _, _, hrp = GetCharState()
	return hrp and hrp.Position.Z > 25000 or false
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

local leverState = { checkedAt = 0, pulled = false, lastMirageCheck = 0, arrivedAt = 0, v3Fired = false, forceFirstPersonDone = false }

local function CheckTempleDoorPulled(force)
	local now = os.clock()
	if not force and (now - leverState.checkedAt) < 15 then return leverState.pulled end
	leverState.checkedAt = now
	local res = InvokeCommF("CheckTempleDoor")
	if res ~= nil then leverState.pulled = (res == true) end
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
	sg.Name = "TawxmTopBar"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 999; sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Parent = parentGui

	local frame = Instance.new("Frame")
	frame.Name = "Pill"; frame.AnchorPoint = Vector2.new(0.5, 0); frame.Position = UDim2.new(0.5, 0, 0, 8); frame.Size = UDim2.fromOffset(240, 26)
	frame.BackgroundColor3 = Color3.fromRGB(10, 18, 30); frame.BackgroundTransparency = 0.08; frame.Parent = sg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 13)

	local pillStroke = Instance.new("UIStroke")
	pillStroke.Thickness = 2.0; pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; pillStroke.Color = Color3.fromRGB(255, 255, 255); pillStroke.Parent = frame

	local idleGrad = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 119, 255)), ColorSequenceKeypoint.new(0.35, Color3.fromRGB(0, 229, 255)),
		ColorSequenceKeypoint.new(0.70, Color3.fromRGB(14, 165, 233)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 119, 255)),
	})
	local workingGrad = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(202, 138, 4)), ColorSequenceKeypoint.new(0.35, Color3.fromRGB(250, 204, 21)),
		ColorSequenceKeypoint.new(0.70, Color3.fromRGB(254, 240, 138)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(202, 138, 4)),
	})

	local pillGrad = Instance.new("UIGradient"); pillGrad.Color = idleGrad; pillGrad.Parent = pillStroke

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(7, 7); dot.Position = UDim2.new(0, 9, 0.5, -3.5); dot.BackgroundColor3 = Color3.fromRGB(120, 125, 135); dot.BorderSizePixel = 0; dot.Parent = frame
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -24, 1, 0); lbl.Position = UDim2.new(0, 21, 0, 0); lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 10; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.TextColor3 = Color3.fromRGB(224, 242, 254); lbl.Text = "tawxm"; lbl.Parent = frame
	TopHudLabel = lbl

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Name = "TawxmToggleBtn"; toggleBtn.AnchorPoint = Vector2.new(0, 0.5); toggleBtn.Position = UDim2.new(0, 12, 0.5, 0); toggleBtn.Size = UDim2.fromOffset(38, 38)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(8, 20, 36); toggleBtn.AutoButtonColor = false; toggleBtn.Font = Enum.Font.GothamBold; toggleBtn.TextSize = 11
	toggleBtn.TextColor3 = Color3.fromRGB(186, 230, 253); toggleBtn.Text = "UI"; toggleBtn.Parent = sg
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
		if isWorkingState then
			dot.BackgroundColor3 = Color3.fromRGB(250, 204, 21); pillGrad.Color = workingGrad; borderGrad.Color = workingGrad; lbl.TextColor3 = Color3.fromRGB(254, 249, 195)
		else
			dot.BackgroundColor3 = Color3.fromRGB(120, 125, 135); pillGrad.Color = idleGrad; borderGrad.Color = idleGrad; lbl.TextColor3 = Color3.fromRGB(224, 242, 254)
		end
	end

	toggleBtn.Activated:Connect(function()
		if FluentWindow and FluentWindow.Minimize then pcall(function() FluentWindow:Minimize() end) end
	end)
end

SetTopBarText = function(txt)
	if TopHudLabel then TopHudLabel.Text = tostring(txt or "tawxm") end
end

print("[tawxm] Step 3: HUD OK")

-- PHÂN LOẠI & TRANG BỊ VŨ KHÍ
local FRUIT_KW = { "fruit", "kitsune", "leopard", "dough", "dragon", "buddha", "magma", "light", "ice", "flame", "quake", "venom", "shadow", "control", "spirit", "mammoth", "trex", "portal", "rumble", "sound", "blizzard", "gas", "yeti", "gravity", "phoenix" }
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
	if not IsAlive(tool) or not tool:IsA("Tool") then return nil end
	local direct = tool:FindFirstChild("LeftClickRemote")
	if direct and direct:IsA("RemoteEvent") then return direct end
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("RemoteEvent") and string.lower(d.Name):find("leftclick", 1, true) then return d end
	end
	return nil
end

local function ClassifyTool(tool)
	if not IsAlive(tool) or not tool:IsA("Tool") then return nil end
	local tip = string.lower(tostring(tool.ToolTip or ""))
	local name = string.lower(tostring(tool.Name or ""))
	if tip ~= "" then
		if tip:find("fruit", 1, true) then return "Fruit"
		elseif tip:find("melee", 1, true) or tip:find("fighting", 1, true) then return "Melee"
		elseif tip:find("sword", 1, true) then return "Sword"
		elseif tip:find("gun", 1, true) then return "Gun" end
	end
	if HasAny(name, FRUIT_KW) then return "Fruit" end
	if HasAny(name, GUN_KW) then return "Gun" end
	if HasAny(name, SWORD_KW) then return "Sword" end
	if HasAny(name, MELEE_KW) then return "Melee" end
	if FindLeftClickRemote(tool) then return "Fruit" end
	return "Melee"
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
			pcall(function() hum:EquipTool(tool) end)
			if tool.Parent ~= char then pcall(function() tool.Parent = char end) end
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
	InvokeCommF("EquipFruit", fruitTool.Name)
end

-- FAST ATTACK MỚI (ĐÁNH THẬT, KHÔNG ĐỆ QUY, TỰ QUÉT REMOTE)
local FastAttack = {
	remAttack = nil,
	remHit = nil,
	remShootGun = nil,
	lastScan = 0,
	lastMelee = 0,
	lastFruit = 0,
	lastGun = 0,
}

function FastAttack:ScanRemotes(force)
	local now = os.clock()
	if not force and (now - self.lastScan) < (Config.RescanInterval or 4) and (self.remAttack or self.remHit) then
		return
	end
	self.lastScan = now

	local net = ReplicatedStorage:FindFirstChild("Modules")
	net = net and net:FindFirstChild("Net")
	local roots = { net, ReplicatedStorage:FindFirstChild("Remotes") }

	for _, root in ipairs(roots) do
		if root then
			for _, obj in ipairs(root:GetDescendants()) do
				if obj:IsA("RemoteEvent") then
					local n = string.lower(obj.Name)
					local p = string.lower(obj:GetFullName())
					if n:find("registerattack", 1, true) then
						self.remAttack = obj
					elseif n:find("registerhit", 1, true) then
						self.remHit = obj
					elseif p:find("shootgunevent", 1, true) or n == "shootgun" then
						self.remShootGun = obj
					end
				end
			end
		end
	end
end

function FastAttack:GetTargets(originPos)
	local models, parts = {}, {}
	local enemies = workspace:FindFirstChild("Enemies")
	if not enemies then return models, parts end
	local maxRange = Config.Range or 185
	local maxHits = Config.MaxHits or 32
	for _, mob in ipairs(enemies:GetChildren()) do
		if mob:IsA("Model") then
			local hum = mob:FindFirstChildOfClass("Humanoid")
			local hrp = GetHRP(mob)
			if hum and hrp and hum.Health > 0 and (hrp.Position - originPos).Magnitude <= maxRange then
				table.insert(models, mob)
				table.insert(parts, hrp)
				if #parts >= maxHits then break end
			end
		end
	end
	return models, parts
end

function FastAttack:HitTool(tool, hrp, models, parts)
	if not tool or not tool:IsA("Tool") then return end
	local now = os.clock()
	local kind = ClassifyTool(tool) or "Melee"
	local target = parts[1]
	local dir = target
		and ((target.Position - hrp.Position).Magnitude > 0.001 and (target.Position - hrp.Position).Unit or Vector3.new(0, 0, 1))
		or hrp.CFrame.LookVector

	if kind == "Fruit" then
		if (now - self.lastFruit) < (Config.FruitInterval or 0.08) then return end
		self.lastFruit = now
		local lc = FindLeftClickRemote(tool)
		if lc then
			pcall(function() lc:FireServer(dir, 1) end)
			if target then pcall(function() lc:FireServer(target.Position) end) end
		end
		pcall(function() tool:Activate() end)
		return
	end

	if #parts == 0 then return end
	self:ScanRemotes(false)

	if kind == "Gun" then
		if (now - self.lastGun) < (Config.GunInterval or 0.14) then return end
		self.lastGun = now
		if self.remShootGun then
			pcall(function() self.remShootGun:FireServer(target.Position, parts) end)
		end
		pcall(function() tool:Activate() end)
		return
	end

	if (now - self.lastMelee) < (Config.BurstInterval or 0.08) then return end
	self.lastMelee = now
	EnableArmamentHaki()
	pcall(function() tool:Activate() end)
	if self.remAttack then
		pcall(function() self.remAttack:FireServer(0.08) end)
	end
	if self.remHit and target then
		local extra = {}
		for i = 2, #parts do
			table.insert(extra, { models[i], parts[i] })
		end
		pcall(function() self.remHit:FireServer(target, extra) end)
	end
end

function FastAttack:Step()
	if not Config.FastAttack then return end
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end

	local models, parts = self:GetTargets(hrp.Position)
	if Config.DoubleDamage then
		local melee = FindTool("Melee")
		local fruit = FindTool("Fruit")
		if melee then
			EquipSpecificTool(melee)
			self:HitTool(melee, hrp, models, parts)
		end
		if fruit then
			StageFruitEquipped(fruit)
			self:HitTool(fruit, hrp, models, parts)
		end
		return
	end

	local tool = EnsureWeaponEquipped()
	if tool then
		self:HitTool(tool, hrp, models, parts)
	end
end

FastAttack:ScanRemotes(true)

local lockedBossPart = nil
local function IsBossTarget(name) return BossTargets[name] == true end
local function IsHakiColorTarget(name) return HakiColorTargets[name] == true end
local function IsEventTarget(name) return EventTargets[name] == true end

local lastCakeSpawnerCheck, cachedCakeSpawnerText = 0, "Unknown"
local function GetCakePrinceSpawnerStatus()
	local now = os.clock()
	if (now - lastCakeSpawnerCheck) < 2.5 then return cachedCakeSpawnerText end
	lastCakeSpawnerCheck = now
	local result = InvokeCommF("CakePrinceSpawner")
	if result == nil then return cachedCakeSpawnerText end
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
			for k, x in pairs(v) do if typeof(k) == "string" then table.insert(detected, k) end; collect(x) end
		end
	end
	for i = 1, res.n do collect(res[i]) end
	for _, item in ipairs(detected) do
		local norm = NormalizeColorName(item)
		if norm ~= "" and (norm == wanted or norm:find(wanted, 1, true)) then return true, item end
	end
	return false, table.concat(detected, ", ")
end

local lastBuyInvoke, lastDealerCheck, boughtHakiSession = 0, 0, {}

local function StepGlideToPos(pos, label, dt)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return false end
	if TrySmartPortalTravel(pos, label, dt) then return false end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	questStatusLabel = tostring(label or "Moving"); SetTopBarText(questStatusLabel)
	local targetPos = pos + Vector3.new(0, 3, 0)
	local delta = targetPos - hrp.Position
	local dist = delta.Magnitude
	SetNoClip(char); hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	if dist <= 8 then return true end
	local maxStep = Config.GlideSpeed * realDt
	hrp.CFrame = CFrame.lookAt(dist > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos, pos)
	return false
end

local function StepApproachExactPos(pos, label, dt)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return false end
	if TrySmartPortalTravel(pos, label, dt) then return false end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	questStatusLabel = tostring(label or "Moving"); SetTopBarText(questStatusLabel)
	SetNoClip(char); hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	local delta = pos - hrp.Position
	local dist = delta.Magnitude
	if dist <= 2.5 then hrp.CFrame = CFrame.new(pos); return true end
	local maxStep = Config.GlideSpeed * realDt
	hrp.CFrame = CFrame.lookAt(dist > maxStep and (hrp.Position + delta.Unit * maxStep) or pos, pos)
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
	activeFightLabel = tostring(label or "Boss"); SetTopBarText(activeFightLabel)
	local cleanBoss = activeFightLabel:gsub("^Fight Boss ", "")
	local lowerBoss = string.lower(cleanBoss)
	if lowerBoss:find("cake prince", 1, true) or lowerBoss:find("dough king", 1, true) then
		if EnterCakeDomainIfNeeded(cleanBoss, targetPart.Position, true) then return end
	elseif lowerBoss:find("cake queen", 1, true) then
		if EnterCakeDomainIfNeeded("Cake Queen", targetPart.Position, true) then return end
	elseif lowerBoss:find("cursed captain", 1, true) and not IsInsideCursedShip() then
		StepApproachExactPos(CURSED_SHIP_ENTER_POS, "Enter Cursed Ship", dt); return
	end
	if TrySmartPortalTravel(targetPart.Position, activeFightLabel, dt) then return end
	local targetPos = targetPart.Position + Vector3.new(0, Config.HoverHeight, 0)
	local delta = targetPos - hrp.Position
	local maxStep = Config.GlideSpeed * realDt
	SetNoClip(char); hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(delta.Magnitude > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos, targetPart.Position)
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
	if TrySmartPortalTravel(npcPos, "Buy " .. colorName, dt) then return end
	local now, realDt = os.clock(), math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	local targetPos = npcPos + Vector3.new(0, 4, 0)
	local delta = targetPos - hrp.Position
	activeBuyLabel = "Buy " .. colorName; SetTopBarText(activeBuyLabel)
	if delta.Magnitude > 7 then
		local maxStep = Config.GlideSpeed * realDt
		SetNoClip(char); hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = CFrame.lookAt(delta.Magnitude > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos, npcPos)
		return
	end
	if (now - lastDealerCheck) < 2.5 then return end
	lastDealerCheck = now
	local matched, info = DealerMatchesTarget(colorName)
	if not matched then activeBuyLabel = (info and info ~= "") and ("Dealer: " .. tostring(info)) or ("Haki: No " .. colorName); SetTopBarText(activeBuyLabel); return end
	if (now - lastBuyInvoke) < 2 then return end
	lastBuyInvoke = now
	local out = InvokeCommF("ColorsDealer", "2")
	print("[ColorsDealer 2]", colorName, out or "err")
	boughtHakiSession[colorName] = true; activeBuyLabel = "Bought " .. colorName; SetTopBarText(activeBuyLabel)
end

local function TravelToSea(requiredSea)
	local args = SeaTravelArgs[requiredSea]
	if not args or seaTravelAttempted then return false end
	local now = os.clock()
	if (now - lastSeaTravelAt) < 12 then return true end
	lastSeaTravelAt = now; seaTravelAttempted = true
	local msg = "Teleport to " .. requiredSea
	seaNoticeText = msg; seaNoticeUntil = now + 10; SetTopBarText(msg); SyncAutoLoadQueue()
	task.spawn(function() InvokeCommF(table.unpack(args)) end)
	return true
end

local function CanAutoSeaTravel(targetName, immediate)
	if immediate == true then return true end
	return Config.AutoHop == true and Config.HopTarget == targetName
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
	if e == "" or e == a or e == t then return true end
	if a ~= "" and e:find(a, 1, true) then return true end
	if IsHakiColorTarget(targetName) then return e:find(t, 1, true) or e:find("haki", 1, true) or e:find("aura", 1, true) or e:find("color", 1, true) end
	if CakeBossTargets[targetName] then return e:find("cake", 1, true) or e:find("dough", 1, true) end
	if t:find("indra", 1, true) or a:find("indra", 1, true) then return e:find("indra", 1, true) end
	if t:find("tyrant", 1, true) then return e:find("tyrant", 1, true) or e:find("tiki", 1, true) end
	if t:find("longma", 1, true) then return e:find("longma", 1, true) or e:find("tushita", 1, true) end
	if t:find("reaper", 1, true) then return e:find("reaper", 1, true) or e:find("soul", 1, true) end
	if t:find("darkbeard", 1, true) then return e:find("darkbeard", 1, true) or e:find("beard", 1, true) end
	if t:find("cursed", 1, true) then return e:find("cursed", 1, true) or e:find("ship", 1, true) end
	if t:find("raid", 1, true) then return e:find("raid", 1, true) or e:find("castle", 1, true) or e:find("pirate", 1, true) end
	if t:find("moon", 1, true) then return e:find("moon", 1, true) end
	if t:find("4hours", 1, true) or t:find("chalice", 1, true) then return e:find("4h", 1, true) or e:find("hour", 1, true) or e:find("chalice", 1, true) or e:find("fist", 1, true) end
	return false
end

local function FetchRobloxFallbackServer()
	local cursor = ""
	for _ = 1, 2 do
		local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s", game.PlaceId, cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or "")
		local okGet, raw = pcall(function() return game:HttpGet(url) end)
		if not okGet or type(raw) ~= "string" or raw == "" then break end
		local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if not okDec or type(data) ~= "table" or type(data.data) ~= "table" then break end
		for _, s in ipairs(data.data) do
			local id, playing, maxPlayers = s.id, tonumber(s.playing) or 12, tonumber(s.maxPlayers) or 12
			if type(id) == "string" and id ~= game.JobId and playing < maxPlayers and not tried[id] then return id end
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
		if forceFresh then url = url .. "&_t=" .. tostring(math.floor(os.clock())) .. "_" .. tostring(math.random(100, 999)) end
		local okGet, raw = pcall(function() return game:HttpGet(url) end)
		if okGet and type(raw) == "string" and raw ~= "" then
			local okDec, result = pcall(function() return HttpService:JSONDecode(raw) end)
			local list = (okDec and type(result) == "table") and (type(result.data) == "table" and result.data or result) or nil
			if type(list) == "table" then
				for _, rawEntry in ipairs(list) do
					local s = NormalizeServerEntry(rawEntry)
					if s and ((not s.placeId) or (s.placeId == 0) or (s.placeId == game.PlaceId)) and ((not s.players) or (s.players < s.maxPlayers)) and EntryMatchesTarget(s.name, targetName, apiName) then
						table.insert(candidates, s.jobId)
					end
				end
			end
		end
	end
	for _, jobId in ipairs(candidates) do if not tried[jobId] then return jobId end end
	if #candidates > 0 then for _, jobId in ipairs(candidates) do tried[jobId] = nil end; return candidates[1] end
	return FetchRobloxFallbackServer()
end

local function SkipFailedJobAndHop(reason)
	if lastJobId and lastJobId ~= "" then tried[lastJobId] = true end
	busy, hopInFlight, hopAttemptedThisServer = false, false, false
	hopGeneration = hopGeneration + 1
	SetTopBarStatus(reason or "Hop failed, wait...", 4)
end

local function HopToServer(targetName, immediate)
	if not immediate and not Config.AutoHop then return false end
	if immediate then hopAttemptedThisServer = false; hopInFlight = false; busy = false; hopGeneration = hopGeneration + 1 end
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
	local myGen, useFresh = hopGeneration, forceFreshNextHop
	forceFreshNextHop = false
	SetTopBarStatus("Finding " .. targetName .. "...", 6)
	local deadline, attempt, jobId = os.clock() + Config.HopSearchTimeout, 0, nil
	while os.clock() < deadline and myGen == hopGeneration do
		attempt = attempt + 1; jobId = FetchServer(targetName, useFresh or attempt > 1)
		if jobId then break end
		task.wait(1)
	end
	if myGen ~= hopGeneration then hopInFlight = false; busy = false; return false end
	if not jobId then
		SetTopBarStatus("No server (" .. targetName .. ")", 6)
		noServerRetryAt = os.clock() + 8; forceFreshNextHop = true; table.clear(tried)
		hopAttemptedThisServer = false; hopInFlight = false; busy = false; return false
	end
	lastJobId = jobId; tried[jobId] = true
	SetTopBarStatus("Hop to " .. tostring(jobId), 12)
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if browser and browser:IsA("RemoteFunction") then pcall(function() browser:InvokeServer("teleport", jobId) end)
	else pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer) end) end
	task.delay(12, function() if hopInFlight and myGen == hopGeneration then SkipFailedJobAndHop("Hop timeout") end end)
	return true
end

TeleportService.TeleportInitFailed:Connect(function(who) if who == LocalPlayer and hopInFlight then SkipFailedJobAndHop("Hop failed") end end)
GuiService.ErrorMessageChanged:Connect(function(msg) if hopInFlight and type(msg) == "string" and msg ~= "" then SkipFailedJobAndHop("Hop error") end end)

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
	if sea == "Sea 3" or sea == "Unknown Sea" or IsRaidActive() then return true end
	local _, _, hrp = GetCharState()
	return hrp and (hrp.Position - CASTLE_POS).Magnitude < 2500
end

-- AUTO YAMA (ĐÚNG LUỒNG 30 ELITE + SEALED KATANA + HOP __ServerBrowser)
local yamaRunning, yamaHopping = false, false
local function HopServerBrowserPages()
	if yamaHopping then return end
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if not browser or not browser:IsA("RemoteFunction") then return end
	yamaHopping = true
	task.spawn(function()
		for page = math.random(1, 10), 40 do
			if not Config.AutoYamaHop or not yamaRunning then break end
			local ok, list = pcall(function() return browser:InvokeServer(page) end)
			if ok and type(list) == "table" then
				for id, info in pairs(list) do
					if not Config.AutoYamaHop or not yamaRunning then break end
					if id ~= game.JobId and type(info) == "table" and (info.Count or 12) < 11 and not tried[id] then
						tried[id] = true
						SetTopBarText("Yama Hop -> " .. tostring(id))
						pcall(function() browser:InvokeServer("teleport", id) end)
						task.wait(8)
					end
				end
			end
		end
		yamaHopping = false
	end)
end

local function FindLiveEliteModel()
	for _, place in ipairs({ workspace.Enemies, ReplicatedStorage }) do
		if place then
			for _, name in ipairs(ELITES) do
				for _, m in ipairs(place:GetChildren()) do
					if m:IsA("Model") and m.Name:find(name, 1, true) then
						local hum = m:FindFirstChildOfClass("Humanoid")
						local root = m:FindFirstChild("HumanoidRootPart")
						if hum and root and hum.Health > 0 then return m, hum, root end
					end
				end
			end
		end
	end
end

local function RunAutoYamaLoop()
	if yamaRunning then return end
	yamaRunning = true
	task.spawn(function()
		while Config.AutoYamaHop do
			if HasOwnedItem("Yama", 135, 1202) then
				SetTopBarText("Đã có Yama")
				SetToggleValue("AutoYamaHop", false)
				break
			end
			local progress = tonumber(InvokeCommF("EliteHunter", "Progress")) or 0
			if progress >= 30 then
				local reached = false
				while Config.AutoYamaHop and not HasOwnedItem("Yama", 135, 1202) do
					local dt = RunService.Heartbeat:Wait()
					reached = StepGlideToPos(YAMA_KATANA_POS, "Đi lấy Yama", dt)
					if reached then
						local map = workspace:FindFirstChild("Map")
						local katana = map and map:FindFirstChild("SealedKatana", true)
						local click = katana and katana:FindFirstChildWhichIsA("ClickDetector", true)
						if click and type(fireclickdetector) == "function" then
							pcall(fireclickdetector, click)
						end
						task.wait(1)
					end
				end
			else
				local model, hum, root = FindLiveEliteModel()
				if model and hum and root then
					InvokeCommF("EliteHunter")
					while Config.AutoYamaHop and model.Parent and hum.Health > 0 and root.Parent do
						local dt = RunService.Heartbeat:Wait()
						StepFollowTarget(root, "Elite " .. model.Name .. " (" .. progress .. "/30)", dt)
						FastAttack:Step()
					end
				else
					SetTopBarText("Elite " .. progress .. "/30, chờ...")
					task.wait(8)
					if Config.AutoYamaHop and not FindLiveEliteModel() and Config.AutoHop then
						HopServerBrowserPages()
					end
				end
			end
			task.wait(1)
		end
		yamaRunning = false
	end)
end

-- AUTO TUSHITA (ĐÚNG LUỒNG TushitaProgress + Holy Torch + 5 ĐUỐC + Longma + HOP rip_indra)
local tushitaRunning, tushitaHopping = false, false
local function HopRipIndraApi()
	if tushitaHopping then return end
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if not browser or not browser:IsA("RemoteFunction") then return end
	tushitaHopping = true
	task.spawn(function()
		local ok, raw = pcall(function()
			return game:HttpGet("https://raw.banana-hub.xyz/api/data/recent?name=" .. HttpService:UrlEncode("rip_indra True Form"))
		end)
		if ok and type(raw) == "string" then
			local okDec, result = pcall(function() return HttpService:JSONDecode(raw) end)
			if okDec and type(result) == "table" and type(result.data) == "table" then
				for _, s in ipairs(result.data) do
					if not Config.AutoTushitaHop then break end
					if s.placeid == game.PlaceId and s.jobid ~= game.JobId and (s.Players or 12) < 12 and not tried[s.jobid] then
						tried[s.jobid] = true
						SetTopBarText("Đổi server tìm rip_indra")
						pcall(function() browser:InvokeServer("teleport", s.jobid) end)
						task.wait(8)
					end
				end
			end
		end
		SetTopBarText("Chưa có server rip_indra, chờ 30s")
		task.wait(30)
		tushitaHopping = false
	end)
end

local function RunAutoTushitaLoop()
	if tushitaRunning then return end
	tushitaRunning = true
	task.spawn(function()
		while Config.AutoTushitaHop do
			if HasOwnedItem("Tushita", 136, 1203) then
				SetTopBarText("Đã có Tushita")
				SetToggleValue("AutoTushitaHop", false)
				break
			end
			local progress = InvokeCommF("TushitaProgress")
			if type(progress) ~= "table" then
				SetTopBarText("Không đọc được TushitaProgress")
				task.wait(3)
			else
				local done = 0
				for i = 1, 5 do
					if progress.Torches and progress.Torches[i] then done += 1 end
				end

				if done == 5 then
					if progress.KilledLongma then
						SetTopBarText("Đã hạ Longma, chờ Tushita")
						task.wait(5)
					else
						local _, alive, model = FindLiveBoss("Longma")
						local root = alive and model and GetHRP(model)
						local hum = model and model:FindFirstChildOfClass("Humanoid")
						if root and hum then
							while Config.AutoTushitaHop and model.Parent and hum.Health > 0 and root.Parent do
								local dt = RunService.Heartbeat:Wait()
								StepFollowTarget(root, "Đánh Longma (" .. math.floor(hum.Health) .. ")", dt)
								FastAttack:Step()
							end
						else
							SetTopBarText("Chờ Longma spawn")
							task.wait(5)
						end
					end
				elseif progress.OpenedDoor or FindToolAnywhere("Holy Torch") then
					for i = 1, 5 do
						if not Config.AutoTushitaHop then break end
						local cur = InvokeCommF("TushitaProgress")
						if type(cur) == "table" and cur.Torches and not cur.Torches[i] then
							EquipToolByName("Holy Torch")
							while Config.AutoTushitaHop and not StepGlideToPos(TUSHITA_TORCHES[i], "Đuốc " .. i .. "/5", RunService.Heartbeat:Wait()) do end
							local map = workspace:FindFirstChild("Map")
							local folder = map and map:FindFirstChild("QuestTorches", true)
							local torch = folder and folder:FindFirstChild("Torch" .. i)
							if torch then
								local pos = torch:IsA("BasePart") and torch.Position or torch:GetPivot().Position
								while Config.AutoTushitaHop and not StepGlideToPos(pos, "Thắp đuốc " .. i, RunService.Heartbeat:Wait()) do end
							end
							EquipToolByName("Holy Torch")
							InvokeCommF("TushitaProgress", "Torch", i)
							task.wait(0.5)
						end
					end
				elseif select(2, FindLiveBoss("rip_indra True Form")) then
					while Config.AutoTushitaHop and not StepGlideToPos(TUSHITA_DOOR_POS, "Vào phòng lấy Holy Torch", RunService.Heartbeat:Wait()) do end
					task.wait(3)
				elseif Config.AutoHop then
					HopRipIndraApi()
					task.wait(5)
				else
					SetTopBarText("Bật Auto Hop để tìm rip_indra")
					task.wait(3)
				end
			end
			task.wait(1)
		end
		tushitaRunning = false
	end)
end

local function StepAutoPullLever(dt)
	if not Config.AutoPullLever then return end
	if not HasOwnedItem("Mirror Fractal", 555, 555) then questStatusLabel = "You dont have Mirror Fractal"; SetTopBarText(questStatusLabel); SetToggleValue("AutoPullLever", false); return end
	if CheckTempleDoorPulled(false) then questStatusLabel = "you already pull lever"; SetTopBarText(questStatusLabel); SetToggleValue("AutoPullLever", false); return end
	local now = os.clock()
	if (now - leverState.lastMirageCheck) >= 5 then leverState.lastMirageCheck = now end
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

local function CreateFallbackUI()
	local pg = LocalPlayer:WaitForChild("PlayerGui")
	local old = pg:FindFirstChild("TawxmFallbackUI"); if old then old:Destroy() end
	local sg = Instance.new("ScreenGui"); sg.Name = "TawxmFallbackUI"; sg.ResetOnSpawn = false; sg.Parent = pg
	local frame = Instance.new("Frame"); frame.Size = UDim2.fromOffset(210, 120); frame.Position = UDim2.new(0, 16, 0.5, -60); frame.BackgroundColor3 = Color3.fromRGB(15, 23, 42); frame.Active = true; frame.Draggable = true; frame.Parent = sg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
	local function Btn(txt, y, fn)
		local b = Instance.new("TextButton"); b.Size = UDim2.new(1, -16, 0, 28); b.Position = UDim2.new(0, 8, 0, y); b.BackgroundColor3 = Color3.fromRGB(30, 41, 59); b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.TextColor3 = Color3.fromRGB(255, 255, 255); b.Text = txt; b.Parent = frame
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		b.MouseButton1Click:Connect(function() fn(b) end)
	end
	Btn("AutoFarm: OFF", 10, function(b) Config.AutoFarmTarget = not Config.AutoFarmTarget; b.Text = "AutoFarm: " .. (Config.AutoFarmTarget and "ON" or "OFF") end)
	Btn("FastAttack: " .. (Config.FastAttack and "ON" or "OFF"), 44, function(b) Config.FastAttack = not Config.FastAttack; b.Text = "FastAttack: " .. (Config.FastAttack and "ON" or "OFF") end)
	Btn("Hop Now", 78, function() task.spawn(function() HopToServer(Config.HopTarget, true) end) end)
end

local okFetch, fluentSrc = pcall(function() return game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua") end)
if not okFetch or type(fluentSrc) ~= "string" or #fluentSrc < 100 then
	print("[tawxm] Fluent fetch failed -> Fallback UI"); CreateFallbackUI()
else
	print("[tawxm] Step 4: Fluent bytes =", #fluentSrc)
	local okLoad, Fluent = pcall(function() return loadstring(fluentSrc)() end)
	if not okLoad or type(Fluent) ~= "table" or not Fluent.CreateWindow then
		print("[tawxm] Fluent load failed -> Fallback UI"); CreateFallbackUI()
	else
		print("[tawxm] Step 5: Fluent loaded")
		local MoonPara, TimePara, KeyChalicePara, RaidPara, PlayersPara, CakeMobPara
		local function SafeSetPara(para, txt)
			if not para then return end
			if para.SetDesc then pcall(function() para:SetDesc(txt) end)
			elseif para.SetContent then pcall(function() para:SetContent(txt) end) end
		end
		FluentWindow = Fluent:CreateWindow({ Title = "tawxm", SubTitle = "Fluent", TabWidth = 105, Size = UDim2.fromOffset(440, 290), Acrylic = false, Theme = "Dark", MinimizeKey = Enum.KeyCode.LeftControl })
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
			local rem4h = FOUR_HOURS - (up % FOUR_HOURS); if rem4h >= FOUR_HOURS then rem4h = 0 end
			local raid, mobCount = IsRaidActive()
			SafeSetPara(MoonPara, tostring(GetMoonPercent()) .. "%"); SafeSetPara(TimePara, FormatHMS(up)); SafeSetPara(KeyChalicePara, FormatHMS(rem4h))
			SafeSetPara(RaidPara, raid and ("Active: " .. tostring(mobCount) .. " mobs") or "No raid"); SafeSetPara(CakeMobPara, GetCakePrinceSpawnerStatus()); SafeSetPara(PlayersPara, tostring(#Players:GetPlayers()) .. "/12")
		end
		Players.PlayerAdded:Connect(UpdateServerStatusTab); Players.PlayerRemoving:Connect(UpdateServerStatusTab)

		Tabs.Hop:AddDropdown("HopTarget", { Title = "Hop Target", Values = HopTargets, Multi = false, Default = Config.HopTarget, Callback = function(v) Config.HopTarget = v; lockedBossPart = nil; cakeDomainEntered = false; cakeQueenSleighCalled = false; checkMissingSince = nil; noServerRetryAt = 0; hopAttemptedThisServer = false; lastDealerCheck = 0; SaveConfig() end })
		UI_Toggles.AutoHop = Tabs.Hop:AddToggle("AutoHop", { Title = "Auto Hop", Default = Config.AutoHop, Callback = function(v) Config.AutoHop = v; checkMissingSince = nil; noServerRetryAt = 0; hopAttemptedThisServer = false; SetTopBarWorking(v or hopInFlight); SaveConfig(); if v then CheckBossSeaMismatch(Config.HopTarget, false) end end })
		Tabs.Hop:AddButton({ Title = "Hop Now", Callback = function() task.spawn(function() HopToServer(Config.HopTarget, true) end) end })

		UI_Toggles.AutoFarmTarget = Tabs.Farm:AddToggle("AutoFarmTarget", { Title = "Auto Farm Target", Default = Config.AutoFarmTarget, Callback = function(v) Config.AutoFarmTarget = v; if not v then lockedBossPart = nil; cakeDomainEntered = false; cakeQueenSleighCalled = false end; SaveConfig() end })
		UI_Toggles.AutoPirate = Tabs.Farm:AddToggle("AutoPirate", { Title = "Auto Pirate", Default = Config.AutoPirate, Callback = function(v) Config.AutoPirate = v; SaveConfig() end })
		UI_Toggles.AutoBuyHakiColor = Tabs.Farm:AddToggle("AutoBuyHakiColor", { Title = "Auto Buy Haki Color", Default = Config.AutoBuyHakiColor, Callback = function(v) Config.AutoBuyHakiColor = v; lastDealerCheck = 0; activeBuyLabel = v and ("Haki: Check " .. tostring(Config.HopTarget)) or nil; SetTopBarText(activeBuyLabel or "tawxm"); SaveConfig() end })
		UI_Toggles.AutoYamaHop = Tabs.Farm:AddToggle("AutoYamaHop", { Title = "Auto Yama (Hop)", Default = Config.AutoYamaHop, Callback = function(v) Config.AutoYamaHop = v; hopAttemptedThisServer = false; SaveConfig(); if v then RunAutoYamaLoop() end end })
		UI_Toggles.AutoTushitaHop = Tabs.Farm:AddToggle("AutoTushitaHop", { Title = "Auto Tushita (Hop)", Default = Config.AutoTushitaHop, Callback = function(v) Config.AutoTushitaHop = v; hopAttemptedThisServer = false; SaveConfig(); if v then RunAutoTushitaLoop() end end })
		UI_Toggles.AutoPullLever = Tabs.Farm:AddToggle("AutoPullLever", { Title = "Auto Pull Lever", Default = Config.AutoPullLever, Callback = function(v) Config.AutoPullLever = v; leverState.checkedAt = 0; leverState.lastMirageCheck = 0; leverState.v3Fired = false; leverState.forceFirstPersonDone = false; hopAttemptedThisServer = false; SaveConfig(); if v then task.spawn(function() if not HasOwnedItem("Mirror Fractal", 555, 555) then SetTopBarText("You dont have Mirror Fractal"); SetToggleValue("AutoPullLever", false) elseif CheckTempleDoorPulled(true) then SetTopBarText("you already pull lever"); SetToggleValue("AutoPullLever", false) end end) end })

		Tabs.Setting:AddToggle("AutoLoadScript", { Title = "Auto Load Script", Default = Config.AutoLoadScript, Callback = function(v) Config.AutoLoadScript = v; SaveConfig(); SyncAutoLoadQueue() end })
		Tabs.Setting:AddInput("ScriptUrl", { Title = "Script URL", Default = Config.ScriptUrl, Placeholder = "https://...", Finished = true, Callback = function(v) Config.ScriptUrl = tostring(v or ""); SaveConfig(); SyncAutoLoadQueue() end })
		Tabs.Setting:AddToggle("UseIslandPortals", { Title = "Use Island Portals", Default = Config.UseIslandPortals, Callback = function(v) Config.UseIslandPortals = v; SaveConfig() end })
		Tabs.Setting:AddToggle("FastAttack", { Title = "Fast Attack", Default = Config.FastAttack, Callback = function(v) Config.FastAttack = v; SaveConfig() end })
		Tabs.Setting:AddToggle("DoubleDamage", { Title = "Double Damage", Default = Config.DoubleDamage, Callback = function(v) Config.DoubleDamage = v; SaveConfig() end })
		Tabs.Setting:AddDropdown("WeaponType", { Title = "Weapon", Values = { "Melee", "Sword", "Gun", "Fruit" }, Multi = false, Default = Config.WeaponType, Callback = function(v) Config.WeaponType = v; SaveConfig(); EnsureWeaponEquipped() end })
		Tabs.Setting:AddSlider("GlideSpeed", { Title = "Glide Speed", Min = 60, Max = 250, Default = Config.GlideSpeed, Rounding = 0, Callback = function(v) Config.GlideSpeed = tonumber(v) or Config.GlideSpeed; SaveConfig() end })

		FluentWindow:SelectTab(1)
		print("[tawxm] Step 6: UI Ready")
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.LeftControl and FluentWindow and FluentWindow.Minimize then pcall(function() FluentWindow:Minimize() end) end
end)

task.spawn(function()
	while true do
		task.wait(0.6)
		pcall(UpdateServerStatusTab); EnableArmamentHaki()
		local now, targetName = os.clock(), Config.HopTarget
		local isBoss, isEvent, isHaki = IsBossTarget(targetName), IsEventTarget(targetName), IsHakiColorTarget(targetName)
		local seaMismatch = (Config.AutoHop and isBoss) and CheckBossSeaMismatch(targetName, false) or false
		local _, isBossAlive = nil, false
		if not seaMismatch and isBoss then _, isBossAlive = FindLiveBoss(targetName) end
		local eventOk, eventLabel = false, nil
		if isEvent then eventOk, eventLabel = CheckEventOrNpcPresent(targetName) end
		SetTopBarWorking(Config.AutoHop == true or hopInFlight == true)
		local hasTargetHere = (isBoss and isBossAlive) or (isEvent and eventOk) or isHaki
		if hasTargetHere or not Config.AutoHop or seaMismatch then checkMissingSince = nil elseif not checkMissingSince then checkMissingSince = now end
		if not seaMismatch and not Config.AutoYamaHop and not Config.AutoTushitaHop then
			if now < seaNoticeUntil and seaNoticeText ~= "" then SetTopBarText(seaNoticeText)
			elseif questStatusLabel then SetTopBarText(questStatusLabel)
			elseif hopStatusOverride and now < hopStatusUntil then SetTopBarText(hopStatusOverride)
			elseif activeBuyLabel then SetTopBarText(activeBuyLabel)
			elseif isBoss and isBossAlive then SetTopBarText("Fight Boss " .. tostring(targetName))
			elseif isEvent and eventOk then SetTopBarText(eventLabel or targetName)
			elseif Config.AutoHop and isHaki then
				if not hopInFlight and not hopAttemptedThisServer and now >= noServerRetryAt and (now - lastHopTry) >= Config.HopDelay then lastHopTry = now; task.spawn(function() HopToServer(targetName, false) end) end
			elseif Config.AutoHop and checkMissingSince then
				local remain = math.max(0, math.ceil(5 - (now - checkMissingSince)))
				if remain > 0 then SetTopBarText((isBoss and "Check boss " or "Check event ") .. tostring(remain) .. "s")
				elseif not hopInFlight and not hopAttemptedThisServer and now >= noServerRetryAt and (now - lastHopTry) >= Config.HopDelay then lastHopTry = now; task.spawn(function() HopToServer(targetName, false) end) end
			elseif Config.AutoFarmTarget and isBoss and not isBossAlive then SetTopBarText("Wait boss " .. targetName)
			elseif activeFightLabel then SetTopBarText(activeFightLabel)
			else SetTopBarText("tawxm") end
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	activeFightLabel = nil; questStatusLabel = nil
	if Config.AutoPullLever then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then TravelToSea("Sea 3"); return end
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoPullLever(dt)
	elseif Config.AutoYamaHop then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then TravelToSea("Sea 3"); return end
		if StepExitCursedShipIfNeeded(dt) then return end
		if not yamaRunning then RunAutoYamaLoop() end
	elseif Config.AutoTushitaHop then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then TravelToSea("Sea 3"); return end
		if StepExitCursedShipIfNeeded(dt) then return end
		if not tushitaRunning then RunAutoTushitaLoop() end
	elseif Config.AutoFarmTarget and IsBossTarget(Config.HopTarget) then
		local isCursedCaptain = string.lower(tostring(Config.HopTarget)):find("cursed captain", 1, true) ~= nil
		if not isCursedCaptain and StepExitCursedShipIfNeeded(dt) then return end
		EnsureWeaponEquipped()
		local bossPart, isBossAlive = FindLiveBoss(Config.HopTarget)
		if isBossAlive and IsModelAlive(bossPart) then lockedBossPart = bossPart; StepFollowTarget(lockedBossPart, "Fight Boss " .. tostring(Config.HopTarget), dt) else lockedBossPart = nil end
	elseif Config.AutoPirate and CanRunAutoPirate() then
		if StepExitCursedShipIfNeeded(dt) then return end
		EnsureWeaponEquipped()
		local count, raidPart, raidName = GetCastleRaidStatus()
		if count > 0 and IsModelAlive(raidPart) then StepFollowTarget(raidPart, "Fight " .. tostring(raidName or "Raid castle"), dt) end
	elseif Config.AutoBuyHakiColor and IsHakiColorTarget(Config.HopTarget) then
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoBuyHakiColor(dt)
	else
		lockedBossPart = nil; activeBuyLabel = nil
	end
	local okAtk, errAtk = pcall(function() FastAttack:Step() end)
	if not okAtk then warn("[tawxm] FastAttack err:", errAtk) end
end)
