local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local envStore = (type(getgenv) == "function" and getgenv()) or _G
envStore.__TAWXM_GEN__ = (tonumber(envStore.__TAWXM_GEN__) or 0) + 1
local MY_GEN = envStore.__TAWXM_GEN__
envStore.__TAWXM_HOPBOSS_ACTIVE_JOB__ = game.JobId
envStore.__TAWXM_RUNNING__ = true

local DEFAULT_AUTOLOAD_SCRIPT = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/tawxm/NgThanhTam/refs/heads/main/HopBoss.lua"))()'
local TOGGLE_BUTTON_TEXTURE = "rbxassetid://121360214592634"
local CONFIG_FILE_PATH = "tawxm_hopboss_config.json"
local FLUENT_URL = "https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"

local FOUR_HOURS = 4 * 3600
local CASTLE_POS = Vector3.new(-5060.4, 317.0, -3193.2)
local CASTLE_RADIUS = 1800
local CAKE_PRINCE_DOUGH_POS = Vector3.new(-2134.81, 70.46, -12400.38)
local CAKE_QUEEN_SLEIGH_DIST = 420
local CAKE_QUEEN_TWEEN_DIRECT_DIST = 260
local CAKE_QUEEN_CUTSCENE_WAIT = 12
local CURSED_SHIP_ENTER_POS = Vector3.new(-6501.80, 85.01, -123.81)
local CURSED_SHIP_EXIT_POS = Vector3.new(921.78, 125.54, 32843.11)
local BLUE_GEAR_MESH_ID = "10153114969"
local DEALER = Vector3.new(-16192.6, 11.1, 1741.5)
local BARISTA_COUSIN_POS = Vector3.new(-588.0, 7.6, 305.0)
local OUT_DIR = Vector3.new(-1, 0, 0)
local BOAT_FAR = 1500
local BOAT_MAX_FLY = 12
local WATER_SURFACE_Y = 0.0
local HOP_CHECK_SECONDS = 5
local NOTICE_TTL = 3.0

local CONG = {
	SeaToHydra   = Vector3.new(-5027.0, 317.0, -3206.7),
	HydraToSea   = Vector3.new(5650.9, 1015.7, -350.4),
	SeaToMansion = Vector3.new(-5060.4, 317.0, -3193.2),
	MansionToSea = Vector3.new(-12463.6, 376.8, -7566.1),
	SeaToTiki    = Vector3.new(-5096.1, 317.0, -3179.0),
	TikiToSea    = Vector3.new(-16798.4, 60.4, 290.1),
}

local YAMA_KATANA_POS = Vector3.new(5251.9, 18, 453.7)
local TUSHITA_DOOR_POS = Vector3.new(5148.0, 162.4, 910.5)
local TUSHITA_TORCHES = {
	Vector3.new(-10752, 417, -9366), Vector3.new(-11672, 334, -9474),
	Vector3.new(-12132, 521, -10655), Vector3.new(-13336, 486, -6985),
	Vector3.new(-13489, 332, -7925),
}

local ISLAND_CENTERS = {
	{ Name = "SeaCastle", Pos = Vector3.new(-5060.4, 317.0, -3193.2) },
	{ Name = "Tiki", Pos = Vector3.new(-16798.4, 60.4, 290.1) },
	{ Name = "Hydra", Pos = Vector3.new(5650.9, 1015.7, -350.4) },
	{ Name = "Mansion", Pos = Vector3.new(-12463.6, 376.8, -7566.1) },
	{ Name = "Port", Pos = Vector3.new(-289.0, 43.0, 5580.0) },
	{ Name = "SeaOfTreats", Pos = Vector3.new(-2095.0, 70.0, -12395.0) },
	{ Name = "Cafe", Pos = Vector3.new(-382.0, 73.0, 290.0) },
	{ Name = "Jungle", Pos = Vector3.new(-1249.0, 12.0, 342.0) },
}

local ISLAND_CENTER_BY_NAME = {}
for _, isl in ipairs(ISLAND_CENTERS) do
	ISLAND_CENTER_BY_NAME[isl.Name] = isl.Pos
end

local PORTAL_ROUTES = {
	["SeaCastle->Hydra"] = { Name = "SeaToHydra", DestIsland = "Hydra", Entrance = CONG.SeaToHydra, Dest = CONG.HydraToSea },
	["Hydra->SeaCastle"] = { Name = "HydraToSea", DestIsland = "SeaCastle", Entrance = CONG.HydraToSea, Dest = CONG.SeaToHydra },
	["SeaCastle->Mansion"] = { Name = "SeaToMansion", DestIsland = "Mansion", Entrance = CONG.SeaToMansion, Dest = CONG.MansionToSea },
	["Mansion->SeaCastle"] = { Name = "MansionToSea", DestIsland = "SeaCastle", Entrance = CONG.MansionToSea, Dest = CONG.SeaToMansion },
	["SeaCastle->Tiki"] = { Name = "SeaToTiki", DestIsland = "Tiki", Entrance = CONG.SeaToTiki, Dest = CONG.TikiToSea },
	["Tiki->SeaCastle"] = { Name = "TikiToSea", DestIsland = "SeaCastle", Entrance = CONG.TikiToSea, Dest = CONG.TikiToSea },
}

local HakiColorOptions = { "Pure Red", "Snow White", "Winter Sky" }
local TeamOptions = { "Marines", "Pirates" }

local Config = {
	AutoHop = false,
	HopTarget = "Dough King",
	ManualTarget = "Dough King",
	HopDelay = 4,
	HopSearchTimeout = 6,

	JoinTeam = "Marines",
	AutoFarmTarget = false,
	AutoPirate = false,
	TweenToMirage = false,
	AutoSailSea = false,
	SelectedHakiColor = "Snow White",
	AutoBuyHakiColor = false,
	AutoYamaHop = false,
	AutoTushitaHop = false,
	AutoPullLever = false,
	AutoLoadScript = true,

	WebhookUrl = "",
	WarnWhenKillBoss = false,

	FastAttack = true,
	DoubleDamage = false,
	WeaponType = "Melee",
	HoverHeight = 14,
	GlideSpeed = 170,
	Range = 185,
	MaxHits = 32,
	BurstInterval = 0.06,
	FruitInterval = 0.06,
	GunInterval = 0.12,
	GunReloadWait = 0.15,
	RescanInterval = 2.0,
	AutoEquipWhenFarming = true,
	DebugGun = false,
	UseIslandPortals = true,
	PortalMinDist = 1400,
	UseBoatForSeaEvent = false,
	WalkOnWater = false,

	EspPlayers = false,
	EspBosses = false,
	EspMirageGear = false,
}

-- Dọn chỉ các GUI của script cũ (không xóa Fluent mới vừa tạo)
pcall(function()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		for _, name in ipairs({ "TawxmTopBar", "TawxmESP", "AutoThuyen", "TawxmFallbackUI" }) do
			local old = pg:FindFirstChild(name)
			if old then old:Destroy() end
		end
	end
	if CoreGui then
		for _, name in ipairs({ "TawxmTopBar", "TawxmESP", "AutoThuyen", "TawxmFallbackUI" }) do
			local old = CoreGui:FindFirstChild(name)
			if old then old:Destroy() end
		end
	end
end)

local function CanFileIO()
	return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
end

local function SaveAllConfig()
	if not CanFileIO() then return false end
	local payload = {}
	for k, v in pairs(Config) do
		local tv = type(v)
		if tv == "boolean" or tv == "number" or tv == "string" then
			payload[k] = v
		end
	end
	local okEnc, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
	if not okEnc or type(encoded) ~= "string" then return false end
	return pcall(function() writefile(CONFIG_FILE_PATH, encoded) end)
end

local function LoadAllConfig()
	if not CanFileIO() then return false end
	local okExists, exists = pcall(isfile, CONFIG_FILE_PATH)
	if not okExists or not exists then return false end
	local okRead, raw = pcall(readfile, CONFIG_FILE_PATH)
	if not okRead or type(raw) ~= "string" or raw == "" then return false end
	local okDec, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
	if not okDec or type(decoded) ~= "table" then return false end
	for k, defaultVal in pairs(Config) do
		local v = decoded[k]
		if v ~= nil and type(v) == type(defaultVal) then
			Config[k] = v
		end
	end
	if Config.JoinTeam ~= "Pirates" and Config.JoinTeam ~= "Marines" then
		Config.JoinTeam = "Marines"
	end
	return true
end
pcall(LoadAllConfig)

local lastConfigSaveAt = 0
local function MarkConfigDirty(immediate)
	local now = os.clock()
	if immediate or (now - lastConfigSaveAt) >= 0.35 then
		lastConfigSaveAt = now
		pcall(SaveAllConfig)
	end
end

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
	"Pure Red", "Snow White", "Winter Sky", "FullMoon", "NearFullMoon",
	"Mirage", "Raid Castle", "Near4Hours",
}

local HakiColorTargets = { ["Pure Red"] = true, ["Snow White"] = true, ["Winter Sky"] = true }
local EventTargets = { ["FullMoon"] = true, ["NearFullMoon"] = true, ["Raid Castle"] = true, ["Near4Hours"] = true }
local IslandTargets = { ["Mirage"] = true }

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

local function HttpGetSafe(url)
	local headers = { ["User-Agent"] = "Mozilla/5.0" }
	for _, fn in ipairs({
		type(syn) == "table" and syn.request,
		type(http) == "table" and http.request,
		request,
		http_request,
	}) do
		if type(fn) == "function" then
			local ok, r = pcall(fn, { Url = url, Method = "GET", Headers = headers })
			if ok and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then
				return r.Body
			end
		end
	end
	local ok, raw = pcall(function() return game:HttpGet(url, true) end)
	if ok and type(raw) == "string" and raw ~= "" then return raw end
	local ok2, raw2 = pcall(function() return game:HttpGet(url) end)
	if ok2 and type(raw2) == "string" and raw2 ~= "" then return raw2 end
	return nil
end

local function SendDiscordWebhook(title, description, color)
	local url = tostring(Config.WebhookUrl or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if url == "" then return false, "Webhook URL empty" end
	local payload = {
		username = "tawxm Webhook",
		embeds = {
			{
				title = tostring(title or "Notification"),
				description = tostring(description or ""),
				color = tonumber(color) or 0x22C55E,
				timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
			},
		},
	}
	local okEnc, body = pcall(function() return HttpService:JSONEncode(payload) end)
	if not okEnc or type(body) ~= "string" then return false, "JSON encode failed" end
	local headers = { ["Content-Type"] = "application/json" }
	for _, fn in ipairs({
		type(syn) == "table" and syn.request,
		type(http) == "table" and http.request,
		request,
		http_request,
	}) do
		if type(fn) == "function" then
			local ok, res = pcall(fn, { Url = url, Method = "POST", Headers = headers, Body = body })
			if ok then
				local code = type(res) == "table" and (res.StatusCode or res.status_code) or 200
				if code >= 200 and code < 300 then return true, "OK" end
			end
		end
	end
	local okPost = pcall(function()
		HttpService:PostAsync(url, body, Enum.HttpContentType.ApplicationJson)
	end)
	if okPost then return true, "OK" end
	return false, "Request failed"
end

local reportedBossKills = {}
local function NotifyBossKilled(bossName)
	if not Config.WarnWhenKillBoss then return end
	local cleanName = tostring(bossName or "Boss")
	local key = cleanName .. "|" .. tostring(game.JobId)
	local now = os.clock()
	if reportedBossKills[key] and (now - reportedBossKills[key]) < 15 then return end
	reportedBossKills[key] = now
	task.spawn(function()
		local desc = string.format(
			"**Player:** %s\n**Boss:** %s\n**JobId:** `%s`",
			LocalPlayer.Name,
			cleanName,
			tostring(game.JobId)
		)
		SendDiscordWebhook("Boss Killed!", desc, 0xF59E0B)
	end)
end

local function GetCommF()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	return (commF and commF:IsA("RemoteFunction")) and commF or nil
end

local function InvokeCommF(...)
	local commF = GetCommF()
	if not commF then return nil end
	local args = table.pack(...)
	local ok, res = pcall(function() return commF:InvokeServer(table.unpack(args, 1, args.n)) end)
	return ok and res or nil
end

local function GetCommE()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commE = remotes and remotes:FindFirstChild("CommE")
	return (commE and commE:IsA("RemoteEvent")) and commE or nil
end

local lastTeamJoinAt = 0
local function JoinTeam(teamName)
	local wanted = (teamName == "Pirates") and "Pirates" or "Marines"
	if LocalPlayer.Team and LocalPlayer.Team.Name == wanted then return true end
	local now = os.clock()
	if (now - lastTeamJoinAt) < 2.0 then return false end
	lastTeamJoinAt = now
	pcall(function() InvokeCommF("SetTeam", wanted) end)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local choose = remotes and remotes:FindFirstChild("ChooseTeam")
	if choose and choose:IsA("RemoteFunction") then
		pcall(function() choose:InvokeServer(wanted) end)
	elseif choose and choose:IsA("RemoteEvent") then
		pcall(function() choose:FireServer(wanted) end)
	end
	return LocalPlayer.Team and LocalPlayer.Team.Name == wanted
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

local lastBusoToggle = 0
local function EnableArmamentHaki()
	local char = LocalPlayer.Character
	if not char or char:FindFirstChild("HasBuso") then return end
	local now = os.clock()
	if (now - lastBusoToggle) < 1.5 then return end
	lastBusoToggle = now
	InvokeCommF("Buso")
end

local queuedForCurrentTeleport = false
local function QueueScriptOnTeleportOnce(code)
	if queuedForCurrentTeleport or type(code) ~= "string" or code == "" then return end
	local q = (type(queue_on_teleport) == "function" and queue_on_teleport)
		or (type(syn) == "table" and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
		or (type(fluxus) == "table" and type(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
	if q then
		queuedForCurrentTeleport = true
		pcall(q, code)
	end
end

local function SyncAutoLoadQueue()
	if not Config.AutoLoadScript then return end
	QueueScriptOnTeleportOnce(DEFAULT_AUTOLOAD_SCRIPT)
end

LocalPlayer.OnTeleport:Connect(function(state)
	if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
		pcall(SaveAllConfig)
		envStore.__TAWXM_RUNNING__ = false
		SyncAutoLoadQueue()
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.8)
	JoinTeam(Config.JoinTeam)
	EnableArmamentHaki()
end)

local joinServerClock = os.clock()
local busy, hopInFlight, hopAttemptedThisServer, seaTravelAttempted = false, false, false, false
local tried, lastJobId, lastHopTry, hopGeneration = {}, nil, 0, 0
if type(game.JobId) == "string" and game.JobId ~= "" then tried[game.JobId] = true end
local checkMissingSince, noServerRetryAt, forceFreshNextHop = nil, 0, false
local activeFightLabel, activeBuyLabel, questStatusLabel = nil, nil, nil
local seaNoticeUntil, seaNoticeText, lastSeaTravelAt = 0, "", 0
local cakeDomainEntered, cakeDomainCooldownUntil, cakeQueenSleighCalled, cakeQueenCutsceneUntil = false, 0, false, 0
local hopNoticeText, hopNoticeUntil = nil, 0
local tushitaTriedJobs = {}

local SetTopBarText = function(_) end
local SetTopBarWorking = function(_) end
local UpdateServerStatusTab = function() end
local ToggleWindowUI = function() end
local UI_Toggles = {}

local function SetHopNotice(txt, dur)
	local s = tostring(txt or "")
	if s == "" then
		hopNoticeText, hopNoticeUntil = nil, 0
		return
	end
	hopNoticeText = s
	hopNoticeUntil = os.clock() + math.min(tonumber(dur) or NOTICE_TTL, NOTICE_TTL)
	SetTopBarText(hopNoticeText)
end

local function SetTopBarStatus(txt, _)
	local now = os.clock()
	if hopNoticeText and now < hopNoticeUntil then
		SetTopBarText(hopNoticeText)
		return
	end
	SetTopBarText(tostring(txt or "tawxm"))
end

local function SetToggleValue(key, val)
	Config[key] = val
	MarkConfigDirty(false)
	local t = UI_Toggles[key]
	if type(t) == "function" then
		pcall(t, val)
	elseif t and type(t.SetValue) == "function" then
		pcall(function() t:SetValue(val) end)
	end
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

local cachedChar, cachedHum, cachedHrp, cachedParts, lastPartCacheAt = nil, nil, nil, {}, 0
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

local waterWalkPart = nil
local function EnsureWaterWalkPart()
	if waterWalkPart and waterWalkPart.Parent == workspace then return waterWalkPart end
	local p = Instance.new("Part")
	p.Name = "TawxmWaterWalkPart"
	p.Size = Vector3.new(28, 1, 28)
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide = true
	p.Material = Enum.Material.SmoothPlastic
	p.Parent = workspace
	waterWalkPart = p
	return p
end

local function UpdateWaterWalk(pos, active)
	if not Config.WalkOnWater or not active then
		if waterWalkPart then waterWalkPart.Position = Vector3.new(0, -5000, 0) end
		return
	end
	local p = EnsureWaterWalkPart()
	local surfaceY = WATER_SURFACE_Y
	local _, _, hrp = GetCharState()
	if hrp then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { LocalPlayer.Character, p }
		local hit = workspace:Raycast(Vector3.new(pos.X, math.max(hrp.Position.Y, 60), pos.Z), Vector3.new(0, -140, 0), params)
		if hit and hit.Material == Enum.Material.Water then
			surfaceY = hit.Position.Y
		end
	end
	p.CFrame = CFrame.new(pos.X, surfaceY - 0.5, pos.Z)
end

task.spawn(function()
	while envStore.__TAWXM_GEN__ == MY_GEN do
		task.wait(0.08)
		if Config.WalkOnWater then
			local _, _, hrp = GetCharState()
			if hrp then UpdateWaterWalk(hrp.Position, true) end
		elseif waterWalkPart and waterWalkPart.Position.Y > -4000 then
			waterWalkPart.Position = Vector3.new(0, -5000, 0)
		end
	end
end)

local function FindMirageIsland()
	local map = workspace:FindFirstChild("Map")
	local locations = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
	local island = (map and map:FindFirstChild("MysticIsland")) or (locations and locations:FindFirstChild("Mirage Island"))
	if not island then return nil end
	local pivot = island:GetPivot()
	if not pivot or pivot.Position.Magnitude < 50 then return nil end
	return island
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
	if not force and (now - itemValuesCache.at) < 10 and next(itemValuesCache.data) ~= nil then return itemValuesCache.data, itemValuesCache.ok end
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

local function FindNearestIslandName(pos)
	local bestName, bestDist = nil, math.huge
	for _, isl in ipairs(ISLAND_CENTERS) do
		local d = (isl.Pos - pos).Magnitude
		if d < bestDist then bestDist = d; bestName = isl.Name end
	end
	return bestName, bestDist
end

local function FindPortalRoute(fromPos, targetPos)
	local fromIsland = FindNearestIslandName(fromPos)
	local toIsland, distToCenter = FindNearestIslandName(targetPos)
	if not fromIsland or not toIsland then return nil end

	local connectedIsland = toIsland
	if not PORTAL_ROUTES[fromIsland .. "->" .. connectedIsland] and not PORTAL_ROUTES[fromIsland .. "->SeaCastle"] then
		local bestLinked, bestLinkedDist = nil, math.huge
		for _, isl in ipairs(ISLAND_CENTERS) do
			if PORTAL_ROUTES[fromIsland .. "->" .. isl.Name] then
				local d = (isl.Pos - targetPos).Magnitude
				if d < bestLinkedDist then bestLinkedDist = d; bestLinked = isl.Name end
			end
		end
		if bestLinked and bestLinkedDist < (distToCenter or math.huge) + 1200 then
			connectedIsland = bestLinked
		end
	end

	if fromIsland == connectedIsland then return nil end
	local directKey = fromIsland .. "->" .. connectedIsland
	if PORTAL_ROUTES[directKey] then return PORTAL_ROUTES[directKey] end
	if connectedIsland == "SeaCastle" then return PORTAL_ROUTES[fromIsland .. "->SeaCastle"] end
	if fromIsland == "SeaCastle" then return PORTAL_ROUTES["SeaCastle->" .. connectedIsland] end
	return nil
end

local portalState = { lastUseAt = 0, holdUntil = 0, lastPos = nil, lastRouteName = nil, stuckCount = 0 }

local function TrySmartPortalTravel(targetPos, label, dt)
	if not Config.UseIslandPortals or not targetPos then return false end
	local _, _, hrp = GetCharState()
	if not hrp then return false end
	local now = os.clock()

	if now < portalState.holdUntil then
		local moved = portalState.lastPos and (hrp.Position - portalState.lastPos).Magnitude or 0
		if moved > 450 then
			portalState.holdUntil = 0; portalState.stuckCount = 0
			return false
		end
		SetNoClipCached()
		hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
		questStatusLabel = "Portal " .. tostring(portalState.lastRouteName or ""); SetTopBarStatus(questStatusLabel, 3)
		return true
	end

	local route = FindPortalRoute(hrp.Position, targetPos)
	if not route then return false end
	local curIsland = FindNearestIslandName(hrp.Position)
	if curIsland == route.DestIsland and (hrp.Position - targetPos).Magnitude < Config.PortalMinDist then return false end
	if (route.Dest - targetPos).Magnitude + 500 >= (hrp.Position - targetPos).Magnitude and curIsland ~= "SeaCastle" then return false end

	local distToPortal = (hrp.Position - route.Entrance).Magnitude
	if distToPortal > 16 then
		local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
		questStatusLabel = "Portal -> " .. tostring(route.DestIsland or "Island"); SetTopBarStatus(questStatusLabel, 3)
		SetNoClipCached()
		hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
		local delta = route.Entrance - hrp.Position
		local nextPos = distToPortal > (Config.GlideSpeed * realDt) and (hrp.Position + delta.Unit * Config.GlideSpeed * realDt) or route.Entrance
		hrp.CFrame = CFrame.lookAt(nextPos, route.Entrance)
		return true
	end

	if (now - portalState.lastUseAt) >= 2.2 then
		portalState.lastUseAt = now; portalState.lastPos = hrp.Position; portalState.lastRouteName = route.Name
		portalState.holdUntil = now + 2.2
		InvokeCommF("requestEntrance", route.Entrance)
		portalState.stuckCount += 1
		if portalState.stuckCount >= 3 then
			portalState.stuckCount = 0; portalState.holdUntil = 0; return false
		end
	end
	questStatusLabel = "Portal -> " .. tostring(route.DestIsland or "Island"); SetTopBarStatus(questStatusLabel, 3)
	return true
end

local boatState = {
	lastAngle = 0, dropped = {}, loopRunning = false,
	throttle = 0, steer = 0, activeOverride = false,
}

local function HookBoatInputOnce()
	local ok, Input = pcall(function()
		return require(ReplicatedStorage.Controllers.BoatController.Input)
	end)
	if not ok or type(Input) ~= "table" or type(Input.sampleAxes) ~= "function" then return nil end
	if not envStore.__TAWXM_ORIG_SAMPLE_AXES__ then
		envStore.__TAWXM_ORIG_SAMPLE_AXES__ = Input.sampleAxes
	end
	local orig = envStore.__TAWXM_ORIG_SAMPLE_AXES__
	Input.sampleAxes = function(...)
		if boatState.activeOverride and envStore.__TAWXM_RUNNING__ then
			return boatState.throttle, boatState.steer
		end
		return orig(...)
	end
	return Input
end

local function RestoreBoatInput()
	boatState.activeOverride = false
	boatState.throttle, boatState.steer = 0, 0
	local orig = envStore.__TAWXM_ORIG_SAMPLE_AXES__
	if orig then
		pcall(function()
			local Input = require(ReplicatedStorage.Controllers.BoatController.Input)
			if Input then Input.sampleAxes = orig end
		end)
	end
end

local function FindOwnedBoat()
	local boatsFolder = workspace:FindFirstChild("Boats")
	if not boatsFolder then return nil end
	local _, _, hrp = GetCharState()
	local function checkList(preferFresh)
		for _, b in ipairs(boatsFolder:GetChildren()) do
			local owner = b:FindFirstChild("Owner")
			local seat = b:FindFirstChild("VehicleSeat") or b:FindFirstChildWhichIsA("VehicleSeat", true)
			if owner and seat and tostring(owner.Value) == LocalPlayer.Name then
				if preferFresh and boatState.dropped[b] then
				elseif not hrp or (seat.Position - hrp.Position).Magnitude <= BOAT_FAR then
					return b
				end
			end
		end
		return nil
	end
	return checkList(true) or checkList(false)
end

local function FlyToPosSimple(goal, maxSeconds)
	local deadline = maxSeconds and (os.clock() + maxSeconds) or nil
	while envStore.__TAWXM_GEN__ == MY_GEN and (Config.AutoSailSea or Config.UseBoatForSeaEvent) do
		if deadline and os.clock() > deadline then return false end
		local dt = RunService.Heartbeat:Wait()
		local _, _, hrp = GetCharState()
		if not hrp then return false end
		local goalPos = (typeof(goal) == "Instance" and goal.Position or goal) + Vector3.new(0, 3, 0)
		local d = goalPos - hrp.Position
		if d.Magnitude < 5 then return true end
		SetNoClipCached()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = CFrame.new(hrp.Position + d.Unit * math.min(d.Magnitude, math.max(Config.GlideSpeed, 170) * dt))
	end
	return false
end

local function CollectSeaEventThreats(cf)
	local threats = {}
	for _, name in ipairs({ "SeaBeasts", "Enemies", "SeaEvents" }) do
		local folder = workspace:FindFirstChild(name)
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				if m:IsA("Model") then
					local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
					local pos = root and root.Position or m:GetPivot().Position
					local rel = (pos - cf.Position) * Vector3.new(1, 0, 1)
					local dist = rel.Magnitude
					if dist > 2 and dist < 950 then
						local lname = string.lower(m.Name)
						local isHeavy = lname:find("terror", 1, true) or lname:find("levi", 1, true) or lname:find("piranha", 1, true) or name == "SeaBeasts"
						table.insert(threats, { rel = rel, dist = dist, weight = isHeavy and 2.4 or 1.3 })
					end
				end
			end
		end
	end
	return threats
end

local function SteerBoatSmart(boat, cf, goal)
	local flatFwd = cf.LookVector * Vector3.new(1, 0, 1)
	if flatFwd.Magnitude < 0.01 then flatFwd = OUT_DIR end
	local fwd = flatFwd.Unit
	local flatWant = (goal - cf.Position) * Vector3.new(1, 0, 1)
	local want = flatWant.Magnitude > 0.01 and flatWant.Unit or fwd

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { boat, LocalPlayer.Character, waterWalkPart }
	params.IgnoreWater = true
	params.RespectCanCollide = true

	local threats = CollectSeaEventThreats(cf)
	local scanDist = 680
	local best, bestScore, bestClear = 0, -math.huge, 0

	for angle = -135, 135, 15 do
		local dir = CFrame.Angles(0, math.rad(angle), 0):VectorToWorldSpace(fwd)
		local side = Vector3.new(-dir.Z, 0, dir.X) * 28
		local clear = scanDist
		for _, offset in ipairs({ -1.2, -0.6, 0, 0.6, 1.2 }) do
			local hitLow = workspace:Raycast(cf.Position + side * offset + Vector3.new(0, 4.5, 0), dir * scanDist, params)
			if hitLow then clear = math.min(clear, hitLow.Distance) end
			local hitHigh = workspace:Raycast(cf.Position + side * offset + Vector3.new(0, 18, 0), dir * scanDist, params)
			if hitHigh then clear = math.min(clear, hitHigh.Distance) end
		end
		local penalty = 0
		for _, t in ipairs(threats) do
			local toward = dir:Dot(t.rel.Unit)
			if toward > 0.35 then
				penalty += toward * ((950 - t.dist) / 170) * t.weight
			end
		end
		local score = (clear / scanDist) * 2.4 + dir:Dot(want) * 1.35 - math.abs(angle - boatState.lastAngle) / 340 - penalty
		if clear < 110 then score -= 5.5
		elseif clear < 200 then score -= 2.5 end
		if score > bestScore then best, bestScore, bestClear = angle, score, clear end
	end

	boatState.lastAngle = best
	return math.clamp(-best / 42, -1, 1), bestClear, #threats > 0
end

local function RunBoatLoop()
	if boatState.loopRunning then return end
	boatState.loopRunning = true
	local Input = HookBoatInputOnce()
	boatState.activeOverride = true
	boatState.throttle, boatState.steer = 0, 0

	local boat, lastPos, lastCheck, reverseUntil = nil, nil, 0, 0
	local ok, err = pcall(function()
		while envStore.__TAWXM_GEN__ == MY_GEN and (Config.AutoSailSea or (Config.UseBoatForSeaEvent and Config.TweenToMirage)) do
			local nearMirage = false
			if Config.TweenToMirage then
				local isl = FindMirageIsland()
				local _, _, hrp = GetCharState()
				if isl and hrp and (isl:GetPivot().Position - hrp.Position).Magnitude <= 950 then
					nearMirage = true
					boatState.throttle, boatState.steer = 0, 0
					task.wait(0.5)
				end
			end

			if not nearMirage then
				if not boat or not boat.Parent or not boat:FindFirstChild("VehicleSeat") then
					boat = FindOwnedBoat()
					local _, _, hrp = GetCharState()
					if boat and hrp and (boat.VehicleSeat.Position - hrp.Position).Magnitude > BOAT_FAR then
						boatState.dropped[boat] = true
						boat = nil
					end
					if not boat then
						questStatusLabel = "Fly To Boat Dealer"; SetTopBarStatus(questStatusLabel, 3)
						if FlyToPosSimple(DEALER) then
							questStatusLabel = "Buy Sleigh"; SetTopBarStatus(questStatusLabel, 3)
							InvokeCommF("BuyBoat", "Sleigh")
							for _ = 1, 20 do
								task.wait(0.5)
								boat = FindOwnedBoat()
								if boat then break end
							end
						end
						if not boat then task.wait(2) end
					end
					lastPos = nil
				end

				if boat and boat.Parent and boat:FindFirstChild("VehicleSeat") then
					local seat = boat.VehicleSeat
					local _, hum, hrp = GetCharState()
					if not hrp or not hum then
						boatState.throttle, boatState.steer = 0, 0
						task.wait(1)
					elseif seat:GetAttribute("ServerSeatOccupant") ~= LocalPlayer.UserId then
						boatState.throttle, boatState.steer = 0, 0
						lastPos = nil
						if (seat.Position - hrp.Position).Magnitude > BOAT_FAR then
							boatState.dropped[boat] = true
							boat = nil
						else
							questStatusLabel = "Sit Helm"; SetTopBarStatus(questStatusLabel, 3)
							if FlyToPosSimple(seat.Position, BOAT_MAX_FLY) then
								local net = ReplicatedStorage:FindFirstChild("Modules")
								net = net and net:FindFirstChild("Net")
								local sr = net and net:FindFirstChild("RE/ServerSeat")
								if sr then pcall(function() sr:FireServer("Sit", seat) end) end
								pcall(function() seat:Sit(hum) end)
								task.wait(1.5)
							else
								boatState.dropped[boat] = true
								boat = nil
							end
						end
					else
						local goal = seat.Position + OUT_DIR * 3000
						if Config.TweenToMirage then
							local isl = FindMirageIsland()
							if isl then goal = isl:GetPivot().Position end
						end
						local turn, clear, hasThreat = SteerBoatSmart(boat, seat.CFrame, goal)
						local now = os.clock()
						if not lastPos then lastPos, lastCheck = seat.Position, now end
						if now - lastCheck > 4 then
							if (seat.Position - lastPos).Magnitude < 20 then reverseUntil = now + 3 end
							lastPos, lastCheck = seat.Position, now
						end
						if now < reverseUntil or clear < 65 then
							boatState.throttle, boatState.steer = -1, -turn
							questStatusLabel = "Avoid Rock / Reverse"
						else
							boatState.throttle, boatState.steer = 1, turn
							questStatusLabel = hasThreat and "Avoid Sea Event" or "Sailing Sea (Sleigh)"
						end
						SetTopBarStatus(questStatusLabel, 3)
						task.wait(0.15)
					end
				end
			end
		end
	end)

	RestoreBoatInput()
	if Input and envStore.__TAWXM_ORIG_SAMPLE_AXES__ then
		pcall(function() Input.sampleAxes = envStore.__TAWXM_ORIG_SAMPLE_AXES__ end)
	end
	if not ok then warn("[tawxm boat]", err) end
	boatState.loopRunning = false
end

local function SyncBoatLoop()
	if (Config.AutoSailSea or (Config.UseBoatForSeaEvent and Config.TweenToMirage)) and not boatState.loopRunning then
		task.spawn(RunBoatLoop)
	elseif not Config.AutoSailSea and not (Config.UseBoatForSeaEvent and Config.TweenToMirage) then
		RestoreBoatInput()
	end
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
			questStatusLabel = "TP 1x -> " .. bossName; SetTopBarStatus(questStatusLabel, 3); return true
		end
		return false
	end
	if bossName == "Cake Queen" then
		if not bossAlive or not targetPos then cakeQueenSleighCalled = false; cakeQueenCutsceneUntil = 0; return false end
		local distToBoss = (hrp.Position - targetPos).Magnitude
		if distToBoss <= CAKE_QUEEN_SLEIGH_DIST or distToBoss <= CAKE_QUEEN_TWEEN_DIRECT_DIST then
			cakeQueenSleighCalled = false; cakeQueenCutsceneUntil = 0; return false
		end
		if cakeQueenSleighCalled and (now < cakeQueenCutsceneUntil or IsCutsceneActive()) then
			questStatusLabel = "Cutscene " .. tostring(math.max(0, math.ceil(cakeQueenCutsceneUntil - now))) .. "s"
			SetTopBarStatus(questStatusLabel, 3); return true
		end
		if not cakeQueenSleighCalled and not IsCutsceneActive() then
			cakeQueenSleighCalled = true; cakeQueenCutsceneUntil = now + CAKE_QUEEN_CUTSCENE_WAIT
			questStatusLabel = "Wait " .. CAKE_QUEEN_CUTSCENE_WAIT .. "s"; SetTopBarStatus(questStatusLabel, 3); return true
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
	local mins = Lighting:GetMinutesAfterMidnight()
	if type(mins) == "number" and mins >= 0 then
		local map = { [0] = 0, [1] = 25, [2] = 50, [3] = 75 }
		return map[math.floor((mins / 1440) * 4) % 4] or 0
	end
	return 0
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

local function IsPlayerOnMirageIsland(island)
	if not island then return false end
	local _, _, hrp = GetCharState()
	if not hrp then return false end
	return (hrp.Position - island:GetPivot().Position).Magnitude <= 950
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
	local res = InvokeCommF("CheckTempleDoor")
	if res ~= nil then leverState.pulled = (res == true) end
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
			cam.CameraType = Enum.CameraType.Custom; cam.CFrame = CFrame.lookAt(eye, eye + moonDir.Unit * 500)
		end
	end
end

local function GetServerUptimeSec()
	local d = tonumber(workspace.DistributedGameTime) or 0
	if d > 1 then return math.floor(d) end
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

-- Top HUD Pill + Toggle Button
local TopHudLabel = nil
local UpdatePillWidthByText = function(_) end
do
	local parentGui = LocalPlayer:WaitForChild("PlayerGui", 10) or CoreGui
	local sg = Instance.new("ScreenGui")
	sg.Name = "TawxmTopBar"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 999
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; sg.Parent = parentGui

	local toggleBtn = Instance.new("ImageButton")
	toggleBtn.Name = "TawxmToggleBtn"
	toggleBtn.AnchorPoint = Vector2.new(0, 0.5)
	toggleBtn.Position = UDim2.new(0, 8, 0.5, 0)
	toggleBtn.Size = UDim2.fromOffset(44, 44)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(8, 20, 36)
	toggleBtn.AutoButtonColor = false
	toggleBtn.ScaleType = Enum.ScaleType.Crop
	toggleBtn.Active = true
	toggleBtn.ZIndex = 5
	toggleBtn.Image = TOGGLE_BUTTON_TEXTURE
	toggleBtn.Parent = sg
	Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)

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

	local btnStroke = Instance.new("UIStroke")
	btnStroke.Thickness = 2.0
	btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	btnStroke.Color = Color3.fromRGB(255, 255, 255)
	btnStroke.Parent = toggleBtn
	local borderGrad = Instance.new("UIGradient")
	borderGrad.Color = idleGrad
	borderGrad.Parent = btnStroke

	local frame = Instance.new("Frame")
	frame.Name = "Pill"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 6)
	frame.Size = UDim2.fromOffset(170, 36)
	frame.ClipsDescendants = true
	frame.BackgroundColor3 = Color3.fromRGB(10, 18, 30)
	frame.BackgroundTransparency = 0.06
	frame.Parent = sg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

	local pillPadding = Instance.new("UIPadding")
	pillPadding.PaddingLeft = UDim.new(0, 12)
	pillPadding.PaddingRight = UDim.new(0, 14)
	pillPadding.Parent = frame

	local pillLayout = Instance.new("UIListLayout")
	pillLayout.FillDirection = Enum.FillDirection.Horizontal
	pillLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	pillLayout.Padding = UDim.new(0, 8)
	pillLayout.Parent = frame

	local pillStroke = Instance.new("UIStroke")
	pillStroke.Thickness = 2.0
	pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	pillStroke.Color = Color3.fromRGB(255, 255, 255)
	pillStroke.Parent = frame
	local pillGrad = Instance.new("UIGradient")
	pillGrad.Color = idleGrad
	pillGrad.Parent = pillStroke

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(9, 9)
	dot.BackgroundColor3 = Color3.fromRGB(120, 125, 135)
	dot.BorderSizePixel = 0
	dot.Parent = frame
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromOffset(120, 28)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ClipsDescendants = true
	lbl.TextColor3 = Color3.fromRGB(224, 242, 254)
	lbl.Text = "tawxm"
	lbl.Parent = frame
	TopHudLabel = lbl

	local pillTweenInfo = TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local activeFrameTween, activeLabelTween = nil, nil
	local lastTargetW = -1

	UpdatePillWidthByText = function(txt)
		local s = tostring(txt or "tawxm")
		local ok, bounds = pcall(function()
			return TextService:GetTextSize(s, lbl.TextSize, lbl.Font, Vector2.new(2000, 36))
		end)
		local textW = (ok and bounds and bounds.X) or (#s * 8)
		local vpW = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X) or 1280
		local maxTextW = math.max(160, vpW - 120)
		local clampedTextW = math.clamp(math.ceil(textW) + 14, 72, maxTextW)
		if clampedTextW == lastTargetW then return end
		lastTargetW = clampedTextW
		if activeFrameTween then activeFrameTween:Cancel() end
		if activeLabelTween then activeLabelTween:Cancel() end
		activeLabelTween = TweenService:Create(lbl, pillTweenInfo, { Size = UDim2.fromOffset(clampedTextW, 28) })
		activeFrameTween = TweenService:Create(frame, pillTweenInfo, { Size = UDim2.fromOffset(clampedTextW + 52, 36) })
		activeLabelTween:Play()
		activeFrameTween:Play()
	end
	UpdatePillWidthByText("tawxm")

	local activeInput, dragStartPos, btnStartPos, isDragging = nil, Vector2.zero, UDim2.new(), false
	toggleBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeInput = input; dragStartPos = input.Position
			btnStartPos = toggleBtn.Position; isDragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if activeInput and input == activeInput then
			local delta = input.Position - dragStartPos
			if not isDragging and delta.Magnitude >= 5 then isDragging = true; btnStroke.Thickness = 2.6 end
			if isDragging then
				toggleBtn.Position = UDim2.new(btnStartPos.X.Scale, btnStartPos.X.Offset + delta.X, btnStartPos.Y.Scale, btnStartPos.Y.Offset + delta.Y)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if activeInput and input == activeInput then
			local wasDragging = isDragging
			activeInput = nil; isDragging = false; btnStroke.Thickness = 2.0
			if not wasDragging then pcall(ToggleWindowUI) end
		end
	end)

	local isWorkingState = false
	task.spawn(function()
		local rot = 0
		while sg.Parent and envStore.__TAWXM_GEN__ == MY_GEN do
			rot = (rot + (isWorkingState and 11 or 5)) % 360
			borderGrad.Rotation = rot
			pillGrad.Rotation = (rot + 180) % 360
			task.wait(0.03)
		end
	end)

	SetTopBarWorking = function(working)
		isWorkingState = working == true
		dot.BackgroundColor3 = isWorkingState and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(120, 125, 135)
		pillGrad.Color = isWorkingState and workingGrad or idleGrad
		lbl.TextColor3 = isWorkingState and Color3.fromRGB(254, 249, 195) or Color3.fromRGB(224, 242, 254)
	end
end

SetTopBarText = function(txt)
	local s = tostring(txt or "tawxm")
	if TopHudLabel then TopHudLabel.Text = s end
	UpdatePillWidthByText(s)
end

local function IsFarmingActive()
	return Config.AutoFarmTarget or Config.AutoPirate or Config.TweenToMirage or Config.AutoSailSea or Config.AutoYamaHop or Config.AutoTushitaHop or Config.AutoPullLever
end

local AttackConfig = {
	Enabled = Config.FastAttack, WeaponType = Config.WeaponType, AutoEquipWhenFarming = Config.AutoEquipWhenFarming,
	IsFarmingGetter = IsFarmingActive, BurstInterval = Config.BurstInterval, FruitInterval = Config.FruitInterval,
	GunInterval = Config.GunInterval, GunReloadWait = Config.GunReloadWait, Range = Config.Range, MaxHits = Config.MaxHits,
	RescanRemotesEvery = Config.RescanInterval, DebugGun = Config.DebugGun,
}

local AttackEngine = {}
do
	local registerAttackRemotes, registerHitRemotes, gunRemotes = {}, {}, {}
	local lastScanAt, lastAttackAt, lastFruitAt, lastGunAt = 0, 0, 0, 0
	local gunReloadUntil = 0
	local connHeartbeat = nil
	local hitSeq = 0

	function AttackEngine.ClassifyTool(tool)
		if not tool or not tool:IsA("Tool") then return "Other" end
		local tip = string.lower(tostring(tool.ToolTip or ""))
		local name = string.lower(tostring(tool.Name or ""))
		if tip == "blox fruit" or tip:find("fruit", 1, true) then return "Fruit" end
		if tip == "sword" or tip:find("sword", 1, true) then return "Sword" end
		if tip == "gun" or tip:find("gun", 1, true) then return "Gun" end
		if tip == "melee" or tip:find("melee", 1, true) then return "Melee" end
		if name:find("gun", 1, true) or name:find("rifle", 1, true) or name:find("guitar", 1, true) then return "Gun" end
		if name:find("fruit", 1, true) or name:find("dough", 1, true) or name:find("kitsune", 1, true) then return "Fruit" end
		if name:find("sword", 1, true) or name:find("yama", 1, true) or name:find("tushita", 1, true) or name:find("cdk", 1, true) then return "Sword" end
		if name:find("combat", 1, true) or name:find("godhuman", 1, true) or name:find("sanguine", 1, true) then return "Melee" end
		return "Other"
	end

	function AttackEngine.AutoEquip()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not char or not hum or hum.Health <= 0 then return nil end
		local current = char:FindFirstChildOfClass("Tool")
		if current and AttackEngine.ClassifyTool(current) == AttackConfig.WeaponType then return current end
		local bp = GetBackpack()
		if bp then
			for _, item in ipairs(bp:GetChildren()) do
				if item:IsA("Tool") and AttackEngine.ClassifyTool(item) == AttackConfig.WeaponType then
					pcall(function() hum:EquipTool(item) end)
					return item
				end
			end
		end
		return current
	end

	local function FindLeftClickRemote(tool)
		if not tool then return nil end
		local direct = tool:FindFirstChild("LeftClickRemote")
		if direct and direct:IsA("RemoteEvent") then return direct end
		for _, d in ipairs(tool:GetDescendants()) do
			if d:IsA("RemoteEvent") and string.lower(d.Name):find("leftclick", 1, true) then return d end
		end
		return nil
	end

	local function CollectRemotesFrom(root)
		if not root then return end
		for _, obj in ipairs(root:GetDescendants()) do
			if obj:IsA("RemoteEvent") or obj:IsA("UnreliableRemoteEvent") then
				local n = string.lower(obj.Name)
				if n:find("registerattack", 1, true) then table.insert(registerAttackRemotes, obj)
				elseif n:find("registerhit", 1, true) then table.insert(registerHitRemotes, obj)
				elseif n:find("shootgun", 1, true) then table.insert(gunRemotes, obj) end
			end
		end
	end

	function AttackEngine.ScanRemotes(force)
		local now = os.clock()
		if not force and (now - lastScanAt) < math.max(2, AttackConfig.RescanRemotesEvery or 2) then return end
		lastScanAt = now
		table.clear(registerAttackRemotes); table.clear(registerHitRemotes); table.clear(gunRemotes)
		local net = ReplicatedStorage:FindFirstChild("Modules")
		net = net and net:FindFirstChild("Net")
		CollectRemotesFrom(net); CollectRemotesFrom(ReplicatedStorage:FindFirstChild("Remotes"))
	end

	local function CollectTargets(originPos)
		local models, parts = {}, {}
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return models, parts end
		local r2 = (AttackConfig.Range or 185) ^ 2
		for _, mob in ipairs(enemies:GetChildren()) do
			if mob:IsA("Model") then
				local humM, hrpM = mob:FindFirstChildOfClass("Humanoid"), GetHRP(mob)
				if humM and hrpM and humM.Health > 0 then
					local d = hrpM.Position - originPos
					if (d.X * d.X + d.Y * d.Y + d.Z * d.Z) <= r2 then
						table.insert(models, mob); table.insert(parts, hrpM)
						if #parts >= (AttackConfig.MaxHits or 32) then break end
					end
				end
			end
		end
		return models, parts
	end

	local function FireCombatBurst(tool, target, models, parts, dir)
		hitSeq += 1
		local lc = FindLeftClickRemote(tool)
		if lc then pcall(function() lc:FireServer(dir, hitSeq) end) end
		pcall(function() tool:Activate() end)
		for _, r in ipairs(registerAttackRemotes) do if r and r.Parent then pcall(function() r:FireServer(0) end) end end
		if target and #parts > 0 then
			local extra = {}
			for i = 2, #parts do table.insert(extra, { models[i], parts[i] }) end
			for _, r in ipairs(registerHitRemotes) do if r and r.Parent then pcall(function() r:FireServer(target, extra) end) end end
		end
	end

	function AttackEngine.AttackModel(targetModel, targetRoot, rangeOverride)
		local char, hum, hrp = GetCharState()
		if not char or not hum or not hrp or not targetRoot or not targetRoot.Parent then return end
		if (targetRoot.Position - hrp.Position).Magnitude > (rangeOverride or AttackConfig.Range or 185) then return end
		hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(targetRoot.Position.X, hrp.Position.Y, targetRoot.Position.Z))
		local tool = char:FindFirstChildOfClass("Tool") or AttackEngine.AutoEquip()
		if not tool then return end
		local now = os.clock()
		if (now - lastAttackAt) < math.max(0.05, AttackConfig.BurstInterval or 0.06) then return end
		lastAttackAt = now
		AttackEngine.ScanRemotes(false)
		local models, parts = CollectTargets(hrp.Position)
		if #parts == 0 then table.insert(models, targetModel); table.insert(parts, targetRoot) end
		local dir = (targetRoot.Position - hrp.Position).Magnitude > 0.001 and (targetRoot.Position - hrp.Position).Unit or hrp.CFrame.LookVector
		FireCombatBurst(tool, targetRoot, models, parts, dir)
	end

	function AttackEngine.Step()
		if not AttackConfig.Enabled then return end
		local char, hum, hrp = GetCharState()
		if not char or not hum or not hrp then return end
		local isFarming = AttackConfig.IsFarmingGetter and AttackConfig.IsFarmingGetter() or false
		local tool = (isFarming and AttackConfig.AutoEquipWhenFarming) and AttackEngine.AutoEquip() or char:FindFirstChildOfClass("Tool")
		if not tool then return end
		local kind = AttackEngine.ClassifyTool(tool)
		local models, parts = CollectTargets(hrp.Position)
		if #parts == 0 then return end
		local now = os.clock()
		local target = parts[1]
		local dir = (target.Position - hrp.Position).Magnitude > 0.001 and (target.Position - hrp.Position).Unit or hrp.CFrame.LookVector
		AttackEngine.ScanRemotes(false)
		if kind == "Fruit" then
			if (now - lastFruitAt) < math.max(0.05, AttackConfig.FruitInterval or 0.06) then return end
			lastFruitAt = now
			hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(target.Position.X, hrp.Position.Y, target.Position.Z))
			FireCombatBurst(tool, target, models, parts, dir)
			return
		end
		if kind == "Gun" then
			if now < gunReloadUntil or (now - lastGunAt) < math.max(0.10, AttackConfig.GunInterval or 0.12) then return end
			lastGunAt = now
			for _, r in ipairs(gunRemotes) do if r and r.Parent then pcall(function() r:FireServer(target.Position, parts) end) end end
			pcall(function() tool:Activate() end); return
		end
		if (now - lastAttackAt) < math.max(0.05, AttackConfig.BurstInterval or 0.06) then return end
		lastAttackAt = now; FireCombatBurst(tool, target, models, parts, dir)
	end

	function AttackEngine.Start()
		AttackEngine.Stop(); AttackEngine.ScanRemotes(true)
		connHeartbeat = RunService.Heartbeat:Connect(function() if AttackConfig.Enabled then pcall(AttackEngine.Step) end end)
	end
	function AttackEngine.Stop() if connHeartbeat then connHeartbeat:Disconnect(); connHeartbeat = nil end end
end

local function SyncAttackEngineConfig()
	AttackConfig.Enabled = Config.FastAttack == true; AttackConfig.WeaponType = Config.WeaponType
	AttackConfig.AutoEquipWhenFarming = Config.AutoEquipWhenFarming == true
	AttackConfig.BurstInterval = Config.BurstInterval; AttackConfig.FruitInterval = Config.FruitInterval
	AttackConfig.GunInterval = Config.GunInterval; AttackConfig.GunReloadWait = Config.GunReloadWait
	AttackConfig.Range = Config.Range; AttackConfig.MaxHits = Config.MaxHits
	AttackConfig.RescanRemotesEvery = Config.RescanInterval; AttackConfig.DebugGun = Config.DebugGun == true
end
SyncAttackEngineConfig(); AttackEngine.Start()

local lockedBossPart = nil
local trackedBossModels = {}
local function IsBossTarget(name) return BossTargets[name] == true end
local function IsHakiColorTarget(name) return HakiColorTargets[name] == true end
local function IsEventTarget(name) return EventTargets[name] == true end
local function IsIslandTarget(name) return IslandTargets[name] == true end

local lastCakeSpawnerCheck = 0
local cachedCakeSpawnerText = "Checking..."
local function GetCakePrinceSpawnerStatus()
	local now = os.clock()
	if (now - lastCakeSpawnerCheck) < 2.5 and cachedCakeSpawnerText ~= "Checking..." then
		return cachedCakeSpawnerText
	end
	lastCakeSpawnerCheck = now
	local kq = InvokeCommF("CakePrinceSpawner")
	if kq ~= nil then
		local conLai = tonumber(tostring(kq):match("%d+"))
		cachedCakeSpawnerText = conLai and (tostring(conLai) .. " mobs left") or tostring(kq)
	end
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
		end
		local hum = boss and boss:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			local hrp = GetHRP(boss)
			if hrp then return hrp, true, boss end
		end
	end
	return nil, false, nil
end

local function HookBossDeathWatcher(model, bossName)
	if not model or not model:IsA("Model") or trackedBossModels[model] then return end
	trackedBossModels[model] = true
	local hum = model:FindFirstChildOfClass("Humanoid")
	local fired = false
	local wasAlive = hum and hum.Health > 0 or false
	local function trigger()
		if fired then return end
		fired = true
		NotifyBossKilled(bossName or model.Name)
	end
	if hum then
		hum.Died:Connect(trigger)
		hum:GetPropertyChangedSignal("Health"):Connect(function()
			if wasAlive and hum.Health <= 0 then trigger() end
		end)
	end
	model.AncestryChanged:Connect(function(_, parent)
		if not parent then
			if wasAlive and (not hum or hum.Health <= 0) then trigger() end
			trackedBossModels[model] = nil
		end
	end)
end

task.spawn(function()
	while envStore.__TAWXM_GEN__ == MY_GEN do
		local enemies = workspace:FindFirstChild("Enemies")
		if enemies then
			for _, b in ipairs(BossList) do
				local _, alive, model = FindLiveBoss(b.Name)
				if alive and model then HookBossDeathWatcher(model, b.Name) end
			end
		end
		task.wait(1.0)
	end
end)

local function IsModelAlive(part)
	if not IsAlive(part) or not part:IsA("BasePart") then return false end
	local model = part:FindFirstAncestorOfClass("Model")
	local hum = model and model:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function FindBaristaCousin()
	for _, name in ipairs({ "Barista Cousin", "Barista" }) do
		for _, loc in ipairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs"), workspace }) do
			local npc = loc and loc:FindFirstChild(name, true)
			if npc and (npc:IsA("Model") or npc:IsA("BasePart")) then
				local pos = npc:GetPivot().Position
				if typeof(pos) == "Vector3" and pos.Magnitude > 5 then return name, pos end
			end
		end
	end
	return "Barista Cousin", BARISTA_COUSIN_POS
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

local function LearnHakiColorViaCommE(colorName)
	local commE = GetCommE()
	local okAny = false
	if commE then
		for _, p in ipairs({
			{ "ColorChange", colorName }, { "BuyHakiColor", colorName },
			{ "ColorsDealer", colorName }, { "AuraColor", colorName }, { "HakiColor", colorName },
		}) do
			if pcall(function() commE:FireServer(table.unpack(p)) end) then okAny = true end
		end
	end
	if InvokeCommF("ColorsDealer", "2") == true then okAny = true end
	return okAny
end

local lastBuyInvoke, lastDealerCheck = 0, 0
local boughtHakiSession = {}
local hakiRunning = false

local function StepGlideToPos(pos, label, dt, fallbackIslandCenter)
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return false end
	local goalPos = pos
	if fallbackIslandCenter then
		local islName = FindNearestIslandName(pos)
		local center = islName and ISLAND_CENTER_BY_NAME[islName]
		if center and (hrp.Position - pos).Magnitude > 900 then goalPos = center end
	end
	if TrySmartPortalTravel(goalPos, label, dt) then return false end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	questStatusLabel = tostring(label or "Moving"); SetTopBarStatus(questStatusLabel, 3)
	local targetPos = goalPos + Vector3.new(0, 3, 0)
	local delta = targetPos - hrp.Position
	local dist = delta.Magnitude
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	if dist <= 8 then return true end
	local maxStep = Config.GlideSpeed * realDt
	local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
	hrp.CFrame = CFrame.lookAt(nextPos, goalPos)
	return false
end

local function StepExitCursedShipIfNeeded(dt)
	if not IsInsideCursedShip() then return false end
	return not StepGlideToPos(CURSED_SHIP_EXIT_POS, "Exit Cursed Ship", dt, false)
end

local function StepFollowTarget(targetPart, label, dt)
	if not IsModelAlive(targetPart) then return end
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	activeFightLabel = tostring(label or "Boss"); SetTopBarStatus(activeFightLabel, 3)
	local cleanBoss = activeFightLabel:gsub("^Fight Boss ", "")
	local lowerBoss = string.lower(cleanBoss)
	if lowerBoss:find("cake prince", 1, true) or lowerBoss:find("dough king", 1, true) then
		if EnterCakeDomainIfNeeded(cleanBoss, targetPart.Position, true) then return end
	elseif lowerBoss:find("cake queen", 1, true) then
		if EnterCakeDomainIfNeeded("Cake Queen", targetPart.Position, true) then return end
	elseif lowerBoss:find("cursed captain", 1, true) and not IsInsideCursedShip() then
		StepGlideToPos(CURSED_SHIP_ENTER_POS, "Enter Cursed Ship", dt, false); return
	end
	if TrySmartPortalTravel(targetPart.Position, activeFightLabel, dt) then return end
	local targetPos = targetPart.Position + Vector3.new(0, Config.HoverHeight, 0)
	local delta = targetPos - hrp.Position
	local maxStep = Config.GlideSpeed * realDt
	local nextPos = delta.Magnitude > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
	SetNoClipCached()
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(nextPos, targetPart.Position)
end

local function StepAutoBuyHakiColor(dt, forceOnce)
	activeBuyLabel = nil
	if not forceOnce and not Config.AutoBuyHakiColor then return end
	local colorName = Config.SelectedHakiColor
	if not IsHakiColorTarget(colorName) then return end
	if boughtHakiSession[colorName] and not forceOnce then
		activeBuyLabel = "Bought " .. colorName; SetTopBarStatus(activeBuyLabel, 3); return
	end
	local now = os.clock()
	if not forceOnce and (now - lastDealerCheck) < 2.0 then return end
	lastDealerCheck = now
	local matched, info = DealerMatchesTarget(colorName)
	if not matched then
		activeBuyLabel = "No " .. colorName .. (info and info ~= "" and (" (" .. tostring(info) .. ")") or "")
		SetTopBarStatus(activeBuyLabel, 3); return
	end
	local _, npcPos = FindBaristaCousin()
	local char, hum, hrp = GetCharState()
	if not char or not hum or not hrp then return end
	if TrySmartPortalTravel(npcPos, "Barista Cousin " .. colorName, dt) then return end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	local targetPos = npcPos + Vector3.new(0, 4, 0)
	local delta = targetPos - hrp.Position
	activeBuyLabel = "Tween -> Barista Cousin (" .. colorName .. ")"; SetTopBarStatus(activeBuyLabel, 3)
	if delta.Magnitude > 9 then
		local maxStep = Config.GlideSpeed * realDt
		local nextPos = delta.Magnitude > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
		SetNoClipCached()
		hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = CFrame.lookAt(nextPos, npcPos); return
	end
	if forceOnce or (now - lastBuyInvoke) >= 2.0 then
		lastBuyInvoke = now
		if LearnHakiColorViaCommE(colorName) then
			boughtHakiSession[colorName] = true
			activeBuyLabel = "Learned " .. colorName; SetTopBarStatus(activeBuyLabel, 3)
		end
	end
end

local function RunAutoBuyHakiLoop()
	if hakiRunning then return end
	hakiRunning = true
	while envStore.__TAWXM_GEN__ == MY_GEN and Config.AutoBuyHakiColor do
		local deadline = os.clock() + 25
		while envStore.__TAWXM_GEN__ == MY_GEN and Config.AutoBuyHakiColor and os.clock() < deadline do
			local dt = RunService.Heartbeat:Wait()
			pcall(StepAutoBuyHakiColor, dt, false)
			if boughtHakiSession[Config.SelectedHakiColor] then break end
		end
		task.wait(2)
	end
	hakiRunning = false
end

local function StepTweenToMirage(dt)
	local island = FindMirageIsland()
	if not island then
		if Config.UseBoatForSeaEvent then
			SyncBoatLoop()
			return
		end
		questStatusLabel = "No Mirage"; SetTopBarStatus(questStatusLabel, 3); return
	end
	if IsPlayerOnMirageIsland(island) then
		boatState.throttle, boatState.steer = 0, 0
		questStatusLabel = "On Mirage"; SetTopBarStatus(questStatusLabel, 3); return
	end
	local topPos = GetMirageHighestPos(island)
	if topPos and StepGlideToPos(topPos, "Mirage", dt, true) then
		questStatusLabel = "Arrived Mirage"; SetTopBarStatus(questStatusLabel, 3)
	end
end

local function TravelToSea(requiredSea)
	local args = SeaTravelArgs[requiredSea]
	if not args or seaTravelAttempted then return false end
	local now = os.clock()
	if (now - lastSeaTravelAt) < 12 then return true end
	lastSeaTravelAt = now; seaTravelAttempted = true
	local msg = "TP " .. requiredSea
	seaNoticeText = msg; seaNoticeUntil = now + NOTICE_TTL; SetHopNotice(msg, NOTICE_TTL)
	pcall(SaveAllConfig); SyncAutoLoadQueue()
	task.spawn(function() InvokeCommF(table.unpack(args)) end)
	return true
end

local function CanAutoSeaTravel(targetName, immediate)
	return immediate == true or (Config.AutoHop == true and Config.HopTarget == targetName)
end

local function CheckBossSeaMismatch(targetName, immediate)
	if not IsBossTarget(targetName) then return false end
	local requiredSea = BossSeaMap[targetName]
	local currentSea = GetCurrentSea()
	if requiredSea and currentSea ~= "Unknown Sea" and currentSea ~= requiredSea and CanAutoSeaTravel(targetName, immediate) then
		TravelToSea(requiredSea); return true
	end
	return false
end

local espFolder = Instance.new("Folder")
espFolder.Name = "TawxmESP"
espFolder.Parent = LocalPlayer:WaitForChild("PlayerGui", 10) or CoreGui
local espObjects = {}

local function ClearESP()
	for k, gui in pairs(espObjects) do
		if typeof(gui) == "Instance" then pcall(function() gui:Destroy() end) end
		espObjects[k] = nil
	end
end

local function AttachBillboard(key, adornee, text, color)
	if not IsAlive(adornee) then return end
	local gui = espObjects[key]
	if not gui or not gui.Parent then
		gui = Instance.new("BillboardGui")
		gui.Name = "EspTag"; gui.AlwaysOnTop = true; gui.Size = UDim2.fromOffset(150, 22)
		gui.StudsOffset = Vector3.new(0, 3.5, 0); gui.Parent = espFolder
		local lbl = Instance.new("TextLabel")
		lbl.Name = "Lbl"; lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 10; lbl.TextStrokeTransparency = 0.25
		lbl.Parent = gui
		espObjects[key] = gui
	end
	gui.Adornee = adornee
	local lbl = gui:FindFirstChild("Lbl")
	if lbl then lbl.Text = text; lbl.TextColor3 = color end
end

local function RefreshESP()
	if not Config.EspPlayers and not Config.EspBosses and not Config.EspMirageGear then ClearESP(); return end
	local seen = {}
	local _, _, myHrp = GetCharState()
	local myPos = myHrp and myHrp.Position or Vector3.zero
	if Config.EspPlayers then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local hrp, hum = GetHRP(plr.Character), plr.Character:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.Health > 0 then
					local k = "P_" .. plr.UserId; seen[k] = true
					AttachBillboard(k, hrp, string.format("%s [%dm]", plr.Name, math.floor((hrp.Position - myPos).Magnitude)), Color3.fromRGB(255, 90, 90))
				end
			end
		end
	end
	if Config.EspBosses then
		for _, b in ipairs(BossList) do
			local hrp, alive = FindLiveBoss(b.Name)
			if alive and hrp then
				local k = "B_" .. b.Name; seen[k] = true
				AttachBillboard(k, hrp, string.format("%s [%dm]", b.Name, math.floor((hrp.Position - myPos).Magnitude)), Color3.fromRGB(250, 204, 21))
			end
		end
	end
	if Config.EspMirageGear then
		local isl = FindMirageIsland()
		if isl then
			local part = isl:FindFirstChildWhichIsA("BasePart", true)
			if part then
				local k = "M_Island"; seen[k] = true
				AttachBillboard(k, part, string.format("Mirage [%dm]", math.floor((isl:GetPivot().Position - myPos).Magnitude)), Color3.fromRGB(56, 189, 248))
			end
			local gear = FindBlueGear(isl)
			if gear then
				local gk = "M_Gear"; seen[gk] = true
				AttachBillboard(gk, gear, string.format("Gear [%dm]", math.floor((gear.Position - myPos).Magnitude)), Color3.fromRGB(34, 211, 238))
			end
		end
	end
	for k, gui in pairs(espObjects) do
		if not seen[k] then
			if typeof(gui) == "Instance" then pcall(function() gui:Destroy() end) end
			espObjects[k] = nil
		end
	end
end

Players.PlayerRemoving:Connect(function(plr)
	local gui = espObjects["P_" .. plr.UserId]
	if gui then pcall(function() gui:Destroy() end); espObjects["P_" .. plr.UserId] = nil end
end)

task.spawn(function()
	while envStore.__TAWXM_GEN__ == MY_GEN do
		task.wait(0.35)
		pcall(RefreshESP)
	end
end)

local function NormalizeServerEntry(s)
	if type(s) ~= "table" then return nil end
	local jobId = s.jobid or s.jobId or s.id or s.guid
	if type(jobId) ~= "string" or jobId == "" or jobId == game.JobId or tried[jobId] then return nil end
	return {
		jobId = jobId, placeId = tonumber(s.placeid or s.placeId or s.rootPlaceId),
		players = tonumber(s.Players or s.players or s.playing), maxPlayers = tonumber(s.maxPlayers or s.maxplayer) or 12,
		name = tostring(s.name or s.boss or s.target or s.event or ""),
	}
end

local function EntryMatchesTarget(entryName, targetName, apiName)
	local e, t, a = string.lower(entryName or ""), string.lower(targetName or ""), string.lower(apiName or "")
	if e == "" or e == a or e == t or (a ~= "" and e:find(a, 1, true)) then return true end
	if IsHakiColorTarget(targetName) then return e:find(t, 1, true) or e:find("haki", 1, true) or e:find("aura", 1, true) or e:find("color", 1, true) end
	if targetName == "Cake Prince" or targetName == "Dough King" then return e:find("cake prince", 1, true) or e:find("dough", 1, true) end
	if targetName == "Cake Queen" then return e:find("cake queen", 1, true) end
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

local function FetchServersForTarget(targetName, forceFresh)
	local entries, seen = {}, {}
	for _, apiName in ipairs(ApiTargetAliases[targetName] or { targetName }) do
		local url = "https://raw.banana-hub.xyz/api/data/recent?name=" .. HttpService:UrlEncode(apiName)
		if forceFresh then url = url .. "&_t=" .. tostring(math.floor(os.clock())) .. "_" .. tostring(math.random(100, 999)) end
		local raw = HttpGetSafe(url)
		if raw then
			local okDec, result = pcall(function() return HttpService:JSONDecode(raw) end)
			local list = (okDec and type(result) == "table") and (type(result.data) == "table" and result.data or result) or nil
			if type(list) == "table" then
				for _, rawEntry in ipairs(list) do
					local s = NormalizeServerEntry(rawEntry)
					if s and not seen[s.jobId] and ((not s.placeId) or s.placeId == 0 or s.placeId == game.PlaceId) and ((not s.players) or s.players < s.maxPlayers) and EntryMatchesTarget(s.name, targetName, apiName) then
						seen[s.jobId] = true; table.insert(entries, s)
					end
				end
			end
		end
	end
	return entries
end

local function FetchRobloxFallbackServer()
	local cursor = ""
	for _ = 1, 2 do
		local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s", game.PlaceId, cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or "")
		local raw = HttpGetSafe(url)
		if not raw then break end
		local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if not okDec or type(data) ~= "table" or type(data.data) ~= "table" then break end
		for _, s in ipairs(data.data) do
			local id = s.id
			if type(id) == "string" and id ~= game.JobId and (tonumber(s.playing) or 12) < (tonumber(s.maxPlayers) or 12) and not tried[id] then return id end
		end
		cursor = type(data.nextPageCursor) == "string" and data.nextPageCursor or ""
		if cursor == "" then break end
	end
	return nil
end

local function FetchServer(targetName, forceFresh)
	for _, s in ipairs(FetchServersForTarget(targetName, forceFresh)) do
		if not tried[s.jobId] then return s.jobId end
	end
	return FetchRobloxFallbackServer()
end

local function SkipFailedJobAndHop(reason)
	if lastJobId and lastJobId ~= "" then tried[lastJobId] = true end
	busy, hopInFlight, hopAttemptedThisServer, queuedForCurrentTeleport = false, false, false, false
	envStore.__TAWXM_RUNNING__ = false
	noServerRetryAt = os.clock() + 3
	hopGeneration = hopGeneration + 1
	SetHopNotice(reason or "Hop failed", NOTICE_TTL)
end

local function TeleportToJobId(jobId, labelText)
	if type(jobId) ~= "string" or jobId == "" or tried[jobId] then return false end
	pcall(SaveAllConfig); SyncAutoLoadQueue()
	hopAttemptedThisServer, hopInFlight, busy = true, true, true
	hopGeneration = hopGeneration + 1
	local myGen = hopGeneration
	lastJobId = jobId; tried[jobId] = true
	SetHopNotice(labelText or ("Hop -> " .. string.sub(jobId, 1, 8)), NOTICE_TTL)

	local teleOk = false
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if browser and browser:IsA("RemoteFunction") then
		teleOk = pcall(function() browser:InvokeServer("teleport", jobId) end)
	end
	if not teleOk then
		pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer) end)
	end
	task.delay(10, function() if hopInFlight and myGen == hopGeneration then SkipFailedJobAndHop("Hop timeout") end end)
	return true
end

local function HopToServer(targetName, immediate)
	if not immediate and not Config.AutoHop then return false end
	if immediate then hopAttemptedThisServer, hopInFlight, busy = false, false, false; hopGeneration = hopGeneration + 1 end
	if hopInFlight or busy then return false end
	if CheckBossSeaMismatch(targetName, immediate) then return false end
	pcall(SaveAllConfig); SyncAutoLoadQueue()
	hopAttemptedThisServer, hopInFlight, busy = true, true, true
	hopGeneration = hopGeneration + 1
	local myGen = hopGeneration
	local useFresh = forceFreshNextHop; forceFreshNextHop = false
	SetHopNotice("Finding " .. targetName, NOTICE_TTL)
	local deadline = os.clock() + Config.HopSearchTimeout
	local attempt, jobId = 0, nil
	while os.clock() < deadline and myGen == hopGeneration do
		attempt = attempt + 1
		jobId = FetchServer(targetName, useFresh or attempt > 1)
		if jobId then break end
		task.wait(1)
	end
	if myGen ~= hopGeneration then hopInFlight, busy = false, false; return false end
	if not jobId then
		SetHopNotice("No srv " .. targetName, NOTICE_TTL)
		noServerRetryAt = os.clock() + math.max(4, Config.HopDelay)
		forceFreshNextHop = true
		hopAttemptedThisServer, hopInFlight, busy = false, false, false; return false
	end
	hopInFlight, busy = false, false
	return TeleportToJobId(jobId, "Hop -> " .. string.sub(jobId, 1, 8))
end

TeleportService.TeleportInitFailed:Connect(function(who) if who == LocalPlayer and hopInFlight then SkipFailedJobAndHop("Hop failed") end end)
GuiService.ErrorMessageChanged:Connect(function(msg) if hopInFlight and type(msg) == "string" and msg ~= "" then SkipFailedJobAndHop("Hop error") end end)

local function IsRaidActive()
	local enemies = workspace:FindFirstChild("Enemies")
	local count = 0
	if IsAlive(enemies) then
		for _, m in ipairs(enemies:GetChildren()) do
			local hum, hrp = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart") or GetHRP(m)
			if hum and hrp and hum.Health > 0 and (hrp.Position - CASTLE_POS).Magnitude < CASTLE_RADIUS then count += 1 end
		end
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
				count += 1
				local d = (mp.Position - refPos).Magnitude
				if d < bestDist then bestDist = d; bestPart = mp; bestName = m.Name end
			end
		end
	end
	return count, bestPart, bestName
end

local lastRaidHopAt = 0
local function StepCastleRaidLogic(dt, allowHop)
	local _, _, hrp = GetCharState()
	if not hrp then return end
	if (hrp.Position - CASTLE_POS).Magnitude > 140 then StepGlideToPos(CASTLE_POS, "Center Castle", dt, false); return end
	local raidCount, raidPart, raidName = GetCastleRaidStatus()
	if raidCount > 0 and IsModelAlive(raidPart) then StepFollowTarget(raidPart, "Raid " .. tostring(raidName or "Castle"), dt); return end
	if not allowHop then questStatusLabel = "Wait Raid"; SetTopBarStatus(questStatusLabel, 3); return end
	local now = os.clock()
	if not hopInFlight and not busy and (now - lastRaidHopAt) >= 6 then
		lastRaidHopAt = now
		SetHopNotice("No raid, hop...", NOTICE_TTL)
		task.spawn(function()
			local jobId = FetchServer("Raid Castle", true)
			if jobId then TeleportToJobId(jobId, "RaidHop -> " .. string.sub(jobId, 1, 8))
			else SetHopNotice("No Raid srv", NOTICE_TTL) end
		end)
	end
end

local ELITES = { "Diablo", "Deandre", "Urban" }
local yamaTaskRunning = false

local function FindEliteModel()
	local enemies = workspace:FindFirstChild("Enemies")
	for _, place in ipairs({ enemies, ReplicatedStorage }) do
		if place then
			for _, name in ipairs(ELITES) do
				for _, m in ipairs(place:GetChildren()) do
					if m:IsA("Model") and m.Name:find(name, 1, true) then
						local hum, root = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
						if hum and root and hum.Health > 0 then return m, hum, root end
					end
				end
			end
		end
	end
end

local function HopEliteBrowser()
	SetHopNotice("No Elite, hop", NOTICE_TTL)
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if not browser then return end
	for page = math.random(1, 10), 40 do
		if not Config.AutoYamaHop then return end
		local ok, list = pcall(function() return browser:InvokeServer(page) end)
		if ok and type(list) == "table" then
			for id, info in pairs(list) do
				if id ~= game.JobId and not tried[id] and type(info) == "table" and (info.Count or 12) < 11 then
					tried[id] = true; SetHopNotice("Hop -> " .. string.sub(id, 1, 8), NOTICE_TTL)
					pcall(SaveAllConfig); SyncAutoLoadQueue()
					pcall(function() browser:InvokeServer("teleport", id) end); task.wait(8)
				end
				if not Config.AutoYamaHop then return end
			end
		end
	end
end

local function RunAutoYamaLoop()
	if yamaTaskRunning then return end
	yamaTaskRunning = true
	while Config.AutoYamaHop do
		if HasItemFromRemote("Yama", false) then questStatusLabel = "Yama owned"; SetTopBarStatus(questStatusLabel, 3); SetToggleValue("AutoYamaHop", false); break end
		local progress = tonumber(InvokeCommF("EliteHunter", "Progress")) or 0
		if progress >= 30 then
			while Config.AutoYamaHop and not HasItemFromRemote("Yama", false) do
				local dt = RunService.Heartbeat:Wait()
				if StepGlideToPos(YAMA_KATANA_POS, "Claim Yama", dt, false) then
					local click = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("SealedKatana", true)
					click = click and click:FindFirstChildWhichIsA("ClickDetector", true)
					if click and fireclickdetector then pcall(fireclickdetector, click) end
					task.wait(1)
				end
			end
		else
			local model, hum, root = FindEliteModel()
			if model and hum and root then
				InvokeCommF("EliteHunter")
				while Config.AutoYamaHop and model.Parent and hum.Health > 0 and root.Parent do
					local dt = RunService.Heartbeat:Wait()
					StepGlideToPos(root.Position + Vector3.new(0, 8, 0), "Elite " .. model.Name, dt, false)
					EnableArmamentHaki(); AttackEngine.AttackModel(model, root, Config.Range)
				end
			else
				questStatusLabel = "Elite " .. progress .. "/30"; SetTopBarStatus(questStatusLabel, 3); task.wait(8)
				if Config.AutoYamaHop and not FindEliteModel() then HopEliteBrowser() end
			end
		end
		task.wait(1)
	end
	yamaTaskRunning = false
end

local tushitaTaskRunning = false

local function HoldHolyTorch()
	local char, hum = select(1, GetCharState()), select(2, GetCharState())
	if not char or not hum then return end
	local torch = GetBackpack() and GetBackpack():FindFirstChild("Holy Torch")
	if torch then pcall(function() hum:EquipTool(torch) end) end
	return char:FindFirstChild("Holy Torch")
end

local function HopToIndraTushita()
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	local raw = HttpGetSafe("https://raw.banana-hub.xyz/api/data/recent?name=" .. HttpService:UrlEncode("rip_indra True Form"))
	local ok, result = false, nil
	if raw then ok, result = pcall(function() return HttpService:JSONDecode(raw) end) end
	if browser and ok and type(result) == "table" and type(result.data) == "table" then
		for _, s in ipairs(result.data) do
			if not Config.AutoTushitaHop then return end
			if s.placeid == game.PlaceId and s.jobid ~= game.JobId and (s.Players or 12) < 12 and not tried[s.jobid] and not tushitaTriedJobs[s.jobid] then
				tushitaTriedJobs[s.jobid] = true; tried[s.jobid] = true
				SetHopNotice("Hop rip_indra", NOTICE_TTL)
				pcall(SaveAllConfig); SyncAutoLoadQueue()
				pcall(function() browser:InvokeServer("teleport", s.jobid) end); task.wait(8)
			end
		end
	end
	SetHopNotice("No rip_indra srv", NOTICE_TTL); task.wait(30)
end

local function RunAutoTushitaLoop()
	if tushitaTaskRunning then return end
	tushitaTaskRunning = true
	while Config.AutoTushitaHop do
		if HasItemFromRemote("Tushita", false) then questStatusLabel = "Tushita owned"; SetTopBarStatus(questStatusLabel, 3); SetToggleValue("AutoTushitaHop", false); break end
		local progress = InvokeCommF("TushitaProgress")
		if type(progress) ~= "table" then break end
		local done = 0
		for i = 1, 5 do if progress.Torches and progress.Torches[i] then done += 1 end end
		if done == 5 then
			if not progress.KilledLongma then
				local hrpBoss, alive, model = FindLiveBoss("Longma")
				if alive and model and hrpBoss then
					local hum = model:FindFirstChildOfClass("Humanoid")
					while Config.AutoTushitaHop and model.Parent and hum and hum.Health > 0 and hrpBoss.Parent do
						local dt = RunService.Heartbeat:Wait()
						StepGlideToPos(hrpBoss.Position + Vector3.new(0, 8, 0), "Fight Longma", dt, false)
						EnableArmamentHaki(); AttackEngine.AttackModel(model, hrpBoss, Config.Range)
					end
				end
			end
		elseif progress.OpenedDoor or (GetBackpack() and GetBackpack():FindFirstChild("Holy Torch")) then
			for i = 1, 5 do
				if not Config.AutoTushitaHop then break end
				local p2 = InvokeCommF("TushitaProgress")
				if type(p2) ~= "table" then break end
				if not (p2.Torches and p2.Torches[i]) then
					HoldHolyTorch()
					while Config.AutoTushitaHop and not StepGlideToPos(TUSHITA_TORCHES[i], "Torch " .. i .. "/5", RunService.Heartbeat:Wait(), false) do end
					InvokeCommF("TushitaProgress", "Torch", i); task.wait(0.5)
				end
			end
		elseif select(2, FindLiveBoss("rip_indra True Form")) then
			while Config.AutoTushitaHop and not StepGlideToPos(TUSHITA_DOOR_POS, "Torch room", RunService.Heartbeat:Wait(), false) do end
			task.wait(3)
		else HopToIndraTushita() end
		task.wait(1)
	end
	tushitaTaskRunning = false
end

local function StepAutoPullLever(dt)
	if not Config.AutoPullLever then return end
	if not HasItemFromRemote("Mirror Fractal", false) then questStatusLabel = "No Fractal"; SetTopBarStatus(questStatusLabel, 3); SetToggleValue("AutoPullLever", false); return end
	if CheckTempleDoorPulled(false) then questStatusLabel = "Lever pulled"; SetTopBarStatus(questStatusLabel, 3); SetToggleValue("AutoPullLever", false); return end
	local now = os.clock()
	if (now - leverState.lastMirageCheck) >= 5 then leverState.lastMirageCheck = now; leverState.hasMirage = FindMirageIsland() ~= nil end
	local island = FindMirageIsland()
	if not island then questStatusLabel = "No mirage"; SetTopBarStatus(questStatusLabel, 3); return end
	local gear = FindBlueGear(island)
	if gear then StepGlideToPos(gear.Position, "Blue Gear", dt, true); return end
	local reached = StepGlideToPos(GetMirageHighestPos(island), "Mirage", dt, true)
	if not reached then leverState.arrivedAt = 0; leverState.v3Fired = false; return end
	if not leverState.forceFirstPersonDone then leverState.forceFirstPersonDone = true; leverState.arrivedAt = now end
	ForceFirstPersonAndAimMoon()
	questStatusLabel = "Moon + V3"; SetTopBarStatus(questStatusLabel, 3)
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

local function SafeSetPara(para, txt)
	if not para then return end
	local s = tostring(txt or "")
	if type(para.SetDesc) == "function" then pcall(function() para:SetDesc(s) end) end
	if type(para.SetContent) == "function" then pcall(function() para:SetContent(s) end) end
	if type(para.SetValue) == "function" then pcall(function() para:SetValue(s) end) end
end

local function SafeAddTab(win, title, icon)
	local ok, tab = pcall(function() return win:AddTab({ Title = title, Icon = icon }) end)
	if ok and tab then return tab end
	local ok2, tab2 = pcall(function() return win:AddTab({ Title = title }) end)
	return ok2 and tab2 or nil
end

local function SafeAddSection(tab, name)
	if not tab then return nil end
	local ok, sec = pcall(function() return tab:AddSection(name) end)
	return (ok and sec) and sec or tab
end

local function SafeAddToggle(sec, id, opts)
	if not sec then return nil end
	local ok, ctrl = pcall(function() return sec:AddToggle(id, opts) end)
	if ok and ctrl then return ctrl end
	local ok2, ctrl2 = pcall(function() return sec:AddToggle(opts.Title or id, opts) end)
	return ok2 and ctrl2 or nil
end

local function SafeAddDropdown(sec, id, opts)
	if not sec then return nil end
	local ok, ctrl = pcall(function() return sec:AddDropdown(id, opts) end)
	if ok and ctrl then return ctrl end
	local ok2, ctrl2 = pcall(function() return sec:AddDropdown(opts.Title or id, opts) end)
	return ok2 and ctrl2 or nil
end

local function SafeAddInput(sec, id, opts)
	if not sec then return nil end
	local ok, ctrl = pcall(function() return sec:AddInput(id, opts) end)
	if ok and ctrl then return ctrl end
	local ok2, ctrl2 = pcall(function() return sec:AddInput(opts.Title or id, opts) end)
	return ok2 and ctrl2 or nil
end

local function SafeAddButton(sec, opts)
	if not sec then return nil end
	local ok, ctrl = pcall(function() return sec:AddButton(opts) end)
	return ok and ctrl or nil
end

local function SafeAddSlider(sec, id, opts)
	if not sec then return nil end
	local ok, ctrl = pcall(function() return sec:AddSlider(id, opts) end)
	return ok and ctrl or nil
end

local function SafeAddParagraph(sec, opts)
	if not sec then return nil end
	local ok, ctrl = pcall(function() return sec:AddParagraph(opts) end)
	return ok and ctrl or nil
end

local function LoadFluentSafe()
	local raw = HttpGetSafe(FLUENT_URL)
	if not raw then return nil, "HttpGet Fluent failed" end
	local chunk, loadErr = loadstring(raw)
	if type(chunk) ~= "function" then return nil, tostring(loadErr or "loadstring failed") end
	local ok, lib = pcall(chunk)
	if not ok or type(lib) ~= "table" or type(lib.CreateWindow) ~= "function" then
		return nil, tostring(lib or "Fluent invalid")
	end
	return lib, nil
end

local Fluent, fluentErr = LoadFluentSafe()
local win = nil
local statusLabels = {}

if Fluent then
	local okWin, created = pcall(function()
		return Fluent:CreateWindow({
			Title = "tawxm",
			SubTitle = "NgThanhTam",
			TabWidth = 126,
			Size = UDim2.fromOffset(460, 320),
			Acrylic = false,
			Theme = "Dark",
			MinimizeKey = Enum.KeyCode.RightControl,
		})
	end)
	if okWin and created then
		win = created
	else
		fluentErr = tostring(created or "CreateWindow failed")
		win = nil
	end
end

if win then
	local Tabs = {
		Status = SafeAddTab(win, "Server Status", "activity"),
		Hop = SafeAddTab(win, "Auto Hop", "compass"),
		ManualHop = SafeAddTab(win, "Manual Hop", "search"),
		Farm = SafeAddTab(win, "Farm", "swords"),
		ESP = SafeAddTab(win, "ESP", "eye"),
		Webhook = SafeAddTab(win, "Webhook", "bell"),
		Setting = SafeAddTab(win, "Setting", "settings"),
	}

	local secStatus = SafeAddSection(Tabs.Status, "Live Status")
	statusLabels = {
		Moon = { para = SafeAddParagraph(secStatus, { Title = "Moon", Content = "0%" }) },
		Time = { para = SafeAddParagraph(secStatus, { Title = "Server Uptime", Content = "00:00:00" }) },
		Chalice = { para = SafeAddParagraph(secStatus, { Title = "Fist / Chalice Prediction", Content = "04:00:00" }) },
		Raid = { para = SafeAddParagraph(secStatus, { Title = "Raid Castle", Content = "Checking..." }) },
		Cake = { para = SafeAddParagraph(secStatus, { Title = "Cake Prince Spawner", Content = "Checking..." }) },
		Players = { para = SafeAddParagraph(secStatus, { Title = "Players", Content = tostring(#Players:GetPlayers()) .. "/12" }) },
	}

	local secHop = SafeAddSection(Tabs.Hop, "Target & Hop")
	SafeAddDropdown(secHop, "HopTarget", {
		Title = "Hop Target", Values = HopTargets, Multi = false, Default = Config.HopTarget,
		Callback = function(v)
			Config.HopTarget = v; MarkConfigDirty(false)
			lockedBossPart = nil; cakeDomainEntered = false; cakeQueenSleighCalled = false; cakeQueenCutsceneUntil = 0
			checkMissingSince = nil; noServerRetryAt = 0; hopAttemptedThisServer = false; lastDealerCheck = 0
		end,
	})
	UI_Toggles.AutoHop = SafeAddToggle(secHop, "AutoHop", {
		Title = "Auto Hop", Default = Config.AutoHop,
		Callback = function(v)
			Config.AutoHop = (v == true); checkMissingSince = nil; noServerRetryAt = 0; hopAttemptedThisServer = false
			MarkConfigDirty(false); SetTopBarWorking(Config.AutoHop or hopInFlight)
			if Config.AutoHop then CheckBossSeaMismatch(Config.HopTarget, false) end
		end,
	})

	local manualServerMap, selectedManualLabel, ServerDropdown = {}, nil, nil
	local function RefreshManualServers(targetName)
		local tName = tostring(targetName or Config.ManualTarget or "Dough King")
		SetHopNotice("Fetch " .. tName, NOTICE_TTL)
		local entries = FetchServersForTarget(tName, true)
		table.clear(manualServerMap)
		local labels = {}
		for i, entry in ipairs(entries) do
			local label = string.format("#%d | %s/%d | %s", i, tostring(entry.players or "?"), entry.maxPlayers or 12, string.sub(entry.jobId, 1, 8))
			manualServerMap[label] = entry; table.insert(labels, label)
		end
		if #labels == 0 then labels = { "No server " .. tName }; selectedManualLabel = nil; SetHopNotice("No srv " .. tName, NOTICE_TTL)
		else selectedManualLabel = labels[1]; SetHopNotice("Found " .. tostring(#entries), NOTICE_TTL) end
		if ServerDropdown then
			if ServerDropdown.SetValues then pcall(function() ServerDropdown:SetValues(labels) end) end
			if ServerDropdown.SetValue and selectedManualLabel then pcall(function() ServerDropdown:SetValue(selectedManualLabel) end) end
		end
	end
	local secManual = SafeAddSection(Tabs.ManualHop, "Server Browser")
	SafeAddDropdown(secManual, "ManualTarget", { Title = "Target", Values = HopTargets, Multi = false, Default = Config.ManualTarget, Callback = function(v) Config.ManualTarget = v; MarkConfigDirty(false) end })
	ServerDropdown = SafeAddDropdown(secManual, "ManualServer", { Title = "Server", Values = { "Press Refresh Server" }, Multi = false, Default = "Press Refresh Server", Callback = function(v) selectedManualLabel = v end })
	SafeAddButton(secManual, { Title = "Refresh Server", Callback = function() task.spawn(function() RefreshManualServers(Config.ManualTarget) end) end })
	SafeAddButton(secManual, {
		Title = "Hop to Server",
		Callback = function()
			task.spawn(function()
				local entry = selectedManualLabel and manualServerMap[selectedManualLabel] or nil
				if not entry or not entry.jobId then SetHopNotice("No srv " .. tostring(Config.ManualTarget), NOTICE_TTL); return end
				TeleportToJobId(entry.jobId, "Hop -> " .. string.sub(entry.jobId, 1, 8))
			end)
		end,
	})

	local secBossEvent = SafeAddSection(Tabs.Farm, "Boss & Event")
	UI_Toggles.AutoFarmTarget = SafeAddToggle(secBossEvent, "AutoFarmTarget", { Title = "Auto Farm Target", Default = Config.AutoFarmTarget, Callback = function(v) Config.AutoFarmTarget = (v == true); MarkConfigDirty(false) end })
	UI_Toggles.AutoPirate = SafeAddToggle(secBossEvent, "AutoPirate", { Title = "Auto Raid Pirate (Hop)", Default = Config.AutoPirate, Callback = function(v) Config.AutoPirate = (v == true); lastRaidHopAt = 0; MarkConfigDirty(false) end })

	local secItems = SafeAddSection(Tabs.Farm, "Items")
	UI_Toggles.AutoYamaHop = SafeAddToggle(secItems, "AutoYamaHop", { Title = "Auto Get Yama", Default = Config.AutoYamaHop, Callback = function(v) Config.AutoYamaHop = (v == true); MarkConfigDirty(false); if Config.AutoYamaHop then task.spawn(RunAutoYamaLoop) end end })
	UI_Toggles.AutoTushitaHop = SafeAddToggle(secItems, "AutoTushitaHop", { Title = "Auto Get Tushita", Default = Config.AutoTushitaHop, Callback = function(v) Config.AutoTushitaHop = (v == true); MarkConfigDirty(false); if Config.AutoTushitaHop then task.spawn(RunAutoTushitaLoop) end end })
	UI_Toggles.AutoPullLever = SafeAddToggle(secItems, "AutoPullLever", { Title = "Auto Pull Lever", Default = Config.AutoPullLever, Callback = function(v) Config.AutoPullLever = (v == true); MarkConfigDirty(false) end })
	SafeAddDropdown(secItems, "SelectedHakiColor", { Title = "Haki Color", Values = HakiColorOptions, Multi = false, Default = Config.SelectedHakiColor, Callback = function(v) Config.SelectedHakiColor = v; lastDealerCheck = 0; MarkConfigDirty(false) end })
	UI_Toggles.AutoBuyHakiColor = SafeAddToggle(secItems, "AutoBuyHakiColor", { Title = "Auto Buy Haki Color", Default = Config.AutoBuyHakiColor, Callback = function(v) Config.AutoBuyHakiColor = (v == true); lastDealerCheck = 0; lastBuyInvoke = 0; MarkConfigDirty(false); if Config.AutoBuyHakiColor then task.spawn(RunAutoBuyHakiLoop) end end })
	SafeAddButton(secItems, { Title = "Fly To Barista Cousin & Check Haki", Callback = function() task.spawn(function() StepAutoBuyHakiColor(0.05, true) end) end })

	local secIslands = SafeAddSection(Tabs.Farm, "Islands")
	UI_Toggles.TweenToMirage = SafeAddToggle(secIslands, "TweenToMirage", { Title = "Tween To Mirage Island", Default = Config.TweenToMirage, Callback = function(v) Config.TweenToMirage = (v == true); MarkConfigDirty(false); SyncBoatLoop() end })
	UI_Toggles.AutoSailSea = SafeAddToggle(secIslands, "AutoSailSea", { Title = "Auto Sail Sea (Sleigh)", Default = Config.AutoSailSea, Callback = function(v) Config.AutoSailSea = (v == true); MarkConfigDirty(false); SyncBoatLoop() end })

	local secEsp = SafeAddSection(Tabs.ESP, "Visuals")
	UI_Toggles.EspPlayers = SafeAddToggle(secEsp, "EspPlayers", { Title = "Player ESP", Default = Config.EspPlayers, Callback = function(v) Config.EspPlayers = (v == true); RefreshESP(); MarkConfigDirty(false) end })
	UI_Toggles.EspBosses = SafeAddToggle(secEsp, "EspBosses", { Title = "Boss ESP", Default = Config.EspBosses, Callback = function(v) Config.EspBosses = (v == true); RefreshESP(); MarkConfigDirty(false) end })
	UI_Toggles.EspMirageGear = SafeAddToggle(secEsp, "EspMirageGear", { Title = "Mirage & Gear ESP", Default = Config.EspMirageGear, Callback = function(v) Config.EspMirageGear = (v == true); RefreshESP(); MarkConfigDirty(false) end })

	local secWebhook = SafeAddSection(Tabs.Webhook, "Discord Webhook")
	SafeAddInput(secWebhook, "WebhookUrl", {
		Title = "Webhook url",
		Default = Config.WebhookUrl,
		Placeholder = "https://discord.com/api/webhooks/...",
		Numeric = false,
		Finished = false,
		Callback = function(v)
			Config.WebhookUrl = tostring(v or "")
			MarkConfigDirty(true)
		end,
	})
	UI_Toggles.WarnWhenKillBoss = SafeAddToggle(secWebhook, "WarnWhenKillBoss", {
		Title = "Warn when kill boss",
		Default = Config.WarnWhenKillBoss,
		Callback = function(v)
			Config.WarnWhenKillBoss = (v == true)
			MarkConfigDirty(true)
		end,
	})
	SafeAddButton(secWebhook, {
		Title = "Test Webhook",
		Callback = function()
			task.spawn(function()
				local ok, msg = SendDiscordWebhook("Webhook Test", "Player: " .. LocalPlayer.Name .. "\nJobId: `" .. tostring(game.JobId) .. "`", 0x38BDF8)
				SetHopNotice(ok and "Webhook OK" or ("Webhook err: " .. tostring(msg)), NOTICE_TTL)
			end)
		end,
	})

	local secMove = SafeAddSection(Tabs.Setting, "Team & Movement")
	SafeAddDropdown(secMove, "JoinTeam", {
		Title = "Join Team", Values = TeamOptions, Multi = false, Default = Config.JoinTeam,
		Callback = function(v)
			Config.JoinTeam = (v == "Pirates") and "Pirates" or "Marines"
			MarkConfigDirty(true)
			task.spawn(function() JoinTeam(Config.JoinTeam) end)
		end,
	})
	UI_Toggles.AutoLoadScript = SafeAddToggle(secMove, "AutoLoadScript", { Title = "Auto Load Script", Default = Config.AutoLoadScript, Callback = function(v) Config.AutoLoadScript = (v == true); SyncAutoLoadQueue(); MarkConfigDirty(false) end })
	UI_Toggles.UseIslandPortals = SafeAddToggle(secMove, "UseIslandPortals", { Title = "Use Island Portals", Default = Config.UseIslandPortals, Callback = function(v) Config.UseIslandPortals = (v == true); MarkConfigDirty(false) end })
	UI_Toggles.UseBoatForSeaEvent = SafeAddToggle(secMove, "UseBoatForSeaEvent", { Title = "Use Boat When Tweening To Sea Island", Default = Config.UseBoatForSeaEvent, Callback = function(v) Config.UseBoatForSeaEvent = (v == true); MarkConfigDirty(false); SyncBoatLoop() end })
	UI_Toggles.WalkOnWater = SafeAddToggle(secMove, "WalkOnWater", { Title = "Walk on Water", Default = Config.WalkOnWater, Callback = function(v) Config.WalkOnWater = (v == true); MarkConfigDirty(false) end })
	SafeAddSlider(secMove, "GlideSpeed", { Title = "Glide Speed", Min = 60, Max = 250, Default = Config.GlideSpeed, Rounding = 0, Callback = function(v) Config.GlideSpeed = tonumber(v) or Config.GlideSpeed; MarkConfigDirty(false) end })

	local secCombat = SafeAddSection(Tabs.Setting, "Combat")
	UI_Toggles.FastAttack = SafeAddToggle(secCombat, "FastAttack", { Title = "Fast Attack", Default = Config.FastAttack, Callback = function(v) Config.FastAttack = (v == true); SyncAttackEngineConfig(); MarkConfigDirty(false) end })
	UI_Toggles.AutoEquipWhenFarming = SafeAddToggle(secCombat, "AutoEquipWhenFarming", { Title = "Auto Equip When Farming", Default = Config.AutoEquipWhenFarming, Callback = function(v) Config.AutoEquipWhenFarming = (v == true); SyncAttackEngineConfig(); MarkConfigDirty(false) end })
	UI_Toggles.DoubleDamage = SafeAddToggle(secCombat, "DoubleDamage", { Title = "Double Damage Melee+Fruit", Default = Config.DoubleDamage, Callback = function(v) Config.DoubleDamage = (v == true); MarkConfigDirty(false) end })
	SafeAddDropdown(secCombat, "WeaponType", { Title = "Weapon", Values = { "Melee", "Sword", "Gun", "Fruit" }, Multi = false, Default = Config.WeaponType, Callback = function(v) Config.WeaponType = v; SyncAttackEngineConfig(); MarkConfigDirty(false) end })
	SafeAddSlider(secCombat, "Range", { Title = "Attack Range", Min = 50, Max = 260, Default = Config.Range, Rounding = 0, Callback = function(v) Config.Range = tonumber(v) or Config.Range; SyncAttackEngineConfig(); MarkConfigDirty(false) end })
	SafeAddButton(secCombat, { Title = "Scan Attack Remotes", Callback = function() AttackEngine.ScanRemotes(true); SetTopBarStatus("Rescanned", 3) end })

	ToggleWindowUI = function()
		if win.Minimize then pcall(function() win:Minimize() end)
		elseif win.Toggle then pcall(function() win:Toggle() end) end
	end
	pcall(function() win:SelectTab(1) end)
else
	-- Fallback UI nếu executor không tải được Fluent
	warn("[tawxm] Fluent fallback:", fluentErr)
	local parentGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or CoreGui
	local sg = Instance.new("ScreenGui")
	sg.Name = "TawxmFallbackUI"; sg.ResetOnSpawn = false; sg.DisplayOrder = 1000; sg.Parent = parentGui

	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(360, 210)
	box.Position = UDim2.new(0.5, -180, 0.5, -105)
	box.BackgroundColor3 = Color3.fromRGB(16, 22, 34)
	box.Active = true; box.Draggable = true; box.Parent = sg
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -16, 0, 28); title.Position = UDim2.fromOffset(8, 6)
	title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBold; title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left; title.TextColor3 = Color3.fromRGB(248, 113, 113)
	title.Text = "tawxm Fallback (Fluent lỗi)"; title.Parent = box

	local info = Instance.new("TextLabel")
	info.Size = UDim2.new(1, -16, 0, 34); info.Position = UDim2.fromOffset(8, 34)
	info.BackgroundTransparency = 1; info.Font = Enum.Font.Gotham; info.TextSize = 11
	info.TextWrapped = true; info.TextXAlignment = Enum.TextXAlignment.Left; info.TextColor3 = Color3.fromRGB(203, 213, 225)
	info.Text = tostring(fluentErr or "Không tải được Fluent"); info.Parent = box

	local urlInput = Instance.new("TextBox")
	urlInput.Size = UDim2.new(1, -16, 0, 30); urlInput.Position = UDim2.fromOffset(8, 74)
	urlInput.BackgroundColor3 = Color3.fromRGB(30, 41, 59); urlInput.TextColor3 = Color3.new(1, 1, 1)
	urlInput.Font = Enum.Font.Gotham; urlInput.TextSize = 11; urlInput.ClearTextOnFocus = false
	urlInput.PlaceholderText = "Webhook url"; urlInput.Text = Config.WebhookUrl; urlInput.Parent = box
	Instance.new("UICorner", urlInput).CornerRadius = UDim.new(0, 6)
	urlInput.FocusLost:Connect(function() Config.WebhookUrl = urlInput.Text; MarkConfigDirty(true) end)

	local warnBtn = Instance.new("TextButton")
	warnBtn.Size = UDim2.new(0.5, -12, 0, 34); warnBtn.Position = UDim2.fromOffset(8, 114)
	warnBtn.BackgroundColor3 = Config.WarnWhenKillBoss and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
	warnBtn.TextColor3 = Color3.new(1, 1, 1); warnBtn.Font = Enum.Font.GothamBold; warnBtn.TextSize = 12
	warnBtn.Text = "Warn Kill Boss: " .. (Config.WarnWhenKillBoss and "ON" or "OFF"); warnBtn.Parent = box
	Instance.new("UICorner", warnBtn).CornerRadius = UDim.new(0, 6)
	warnBtn.MouseButton1Click:Connect(function()
		Config.WarnWhenKillBoss = not Config.WarnWhenKillBoss
		MarkConfigDirty(true)
		warnBtn.Text = "Warn Kill Boss: " .. (Config.WarnWhenKillBoss and "ON" or "OFF")
		warnBtn.BackgroundColor3 = Config.WarnWhenKillBoss and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
	end)

	local hopBtn = Instance.new("TextButton")
	hopBtn.Size = UDim2.new(0.5, -12, 0, 34); hopBtn.Position = UDim2.new(0.5, 4, 0, 114)
	hopBtn.BackgroundColor3 = Config.AutoHop and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
	hopBtn.TextColor3 = Color3.new(1, 1, 1); hopBtn.Font = Enum.Font.GothamBold; hopBtn.TextSize = 12
	hopBtn.Text = "Auto Hop: " .. (Config.AutoHop and "ON" or "OFF"); hopBtn.Parent = box
	Instance.new("UICorner", hopBtn).CornerRadius = UDim.new(0, 6)
	hopBtn.MouseButton1Click:Connect(function()
		Config.AutoHop = not Config.AutoHop
		MarkConfigDirty(true)
		hopBtn.Text = "Auto Hop: " .. (Config.AutoHop and "ON" or "OFF")
		hopBtn.BackgroundColor3 = Config.AutoHop and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
	end)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(1, -16, 0, 30); closeBtn.Position = UDim2.fromOffset(8, 158)
	closeBtn.BackgroundColor3 = Color3.fromRGB(153, 27, 27); closeBtn.TextColor3 = Color3.new(1, 1, 1)
	closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 12; closeBtn.Text = "Ẩn / Hiện"; closeBtn.Parent = box
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
	closeBtn.MouseButton1Click:Connect(function() box.Visible = not box.Visible end)

	ToggleWindowUI = function() box.Visible = not box.Visible end
end

UpdateServerStatusTab = function()
	local up = GetServerUptimeSec()
	local rem4h = FOUR_HOURS - (up % FOUR_HOURS)
	if rem4h >= FOUR_HOURS then rem4h = 0 end
	local raid, mobCount = IsRaidActive()
	local isFull, minsLeft = GetMoonState()
	local moonPct = GetMoonPercent()
	local moonText = tostring(moonPct) .. "%" .. (isFull and " (Full)" or (minsLeft and (" ~" .. tostring(math.floor(minsLeft)) .. "m") or ""))
	local maxPlr = tonumber(Players.MaxPlayers) or 12
	local vals = {
		Moon = moonText,
		Time = FormatHMS(up),
		Chalice = FormatHMS(rem4h),
		Raid = raid and ("Active: " .. tostring(mobCount) .. " mobs") or "No raid",
		Cake = GetCakePrinceSpawnerStatus(),
		Players = tostring(#Players:GetPlayers()) .. "/" .. tostring(maxPlr),
	}
	for k, v in pairs(vals) do
		local slot = statusLabels[k]
		if slot and slot.para then SafeSetPara(slot.para, v) end
	end
end
task.defer(UpdateServerStatusTab)

SyncAutoLoadQueue()
SyncBoatLoop()
if Config.AutoBuyHakiColor then task.spawn(RunAutoBuyHakiLoop) end
if Config.AutoYamaHop then task.spawn(RunAutoYamaLoop) end
if Config.AutoTushitaHop then task.spawn(RunAutoTushitaLoop) end

task.spawn(function()
	while envStore.__TAWXM_GEN__ == MY_GEN do
		task.wait(10)
		pcall(SaveAllConfig)
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.RightControl then
		pcall(ToggleWindowUI)
	end
end)

task.spawn(function()
	while envStore.__TAWXM_GEN__ == MY_GEN do
		task.wait(0.5)
		pcall(UpdateServerStatusTab)
		JoinTeam(Config.JoinTeam)
		EnableArmamentHaki()

		local now = os.clock()
		if hopNoticeText and now >= hopNoticeUntil then hopNoticeText = nil end
		if seaNoticeText ~= "" and now >= seaNoticeUntil then seaNoticeText = "" end

		local targetName = Config.HopTarget
		local isBoss, isEvent, isIsland = IsBossTarget(targetName), IsEventTarget(targetName), IsIslandTarget(targetName)
		local seaMismatch = (Config.AutoHop and isBoss) and CheckBossSeaMismatch(targetName, false) or false
		local _, isBossAlive = nil, false
		if not seaMismatch and isBoss then _, isBossAlive = FindLiveBoss(targetName) end
		local eventOk, eventLabel = false, nil
		if isEvent or isIsland then eventOk, eventLabel = CheckEventOrNpcPresent(targetName) end

		local hasTargetHere = (isBoss and isBossAlive) or ((isEvent or isIsland) and eventOk)
		SetTopBarWorking((Config.AutoHop == true and not hasTargetHere) or hopInFlight == true or Config.AutoPirate == true or Config.AutoSailSea == true or boatState.loopRunning == true)

		if hasTargetHere or not Config.AutoHop or seaMismatch then
			checkMissingSince = nil
		elseif not checkMissingSince then
			checkMissingSince = now
		end

		if hopNoticeText and now < hopNoticeUntil then
			SetTopBarText(hopNoticeText)
		elseif not seaMismatch then
			if now < seaNoticeUntil and seaNoticeText ~= "" then
				SetTopBarText(seaNoticeText)
			elseif Config.AutoHop and hasTargetHere then
				SetTopBarText("Found " .. tostring(eventLabel or targetName) .. " (Hold)")
			elseif Config.AutoHop and checkMissingSince then
				local remain = math.max(0, math.ceil(HOP_CHECK_SECONDS - (now - checkMissingSince)))
				if remain > 0 then
					local prefix = isBoss and "Check Boss " or (isIsland and "Check Island " or "Check Event ")
					SetTopBarText(prefix .. tostring(remain) .. "s")
				elseif not hopInFlight and not busy and now >= noServerRetryAt and (now - lastHopTry) >= Config.HopDelay then
					lastHopTry = now
					task.spawn(function() HopToServer(targetName, false) end)
				end
			elseif isBoss and isBossAlive then
				SetTopBarText("Boss " .. tostring(targetName))
			elseif (isEvent or isIsland) and eventOk then
				SetTopBarText(eventLabel or targetName)
			elseif questStatusLabel then
				SetTopBarText(questStatusLabel)
			elseif activeBuyLabel then
				SetTopBarText(activeBuyLabel)
			elseif Config.AutoFarmTarget and isBoss and not isBossAlive then
				SetTopBarText("Wait " .. targetName)
			elseif activeFightLabel then
				SetTopBarText(activeFightLabel)
			else
				SetTopBarText("tawxm")
			end
		end
	end
end)

local doubleDmgState = { lastSwapAt = 0, phase = "Melee" }
local function StepDoubleDamage()
	if not Config.DoubleDamage or not Config.FastAttack then return end
	local now = os.clock()
	if (now - doubleDmgState.lastSwapAt) < 0.65 then return end
	local char, hum = GetCharState()
	local bp = GetBackpack()
	if not char or not hum or not bp then return end

	local melee, fruit = nil, nil
	for _, place in ipairs({ char, bp }) do
		for _, t in ipairs(place:GetChildren()) do
			if t:IsA("Tool") then
				local k = AttackEngine.ClassifyTool(t)
				if not melee and k == "Melee" then melee = t
				elseif not fruit and k == "Fruit" then fruit = t end
			end
		end
	end
	if not melee or not fruit then return end

	doubleDmgState.lastSwapAt = now
	if doubleDmgState.phase == "Melee" then
		doubleDmgState.phase = "Fruit"
		if melee.Parent ~= char then pcall(function() hum:EquipTool(melee) end) end
		pcall(function() melee:Activate() end)
	else
		doubleDmgState.phase = "Melee"
		if fruit.Parent ~= char then pcall(function() hum:EquipTool(fruit) end) end
		pcall(function() fruit:Activate() end)
	end
end

RunService.Heartbeat:Connect(function(dt)
	if envStore.__TAWXM_GEN__ ~= MY_GEN then return end
	activeFightLabel, questStatusLabel = nil, nil
	if Config.AutoYamaHop or Config.AutoTushitaHop then
		return
	elseif Config.AutoPullLever then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then TravelToSea("Sea 3"); return end
		if StepExitCursedShipIfNeeded(dt) then return end
		StepAutoPullLever(dt)
	else
		if Config.AutoSailSea then
			SyncBoatLoop()
		elseif Config.TweenToMirage then
			if StepExitCursedShipIfNeeded(dt) then return end
			StepTweenToMirage(dt)
		elseif Config.AutoPirate then
			if StepExitCursedShipIfNeeded(dt) then return end
			StepCastleRaidLogic(dt, true)
		elseif Config.AutoFarmTarget and Config.HopTarget == "Raid Castle" then
			if StepExitCursedShipIfNeeded(dt) then return end
			StepCastleRaidLogic(dt, Config.AutoHop == true)
		elseif Config.AutoFarmTarget and IsBossTarget(Config.HopTarget) then
			local isCursedCaptain = string.lower(tostring(Config.HopTarget)):find("cursed captain", 1, true) ~= nil
			if not isCursedCaptain and StepExitCursedShipIfNeeded(dt) then return end
			local bossPart, isBossAlive, bossModel = FindLiveBoss(Config.HopTarget)
			if isBossAlive and IsModelAlive(bossPart) then
				if bossModel then HookBossDeathWatcher(bossModel, Config.HopTarget) end
				lockedBossPart = bossPart
				StepFollowTarget(lockedBossPart, "Fight Boss " .. tostring(Config.HopTarget), dt)
			else
				lockedBossPart = nil; cakeDomainEntered = false; cakeQueenSleighCalled = false; cakeQueenCutsceneUntil = 0
			end
		elseif Config.AutoBuyHakiColor then
			if StepExitCursedShipIfNeeded(dt) then return end
			StepAutoBuyHakiColor(dt, false)
		else
			lockedBossPart, activeBuyLabel = nil, nil
		end
	end
	pcall(StepDoubleDamage)
end)
