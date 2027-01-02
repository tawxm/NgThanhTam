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
local VirtualInputManager = game:GetService("VirtualInputManager")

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
local WEBHOOK_AVATAR_URL = "https://cdn.discordapp.com/attachments/1581165282922078328/1588748043384266894/file_0000000023d48211ada9f0d3d84e191e_1.png?ex=6b39b46b&is=6b3862eb&hm=741c79449b12773a953db80370a0b3a045b455065ce6632ee31c0d345ced0ac8&"
local CONFIG_FILE_PATH = string.format("tawxm_hopboss_config_%d.json", tonumber(LocalPlayer.UserId) or 0)

local FOUR_HOURS = 4 * 3600
local CASTLE_POS = Vector3.new(-5060.4, 317.0, -3193.2)
local CASTLE_CHECK_POS = Vector3.new(-5400, 314, -2900)
local CASTLE_RADIUS = 1800
local CAKE_PRINCE_DOUGH_POS = Vector3.new(-2134.81, 70.46, -12400.38)
local CAKE_QUEEN_CALL_MAX_DIST = 2500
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
local TOPBAR_IDLE_TTL = 5.0
local NOTICE_TTL = 3.5
local STUDS_PER_METER = 3.5714

local CONG = {
	SeaToHydra   = Vector3.new(-5027.0, 317.0, -3206.7),
	HydraToSea   = Vector3.new(5650.9, 1015.7, -350.4),
	SeaToMansion = Vector3.new(-5060.4, 317.0, -3193.2),
	MansionToSea = Vector3.new(-12464.0, 395.0, -7567.0),
	SeaToTiki    = Vector3.new(-5096.1, 317.0, -3179.0),
	TikiToSea    = Vector3.new(-16799.0, 84.0, 291.0),
}

local GATE_DEFS = {
	SeaToMansion = { Folder = "Boat Castle", Model = "MapTeleportA", Fallback = CONG.SeaToMansion, DestIsland = "Mansion" },
	MansionToSea = { Folder = "Turtle",      Model = "MapTeleportB", Fallback = CONG.MansionToSea, DestIsland = "SeaCastle" },
	SeaToHydra   = { Folder = "Boat Castle", Model = "MapTeleportB", Fallback = CONG.SeaToHydra,   DestIsland = "Hydra" },
	HydraToSea   = { Folder = "Waterfall",   Model = "MapTeleportA", Fallback = CONG.HydraToSea,   DestIsland = "SeaCastle" },
	TikiToSea    = { Folder = "TikiOutpost", Model = "MapTeleportC", Fallback = CONG.TikiToSea,    DestIsland = "SeaCastle" },
	SeaToTiki    = { Folder = "Boat Castle", Model = "MapTeleportC", Fallback = CONG.SeaToTiki,    DestIsland = "Tiki" },
}

local function GetLiveGatePos(gateKey)
	local def = GATE_DEFS[gateKey]
	if not def then return nil, false end
	local map = workspace:FindFirstChild("Map")
	local folder = map and map:FindFirstChild(def.Folder)
	local model = folder and folder:FindFirstChild(def.Model)
	local hit = model and model:FindFirstChild("Hitbox")
	if hit and hit:IsA("BasePart") then
		def.Fallback = hit.Position
		return hit.Position, true
	end
	return def.Fallback, false
end

local YAMA_KATANA_POS = Vector3.new(5251.9, 18, 453.7)
local TUSHITA_DOOR_POS = Vector3.new(5148.0, 162.4, 910.5)
local TUSHITA_TORCHES = {
	Vector3.new(-10752, 417, -9366), Vector3.new(-11672, 334, -9474),
	Vector3.new(-12132, 521, -10655), Vector3.new(-13336, 486, -6985),
	Vector3.new(-13489, 332, -7925),
}

local ISLAND_CENTERS = {
	{ Name = "SeaCastle", Pos = Vector3.new(-5060.4, 317.0, -3193.2) },
	{ Name = "Tiki", Pos = Vector3.new(-16799.0, 84.0, 291.0) },
	{ Name = "Hydra", Pos = Vector3.new(5650.9, 1015.7, -350.4) },
	{ Name = "GreatTree", Pos = Vector3.new(2828.0, 14896.0, 105.0) },
	{ Name = "Mansion", Pos = Vector3.new(-12464.0, 395.0, -7567.0) },
	{ Name = "Port", Pos = Vector3.new(-289.0, 43.0, 5580.0) },
	{ Name = "SeaOfTreats", Pos = Vector3.new(-2095.0, 70.0, -12395.0) },
	{ Name = "Cafe", Pos = Vector3.new(-382.0, 73.0, 290.0) },
	{ Name = "Jungle", Pos = Vector3.new(-1249.0, 12.0, 342.0) },
}

local ISLAND_CENTER_BY_NAME = {}
for _, isl in ipairs(ISLAND_CENTERS) do ISLAND_CENTER_BY_NAME[isl.Name] = isl.Pos end

local PORTAL_ROUTES = {
	["SeaCastle->Hydra"]     = { Name = "SeaToHydra",   DestIsland = "Hydra",     GateKey = "SeaToHydra",   DestKey = "HydraToSea" },
	["Hydra->SeaCastle"]     = { Name = "HydraToSea",   DestIsland = "SeaCastle", GateKey = "HydraToSea",   DestKey = "SeaToHydra" },
	["SeaCastle->Mansion"]   = { Name = "SeaToMansion", DestIsland = "Mansion",   GateKey = "SeaToMansion", DestKey = "MansionToSea" },
	["Mansion->SeaCastle"]   = { Name = "MansionToSea", DestIsland = "SeaCastle", GateKey = "MansionToSea", DestKey = "SeaToMansion" },
	["SeaCastle->Tiki"]      = { Name = "SeaToTiki",    DestIsland = "Tiki",      GateKey = "SeaToTiki",    DestKey = "TikiToSea" },
	["Tiki->SeaCastle"]      = { Name = "TikiToSea",    DestIsland = "SeaCastle", GateKey = "TikiToSea",    DestKey = "SeaToTiki" },
	["GreatTree->SeaCastle"] = { Name = "HydraToSea",   DestIsland = "SeaCastle", GateKey = "HydraToSea",   DestKey = "SeaToHydra" },
	["Port->SeaCastle"]      = { Name = "HydraToSea",   DestIsland = "SeaCastle", GateKey = "HydraToSea",   DestKey = "SeaToHydra" },
}

local HakiColorOptions = { "Pure Red", "Snow White", "Winter Sky" }
local TeamOptions = { "Marines", "Pirates" }
local DefaultBoatOptions = { "Sleigh", "Dinghy", "GoSoap", "Lantern", "PirateGrandBrigade", "MarineGrandBrigade" }

local Config = {
	AutoHop = false,
	HopTarget = "Dough King",
	ManualTarget = "Dough King",
	HopDelay = 2,
	HopSearchTimeout = 6,

	JoinTeam = "Marines",
	AutoFarmTarget = false,
	AutoPirate = false,
	TweenToMirage = false,
	TweenToPrehistoric = false,
	TweenToKitsune = false,
	TweenToFrozen = false,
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
	FruitInterval = 0.08,
	GunInterval = 0.12,
	GunReloadWait = 0.15,
	RescanInterval = 2.0,
	AutoEquipWhenFarming = true,
	DebugGun = false,
	UseIslandPortals = true,
	PortalMinDist = 1400,
	UseBoatForSeaEvent = false,
	SelectedBoat = "Sleigh",
	WalkOnWater = false,

	EspPlayers = false,
	EspBosses = false,
	EspSeaEventIslands = false,
	EspColor = Color3.fromRGB(255, 60, 60),
}

local GameNotiModule = nil
task.spawn(function()
	pcall(function()
		local m = ReplicatedStorage:FindFirstChild("Notification")
		if m and m:IsA("ModuleScript") then GameNotiModule = require(m) end
	end)
end)

local function SendGameNotification(colorName, text)
	local msg = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if msg == "" then return end
	local formatted = "<Color=" .. tostring(colorName or "Yellow") .. ">" .. msg .. "<Color=/>"
	if GameNotiModule and type(GameNotiModule.new) == "function" then
		local ok = pcall(function()
			local n = GameNotiModule.new(formatted)
			if n and type(n.Display) == "function" then n:Display() end
		end)
		if ok then return end
	end
	pcall(function()
		local m = ReplicatedStorage:FindFirstChild("Notification")
		if m and m:IsA("ModuleScript") then
			GameNotiModule = require(m)
			local n = GameNotiModule.new(formatted)
			if n and type(n.Display) == "function" then n:Display() end
		end
	end)
end

local Core = {}
function Core.Alive() return envStore.__TAWXM_GEN__ == MY_GEN end

function Core.GetGuiRoots()
	local roots = {}
	local function add(r)
		if typeof(r) == "Instance" and not table.find(roots, r) then table.insert(roots, r) end
	end
	add(LocalPlayer:FindFirstChild("PlayerGui"))
	pcall(function() add(CoreGui) end)
	pcall(function() if type(gethui) == "function" then add(gethui()) end end)
	return roots
end

function Core.GetGuiParent()
	local ok, g = pcall(function() return gethui and gethui() end)
	if ok and typeof(g) == "Instance" then return g end
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:FindFirstChild("PlayerGui")
	if pg then return pg end
	local ok2, cg = pcall(function() return CoreGui end)
	if ok2 and typeof(cg) == "Instance" then return cg end
	return LocalPlayer:WaitForChild("PlayerGui", 5)
end

local function DestroyOldUI()
	pcall(function()
		if envStore.__TAWXM_SN_WINDOW__ and type(envStore.__TAWXM_SN_WINDOW__.Destroy) == "function" then
			pcall(function() envStore.__TAWXM_SN_WINDOW__:Destroy() end)
		end
		envStore.__TAWXM_SN_WINDOW__ = nil
		for _, root in ipairs(Core.GetGuiRoots()) do
			for _, obj in ipairs(root:GetDescendants()) do
				if obj:IsA("ScreenGui") and (
					obj.Name == "TawxmTopBar"
					or obj.Name == "TawxmESP"
					or obj.Name == "AutoThuyen"
					or obj.Name == "TawxmFallbackUI"
					or tostring(obj:GetAttribute("TawxmUI")) == "1"
					or string.lower(obj.Name):find("scriptnow", 1, true)
					or string.lower(obj.Name):find("sn_toggle", 1, true)
				) then
					pcall(function() obj:Destroy() end)
				end
			end
		end
	end)
end
DestroyOldUI()

local function CanFileIO()
	return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
end

function Core.SaveConfig()
	if not CanFileIO() then return false end
	local payload = {}
	for k, v in pairs(Config) do
		local tv = type(v)
		if tv == "boolean" or tv == "number" or tv == "string" then payload[k] = v end
	end
	local okEnc, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
	if not okEnc or type(encoded) ~= "string" then return false end
	return pcall(function() writefile(CONFIG_FILE_PATH, encoded) end)
end

function Core.LoadConfig()
	if not CanFileIO() then return false end
	local okExists, exists = pcall(isfile, CONFIG_FILE_PATH)
	if not okExists or not exists then return false end
	local okRead, raw = pcall(readfile, CONFIG_FILE_PATH)
	if not okRead or type(raw) ~= "string" or raw == "" then return false end
	local okDec, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
	if not okDec or type(decoded) ~= "table" then return false end
	for k, defaultVal in pairs(Config) do
		local v = decoded[k]
		if v ~= nil and type(v) == type(defaultVal) then Config[k] = v end
	end
	if type(decoded.EspMirageGear) == "boolean" and decoded.EspSeaEventIslands == nil then
		Config.EspSeaEventIslands = decoded.EspMirageGear
	end
	if Config.JoinTeam ~= "Pirates" and Config.JoinTeam ~= "Marines" then Config.JoinTeam = "Marines" end
	if not Config.SelectedBoat or Config.SelectedBoat == "" or string.lower(Config.SelectedBoat):find("marinegu", 1, true) then
		Config.SelectedBoat = "Sleigh"
	end
	return true
end
pcall(Core.LoadConfig)

local lastConfigSaveAt = 0
function Core.MarkConfigDirty(immediate)
	local now = os.clock()
	if immediate or (now - lastConfigSaveAt) >= 0.35 then lastConfigSaveAt = now; pcall(Core.SaveConfig) end
end

function Core.HttpGet(url)
	local ok, raw = pcall(function() return game:HttpGet(url, true) end)
	if ok and type(raw) == "string" and raw ~= "" then return raw end
	local ok2, raw2 = pcall(function() return game:HttpGet(url) end)
	if ok2 and type(raw2) == "string" and raw2 ~= "" then return raw2 end
	for _, fn in ipairs({ request, type(http) == "table" and http.request, type(syn) == "table" and syn.request, http_request }) do
		if type(fn) == "function" then
			local okR, r = pcall(fn, { Url = url, Method = "GET", Headers = { ["User-Agent"] = "Mozilla/5.0" } })
			if okR and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
		end
	end
	return nil
end

function Core.CommF()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	return (commF and commF:IsA("RemoteFunction")) and commF or nil
end

function Core.InvokeCommF(...)
	local commF = Core.CommF()
	if not commF then return nil end
	local args = table.pack(...)
	local ok, res = pcall(function() return commF:InvokeServer(table.unpack(args, 1, args.n)) end)
	return ok and res or nil
end

function Core.CommE()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commE = remotes and remotes:FindFirstChild("CommE")
	return (commE and commE:IsA("RemoteEvent")) and commE or nil
end

local function GetCurrentSea()
	local SeaByPlaceId = {
		[2753915549] = "Sea 1", [4442272183] = "Sea 2", [7449423635] = "Sea 3",
		[79091703265657] = "Sea 2", [100117331123089] = "Sea 3",
	}
	if SeaByPlaceId[game.PlaceId] then return SeaByPlaceId[game.PlaceId] end
	local map = workspace:FindFirstChild("Map")
	if map then
		if map:FindFirstChild("Turtle") or map:FindFirstChild("TikiOutpost") or map:FindFirstChild("Castle on the Sea") then return "Sea 3" end
		if map:FindFirstChild("Dressrosa") or map:FindFirstChild("Cafe") or map:FindFirstChild("Swan") then return "Sea 2" end
		if map:FindFirstChild("Jungle") or map:FindFirstChild("MarineStarter") or map:FindFirstChild("Prison") then return "Sea 1" end
	end
	return "Unknown Sea"
end

local lastServerCountCache = 0

function Core.SendBossWebhook(bossName, serverCount)
	local url = tostring(Config.WebhookUrl or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if url == "" then return false, "Webhook URL empty" end
	local cleanBoss = tostring(bossName or "Boss")
	local jobId = tostring(game.JobId ~= "" and game.JobId or "Unknown")
	local sea = GetCurrentSea()
	local countVal = tonumber(serverCount) or lastServerCountCache or 0
	local payload = {
		username = "tawxm", avatar_url = WEBHOOK_AVATAR_URL,
		embeds = {{
			title = "tawxm • Boss Defeat",
			description = string.format("**Username:** `%s`\n**Boss Defeat:** `%s`\n**Sea / Place:** `%s / %d`\n**Server:** `%d` (`%s`)", LocalPlayer.Name, cleanBoss, sea, game.PlaceId, countVal, jobId),
			color = 5793266, thumbnail = { url = WEBHOOK_AVATAR_URL },
			footer = { text = "tawxm • Boss Defeat" }, timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
		}},
	}
	local okEnc, body = pcall(function() return HttpService:JSONEncode(payload) end)
	if not okEnc or type(body) ~= "string" then return false, "JSON encode failed" end
	local headers = { ["Content-Type"] = "application/json" }
	for _, fn in ipairs({ request, type(http) == "table" and http.request, type(syn) == "table" and syn.request, http_request }) do
		if type(fn) == "function" then
			local ok, res = pcall(fn, { Url = url, Method = "POST", Headers = headers, Body = body })
			if ok then
				local code = type(res) == "table" and (res.StatusCode or res.status_code) or 200
				if code >= 200 and code < 300 then return true, "OK" end
			end
		end
	end
	local okPost = pcall(function() HttpService:PostAsync(url, body, Enum.HttpContentType.ApplicationJson) end)
	return okPost and true or false, okPost and "OK" or "Request failed"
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
for _, b in ipairs(BossList) do BossTargets[b.Name] = true; BossSeaMap[b.Name] = b.Sea end
BossTargets["rip_indra"] = true; BossSeaMap["rip_indra"] = "Sea 3"

local SeaTravelArgs = { ["Sea 1"] = { "TravelMainland" }, ["Sea 2"] = { "TravelDressrosa" }, ["Sea 3"] = { "TravelZou" } }

local SetTopBarText = function(_) end
local SetTopBarWorking = function(_) end
local ToggleWindowUI = function() end
local UI_Controls = {}

local actionBarExpiresAt = 0
local lastActionBarText = ""
local lastActionBarAt = 0

local function ClearActionBar()
	actionBarExpiresAt = 0
	lastActionBarText = ""
	lastActionBarAt = 0
	SetTopBarText("Idle")
end

local function SetActionBar(kind, detail)
	local text
	if kind == "boat" then
		text = (detail and detail ~= "" and detail) or "Drive boat"
	elseif kind == "fight" then
		text = "Fight" .. (detail and detail ~= "" and (" • " .. detail) or "")
	elseif kind == "tween" then
		text = "Tween" .. (detail and detail ~= "" and (" • " .. detail) or "")
	else
		return
	end
	local now = os.clock()
	actionBarExpiresAt = now + TOPBAR_IDLE_TTL
	if text == lastActionBarText and (now - lastActionBarAt) < 0.2 then return end
	lastActionBarText, lastActionBarAt = text, now
	SetTopBarText(text)
end

local NoticeThrottle = { lastKey = "", lastAt = 0 }
local function PushUINotice(title, content, _, colorName)
	local msg = tostring(content or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if msg == "" then return end
	local key = tostring(title or "tawxm") .. "|" .. msg:gsub("%d+", "#")
	local now = os.clock()
	if key == NoticeThrottle.lastKey and (now - NoticeThrottle.lastAt) < 2.2 then return end
	NoticeThrottle.lastKey, NoticeThrottle.lastAt = key, now
	local col = colorName
	if not col then
		local t = string.lower(tostring(title or ""))
		if t:find("hop", 1, true) then col = "Blue"
		elseif t:find("status", 1, true) then col = "Yellow"
		else col = "Green" end
	end
	SendGameNotification(col, (title and title ~= "" and (title .. ": ") or "") .. msg)
end

local function PushNotice(txt, ttl) PushUINotice("tawxm", txt, ttl or NOTICE_TTL, "Green") end
local function SetHopNotice(txt, ttl) PushUINotice("Auto Hop", txt, ttl or NOTICE_TTL, "Red") end
local function SetTopBarStatus(txt, _)
	local s = tostring(txt or "")
	local low = string.lower(s)
	if low:find("boat", 1, true) or low:find("sleigh", 1, true) or low:find("seat", 1, true) or low:find("reverse", 1, true) then
		SetActionBar("boat", s)
	elseif low:find("fight", 1, true) or low:find("raid", 1, true) then
		SetActionBar("fight", s:gsub("^Fighting%s*", ""))
	elseif low:find("tween", 1, true) or low:find("fly", 1, true) or low:find("mirage", 1, true) or low:find("portal", 1, true) then
		SetActionBar("tween", s)
	else
		PushUINotice("Status", s, 3, "Yellow")
	end
end

local function HasAnyActionBarFeature()
	return Config.AutoFarmTarget
		or Config.AutoPirate
		or Config.TweenToMirage
		or Config.TweenToPrehistoric
		or Config.TweenToKitsune
		or Config.TweenToFrozen
		or Config.AutoYamaHop
		or Config.AutoTushitaHop
		or Config.AutoPullLever
		or Config.AutoBuyHakiColor
end

local function SetToggleValue(key, val)
	Config[key] = val
	Core.MarkConfigDirty(false)
	local ctrl = UI_Controls[key]
	if ctrl and type(ctrl.Set) == "function" then pcall(function() ctrl:Set(val, true) end) end
	if not val and not HasAnyActionBarFeature() then ClearActionBar() end
end

local CharNav = {}
local cachedChar, cachedHum, cachedHrp, cachedParts, lastPartCacheAt = nil, nil, nil, {}, 0
local waterWalkPart = nil
local portalState = { lastUseAt = 0, holdUntil = 0, lastPos = nil, lastRouteName = nil, stuckCount = 0, unlockCheckedAt = -100, unlocked = true }
local cakeDomainEntered, cakeDomainCooldownUntil, lastCakeCallAt = false, 0, 0

function CharNav.IsAlive(inst) return typeof(inst) == "Instance" and inst.Parent ~= nil end

function CharNav.GetHRP(model)
	if not CharNav.IsAlive(model) then return nil end
	return model:FindFirstChild("Head")
		or model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("UpperTorso")
		or model:FindFirstChild("Torso")
		or model.PrimaryPart
end

function CharNav.GetState()
	local char = LocalPlayer.Character
	if char ~= cachedChar then
		cachedChar = char
		cachedHum = char and char:FindFirstChildOfClass("Humanoid") or nil
		cachedHrp = char and (char:FindFirstChild("HumanoidRootPart") or CharNav.GetHRP(char)) or nil
		lastPartCacheAt = 0
	end
	if not CharNav.IsAlive(cachedChar) or not cachedHum or not cachedHrp or cachedHum.Health <= 0 then return nil, nil, nil end
	local now = os.clock()
	if (now - lastPartCacheAt) > 1.5 then
		lastPartCacheAt = now
		table.clear(cachedParts)
		for _, d in ipairs(cachedChar:GetChildren()) do if d:IsA("BasePart") then table.insert(cachedParts, d) end end
	end
	return cachedChar, cachedHum, cachedHrp
end

function CharNav.NoClip()
	for i = 1, #cachedParts do
		local p = cachedParts[i]
		if CharNav.IsAlive(p) then p.CanCollide = false end
	end
end

function CharNav.TeleportDirect(pos, lookAtPos)
	local char, hum, hrp = CharNav.GetState()
	if not char or not hum or not hrp or not pos then return false end
	CharNav.NoClip()
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = lookAtPos and CFrame.lookAt(pos, lookAtPos) or CFrame.new(pos)
	return true
end

function CharNav.NearestIsland(pos)
	local bestName, bestDist = nil, math.huge
	for _, isl in ipairs(ISLAND_CENTERS) do
		local d = (isl.Pos - pos).Magnitude
		if d < bestDist then bestDist = d; bestName = isl.Name end
	end
	return bestName, bestDist
end

function CharNav.CallSantaOrDomain(reasonLabel)
	local now = os.clock()
	if (now - lastCakeCallAt) < 12 then return false end
	lastCakeCallAt = now
	SetActionBar("tween", reasonLabel or "Cake Domain")
	pcall(function() Core.InvokeCommF("CakePrinceSpawner") end)
	CharNav.TeleportDirect(CAKE_PRINCE_DOUGH_POS, CAKE_PRINCE_DOUGH_POS + Vector3.new(0, 0, -10))
	return true
end

function CharNav.FindPortalRoute(fromPos, targetPos)
	local fromIsland = CharNav.NearestIsland(fromPos)
	local toIsland, distToCenter = CharNav.NearestIsland(targetPos)
	if not fromIsland or not toIsland then return nil end
	if fromIsland == "SeaOfTreats" and toIsland ~= "SeaOfTreats" then
		return { Name = "SeaOfTreatsToCastle", DestIsland = "SeaCastle", DirectCastle = true }
	end
	if fromIsland == "GreatTree" or fromIsland == "Port" then
		if toIsland ~= fromIsland then
			return PORTAL_ROUTES[fromIsland .. "->SeaCastle"]
		end
	end
	local connectedIsland = toIsland
	if not PORTAL_ROUTES[fromIsland .. "->" .. connectedIsland] and not PORTAL_ROUTES[fromIsland .. "->SeaCastle"] then
		local bestLinked, bestLinkedDist = nil, math.huge
		for _, isl in ipairs(ISLAND_CENTERS) do
			if PORTAL_ROUTES[fromIsland .. "->" .. isl.Name] then
				local d = (isl.Pos - targetPos).Magnitude
				if d < bestLinkedDist then bestLinkedDist = d; bestLinked = isl.Name end
			end
		end
		if bestLinked and bestLinkedDist < (distToCenter or math.huge) + 1200 then connectedIsland = bestLinked end
	end
	if fromIsland == connectedIsland then return nil end
	local directKey = fromIsland .. "->" .. connectedIsland
	if PORTAL_ROUTES[directKey] then return PORTAL_ROUTES[directKey] end
	if connectedIsland == "SeaCastle" then return PORTAL_ROUTES[fromIsland .. "->SeaCastle"] end
	if fromIsland == "SeaCastle" then return PORTAL_ROUTES["SeaCastle->" .. connectedIsland] end
	return nil
end

function CharNav.TryPortal(targetPos, dt, onStatus)
	if not Config.UseIslandPortals or not targetPos then return false end
	local _, _, hrp = CharNav.GetState()
	if not hrp then return false end
	local now = os.clock()
	if (now - portalState.unlockCheckedAt) > 60 then
		portalState.unlockCheckedAt = now
		local u = Core.InvokeCommF("GetUnlockables")
		if type(u) == "table" then portalState.unlocked = (u.DefeatedIndraTrueForm == true) end
	end
	if not portalState.unlocked then return false end
	if now < portalState.holdUntil then
		local moved = portalState.lastPos and (hrp.Position - portalState.lastPos).Magnitude or 0
		if moved > 450 then portalState.holdUntil = 0; portalState.stuckCount = 0; return false end
		CharNav.NoClip(); hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
		if onStatus then onStatus(tostring(portalState.lastDestIsland or "Island")) end
		return true
	end
	local route = CharNav.FindPortalRoute(hrp.Position, targetPos)
	if not route then return false end
	if route.DirectCastle then
		local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
		if onStatus then onStatus("Castle") end
		CharNav.NoClip(); hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
		local delta = CASTLE_POS - hrp.Position
		local dist = delta.Magnitude
		if dist <= 16 then return false end
		local nextPos = dist > (Config.GlideSpeed * realDt) and (hrp.Position + delta.Unit * Config.GlideSpeed * realDt) or CASTLE_POS
		hrp.CFrame = CFrame.lookAt(nextPos, CASTLE_POS)
		return true
	end
	local entrancePos = GetLiveGatePos(route.GateKey)
	local destPos = GetLiveGatePos(route.DestKey)
	if not entrancePos or not destPos then return false end
	local curIsland = CharNav.NearestIsland(hrp.Position)
	if curIsland == route.DestIsland and (hrp.Position - targetPos).Magnitude < Config.PortalMinDist then return false end
	if (destPos - targetPos).Magnitude + 500 >= (hrp.Position - targetPos).Magnitude and curIsland ~= "SeaCastle" and curIsland ~= "GreatTree" and curIsland ~= "Port" then return false end
	portalState.lastDestIsland = route.DestIsland
	local distToPortal = (hrp.Position - entrancePos).Magnitude
	if distToPortal > 16 then
		local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
		if onStatus then onStatus(tostring(route.DestIsland or "Island")) end
		CharNav.NoClip(); hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
		local delta = entrancePos - hrp.Position
		local nextPos = distToPortal > (Config.GlideSpeed * realDt) and (hrp.Position + delta.Unit * Config.GlideSpeed * realDt) or entrancePos
		hrp.CFrame = CFrame.lookAt(nextPos, entrancePos)
		return true
	end
	if (now - portalState.lastUseAt) >= 2.2 then
		portalState.lastUseAt = now; portalState.lastPos = hrp.Position; portalState.lastRouteName = route.Name
		portalState.holdUntil = now + 2.2
		Core.InvokeCommF("requestEntrance", entrancePos)
		portalState.stuckCount = portalState.stuckCount + 1
		if portalState.stuckCount >= 3 then portalState.stuckCount = 0; portalState.holdUntil = 0; return false end
	end
	if onStatus then onStatus(tostring(route.DestIsland or "Island")) end
	return true
end

function CharNav.GlideTo(pos, label, dt, fallbackIslandCenter, onStatus)
	local char, hum, hrp = CharNav.GetState()
	if not char or not hum or not hrp then return false end
	local goalPos = pos
	if fallbackIslandCenter then
		local islName = CharNav.NearestIsland(pos)
		local center = islName and ISLAND_CENTER_BY_NAME[islName]
		if center and (hrp.Position - pos).Magnitude > 900 then goalPos = center end
	end
	if CharNav.TryPortal(goalPos, dt, function(dest) if onStatus then onStatus(dest) end end) then return false end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	if onStatus then onStatus(tostring(label or "Destination")) end
	local targetPos = goalPos + Vector3.new(0, 3, 0)
	local delta = targetPos - hrp.Position
	local dist = delta.Magnitude
	CharNav.NoClip(); hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	if dist <= 8 then return true end
	local maxStep = Config.GlideSpeed * realDt
	local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos
	hrp.CFrame = CFrame.lookAt(nextPos, goalPos)
	return false
end

function CharNav.IsInsideCursedShip()
	local _, _, hrp = CharNav.GetState()
	return hrp and hrp.Position.Z > 25000 or false
end

function CharNav.ExitCursedShipIfNeeded(dt, onStatus)
	if not CharNav.IsInsideCursedShip() then return false end
	return not CharNav.GlideTo(CURSED_SHIP_EXIT_POS, "Cursed Ship", dt, false, function(lbl) if onStatus then SetActionBar("tween", lbl) end end)
end

function CharNav.ResetDomainState() cakeDomainEntered = false end

function CharNav.EnterCakeDomainIfNeeded(bossName, targetPos, bossAlive, onStatus)
	local _, _, hrp = CharNav.GetState()
	if not hrp then return false end
	local now = os.clock()
	if bossName == "Cake Prince" or bossName == "Dough King" then
		local distToPortal = (hrp.Position - CAKE_PRINCE_DOUGH_POS).Magnitude
		local distToBoss = targetPos and (hrp.Position - targetPos).Magnitude or math.huge
		if distToBoss <= 220 then cakeDomainEntered = true; return false end
		if cakeDomainEntered and distToPortal > 400 and distToBoss > 600 then cakeDomainEntered = false end
		if not cakeDomainEntered and distToPortal > 120 and distToPortal <= CAKE_QUEEN_CALL_MAX_DIST and now >= cakeDomainCooldownUntil then
			cakeDomainEntered = true; cakeDomainCooldownUntil = now + 8
			CharNav.CallSantaOrDomain(bossName)
			if onStatus then onStatus(bossName) end
			return true
		end
		return false
	end
	if bossName == "Cake Queen" and bossAlive and targetPos then
		if (hrp.Position - targetPos).Magnitude > CAKE_QUEEN_CALL_MAX_DIST then return false end
		local cam = workspace.CurrentCamera
		if cam and cam.CameraType == Enum.CameraType.Scriptable then
			if onStatus then onStatus("Cake Queen") end
			return true
		end
	end
	return false
end

task.spawn(function()
	while Core.Alive() do
		task.wait(0.08)
		if Config.WalkOnWater then
			local _, _, hrp = CharNav.GetState()
			if hrp then
				if not waterWalkPart or waterWalkPart.Parent ~= workspace then
					waterWalkPart = Instance.new("Part"); waterWalkPart.Name = "TawxmWaterWalkPart"
					waterWalkPart.Size = Vector3.new(28, 1, 28); waterWalkPart.Anchored = true; waterWalkPart.Transparency = 1; waterWalkPart.CanCollide = true
					waterWalkPart.Material = Enum.Material.SmoothPlastic; waterWalkPart.Parent = workspace
				end
				local surfaceY = WATER_SURFACE_Y
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { LocalPlayer.Character, waterWalkPart }
				local hit = workspace:Raycast(Vector3.new(hrp.Position.X, math.max(hrp.Position.Y, 60), hrp.Position.Z), Vector3.new(0, -140, 0), params)
				if hit and hit.Material == Enum.Material.Water then surfaceY = hit.Position.Y end
				waterWalkPart.CFrame = CFrame.new(hrp.Position.X, surfaceY - 0.5, hrp.Position.Z)
			end
		elseif waterWalkPart and waterWalkPart.Position.Y > -4000 then
			waterWalkPart.Position = Vector3.new(0, -5000, 0)
		end
	end
end)

local joinServerClock = os.clock()
local lastTeamJoinAt, lastBusoToggle, lastSeaTravelAt = 0, 0, 0
local queuedForCurrentTeleport = false

local function JoinTeam(teamName)
	local wanted = (teamName == "Pirates") and "Pirates" or "Marines"
	if LocalPlayer.Team and LocalPlayer.Team.Name == wanted then return true end
	local now = os.clock()
	if (now - lastTeamJoinAt) < 2.0 then return false end
	lastTeamJoinAt = now
	pcall(function() Core.InvokeCommF("SetTeam", wanted) end)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local choose = remotes and remotes:FindFirstChild("ChooseTeam")
	if choose and choose:IsA("RemoteFunction") then pcall(function() choose:InvokeServer(wanted) end)
	elseif choose and choose:IsA("RemoteEvent") then pcall(function() choose:FireServer(wanted) end) end
	return LocalPlayer.Team and LocalPlayer.Team.Name == wanted
end

local function EnableArmamentHaki()
	local char = LocalPlayer.Character
	if not char or char:FindFirstChild("HasBuso") then return end
	local now = os.clock()
	if (now - lastBusoToggle) < 1.5 then return end
	lastBusoToggle = now; Core.InvokeCommF("Buso")
end

local function QueueScriptOnTeleportOnce(code)
	if queuedForCurrentTeleport or type(code) ~= "string" or code == "" then return end
	local q = (type(queue_on_teleport) == "function" and queue_on_teleport)
		or (type(syn) == "table" and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
		or (type(fluxus) == "table" and type(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
	if q then queuedForCurrentTeleport = true; pcall(q, code) end
end

local function SyncAutoLoadQueue()
	if Config.AutoLoadScript then QueueScriptOnTeleportOnce(DEFAULT_AUTOLOAD_SCRIPT) end
end

local function PrepareForTeleport()
	pcall(Core.SaveConfig)
	SyncAutoLoadQueue()
	DestroyOldUI()
end

LocalPlayer.OnTeleport:Connect(function(state)
	if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
		envStore.__TAWXM_RUNNING__ = false
		PrepareForTeleport()
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.8); JoinTeam(Config.JoinTeam); EnableArmamentHaki()
end)

local function GetBackpack()
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:FindFirstChild("Backpack")
	return CharNav.IsAlive(bp) and bp or nil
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

local function FindIslandByNames(names)
	local map = workspace:FindFirstChild("Map")
	local wo = workspace:FindFirstChild("_WorldOrigin")
	local locations = wo and wo:FindFirstChild("Locations")
	for _, n in ipairs(names) do
		local obj = (map and map:FindFirstChild(n)) or (locations and locations:FindFirstChild(n))
		if obj then
			local pivot = obj:GetPivot()
			if pivot and pivot.Position.Magnitude > 50 then return obj end
		end
	end
	return nil
end

local function FindMirageIsland() return FindIslandByNames({ "MysticIsland", "Mirage Island" }) end
local function FindPrehistoricIsland() return FindIslandByNames({ "PrehistoricIsland", "Prehistoric Island" }) end
local function FindKitsuneIsland() return FindIslandByNames({ "KitsuneIsland", "Kitsune Island" }) end
local function FindFrozenDimension() return FindIslandByNames({ "FrozenDimension", "Frozen Dimension" }) end

local function FindBlueGear(island)
	if not island then return nil end
	for _, v in ipairs(island:GetDescendants()) do
		if v:IsA("MeshPart") and string.find(tostring(v.MeshId or ""), BLUE_GEAR_MESH_ID, 1, true) and v.Transparency < 1 then return v end
	end
	return nil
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

local function GetServerUptimeSec()
	local wo = workspace:FindFirstChild("_WorldOrigin")
	local locations = wo and wo:FindFirstChild("Locations")
	if locations and type(workspace.GetServerTimeNow) == "function" then
		local best
		for _, c in ipairs(locations:GetChildren()) do
			local t = c:GetAttribute("TimeIn")
			if type(t) == "number" and (not best or t < best) then best = t end
		end
		if best then
			local up = workspace:GetServerTimeNow() - best
			if up >= 0 then return math.floor(up) end
		end
	end
	local d = tonumber(workspace.DistributedGameTime) or 0
	if d > 1 then return math.floor(d) end
	return math.max(0, math.floor(os.clock() - joinServerClock))
end

local function IsBossTarget(name) return BossTargets[name] == true end
local function IsHakiColorTarget(name) return HakiColorTargets[name] == true end
local function IsEventTarget(name) return EventTargets[name] == true end
local function IsIslandTarget(name) return IslandTargets[name] == true end

local function CheckEventOrNpcPresent(targetName)
	local isFull, minsLeft = GetMoonState()
	if targetName == "FullMoon" then
		if isFull then return true, "Full Moon 100%" end
		if minsLeft and minsLeft >= 1 and minsLeft <= 5 then return true, string.format("Full Moon %ds", math.floor(minsLeft * 60)) end
		return false, nil
	elseif targetName == "NearFullMoon" then
		if isFull then return true, "Full Moon 100%" end
		if minsLeft and minsLeft >= 1 and minsLeft <= 10 then return true, string.format("Near Full Moon %ds", math.floor(minsLeft * 60)) end
		return false, nil
	elseif targetName == "Mirage" then
		local m = FindMirageIsland()
		return m ~= nil, m ~= nil and "Mirage Island" or nil
	elseif targetName == "Raid Castle" then
		local enemies = workspace:FindFirstChild("Enemies")
		if CharNav.IsAlive(enemies) then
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

local busy, hopInFlight, hopAttemptedThisServer, seaTravelAttempted = false, false, false, false
local tried, lastJobId, lastHopTry, hopGeneration = {}, nil, 0, 0
if type(game.JobId) == "string" and game.JobId ~= "" then tried[game.JobId] = true end
local checkMissingSince, noServerRetryAt, forceFreshNextHop = nil, 0, false
local tushitaTriedJobs = {}

local function NormalizeServerEntry(s)
	if type(s) ~= "table" then return nil end
	local jobId = s.jobid or s.jobId or s.id or s.guid
	if type(jobId) ~= "string" or jobId == "" or jobId == game.JobId or tried[jobId] then return nil end
	return {
		jobId = jobId, placeId = tonumber(s.placeid or s.placeId or s.rootPlaceId),
		players = tonumber(s.Players or s.players or s.playing), maxPlayers = tonumber(s.maxPlayers or s.maxplayer) or 12,
		name = tostring(s.name or s.boss or s.target or s.event or ""),
		created = tostring(s.createdAt or ""),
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
		local raw = Core.HttpGet(url)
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
	for i = #entries, 1, -1 do
		if entries[i].created ~= "" then
			local ok, t = pcall(DateTime.fromIsoDate, entries[i].created)
			if ok and t and DateTime.now().UnixTimestamp - t.UnixTimestamp > 300 then table.remove(entries, i) end
		end
	end
	table.sort(entries, function(a, b) return a.created > b.created end)
	lastServerCountCache = #entries
	return entries
end

local function FetchRobloxFallbackServer()
	local cursor, bestId, bestPlayers = "", nil, math.huge
	for _ = 1, 3 do
		local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s", game.PlaceId, cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or "")
		local raw = Core.HttpGet(url)
		if not raw then break end
		local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if not okDec or type(data) ~= "table" or type(data.data) ~= "table" then break end
		for _, s in ipairs(data.data) do
			local id = s.id; local pl = tonumber(s.playing) or 12; local mx = tonumber(s.maxPlayers) or 12
			if type(id) == "string" and id ~= game.JobId and pl < mx and not tried[id] and pl < bestPlayers then bestPlayers = pl; bestId = id end
		end
		cursor = type(data.nextPageCursor) == "string" and data.nextPageCursor or ""
		if cursor == "" or bestId then break end
	end
	return bestId
end

local function FetchServer(targetName, forceFresh)
	local list = FetchServersForTarget(targetName, forceFresh)
	for _, s in ipairs(list) do if not tried[s.jobId] then return s.jobId, #list end end
	return FetchRobloxFallbackServer(), #list
end

local function TravelToSea(requiredSea)
	local args = SeaTravelArgs[requiredSea]
	if not args then return false end
	local now = os.clock()
	if seaTravelAttempted and (now - lastSeaTravelAt) < 20 then return true end
	if (now - lastSeaTravelAt) < 12 then return true end
	lastSeaTravelAt = now; seaTravelAttempted = true
	SetHopNotice("Moving to " .. requiredSea .. " for target", NOTICE_TTL)
	PrepareForTeleport()
	task.spawn(function() Core.InvokeCommF(table.unpack(args)) end)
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

local function SkipFailedJobAndHop(reason)
	pcall(function() GuiService:ClearError() end)
	if lastJobId and lastJobId ~= "" then tried[lastJobId] = true end
	busy, hopInFlight, hopAttemptedThisServer, queuedForCurrentTeleport = false, false, false, false
	noServerRetryAt = os.clock() + HOP_CHECK_SECONDS
	checkMissingSince = os.clock(); lastHopTry = 0; hopGeneration = hopGeneration + 1
	SetHopNotice(reason or "Couldn't join — trying another server", NOTICE_TTL)
end

local function TeleportToJobId(jobId, labelText)
	if type(jobId) ~= "string" or jobId == "" or tried[jobId] then return false end
	PrepareForTeleport()
	hopAttemptedThisServer, hopInFlight, busy = true, true, true
	hopGeneration = hopGeneration + 1
	local myGen = hopGeneration
	lastJobId = jobId; tried[jobId] = true
	SetHopNotice(labelText or ("Joining server " .. jobId), NOTICE_TTL)

	local teleOk = false
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if browser and browser:IsA("RemoteFunction") then teleOk = pcall(function() browser:InvokeServer("teleport", jobId) end) end
	if not teleOk then teleOk = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer) end) end
	if not teleOk then SkipFailedJobAndHop("Teleport failed — trying another server"); return false end
	task.delay(7, function() if hopInFlight and myGen == hopGeneration then SkipFailedJobAndHop("Took too long to join — trying another server") end end)
	return true
end

local function HopToServer(targetName, immediate)
	if not immediate and not Config.AutoHop then return false end
	if immediate then hopAttemptedThisServer, hopInFlight, busy = false, false, false; hopGeneration = hopGeneration + 1 end
	if hopInFlight or busy then return false end
	if CheckBossSeaMismatch(targetName, immediate) then return false end
	pcall(Core.SaveConfig); SyncAutoLoadQueue()
	hopAttemptedThisServer, hopInFlight, busy = true, true, true
	hopGeneration = hopGeneration + 1
	local myGen = hopGeneration
	local useFresh = forceFreshNextHop; forceFreshNextHop = false
	SetHopNotice("Looking for servers with " .. targetName, NOTICE_TTL)
	local deadline = os.clock() + Config.HopSearchTimeout
	local attempt, jobId, svCount = 0, nil, 0
	while os.clock() < deadline and myGen == hopGeneration do
		attempt = attempt + 1
		jobId, svCount = FetchServer(targetName, useFresh or attempt > 1)
		if jobId then break end
		task.wait(0.6)
	end
	if myGen ~= hopGeneration then hopInFlight, busy = false, false; return false end
	if not jobId then
		SetHopNotice("No servers with " .. targetName .. " right now", NOTICE_TTL)
		noServerRetryAt = os.clock() + HOP_CHECK_SECONDS; checkMissingSince = os.clock(); forceFreshNextHop = true
		hopAttemptedThisServer, hopInFlight, busy = false, false, false; return false
	end
	SetHopNotice("Found " .. tostring(svCount) .. " servers — joining", NOTICE_TTL)
	hopInFlight, busy = false, false
	return TeleportToJobId(jobId, "Joining server " .. jobId .. " (" .. tostring(svCount) .. " found)")
end

TeleportService.TeleportInitFailed:Connect(function(who) if who == LocalPlayer and hopInFlight then SkipFailedJobAndHop("Join blocked — trying another server") end end)
GuiService.ErrorMessageChanged:Connect(function(msg) if hopInFlight and type(msg) == "string" and msg ~= "" then SkipFailedJobAndHop("Join error — skipping this server") end end)

local function IsAnyIslandTweenActive()
	return Config.TweenToMirage or Config.TweenToPrehistoric or Config.TweenToKitsune or Config.TweenToFrozen
end

local function IsFarmingActive()
	return Config.AutoFarmTarget or Config.AutoPirate or IsAnyIslandTweenActive() or Config.AutoYamaHop or Config.AutoTushitaHop or Config.AutoPullLever
end

local AttackEngine = {}
do
	local registerAttackRemotes, registerHitRemotes, gunRemotes = {}, {}, {}
	local lastScanAt, lastAttackAt, lastFruitAt, lastGunAt = 0, 0, 0, 0
	local gunReloadUntil, hitSeq = 0, 0
	local connHeartbeat = nil

	function AttackEngine.ClassifyTool(tool)
		if not tool or not tool:IsA("Tool") then return "Other" end
		local tip = string.lower(tostring(tool.ToolTip or ""))
		local name = string.lower(tostring(tool.Name or ""))
		if tip:find("fruit", 1, true) or name:find("fruit", 1, true) or name:find("dough", 1, true) or name:find("kitsune", 1, true) then return "Fruit" end
		if tip:find("sword", 1, true) or name:find("sword", 1, true) or name:find("yama", 1, true) or name:find("tushita", 1, true) or name:find("cdk", 1, true) then return "Sword" end
		if tip:find("gun", 1, true) or name:find("gun", 1, true) or name:find("rifle", 1, true) or name:find("guitar", 1, true) then return "Gun" end
		if tip:find("melee", 1, true) or name:find("combat", 1, true) or name:find("godhuman", 1, true) or name:find("sanguine", 1, true) then return "Melee" end
		return "Other"
	end

	function AttackEngine.FindToolByKind(kind)
		local char = LocalPlayer.Character
		local bp = GetBackpack()
		for _, place in ipairs({ char, bp }) do
			if place then
				for _, item in ipairs(place:GetChildren()) do
					if item:IsA("Tool") and AttackEngine.ClassifyTool(item) == kind then return item end
				end
			end
		end
		return nil
	end

	function AttackEngine.AutoEquip(desiredType)
		local char, hum = CharNav.GetState()
		if not char or not hum then return nil end
		local wanted = desiredType or Config.WeaponType
		local current = char:FindFirstChildOfClass("Tool")
		if current and AttackEngine.ClassifyTool(current) == wanted then return current end
		local tool = AttackEngine.FindToolByKind(wanted)
		if tool and tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
		return char:FindFirstChildOfClass("Tool") or tool
	end

	local function CollectRemotes(root)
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
		if not force and (now - lastScanAt) < math.max(2, Config.RescanInterval or 2) then return end
		lastScanAt = now
		table.clear(registerAttackRemotes); table.clear(registerHitRemotes); table.clear(gunRemotes)
		local net = ReplicatedStorage:FindFirstChild("Modules")
		net = net and net:FindFirstChild("Net")
		CollectRemotes(net); CollectRemotes(ReplicatedStorage:FindFirstChild("Remotes"))
	end

	local function CollectTargets(originPos)
		local models, parts = {}, {}
		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return models, parts end
		local r2 = (Config.Range or 185) ^ 2
		for _, mob in ipairs(enemies:GetChildren()) do
			if mob:IsA("Model") then
				local humM, hrpM = mob:FindFirstChildOfClass("Humanoid"), CharNav.GetHRP(mob)
				if humM and hrpM and humM.Health > 0 then
					local d = hrpM.Position - originPos
					if (d.X * d.X + d.Y * d.Y + d.Z * d.Z) <= r2 then
						table.insert(models, mob); table.insert(parts, hrpM)
						if #parts >= (Config.MaxHits or 32) then break end
					end
				end
			end
		end
		return models, parts
	end

	local function FireLeftClickRemote(tool, dir)
		if not tool then return end
		hitSeq = hitSeq + 1
		local lc = tool:FindFirstChild("LeftClickRemote")
		if lc and lc:IsA("RemoteEvent") then pcall(function() lc:FireServer(dir, hitSeq) end) end
	end

	local function Burst(tool, targetPart, models, parts, dir)
		FireLeftClickRemote(tool, dir)
		pcall(function() tool:Activate() end)
		for _, r in ipairs(registerAttackRemotes) do if r.Parent then pcall(function() r:FireServer(0) end) end end
		if targetPart and #parts > 0 then
			local extra = {}
			for i = 2, #parts do table.insert(extra, { models[i], parts[i] }) end
			for _, r in ipairs(registerHitRemotes) do if r.Parent then pcall(function() r:FireServer(targetPart, extra) end) end end
		end
	end

	local function FireFruitLeftClick(targetPart, dir, now)
		if not Config.DoubleDamage then return end
		if (now - lastFruitAt) < math.max(0.05, Config.FruitInterval or 0.08) then return end
		local fruit = AttackEngine.FindToolByKind("Fruit")
		if not fruit then return end
		lastFruitAt = now
		FireLeftClickRemote(fruit, dir)
		for _, r in ipairs(registerHitRemotes) do
			if r.Parent and targetPart then pcall(function() r:FireServer(targetPart, {}) end) end
		end
	end

	function AttackEngine.AttackModel(targetModel, targetRoot, rangeOverride)
		local char, hum, hrp = CharNav.GetState()
		if not char or not hum or not targetRoot or not targetRoot.Parent then return end
		if (targetRoot.Position - hrp.Position).Magnitude > (rangeOverride or Config.Range or 185) then return end
		hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(targetRoot.Position.X, hrp.Position.Y, targetRoot.Position.Z))

		local desired = Config.DoubleDamage and "Melee" or Config.WeaponType
		local tool = char:FindFirstChildOfClass("Tool")
		if Config.AutoEquipWhenFarming or not tool then
			tool = AttackEngine.AutoEquip(desired)
		end
		if not tool then return end

		local now = os.clock()
		AttackEngine.ScanRemotes(false)
		local models, parts = CollectTargets(hrp.Position)
		if #parts == 0 then table.insert(models, targetModel); table.insert(parts, targetRoot) end
		local dir = (targetRoot.Position - hrp.Position).Magnitude > 0.001 and (targetRoot.Position - hrp.Position).Unit or hrp.CFrame.LookVector

		local kind = AttackEngine.ClassifyTool(tool)
		if kind == "Gun" then
			if now >= gunReloadUntil and (now - lastGunAt) >= math.max(0.10, Config.GunInterval or 0.12) then
				lastGunAt = now
				for _, r in ipairs(gunRemotes) do if r.Parent then pcall(function() r:FireServer(targetRoot.Position, parts) end) end end
				pcall(function() tool:Activate() end)
			end
		elseif (now - lastAttackAt) >= math.max(0.05, Config.BurstInterval or 0.06) then
			lastAttackAt = now
			Burst(tool, targetRoot, models, parts, dir)
		end
		FireFruitLeftClick(targetRoot, dir, now)
	end

	function AttackEngine.Step()
		if not Config.FastAttack then return end
		local char, hum, hrp = CharNav.GetState()
		if not char or not hum then return end
		local desired = (IsFarmingActive() and Config.DoubleDamage) and "Melee" or Config.WeaponType
		local tool = (IsFarmingActive() and Config.AutoEquipWhenFarming) and AttackEngine.AutoEquip(desired) or char:FindFirstChildOfClass("Tool")
		if not tool then return end
		local models, parts = CollectTargets(hrp.Position)
		if #parts == 0 then return end
		local kind = AttackEngine.ClassifyTool(tool)
		local target = parts[1]
		local dir = (target.Position - hrp.Position).Magnitude > 0.001 and (target.Position - hrp.Position).Unit or hrp.CFrame.LookVector
		local now = os.clock()
		AttackEngine.ScanRemotes(false)

		if kind == "Gun" then
			if now < gunReloadUntil or (now - lastGunAt) < math.max(0.10, Config.GunInterval or 0.12) then return end
			lastGunAt = now
			for _, r in ipairs(gunRemotes) do if r.Parent then pcall(function() r:FireServer(target.Position, parts) end) end end
			pcall(function() tool:Activate() end)
			return
		end
		if (now - lastAttackAt) >= math.max(0.05, Config.BurstInterval or 0.06) then
			lastAttackAt = now
			Burst(tool, target, models, parts, dir)
		end
		FireFruitLeftClick(target, dir, now)
	end

	function AttackEngine.Start()
		if connHeartbeat then connHeartbeat:Disconnect() end
		AttackEngine.ScanRemotes(true)
		connHeartbeat = RunService.Heartbeat:Connect(function()
			if Config.FastAttack and Core.Alive() then pcall(AttackEngine.Step) end
		end)
	end
end
AttackEngine.Start()

-- =========================================================
-- BOAT NAV & INVENTORY (MarineGuard removed)
-- =========================================================
local BoatNav = { lastAngle = 0, dropped = {}, running = false, throttle = 0, steer = 0, override = false, activeLabel = "Mirage Island" }

local function GetOwnedBoats()
	local boats = {}
	local seen = {}
	local function add(name)
		if type(name) ~= "string" or name == "" then return end
		local clean = name:gsub("^%s+", ""):gsub("%s+$", "")
		if clean == "" or seen[clean] or string.lower(clean):find("marinegu", 1, true) then return end
		seen[clean] = true
		table.insert(boats, clean)
	end
	local okRes, res = pcall(function() return Core.InvokeCommF("GetBoats") end)
	if okRes and type(res) == "table" then
		for k, v in pairs(res) do
			if type(k) == "string" and (v == true or type(v) == "table") then add(k)
			elseif type(v) == "string" then add(v) end
		end
	end
	for _, n in ipairs(DefaultBoatOptions) do add(n) end
	if #boats == 0 then table.insert(boats, "Sleigh") end
	return boats
end

local function BuySelectedBoat(boatName)
	local wanted = tostring(boatName or Config.SelectedBoat or "Sleigh")
	if string.lower(wanted):find("marinegu", 1, true) then wanted = "Sleigh" end
	pcall(function() Core.InvokeCommF("BuyBoat", wanted) end)
end

function BoatNav.HookInput()
	local ok, Input = pcall(function() return require(ReplicatedStorage.Controllers.BoatController.Input) end)
	if not ok or type(Input) ~= "table" or type(Input.sampleAxes) ~= "function" then return nil end
	if not envStore.__TAWXM_ORIG_SAMPLE_AXES__ then envStore.__TAWXM_ORIG_SAMPLE_AXES__ = Input.sampleAxes end
	local orig = envStore.__TAWXM_ORIG_SAMPLE_AXES__
	Input.sampleAxes = function(...)
		if BoatNav.override and Core.Alive() then return BoatNav.throttle, BoatNav.steer end
		return orig(...)
	end
	return Input
end

function BoatNav.RestoreInput()
	BoatNav.override = false; BoatNav.throttle, BoatNav.steer = 0, 0
	local orig = envStore.__TAWXM_ORIG_SAMPLE_AXES__
	if orig then pcall(function() local Input = require(ReplicatedStorage.Controllers.BoatController.Input); if Input then Input.sampleAxes = orig end end) end
end

local function PressSpaceJump()
	pcall(function()
		if VirtualInputManager then
			VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
			task.delay(0.08, function()
				pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game) end)
			end)
		end
	end)
	local _, hum = CharNav.GetState()
	if hum then
		pcall(function() hum.Sit = false end)
		pcall(function() hum.Jump = true end)
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
	end
end

local function ExitBoatSafely(seat)
	BoatNav.override = false; BoatNav.throttle, BoatNav.steer = 0, 0
	for _ = 1, 6 do
		local _, hum, hrp = CharNav.GetState()
		if not hum or not hrp then break end
		local stillSeated = seat and seat.Parent and seat:GetAttribute("ServerSeatOccupant") == LocalPlayer.UserId
		if not stillSeated and not hum.Sit then break end
		PressSpaceJump()
		task.wait(0.22)
	end
	local _, hum, hrp = CharNav.GetState()
	if hrp and seat and seat.Parent then
		hrp.CFrame = CFrame.new(seat.Position + Vector3.new(0, 14, 0))
	end
	if hum then pcall(function() hum.Sit = false end) end
end

local function FindNewestOwnedBoat()
	local boatsFolder = workspace:FindFirstChild("Boats")
	if not boatsFolder then return nil end
	local _, _, hrp = CharNav.GetState()
	local list = boatsFolder:GetChildren()
	for i = #list, 1, -1 do
		local b = list[i]
		local owner = b:FindFirstChild("Owner")
		local seat = b:FindFirstChild("VehicleSeat") or b:FindFirstChildWhichIsA("VehicleSeat", true)
		if owner and seat and hrp and not BoatNav.dropped[b] and tostring(owner.Value) == LocalPlayer.Name then return b end
	end
	return nil
end

local function FlyBoatTo(goal, maxSec, label)
	local deadline = maxSec and (os.clock() + maxSec) or nil
	while Core.Alive() and IsAnyIslandTweenActive() do
		if deadline and os.clock() > deadline then return false end
		local dt = RunService.Heartbeat:Wait()
		local _, _, hrp = CharNav.GetState()
		if not hrp then return false end
		local targetPos = (typeof(goal) == "Instance" and goal.Position or goal)
		if not CharNav.TryPortal(targetPos, dt, function(dest) SetActionBar("tween", dest) end) then
			local target = targetPos + Vector3.new(0, 3, 0)
			local d = target - hrp.Position
			if d.Magnitude < 5 then return true end
			SetActionBar("boat", label or "Buy boat")
			CharNav.NoClip(); hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.CFrame = CFrame.new(hrp.Position + d.Unit * math.min(d.Magnitude, math.max(Config.GlideSpeed, 170) * dt))
		end
	end
	return false
end

local function CollectRockObstacles(originPos, maxDist)
	local rocks = {}
	local function scanFolder(folder)
		if not folder then return end
		for _, obj in ipairs(folder:GetDescendants()) do
			if obj:IsA("BasePart") and obj.CanCollide then
				local n = string.lower(obj.Name)
				if n:find("rock", 1, true) or n:find("boulder", 1, true) or n:find("stone", 1, true) or n:find("cliff", 1, true) then
					local d = (obj.Position - originPos).Magnitude
					if d <= maxDist then table.insert(rocks, { pos = obj.Position, radius = math.max(obj.Size.X, obj.Size.Z) * 0.55 + 24, dist = d }) end
				end
			end
		end
	end
	scanFolder(workspace:FindFirstChild("_WorldOrigin")); scanFolder(workspace:FindFirstChild("SeaEvents"))
	local map = workspace:FindFirstChild("Map")
	if map then
		for _, child in ipairs(map:GetChildren()) do
			local n = string.lower(child.Name)
			if n:find("rock", 1, true) or n:find("boulder", 1, true) or n:find("ghost", 1, true) then scanFolder(child) end
		end
	end
	return rocks
end

local function SteerBoatSmart(boat, cf, goal)
	local flatFwd = cf.LookVector * Vector3.new(1, 0, 1)
	local fwd = flatFwd.Magnitude > 0.01 and flatFwd.Unit or OUT_DIR
	local flatWant = (goal - cf.Position) * Vector3.new(1, 0, 1)
	local want = flatWant.Magnitude > 0.01 and flatWant.Unit or fwd
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { boat, LocalPlayer.Character, waterWalkPart }
	params.IgnoreWater = true; params.RespectCanCollide = true

	local threats = {}
	for _, folderName in ipairs({ "SeaBeasts", "Enemies" }) do
		local folder = workspace:FindFirstChild(folderName)
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				if m:IsA("Model") then
					local rel = (m:GetPivot().Position - cf.Position) * Vector3.new(1, 0, 1)
					if rel.Magnitude > 1 and rel.Magnitude < 1250 then table.insert(threats, { vec = rel, dist = rel.Magnitude }) end
				end
			end
		end
	end
	local rocks = CollectRockObstacles(cf.Position, 1150)

	local best, bestScore, bestClear = 0, -math.huge, 980
	for angle = -165, 165, 10 do
		local dir = CFrame.Angles(0, math.rad(angle), 0):VectorToWorldSpace(fwd)
		local side = Vector3.new(-dir.Z, 0, dir.X) * 38
		local clear = 980
		for _, off in ipairs({ -1.5, -0.9, -0.4, 0, 0.4, 0.9, 1.5 }) do
			local hit = workspace:Raycast(cf.Position + side * off + Vector3.new(0, 6, 0), dir * 980, params)
			if hit then clear = math.min(clear, hit.Distance) end
		end
		local rockPenalty = 0
		for _, rk in ipairs(rocks) do
			local toRock = (rk.pos - cf.Position) * Vector3.new(1, 0, 1)
			local proj = toRock:Dot(dir)
			if proj > 0 and proj < 1150 then
				local perp = (toRock - dir * proj).Magnitude
				if perp < rk.radius then
					rockPenalty = rockPenalty + ((rk.radius - perp) / rk.radius) * (1250 - proj) / 75
					if proj < 380 then rockPenalty = rockPenalty + 6.5 end
				end
			end
		end
		local threatPenalty = 0
		for _, t in ipairs(threats) do
			local toward = dir:Dot(t.vec.Unit)
			if toward > 0.25 then threatPenalty = threatPenalty + toward * (1250 - t.dist) / 105 end
		end
		local align = dir:Dot(want)
		local score = (clear / 980) * 3.4 + align * 1.9 - math.abs(angle - BoatNav.lastAngle) / 450 - rockPenalty - threatPenalty
		if clear < 240 then score = score - 8.5 end
		if align < -0.65 then score = score - 2.2 end
		if score > bestScore then best, bestScore, bestClear = angle, score, clear end
	end
	BoatNav.lastAngle = best
	return math.clamp(-best / 34, -1, 1), bestClear
end

local function GetActiveIslandGoal()
	if Config.TweenToMirage then
		local isl = FindMirageIsland()
		return isl, isl and isl:GetPivot().Position or nil, "Mirage Island"
	elseif Config.TweenToPrehistoric then
		local isl = FindPrehistoricIsland()
		return isl, isl and isl:GetPivot().Position or nil, "Prehistoric Island"
	elseif Config.TweenToKitsune then
		local isl = FindKitsuneIsland()
		return isl, isl and isl:GetPivot().Position or nil, "Kitsune Island"
	elseif Config.TweenToFrozen then
		local isl = FindFrozenDimension()
		return isl, isl and isl:GetPivot().Position or nil, "Frozen Dimension"
	end
	return nil, nil, nil
end

function BoatNav.RunLoop()
	if BoatNav.running then return end
	BoatNav.running = true; BoatNav.HookInput(); BoatNav.override = true
	local boat, lastPos, lastCheck, reverseUntil = nil, nil, 0, 0
	pcall(function()
		while Core.Alive() and Config.UseBoatForSeaEvent and IsAnyIslandTweenActive() do
			local island, goal, label = GetActiveIslandGoal()
			BoatNav.activeLabel = label or "Island"
			local _, hum, hrp = CharNav.GetState()
			if not island or not goal then
				BoatNav.throttle, BoatNav.steer = 0, 0
				SetHopNotice((label or "Island") .. " is not here", NOTICE_TTL)
				task.wait(1)
			elseif hrp and CharNav.TryPortal(goal, 0.12, function(dest) SetActionBar("tween", dest) end) then
				task.wait(0.12)
			elseif hrp and (goal - hrp.Position).Magnitude <= 950 then
				local seat = boat and boat:FindFirstChild("VehicleSeat")
				ExitBoatSafely(seat)
				SetActionBar("tween", label)
				while Core.Alive() and IsAnyIslandTweenActive() do
					local dt = RunService.Heartbeat:Wait()
					local curIsl, curGoal, curLbl = GetActiveIslandGoal()
					if not curIsl or not curGoal then break end
					if CharNav.GlideTo(curGoal + Vector3.new(0, 80, 0), curLbl, dt, true, function(dest) SetActionBar("tween", dest) end) then
						SetActionBar("tween", curLbl)
						break
					end
				end
				task.wait(0.5)
			elseif not boat or not boat.Parent or not boat:FindFirstChild("VehicleSeat") then
				boat = FindNewestOwnedBoat()
				if not boat or (boat.VehicleSeat.Position - hrp.Position).Magnitude > BOAT_FAR then
					if boat then BoatNav.dropped[boat] = true end
					SetActionBar("boat", "Buy boat")
					if FlyBoatTo(DEALER, nil, "Buy boat") then
						BuySelectedBoat(Config.SelectedBoat)
						for _ = 1, 20 do task.wait(0.5); boat = FindNewestOwnedBoat(); if boat then break end end
					end
					if not boat then task.wait(2) end
				end
				lastPos = nil
			else
				local seat = boat.VehicleSeat
				if not hrp or not hum then
					BoatNav.throttle, BoatNav.steer = 0, 0; task.wait(1)
				elseif seat:GetAttribute("ServerSeatOccupant") ~= LocalPlayer.UserId then
					BoatNav.throttle, BoatNav.steer = 0, 0
					if (seat.Position - hrp.Position).Magnitude > BOAT_FAR then
						BoatNav.dropped[boat] = true; boat = nil
					else
						SetActionBar("boat", "Sit")
						if FlyBoatTo(seat.Position, BOAT_MAX_FLY, "Sit") then
							local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
							local seatRemote = net and net:FindFirstChild("RE/ServerSeat")
							if seatRemote then pcall(function() seatRemote:FireServer("Sit", seat) end)
							else pcall(function() seat:Sit(hum) end) end
							task.wait(1.5)
						else
							BoatNav.dropped[boat] = true; boat = nil
						end
					end
				else
					BoatNav.override = true
					local turn, clear = SteerBoatSmart(boat, seat.CFrame, goal)
					local now = os.clock()
					if not lastPos then lastPos, lastCheck = seat.Position, now end
					if now - lastCheck > 3.0 then
						if (seat.Position - lastPos).Magnitude < 24 then reverseUntil = now + 2.8 end
						lastPos, lastCheck = seat.Position, now
					end
					if now < reverseUntil or clear < 120 then
						BoatNav.throttle, BoatNav.steer = -1, math.clamp(-turn * 1.4, -1, 1)
						SetActionBar("boat", "Reverse")
					else
						BoatNav.throttle, BoatNav.steer = (clear < 240) and 0.55 or 1, turn
						SetActionBar("boat", label)
					end
					task.wait(0.12)
				end
			end
		end
	end)
	BoatNav.RestoreInput(); BoatNav.running = false
end

function BoatNav.Sync()
	if Config.UseBoatForSeaEvent and IsAnyIslandTweenActive() and not BoatNav.running then task.spawn(BoatNav.RunLoop)
	elseif not (Config.UseBoatForSeaEvent and IsAnyIslandTweenActive()) then BoatNav.RestoreInput() end
end

local trackedBossModels, reportedBossKills = {}, {}

local function NotifyBossKilled(bossName)
	if not Config.WarnWhenKillBoss then return end
	local clean = tostring(bossName or "Boss")
	local key = clean .. "|" .. tostring(game.JobId)
	if reportedBossKills[key] then return end
	reportedBossKills[key] = true
	task.spawn(function() Core.SendBossWebhook(clean, lastServerCountCache) end)
end

local function FindLiveBoss(bossName)
	if not bossName or bossName == "" then return nil, false, nil end
	local enemies = workspace:FindFirstChild("Enemies")
	local candidates = ApiTargetAliases[bossName] or { bossName }
	for _, candidate in ipairs(candidates) do
		local boss = (enemies and enemies:FindFirstChild(candidate)) or ReplicatedStorage:FindFirstChild(candidate) or workspace:FindFirstChild(candidate)
		if not boss then
			local needle = string.lower(candidate)
			for _, folder in ipairs({ enemies, workspace }) do
				if folder then
					for _, obj in ipairs(folder:GetChildren()) do
						if obj:IsA("Model") and string.lower(obj.Name):find(needle, 1, true) then
							local h = obj:FindFirstChildOfClass("Humanoid")
							if h and h.Health > 0 then boss = obj; break end
						end
					end
				end
				if boss then break end
			end
		end
		if boss and boss:IsA("Model") then
			local hum = boss:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local headOrRoot = boss:FindFirstChild("Head") or boss:FindFirstChild("HumanoidRootPart") or CharNav.GetHRP(boss)
				if headOrRoot then return headOrRoot, true, boss end
			end
		end
	end
	return nil, false, nil
end

local function FindNearestCastleRaidMob()
	local char, _, hrp = CharNav.GetState()
	if not char or not hrp then return nil, nil, nil end
	local enemies = workspace:FindFirstChild("Enemies")
	if not enemies then return nil, nil, nil end
	local bestModel, bestRoot, bestDist = nil, nil, math.huge
	for _, mob in ipairs(enemies:GetChildren()) do
		if mob:IsA("Model") then
			local hum = mob:FindFirstChildOfClass("Humanoid")
			local root = CharNav.GetHRP(mob)
			if hum and root and hum.Health > 0 and (root.Position - CASTLE_POS).Magnitude < CASTLE_RADIUS then
				local d = (root.Position - hrp.Position).Magnitude
				if d < bestDist then bestDist = d; bestModel = mob; bestRoot = root end
			end
		end
	end
	return bestModel, bestRoot, bestDist
end

local function HookBossDeath(model, bossName)
	if not model or trackedBossModels[model] then return end
	trackedBossModels[model] = true
	local hum = model:FindFirstChildOfClass("Humanoid")
	local fired = false
	local function trigger() if not fired then fired = true; NotifyBossKilled(bossName or model.Name) end end
	if hum then
		hum.Died:Connect(trigger)
		hum:GetPropertyChangedSignal("Health"):Connect(function() if hum.Health <= 0 then trigger() end end)
	end
end

local function StepFollowTarget(targetModel, targetPart, label, dt)
	local char, hum, hrp = CharNav.GetState()
	if not char or not hum or not CharNav.IsAlive(targetPart) then return end
	local model = targetModel or targetPart:FindFirstAncestorOfClass("Model")
	local mHum = model and model:FindFirstChildOfClass("Humanoid")
	if not mHum or mHum.Health <= 0 then return end

	local clean = tostring(label or (model and model.Name) or "Target")
	local lower = string.lower(clean)
	local distToTarget = (targetPart.Position - hrp.Position).Magnitude

	if lower:find("cake prince", 1, true) or lower:find("dough king", 1, true) or lower:find("cake queen", 1, true) then
		if distToTarget <= CAKE_QUEEN_CALL_MAX_DIST then
			if CharNav.EnterCakeDomainIfNeeded(clean, targetPart.Position, true, function(dest) SetActionBar("tween", dest) end) then return end
		end
	elseif lower:find("cursed captain", 1, true) and not CharNav.IsInsideCursedShip() then
		CharNav.GlideTo(CURSED_SHIP_ENTER_POS, "Cursed Ship", dt, false, function(dest) SetActionBar("tween", dest) end); return
	end

	if CharNav.TryPortal(targetPart.Position, dt, function(dest) SetActionBar("tween", dest) end) then return end

	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	local headPart = (model and model:FindFirstChild("Head")) or targetPart
	local hoverY = math.max(10, tonumber(Config.HoverHeight) or 14)
	local aboveHeadPos = headPart.Position + Vector3.new(0, hoverY, 0)
	local delta = aboveHeadPos - hrp.Position
	local dist = delta.Magnitude
	CharNav.NoClip(); hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero

	if dist > 45 then
		SetActionBar("tween", clean)
		local maxStep = Config.GlideSpeed * realDt
		local nextPos = dist > maxStep and (hrp.Position + delta.Unit * maxStep) or aboveHeadPos
		hrp.CFrame = CFrame.lookAt(nextPos, headPart.Position)
	else
		SetActionBar("fight", clean)
		hrp.CFrame = CFrame.lookAt(aboveHeadPos, headPart.Position)
	end

	EnableArmamentHaki()
	if (headPart.Position - hrp.Position).Magnitude <= (Config.Range or 185) then
		AttackEngine.AttackModel(model, headPart, Config.Range)
	end
end

local lastDealerCheck, lastBuyInvoke = 0, 0
local boughtHakiSession, hakiRunning = {}, false

local function NormalizeColorName(s) return string.lower(tostring(s or "")):gsub("[%s_%-]", "") end

local function DealerMatchesTarget(targetColor)
	local commF = Core.CommF()
	if not commF then return false, nil end
	local ok, res = pcall(function() return table.pack(commF:InvokeServer("ColorsDealer", "1")) end)
	if not ok or not res or res.n == 0 then return false, nil end
	local wanted = NormalizeColorName(targetColor)
	local detected = {}
	local function collect(v)
		local tv = typeof(v)
		if tv == "string" then table.insert(detected, v)
		elseif tv == "table" then for k, x in pairs(v) do if typeof(k) == "string" then table.insert(detected, k) end; collect(x) end end
	end
	for i = 1, res.n do collect(res[i]) end
	for _, item in ipairs(detected) do
		local norm = NormalizeColorName(item)
		if norm ~= "" and (norm == wanted or norm:find(wanted, 1, true)) then return true, item end
	end
	return false, table.concat(detected, ", ")
end

local function StepAutoBuyHaki(dt, forceOnce)
	if not forceOnce and not Config.AutoBuyHakiColor then return end
	local colorName = Config.SelectedHakiColor
	if not IsHakiColorTarget(colorName) then return end
	if boughtHakiSession[colorName] and not forceOnce then PushNotice("Already bought " .. colorName .. " Haki", 3); return end
	local now = os.clock()
	if not forceOnce and (now - lastDealerCheck) < 2.0 then return end
	lastDealerCheck = now
	if not DealerMatchesTarget(colorName) then PushNotice("Barista Cousin does not have " .. colorName, 3); return end
	local char, hum, hrp = CharNav.GetState()
	if not char or not hum then return end
	if CharNav.TryPortal(BARISTA_COUSIN_POS, dt, function(dest) SetActionBar("tween", dest) end) then return end
	if ((BARISTA_COUSIN_POS + Vector3.new(0, 4, 0)) - hrp.Position).Magnitude > 9 then
		CharNav.GlideTo(BARISTA_COUSIN_POS, "Barista Cousin", dt, false, function(dest) SetActionBar("tween", dest) end); return
	end
	if forceOnce or (now - lastBuyInvoke) >= 2.0 then
		lastBuyInvoke = now
		local commE = Core.CommE()
		if commE then pcall(function() commE:FireServer("ColorChange", colorName) end) end
		if Core.InvokeCommF("ColorsDealer", "2") == true then
			boughtHakiSession[colorName] = true
			PushNotice("Bought " .. colorName .. " Haki", 3.5)
		end
	end
end

local function RunAutoBuyHakiLoop()
	if hakiRunning then return end; hakiRunning = true
	while Core.Alive() and Config.AutoBuyHakiColor do
		local deadline = os.clock() + 25
		while Core.Alive() and Config.AutoBuyHakiColor and os.clock() < deadline do
			local dt = RunService.Heartbeat:Wait()
			pcall(StepAutoBuyHaki, dt, false)
			if boughtHakiSession[Config.SelectedHakiColor] then break end
		end
		task.wait(2)
	end
	hakiRunning = false
end

local lastRaidHopAt, raidMissingSince = 0, nil
local function StepCastleRaid(dt, allowHop)
	local char, hum, hrp = CharNav.GetState()
	if not char or not hum then return end
	local bestModel, bestPart = FindNearestCastleRaidMob()
	if bestModel and bestPart then
		raidMissingSince = nil
		StepFollowTarget(bestModel, bestPart, bestModel.Name, dt)
		return
	end
	if (hrp.Position - CASTLE_POS).Magnitude > 140 then
		CharNav.GlideTo(CASTLE_POS, "Castle Raid", dt, false, function(dest) SetActionBar("tween", dest) end); return
	end
	if not allowHop then return end
	local now = os.clock()
	if not raidMissingSince then raidMissingSince = now end
	local remain = math.max(0, math.ceil(HOP_CHECK_SECONDS - (now - raidMissingSince)))
	if remain > 0 then PushNotice("Checking Castle Raid in " .. tostring(remain) .. "s", 2); return end
	if not hopInFlight and not busy and (now - lastRaidHopAt) >= 5 then
		lastRaidHopAt = now
		SetHopNotice("Looking for servers with Castle Raid", NOTICE_TTL)
		task.spawn(function()
			local jobId, svCount = FetchServer("Raid Castle", true)
			if jobId then
				SetHopNotice("Found " .. tostring(svCount) .. " servers — joining", NOTICE_TTL)
				TeleportToJobId(jobId, "Joining server " .. jobId .. " (" .. tostring(svCount) .. " found)")
			else
				raidMissingSince = os.clock()
				SetHopNotice("No Castle Raid servers right now", NOTICE_TTL)
			end
		end)
	end
end

local ELITES = { "Diablo", "Deandre", "Urban" }
local yamaRunning, tushitaRunning = false, false

local function HopEliteBrowser()
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if not browser then return end
	for page = math.random(1, 10), 40 do
		if not Config.AutoYamaHop or not Core.Alive() then return end
		local ok, list = pcall(function() return browser:InvokeServer(page) end)
		if ok and type(list) == "table" then
			for id, info in pairs(list) do
				if id ~= game.JobId and not tried[id] and type(info) == "table" and (info.Count or 12) < 11 then
					tried[id] = true; SetHopNotice("Joining server " .. id, NOTICE_TTL)
					PrepareForTeleport()
					pcall(function() browser:InvokeServer("teleport", id) end); task.wait(7)
				end
				if not Config.AutoYamaHop or not Core.Alive() then return end
			end
		end
	end
end

local function RunAutoYamaLoop()
	if yamaRunning then return end; yamaRunning = true
	while Config.AutoYamaHop and Core.Alive() do
		if HasItemFromRemote("Yama", false) then
			PushNotice("Already have Yama", 4)
			SetToggleValue("AutoYamaHop", false); break
		end
		local progress = tonumber(Core.InvokeCommF("EliteHunter", "Progress")) or 0
		if progress >= 30 then
			while Config.AutoYamaHop and Core.Alive() and not HasItemFromRemote("Yama", false) do
				local dt = RunService.Heartbeat:Wait()
				if CharNav.GlideTo(YAMA_KATANA_POS, "Yama", dt, false, function(dest) SetActionBar("tween", dest) end) then
					PushNotice("Pulling Yama sword out", 3)
					local click = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("SealedKatana", true)
					click = click and click:FindFirstChildWhichIsA("ClickDetector", true)
					if click and fireclickdetector then pcall(fireclickdetector, click) end
					task.wait(1)
				end
			end
			if HasItemFromRemote("Yama", true) then
				PushNotice("Already have Yama", 4)
				SetToggleValue("AutoYamaHop", false)
			end
		else
			local foundModel, foundHum, foundRoot = nil, nil, nil
			local enemies = workspace:FindFirstChild("Enemies")
			if enemies then
				for _, name in ipairs(ELITES) do
					for _, m in ipairs(enemies:GetChildren()) do
						if m:IsA("Model") and m.Name:find(name, 1, true) then
							local h, r = m:FindFirstChildOfClass("Humanoid"), CharNav.GetHRP(m)
							if h and r and h.Health > 0 then foundModel, foundHum, foundRoot = m, h, r; break end
						end
					end
					if foundModel then break end
				end
			end
			if foundModel then
				Core.InvokeCommF("EliteHunter")
				while Config.AutoYamaHop and Core.Alive() and foundModel.Parent and foundHum.Health > 0 and foundRoot.Parent do
					local dt = RunService.Heartbeat:Wait()
					StepFollowTarget(foundModel, foundRoot, foundModel.Name, dt)
				end
			else
				PushNotice("Elite quests done: " .. progress .. "/30", 3); task.wait(6)
				if Config.AutoYamaHop and Core.Alive() then HopEliteBrowser() end
			end
		end
		task.wait(1)
	end
	yamaRunning = false
end

local function HopToIndraTushita()
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	local raw = Core.HttpGet("https://raw.banana-hub.xyz/api/data/recent?name=" .. HttpService:UrlEncode("rip_indra True Form"))
	local ok, result = false, nil
	if raw then ok, result = pcall(function() return HttpService:JSONDecode(raw) end) end
	if browser and ok and type(result) == "table" and type(result.data) == "table" then
		local cnt = #result.data
		for _, s in ipairs(result.data) do
			if not Config.AutoTushitaHop or not Core.Alive() then return end
			if s.placeid == game.PlaceId and s.jobid ~= game.JobId and (s.Players or 12) < 12 and not tried[s.jobid] and not tushitaTriedJobs[s.jobid] then
				tushitaTriedJobs[s.jobid] = true; tried[s.jobid] = true
				SetHopNotice("Joining server " .. tostring(s.jobid) .. " (" .. tostring(cnt) .. " found)", NOTICE_TTL)
				PrepareForTeleport()
				pcall(function() browser:InvokeServer("teleport", s.jobid) end); task.wait(7)
			end
		end
	end
	local randomJob = FetchRobloxFallbackServer()
	if randomJob and browser then
		tried[randomJob] = true
		SetHopNotice("Joining server " .. randomJob .. " (1 found)", NOTICE_TTL)
		PrepareForTeleport()
		pcall(function() browser:InvokeServer("teleport", randomJob) end); task.wait(7)
	else
		task.wait(5)
	end
end

local function RunAutoTushitaLoop()
	if tushitaRunning then return end; tushitaRunning = true
	while Config.AutoTushitaHop and Core.Alive() do
		if HasItemFromRemote("Tushita", false) then
			PushNotice("Already have Tushita", 4)
			SetToggleValue("AutoTushitaHop", false); break
		end
		local progress = Core.InvokeCommF("TushitaProgress")
		if type(progress) ~= "table" then
			task.wait(3)
		else
			local done = 0
			for i = 1, 5 do if progress.Torches and progress.Torches[i] then done = done + 1 end end
			if done == 5 and not progress.KilledLongma then
				local hrpBoss, alive, model = FindLiveBoss("Longma")
				if alive and model and hrpBoss then
					local hum = model:FindFirstChildOfClass("Humanoid")
					while Config.AutoTushitaHop and Core.Alive() and model.Parent and hum and hum.Health > 0 and hrpBoss.Parent do
						local dt = RunService.Heartbeat:Wait()
						StepFollowTarget(model, hrpBoss, "Longma", dt)
					end
				else
					HopToIndraTushita()
				end
			elseif progress.OpenedDoor or (GetBackpack() and GetBackpack():FindFirstChild("Holy Torch")) then
				for i = 1, 5 do
					if not Config.AutoTushitaHop or not Core.Alive() then break end
					local p2 = Core.InvokeCommF("TushitaProgress")
					if type(p2) ~= "table" then break end
					if not (p2.Torches and p2.Torches[i]) then
						local _, hum = CharNav.GetState()
						local torch = GetBackpack() and GetBackpack():FindFirstChild("Holy Torch")
						if hum and torch then pcall(function() hum:EquipTool(torch) end) end
						while Config.AutoTushitaHop and Core.Alive() and not CharNav.GlideTo(TUSHITA_TORCHES[i], "Torch", RunService.Heartbeat:Wait(), false, function(dest) SetActionBar("tween", dest) end) do end
						Core.InvokeCommF("TushitaProgress", "Torch", i); task.wait(0.5)
					end
				end
			elseif select(2, FindLiveBoss("rip_indra True Form")) then
				while Config.AutoTushitaHop and Core.Alive() and not CharNav.GlideTo(TUSHITA_DOOR_POS, "Tushita Door", RunService.Heartbeat:Wait(), false, function(dest) SetActionBar("tween", dest) end) do end
				task.wait(3)
			else
				HopToIndraTushita()
			end
		end
		task.wait(1)
	end
	tushitaRunning = false
end

local leverState = { checkedAt = 0, pulled = false, arrivedAt = 0, v3Fired = false, fpDone = false }
local function StepAutoPullLever(dt)
	if not Config.AutoPullLever then return end
	if not HasItemFromRemote("Mirror Fractal", false) then SetToggleValue("AutoPullLever", false); return end
	local now = os.clock()
	if (now - leverState.checkedAt) >= 15 then
		leverState.checkedAt = now
		local res = Core.InvokeCommF("CheckTempleDoor")
		if res ~= nil then leverState.pulled = (res == true) end
	end
	if leverState.pulled then
		PushNotice("Lever already pulled", 4)
		SetToggleValue("AutoPullLever", false); return
	end
	local island = FindMirageIsland()
	if not island then SetHopNotice("Mirage Island is not here", NOTICE_TTL); return end
	local gear = FindBlueGear(island)
	if gear then CharNav.GlideTo(gear.Position, "Blue Gear", dt, true, function(dest) SetActionBar("tween", dest) end); return end
	local reached = CharNav.GlideTo(island:GetPivot().Position + Vector3.new(0, 80, 0), "Mirage", dt, true, function(dest) SetActionBar("tween", dest) end)
	if not reached then leverState.arrivedAt = 0; leverState.v3Fired = false; return end
	if not leverState.fpDone then leverState.fpDone = true; leverState.arrivedAt = now end
	LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	if not leverState.v3Fired and (now - leverState.arrivedAt) >= 3 then
		leverState.v3Fired = true
		local commE = Core.CommE()
		if commE then pcall(function() commE:FireServer("ActivateAbility") end) end
	end
end

-- =========================================================
-- SEA EVENT ISLAND ESP
-- =========================================================
local espFolder = Instance.new("Folder"); espFolder.Name = "TawxmESP"
pcall(function() espFolder.Parent = Core.GetGuiParent() end)
local espObjects = {}

local function ClearESP()
	for k, gui in pairs(espObjects) do if typeof(gui) == "Instance" then pcall(function() gui:Destroy() end) end; espObjects[k] = nil end
end

local function FormatDistanceMeters(fromPos, toPos)
	return tostring(math.max(0, math.round((toPos - fromPos).Magnitude / STUDS_PER_METER))) .. "m"
end

local function AttachESP(key, adornee, text, color)
	if not CharNav.IsAlive(adornee) then return end
	local gui = espObjects[key]
	if not gui or not gui.Parent then
		gui = Instance.new("BillboardGui"); gui.Name = "EspTag"; gui.AlwaysOnTop = true; gui.MaxDistance = 20000
		gui.Size = UDim2.fromOffset(180, 22); gui.StudsOffset = Vector3.new(0, 3.5, 0); gui.Parent = espFolder
		local lbl = Instance.new("TextLabel"); lbl.Name = "Lbl"; lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.TextStrokeTransparency = 0.2; lbl.Parent = gui
		espObjects[key] = gui
	end
	gui.Adornee = adornee
	local lbl = gui:FindFirstChild("Lbl")
	if lbl then lbl.Text = text; lbl.TextColor3 = color end
end

local SEA_EVENT_ISLANDS = {
	{ Key = "Prehistoric", Label = "Prehistoric Island", Fn = FindPrehistoricIsland, Color = Color3.fromRGB(251, 146, 60) },
	{ Key = "Kitsune", Label = "Kitsune Island", Fn = FindKitsuneIsland, Color = Color3.fromRGB(168, 85, 247) },
	{ Key = "Mirage", Label = "Mirage Island", Fn = FindMirageIsland, Color = Color3.fromRGB(56, 189, 248) },
	{ Key = "Frozen", Label = "Frozen Dimension", Fn = FindFrozenDimension, Color = Color3.fromRGB(125, 211, 252) },
}

local function RefreshESP()
	if not Config.EspPlayers and not Config.EspBosses and not Config.EspSeaEventIslands then ClearESP(); return end
	local seen = {}
	local _, _, myHrp = CharNav.GetState()
	local cam = workspace.CurrentCamera
	local originPos = (myHrp and myHrp.Position) or (cam and cam.CFrame.Position) or Vector3.zero
	local plrColor = Config.EspColor or Color3.fromRGB(255, 90, 90)
	if Config.EspPlayers then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local hrp, hum = CharNav.GetHRP(plr.Character), plr.Character:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.Health > 0 then
					local k = "P_" .. plr.UserId; seen[k] = true
					AttachESP(k, hrp, string.format("%s [%s]", plr.Name, FormatDistanceMeters(originPos, hrp.Position)), plrColor)
				end
			end
		end
	end
	if Config.EspBosses then
		for _, b in ipairs(BossList) do
			local hrp, alive = FindLiveBoss(b.Name)
			if alive and hrp then
				local k = "B_" .. b.Name; seen[k] = true
				AttachESP(k, hrp, string.format("%s [%s]", b.Name, FormatDistanceMeters(originPos, hrp.Position)), Color3.fromRGB(250, 204, 21))
			end
		end
	end
	if Config.EspSeaEventIslands then
		for _, info in ipairs(SEA_EVENT_ISLANDS) do
			local isl = info.Fn()
			if isl then
				local pivotPos = isl:GetPivot().Position
				local anchor = isl:FindFirstChildWhichIsA("BasePart", true)
				if anchor then
					local k = "I_" .. info.Key; seen[k] = true
					AttachESP(k, anchor, string.format("%s [%s]", info.Label, FormatDistanceMeters(originPos, pivotPos)), info.Color)
				end
				if info.Key == "Mirage" then
					local gear = FindBlueGear(isl)
					if gear then local gk = "M_Gear"; seen[gk] = true; AttachESP(gk, gear, string.format("Gear [%s]", FormatDistanceMeters(originPos, gear.Position)), Color3.fromRGB(34, 211, 238)) end
				end
			end
		end
	end
	for k, gui in pairs(espObjects) do if not seen[k] then pcall(function() gui:Destroy() end); espObjects[k] = nil end end
end

Players.PlayerRemoving:Connect(function(plr)
	local gui = espObjects["P_" .. plr.UserId]
	if gui then pcall(function() gui:Destroy() end); espObjects["P_" .. plr.UserId] = nil end
end)

task.spawn(function() while Core.Alive() do task.wait(0.25); pcall(RefreshESP) end end)

-- =========================================================
-- TOP BAR & TOGGLE BUTTON
-- =========================================================
local TopHudLabel = nil
local UpdatePillWidthByText = function(_) end
do
	local sg = Instance.new("ScreenGui"); sg.Name = "TawxmTopBar"; sg:SetAttribute("TawxmUI", "1"); sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 10000
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pcall(function() sg.Parent = Core.GetGuiParent() end)

	local toggleBtn = Instance.new("ImageButton"); toggleBtn.Name = "TawxmToggleBtn"; toggleBtn.AnchorPoint = Vector2.new(0, 0.5)
	toggleBtn.Position = UDim2.new(0, 8, 0.5, 0); toggleBtn.Size = UDim2.fromOffset(58, 58)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(8, 20, 36); toggleBtn.AutoButtonColor = false; toggleBtn.ScaleType = Enum.ScaleType.Crop; toggleBtn.Active = true; toggleBtn.ZIndex = 5
	toggleBtn.Image = TOGGLE_BUTTON_TEXTURE; toggleBtn.Parent = sg
	Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)

	local idleGrad = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 119, 255)), ColorSequenceKeypoint.new(0.35, Color3.fromRGB(0, 229, 255)),
		ColorSequenceKeypoint.new(0.70, Color3.fromRGB(14, 165, 233)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 119, 255)),
	})
	local workingGrad = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(202, 138, 4)), ColorSequenceKeypoint.new(0.35, Color3.fromRGB(250, 204, 21)),
		ColorSequenceKeypoint.new(0.70, Color3.fromRGB(254, 240, 138)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(202, 138, 4)),
	})
	local btnStroke = Instance.new("UIStroke"); btnStroke.Thickness = 2.0; btnStroke.Color = Color3.new(1, 1, 1); btnStroke.Parent = toggleBtn
	local borderGrad = Instance.new("UIGradient"); borderGrad.Color = idleGrad; borderGrad.Parent = btnStroke

	local frame = Instance.new("Frame"); frame.Name = "Pill"; frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 4); frame.Size = UDim2.fromOffset(180, 28); frame.ClipsDescendants = true
	frame.BackgroundColor3 = Color3.fromRGB(10, 18, 30); frame.BackgroundTransparency = 0.08; frame.Parent = sg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

	local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 10); pad.Parent = frame
	local lay = Instance.new("UIListLayout"); lay.FillDirection = Enum.FillDirection.Horizontal; lay.VerticalAlignment = Enum.VerticalAlignment.Center; lay.Padding = UDim.new(0, 6); lay.Parent = frame
	local pillStroke = Instance.new("UIStroke"); pillStroke.Thickness = 1.6; pillStroke.Color = Color3.new(1, 1, 1); pillStroke.Parent = frame
	local pillGrad = Instance.new("UIGradient"); pillGrad.Color = idleGrad; pillGrad.Parent = pillStroke

	local dot = Instance.new("Frame"); dot.Size = UDim2.fromOffset(7, 7); dot.BackgroundColor3 = Color3.fromRGB(120, 125, 135); dot.BorderSizePixel = 0; dot.Parent = frame
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromOffset(150, 22); lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ClipsDescendants = false
	lbl.TextColor3 = Color3.fromRGB(224, 242, 254); lbl.Text = "Idle"; lbl.Parent = frame
	TopHudLabel = lbl

	local pillTweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local activeFrameTween, activeLabelTween, lastTargetW = nil, nil, -1
	UpdatePillWidthByText = function(txt)
		local s = tostring(txt or "Idle")
		local ok, bounds = pcall(function() return TextService:GetTextSize(s, lbl.TextSize, lbl.Font, Vector2.new(2000, 28)) end)
		local textW = (ok and bounds and bounds.X) or (#s * 7)
		local vpW = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X) or 1280
		local clamped = math.clamp(math.ceil(textW) + 12, 90, math.max(160, vpW - 140))
		if clamped == lastTargetW then return end
		lastTargetW = clamped
		if activeFrameTween then activeFrameTween:Cancel() end
		if activeLabelTween then activeLabelTween:Cancel() end
		activeLabelTween = TweenService:Create(lbl, pillTweenInfo, { Size = UDim2.fromOffset(clamped, 22) })
		activeFrameTween = TweenService:Create(frame, pillTweenInfo, { Size = UDim2.fromOffset(clamped + 40, 28) })
		activeLabelTween:Play(); activeFrameTween:Play()
	end

	local dragInput, dragStart, btnStart, moved = nil, nil, nil, false
	toggleBtn.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then dragInput, dragStart, btnStart, moved = input, input.Position, toggleBtn.Position, false end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not dragInput then return end
		if input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement then
			local d = input.Position - dragStart
			if d.Magnitude >= 10 then moved = true end
			if moved then toggleBtn.Position = UDim2.new(btnStart.X.Scale, btnStart.X.Offset + d.X, btnStart.Y.Scale, btnStart.Y.Offset + d.Y) end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == dragInput then dragInput = nil; if not moved then ToggleWindowUI() end end
	end)

	local working = false
	task.spawn(function()
		local rot = 0
		while sg.Parent and Core.Alive() do
			rot = (rot + (working and 11 or 5)) % 360
			borderGrad.Rotation = rot; pillGrad.Rotation = (rot + 180) % 360; task.wait(0.03)
		end
	end)
	SetTopBarWorking = function(w)
		working = w == true
		dot.BackgroundColor3 = working and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(120, 125, 135)
		pillGrad.Color = working and workingGrad or idleGrad
	end
end
SetTopBarText = function(txt)
	local s = tostring(txt or "Idle")
	if TopHudLabel then TopHudLabel.Text = s end
	UpdatePillWidthByText(s)
end

-- =========================================================
-- SCRIPTNOW UI
-- =========================================================
local function LoadRemoteLua(url)
	local raw = Core.HttpGet(url)
	if not raw or raw == "" then return nil end
	local fn = loadstring(raw)
	if not fn then return nil end
	local ok, res = pcall(fn)
	return ok and res or nil
end

local function HideBuiltinScriptNowToggle()
	pcall(function()
		for _, root in ipairs(Core.GetGuiRoots()) do
			for _, obj in ipairs(root:GetDescendants()) do
				if obj:IsA("ScreenGui") and obj.Name ~= "TawxmTopBar" and obj.Name ~= "TawxmESP" and obj.Name ~= "TawxmFallbackUI" then
					local n = string.lower(obj.Name)
					if n:find("toggle", 1, true) and (n:find("scriptnow", 1, true) or n:find("sn", 1, true) or n:find("ui", 1, true)) then
						obj.Enabled = false; obj:Destroy()
					end
				elseif obj:IsA("GuiButton") then
					local gui = obj:FindFirstAncestorOfClass("ScreenGui")
					if gui and gui.Name ~= "TawxmTopBar" and gui.Name ~= "TawxmFallbackUI" and gui.Name ~= "TawxmESP" then
						local txt = string.lower(tostring((obj:IsA("TextButton") and obj.Text) or ""))
						local n = string.lower(obj.Name)
						local isScriptNowBtn = (txt == "scriptnow" or txt:find("scriptnow", 1, true) or n:find("scriptnow", 1, true) or n:find("sn_toggle", 1, true))
						local isSmallCornerBtn = (obj.AbsoluteSize.X <= 120 and obj.AbsoluteSize.Y <= 72) and (n:find("toggle", 1, true) or n:find("open", 1, true) or n:find("minimize", 1, true))
						if isScriptNowBtn or isSmallCornerBtn then
							obj.Visible = false
							pcall(function() obj:Destroy() end)
						end
					end
				end
			end
		end
	end)
end

local SN = LoadRemoteLua("https://scriptnow.net/ui/v1.luau")
local serverAlive = true
local Window, fallbackFrame = nil, nil
local statusLabels = {}

local function SafeSetLabel(lbl, text, color)
	if not lbl then return end
	pcall(function()
		if type(lbl.SetText) == "function" then lbl:SetText(text, color)
		elseif type(lbl.Set) == "function" then lbl:Set(text)
		elseif lbl.Text ~= nil then lbl.Text = text end
	end)
end

if SN and type(SN.CreateWindow) == "function" then
	local okWin, win = pcall(function()
		return SN:CreateWindow({
			Title = "tawxm", Subtitle = "NgThanhTam", ToggleKey = Enum.KeyCode.RightShift,
			Size = UDim2.fromOffset(470, 360), Theme = "Dark", Accent = Color3.fromRGB(79, 140, 255),
			ConfigFolder = "tawxm_HopBoss_" .. tostring(LocalPlayer.UserId), AutoSave = false, ShowToggleButton = false,
			OnClose = function() serverAlive = false end,
		})
	end)
	if okWin and win then
		Window = win; envStore.__TAWXM_SN_WINDOW__ = Window
		pcall(function() if type(Window.SetToggleButtonVisible) == "function" then Window:SetToggleButtonVisible(false) end end)
		pcall(function() if type(SN.SetToggleVisible) == "function" then SN:SetToggleVisible(false) end end)
	end
end

task.delay(0.3, HideBuiltinScriptNowToggle)
task.delay(1.2, HideBuiltinScriptNowToggle)
task.spawn(function()
	for _ = 1, 15 do
		if not Core.Alive() then break end
		HideBuiltinScriptNowToggle()
		task.wait(1)
	end
end)

local gateUnlockLbl = nil
local gateCheckLabels = {}

if Window then
	local TabServer = Window:CreateTab({ Name = "Server", Icon = "info" })
	local sSrv = TabServer:CreateSection("Server")
	statusLabels.up = sSrv:CreateLabel("Server Age: ..."); statusLabels.plr = sSrv:CreateLabel("Players: ...")
	local sFist = TabServer:CreateSection("Fist / Chalice")
	statusLabels.spawn = sFist:CreateLabel("Next Spawn: ..."); statusLabels.hold = sFist:CreateLabel("Holder: ...")
	local sBoss = TabServer:CreateSection("Boss / Raid")
	statusLabels.cake = sBoss:CreateLabel("Cake Prince: ..."); statusLabels.raid = sBoss:CreateLabel("Castle Raid: ...")
	local sIsl = TabServer:CreateSection("Sea Event Islands")
	local statusIslands = {
		{ Name = "Mirage Island", Loc = "Mirage Island", Map = "MysticIsland" },
		{ Name = "Kitsune Island", Loc = "Kitsune Island", Map = "KitsuneIsland" },
		{ Name = "Prehistoric Island", Loc = "Prehistoric Island", Map = "PrehistoricIsland" },
		{ Name = "Frozen Dimension", Loc = "Frozen Dimension", Map = "FrozenDimension" },
	}
	for _, item in ipairs(statusIslands) do item.LabelCtrl = sIsl:CreateLabel(item.Name .. ": ...") end
	statusLabels.other = sIsl:CreateLabel("New Areas: None")

	local sGate = TabServer:CreateSection("Portals / Gates")
	gateUnlockLbl = sGate:CreateLabel("Portal Access: ...")
	local gateCheckList = {
		{ Key = "SeaToMansion", Title = "Castle -> Mansion", Loc = "Castle on the Sea" },
		{ Key = "MansionToSea", Title = "Mansion -> Castle", Loc = "Mansion" },
		{ Key = "SeaToHydra",   Title = "Castle -> Hydra",   Loc = "Castle on the Sea" },
		{ Key = "HydraToSea",   Title = "Hydra -> Castle",   Loc = "Hydra Island" },
		{ Key = "TikiToSea",    Title = "Tiki -> Castle",    Loc = "Tiki Outpost" },
	}
	for _, g in ipairs(gateCheckList) do gateCheckLabels[g.Key] = sGate:CreateLabel(g.Title .. ": ...") end

	local TabHop = Window:CreateTab({ Name = "Auto Hop", Icon = "compass" })
	local secHop = TabHop:CreateSection("Hop Target")
	UI_Controls.HopTarget = secHop:CreateDropdown({
		Name = "Hop Target", Options = HopTargets, Default = Config.HopTarget, Flag = "HopTarget",
		Callback = function(v)
			Config.HopTarget = tostring(v or Config.HopTarget); Core.MarkConfigDirty(false)
			CharNav.ResetDomainState(); checkMissingSince = nil; noServerRetryAt = 0; hopAttemptedThisServer = false; seaTravelAttempted = false
			SetHopNotice("Target changed to " .. Config.HopTarget, NOTICE_TTL)
		end,
	})
	UI_Controls.AutoHop = secHop:CreateToggle({
		Name = "Auto Hop", Description = "Switch server when target is missing", Default = Config.AutoHop, Flag = "AutoHop",
		Callback = function(on)
			Config.AutoHop = on == true; checkMissingSince = Config.AutoHop and os.clock() or nil; noServerRetryAt = 0; hopAttemptedThisServer = false; seaTravelAttempted = false
			hopInFlight = false; busy = false
			Core.MarkConfigDirty(false); SetTopBarWorking(Config.AutoHop or hopInFlight)
			if Config.AutoHop then
				CheckBossSeaMismatch(Config.HopTarget, false)
				task.spawn(function() HopToServer(Config.HopTarget, true) end)
			elseif not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})

	local secManual = TabHop:CreateSection("Manual Hop")
	local manualServerMap, selectedManualLabel, ServerDropdownCtrl = {}, nil, nil
	UI_Controls.ManualTarget = secManual:CreateDropdown({
		Name = "Target", Options = HopTargets, Default = Config.ManualTarget, Flag = "ManualTarget",
		Callback = function(v) Config.ManualTarget = tostring(v or Config.ManualTarget); Core.MarkConfigDirty(false) end,
	})
	ServerDropdownCtrl = secManual:CreateDropdown({
		Name = "Server", Options = { "Press Refresh Server" }, Default = "Press Refresh Server", Flag = "ManualServer",
		Callback = function(v) selectedManualLabel = tostring(v or "") end,
	})
	secManual:CreateButton({
		Name = "Refresh Server",
		Callback = function()
			task.spawn(function()
				local tName = tostring(Config.ManualTarget or "Dough King")
				local entries = FetchServersForTarget(tName, true)
				table.clear(manualServerMap); local labels = {}
				for i, e in ipairs(entries) do
					local l = string.format("#%d | %s/%d | %s", i, tostring(e.players or "?"), e.maxPlayers or 12, string.sub(e.jobId, 1, 8))
					manualServerMap[l] = e; table.insert(labels, l)
				end
				if #labels == 0 then labels = { "No server " .. tName }; selectedManualLabel = nil else selectedManualLabel = labels[1] end
				SetHopNotice("Found " .. tostring(#entries) .. " servers", NOTICE_TTL)
				if ServerDropdownCtrl and type(ServerDropdownCtrl.Refresh) == "function" then pcall(function() ServerDropdownCtrl:Refresh(labels, true) end) end
				if ServerDropdownCtrl and selectedManualLabel and type(ServerDropdownCtrl.Set) == "function" then pcall(function() ServerDropdownCtrl:Set(selectedManualLabel, true) end) end
			end)
		end,
	})
	secManual:CreateButton({
		Name = "Hop to Server",
		Callback = function()
			local e = selectedManualLabel and manualServerMap[selectedManualLabel]
			if e and e.jobId then TeleportToJobId(e.jobId, "Joining server " .. e.jobId) end
		end,
	})

	local TabFarm = Window:CreateTab({ Name = "Farm", Icon = "swords" })
	local secFarm = TabFarm:CreateSection("Farm & Boss")
	UI_Controls.AutoFarmTarget = secFarm:CreateToggle({
		Name = "Auto Farm Target", Default = Config.AutoFarmTarget, Flag = "AutoFarmTarget",
		Callback = function(on)
			Config.AutoFarmTarget = on == true
			if Config.AutoFarmTarget then Config.FastAttack = true; Config.AutoEquipWhenFarming = true; AttackEngine.ScanRemotes(true) end
			Core.MarkConfigDirty(false)
			if not Config.AutoFarmTarget and not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})
	UI_Controls.AutoPirate = secFarm:CreateToggle({
		Name = "Auto Raid Sea Castle (Hop)", Default = Config.AutoPirate, Flag = "AutoPirate",
		Callback = function(on)
			Config.AutoPirate = on == true; lastRaidHopAt = 0; raidMissingSince = nil
			if Config.AutoPirate then Config.FastAttack = true; Config.AutoEquipWhenFarming = true; AttackEngine.ScanRemotes(true) end
			Core.MarkConfigDirty(false)
			if not Config.AutoPirate and not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})
	UI_Controls.AutoYamaHop = secFarm:CreateToggle({
		Name = "Auto Get Yama", Default = Config.AutoYamaHop, Flag = "AutoYamaHop",
		Callback = function(on)
			Config.AutoYamaHop = on == true; Core.MarkConfigDirty(false)
			if Config.AutoYamaHop then
				if HasItemFromRemote("Yama", true) then PushNotice("Already have Yama", 4); SetToggleValue("AutoYamaHop", false)
				else task.spawn(RunAutoYamaLoop) end
			elseif not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})
	UI_Controls.AutoTushitaHop = secFarm:CreateToggle({
		Name = "Auto Get Tushita", Default = Config.AutoTushitaHop, Flag = "AutoTushitaHop",
		Callback = function(on)
			Config.AutoTushitaHop = on == true; Core.MarkConfigDirty(false)
			if Config.AutoTushitaHop then
				if HasItemFromRemote("Tushita", true) then PushNotice("Already have Tushita", 4); SetToggleValue("AutoTushitaHop", false)
				else task.spawn(RunAutoTushitaLoop) end
			elseif not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})

	local secIsland = TabFarm:CreateSection("Island")
	UI_Controls.TweenToMirage = secIsland:CreateToggle({
		Name = "Tween To Mirage Island", Default = Config.TweenToMirage, Flag = "TweenToMirage",
		Callback = function(on)
			Config.TweenToMirage = on == true; Core.MarkConfigDirty(false); BoatNav.Sync()
			if Config.TweenToMirage and not FindMirageIsland() then SetHopNotice("Mirage Island is not here", NOTICE_TTL) end
			if not Config.TweenToMirage and not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})
	UI_Controls.TweenToPrehistoric = secIsland:CreateToggle({
		Name = "Tween To Prehistoric Island", Default = Config.TweenToPrehistoric, Flag = "TweenToPrehistoric",
		Callback = function(on)
			Config.TweenToPrehistoric = on == true; Core.MarkConfigDirty(false); BoatNav.Sync()
			if Config.TweenToPrehistoric and not FindPrehistoricIsland() then SetHopNotice("Prehistoric Island is not here", NOTICE_TTL) end
			if not Config.TweenToPrehistoric and not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})
	UI_Controls.TweenToKitsune = secIsland:CreateToggle({
		Name = "Tween To Kitsune Island", Default = Config.TweenToKitsune, Flag = "TweenToKitsune",
		Callback = function(on)
			Config.TweenToKitsune = on == true; Core.MarkConfigDirty(false); BoatNav.Sync()
			if Config.TweenToKitsune and not FindKitsuneIsland() then SetHopNotice("Kitsune Island is not here", NOTICE_TTL) end
			if not Config.TweenToKitsune and not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})
	UI_Controls.TweenToFrozen = secIsland:CreateToggle({
		Name = "Tween To Frozen Dimension", Default = Config.TweenToFrozen, Flag = "TweenToFrozen",
		Callback = function(on)
			Config.TweenToFrozen = on == true; Core.MarkConfigDirty(false); BoatNav.Sync()
			if Config.TweenToFrozen and not FindFrozenDimension() then SetHopNotice("Frozen Dimension is not here", NOTICE_TTL) end
			if not Config.TweenToFrozen and not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})
	UI_Controls.AutoPullLever = secIsland:CreateToggle({
		Name = "Auto Pull Lever", Default = Config.AutoPullLever, Flag = "AutoPullLever",
		Callback = function(on)
			Config.AutoPullLever = on == true; Core.MarkConfigDirty(false)
			if Config.AutoPullLever then
				local res = Core.InvokeCommF("CheckTempleDoor")
				if res == true then leverState.pulled = true; PushNotice("Lever already pulled", 4); SetToggleValue("AutoPullLever", false) end
			elseif not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})

	local secMirageHaki = TabFarm:CreateSection("Mirage & Haki")
	UI_Controls.SelectedHakiColor = secMirageHaki:CreateDropdown({
		Name = "Haki Color", Options = HakiColorOptions, Default = Config.SelectedHakiColor, Flag = "SelectedHakiColor",
		Callback = function(v) Config.SelectedHakiColor = tostring(v or Config.SelectedHakiColor); lastDealerCheck = 0; Core.MarkConfigDirty(false) end,
	})
	UI_Controls.AutoBuyHakiColor = secMirageHaki:CreateToggle({
		Name = "Auto Buy Haki Color", Default = Config.AutoBuyHakiColor, Flag = "AutoBuyHakiColor",
		Callback = function(on)
			Config.AutoBuyHakiColor = on == true; lastDealerCheck = 0; lastBuyInvoke = 0; Core.MarkConfigDirty(false)
			if Config.AutoBuyHakiColor then task.spawn(RunAutoBuyHakiLoop)
			elseif not HasAnyActionBarFeature() then ClearActionBar() end
		end,
	})
	secMirageHaki:CreateButton({ Name = "Fly To Barista Cousin & Check Haki", Callback = function() task.spawn(function() StepAutoBuyHaki(0.05, true) end) end })

	local TabESP = Window:CreateTab({ Name = "ESP", Icon = "eye" })
	local secESP = TabESP:CreateSection("Visual")
	UI_Controls.EspPlayers = secESP:CreateToggle({ Name = "Player ESP", Default = Config.EspPlayers, Flag = "EspPlayers", Callback = function(on) Config.EspPlayers = on == true; RefreshESP(); Core.MarkConfigDirty(false) end })
	UI_Controls.EspBosses = secESP:CreateToggle({ Name = "Boss ESP", Default = Config.EspBosses, Flag = "EspBosses", Callback = function(on) Config.EspBosses = on == true; RefreshESP(); Core.MarkConfigDirty(false) end })
	UI_Controls.EspSeaEventIslands = secESP:CreateToggle({ Name = "Sea Event Island ESP", Default = Config.EspSeaEventIslands, Flag = "EspSeaEventIslands", Callback = function(on) Config.EspSeaEventIslands = on == true; RefreshESP(); Core.MarkConfigDirty(false) end })
	secESP:CreateColorPicker({ Name = "ESP Color", Default = Config.EspColor, Flag = "EspColor", Callback = function(color) Config.EspColor = color; RefreshESP() end })

	local TabHook = Window:CreateTab({ Name = "Webhook", Icon = "bell" })
	local secHook = TabHook:CreateSection("Discord")
	secHook:CreateInput({ Name = "Webhook URL", Placeholder = "https://discord.com/api/webhooks/...", Default = Config.WebhookUrl, Flag = "WebhookUrl", Callback = function(v) Config.WebhookUrl = tostring(v or ""); Core.MarkConfigDirty(true) end })
	UI_Controls.WarnWhenKillBoss = secHook:CreateToggle({ Name = "Warn when kill boss", Default = Config.WarnWhenKillBoss, Flag = "WarnWhenKillBoss", Callback = function(on) Config.WarnWhenKillBoss = on == true; Core.MarkConfigDirty(true) end })
	secHook:CreateButton({ Name = "Test Boss Webhook", Callback = function() task.spawn(function() Core.SendBossWebhook("Test Boss", lastServerCountCache) end) end })

	local TabSet = Window:CreateTab({ Name = "Settings", Icon = "settings" })
	local secSet = TabSet:CreateSection("Combat & Travel")
	UI_Controls.JoinTeam = secSet:CreateDropdown({ Name = "Join Team", Options = TeamOptions, Default = Config.JoinTeam, Flag = "JoinTeam", Callback = function(v) Config.JoinTeam = (v == "Pirates") and "Pirates" or "Marines"; Core.MarkConfigDirty(true); task.spawn(function() JoinTeam(Config.JoinTeam) end) end })
	UI_Controls.AutoLoadScript = secSet:CreateToggle({ Name = "Auto Load Script", Default = Config.AutoLoadScript, Flag = "AutoLoadScript", Callback = function(on) Config.AutoLoadScript = on == true; SyncAutoLoadQueue(); Core.MarkConfigDirty(false) end })
	UI_Controls.UseIslandPortals = secSet:CreateToggle({ Name = "Use Island Portals", Default = Config.UseIslandPortals, Flag = "UseIslandPortals", Callback = function(on) Config.UseIslandPortals = on == true; Core.MarkConfigDirty(false) end })

	local boatOpts = GetOwnedBoats()
	if not table.find(boatOpts, Config.SelectedBoat) then Config.SelectedBoat = boatOpts[1] end
	UI_Controls.SelectedBoat = secSet:CreateDropdown({
		Name = "Select Boat", Options = boatOpts, Default = Config.SelectedBoat, Flag = "SelectedBoat",
		Callback = function(v)
			Config.SelectedBoat = tostring(v or "Sleigh")
			Core.MarkConfigDirty(true)
			task.spawn(function() BuySelectedBoat(Config.SelectedBoat) end)
		end,
	})
	UI_Controls.UseBoatForSeaEvent = secSet:CreateToggle({ Name = "Use Boat (Select -> Sea Event)", Default = Config.UseBoatForSeaEvent, Flag = "UseBoatForSeaEvent", Callback = function(on) Config.UseBoatForSeaEvent = on == true; Core.MarkConfigDirty(false); BoatNav.Sync() end })
	UI_Controls.WalkOnWater = secSet:CreateToggle({ Name = "Walk on Water", Default = Config.WalkOnWater, Flag = "WalkOnWater", Callback = function(on) Config.WalkOnWater = on == true; Core.MarkConfigDirty(false) end })
	secSet:CreateSlider({ Name = "Glide Speed", Min = 60, Max = 250, Default = Config.GlideSpeed, Step = 5, Suffix = " studs", Flag = "GlideSpeed", Callback = function(n) Config.GlideSpeed = tonumber(n) or Config.GlideSpeed; Core.MarkConfigDirty(false) end })
	secSet:CreateSlider({ Name = "Hover Height", Min = 8, Max = 40, Default = Config.HoverHeight, Step = 1, Suffix = " studs", Flag = "HoverHeight", Callback = function(n) Config.HoverHeight = tonumber(n) or Config.HoverHeight; Core.MarkConfigDirty(false) end })
	UI_Controls.FastAttack = secSet:CreateToggle({ Name = "Fast Attack", Default = Config.FastAttack, Flag = "FastAttack", Callback = function(on) Config.FastAttack = on == true; Core.MarkConfigDirty(false) end })
	UI_Controls.AutoEquipWhenFarming = secSet:CreateToggle({ Name = "Auto Equip When Farming", Default = Config.AutoEquipWhenFarming, Flag = "AutoEquipWhenFarming", Callback = function(on) Config.AutoEquipWhenFarming = on == true; Core.MarkConfigDirty(false) end })
	UI_Controls.DoubleDamage = secSet:CreateToggle({ Name = "Double Damage Melee+Fruit", Default = Config.DoubleDamage, Flag = "DoubleDamage", Callback = function(on) Config.DoubleDamage = on == true; Core.MarkConfigDirty(false) end })
	UI_Controls.WeaponType = secSet:CreateDropdown({ Name = "Weapon", Options = { "Melee", "Sword", "Gun", "Fruit" }, Default = Config.WeaponType, Flag = "WeaponType", Callback = function(v) Config.WeaponType = tostring(v or Config.WeaponType); Core.MarkConfigDirty(false) end })
	secSet:CreateSlider({ Name = "Attack Range", Min = 50, Max = 260, Default = Config.Range, Step = 5, Suffix = " studs", Flag = "Range", Callback = function(n) Config.Range = tonumber(n) or Config.Range; Core.MarkConfigDirty(false) end })

	task.spawn(function()
		local green, grey = Color3.fromRGB(80, 220, 120), Color3.fromRGB(160, 160, 160)
		local function fmt(t)
			t = math.max(0, math.floor(t))
			local h = math.floor(t / 3600)
			local m = math.floor((t % 3600) / 60)
			local s = t % 60
			return string.format("%02d:%02d:%02d", h, m, s)
		end
		local wo = workspace:FindFirstChild("_WorldOrigin")
		local locations = wo and wo:FindFirstChild("Locations")
		local base = {}
		if locations then for _, c in ipairs(locations:GetChildren()) do base[c.Name] = true end end
		local function serverStart()
			if not locations then return nil end
			local best
			for _, c in ipairs(locations:GetChildren()) do
				local t = c:GetAttribute("TimeIn")
				if type(t) == "number" and (not best or t < best) then best = t end
			end
			return best
		end
		local raidMsg, raidAt = nil, 0
		local notif = LocalPlayer.PlayerGui:FindFirstChild("Notifications")
		local conn
		if notif then
			conn = notif.DescendantAdded:Connect(function(d)
				if not d:IsA("TextLabel") then return end
				task.wait(0.2)
				local t = d.Text:gsub("<[^>]->", ""):lower()
				if t:find("pirate") and (t:find("castle") or t:find("raid")) then raidMsg, raidAt = d.Text:gsub("<[^>]->", ""), os.clock() end
			end)
		end
		local function holders()
			local list = {}
			local wanted = { ["God's Chalice"] = true, ["Fist of Darkness"] = true, ["Sweet Chalice"] = true }
			for _, p in ipairs(Players:GetPlayers()) do
				local boxes = {}; local bp = p:FindFirstChildOfClass("Backpack")
				if bp then table.insert(boxes, bp) end; if p.Character then table.insert(boxes, p.Character) end
				for _, box in ipairs(boxes) do for _, t in ipairs(box:GetChildren()) do if wanted[t.Name] then list[#list + 1] = t.Name .. " (" .. p.Name .. ")" end end end
			end
			for _, t in ipairs(workspace:GetChildren()) do if wanted[t.Name] then list[#list + 1] = t.Name .. " (dropped)" end end
			return list
		end
		local cakeText, cakeAt, unlockAt = "...", -100, -100
		while serverAlive and Core.Alive() do
			pcall(function()
				local start = serverStart()
				SafeSetLabel(statusLabels.plr, "Players: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers)
				if start and type(workspace.GetServerTimeNow) == "function" then
					local up = workspace:GetServerTimeNow() - start
					SafeSetLabel(statusLabels.up, "Server Age: " .. fmt(up))
					SafeSetLabel(statusLabels.spawn, "Next Spawn: " .. fmt(FOUR_HOURS - (up % FOUR_HOURS)))
				else
					SafeSetLabel(statusLabels.up, "Server Age: " .. fmt(GetServerUptimeSec()))
					SafeSetLabel(statusLabels.spawn, "Next Spawn: " .. fmt(FOUR_HOURS - (GetServerUptimeSec() % FOUR_HOURS)))
				end
				local h = holders()
				SafeSetLabel(statusLabels.hold, #h > 0 and ("Holder: " .. table.concat(h, ", ")) or "Holder: None", #h > 0 and green or grey)

				if os.clock() - unlockAt > 60 then
					unlockAt = os.clock()
					local u = Core.InvokeCommF("GetUnlockables")
					local yes = type(u) == "table" and (u.DefeatedIndraTrueForm == true)
					portalState.unlocked = yes
					SafeSetLabel(gateUnlockLbl, "Portal Access: " .. (yes and "UNLOCKED" or "LOCKED"), yes and green or grey)
				end
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				for _, g in ipairs(gateCheckList) do
					local pos, loaded = GetLiveGatePos(g.Key)
					local text = g.Title .. (loaded and ": Loaded" or ": Fallback")
					if root and pos then
						local flat = (pos - root.Position) * Vector3.new(1, 0, 1)
						text = text .. " - " .. math.floor(flat.Magnitude) .. " studs"
					end
					SafeSetLabel(gateCheckLabels[g.Key], text, loaded and green or grey)
				end

				if os.clock() - cakeAt > 10 then
					cakeAt = os.clock()
					local r = tostring(Core.InvokeCommF("CakePrinceSpawner") or "Checking..."):gsub("<[^>]->", "")
					local n = r:match("defeat%s+(%d+)")
					cakeText = n and (n .. " enemies left") or r
				end
				local boss = select(3, FindLiveBoss("Cake Prince")) or select(3, FindLiveBoss("Dough King"))
				SafeSetLabel(statusLabels.cake, boss and (boss.Name .. ": Active") or ("Cake Prince: " .. cakeText), boss and green or nil)
				local nRaid = 0
				local enemies = workspace:FindFirstChild("Enemies")
				if enemies then
					for _, m in ipairs(enemies:GetChildren()) do
						if m:IsA("Model") then
							local hMob, rootM = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
							if hMob and rootM and hMob.Health > 0 and (rootM.Position - CASTLE_CHECK_POS).Magnitude < 900 then nRaid = nRaid + 1 end
						end
					end
				end
				if nRaid > 0 then SafeSetLabel(statusLabels.raid, "Castle Raid: Active (" .. nRaid .. ")", green)
				elseif raidMsg and os.clock() - raidAt < 120 then SafeSetLabel(statusLabels.raid, "Castle Raid: " .. raidMsg, green)
				else SafeSetLabel(statusLabels.raid, "Castle Raid: None", grey) end
				local map = workspace:FindFirstChild("Map")
				for _, item in ipairs(statusIslands) do
					local mObj = map and map:FindFirstChild(item.Map); local loc = locations and locations:FindFirstChild(item.Loc)
					local on = mObj or loc; local text = item.Name .. (on and ": Active" or ": None")
					if loc and root then text = text .. " - " .. math.floor((loc.Position - root.Position).Magnitude) .. " studs" end
					SafeSetLabel(item.LabelCtrl, text, on and green or grey)
				end
				if locations then
					local extra, seen = {}, {}
					for _, c in ipairs(locations:GetChildren()) do
						local known = base[c.Name] or c.Name:find("Festive")
						for _, item in ipairs(statusIslands) do if c.Name == item.Loc then known = true end end
						if not known and not seen[c.Name] then seen[c.Name] = true; extra[#extra + 1] = c.Name end
					end
					SafeSetLabel(statusLabels.other, "New Areas: " .. (#extra > 0 and table.concat(extra, ", ") or "None"))
				end
			end)
			task.wait(1)
		end
		if conn then conn:Disconnect() end
	end)

	if type(Window.LoadConfig) == "function" then
		pcall(function() Window:LoadConfig() end)
		task.delay(0.2, HideBuiltinScriptNowToggle)
	end
else
	local sg = Instance.new("ScreenGui"); sg.Name = "TawxmFallbackUI"; sg:SetAttribute("TawxmUI", "1"); sg.ResetOnSpawn = false
	pcall(function() sg.Parent = Core.GetGuiParent() end)
	local box = Instance.new("Frame"); box.Size = UDim2.fromOffset(230, 150); box.Position = UDim2.new(0, 76, 0.5, -75); box.BackgroundColor3 = Color3.fromRGB(14, 20, 32); box.Parent = sg
	fallbackFrame = box
end

ToggleWindowUI = function()
	if fallbackFrame then fallbackFrame.Visible = not fallbackFrame.Visible; return end
	if Window and type(Window.Toggle) == "function" then
		if pcall(function() Window:Toggle() end) then
			task.delay(0.05, HideBuiltinScriptNowToggle)
			return
		end
	end
end

SyncAutoLoadQueue(); BoatNav.Sync()
if Config.AutoBuyHakiColor then task.spawn(RunAutoBuyHakiLoop) end
if Config.AutoYamaHop then task.spawn(RunAutoYamaLoop) end
if Config.AutoTushitaHop then task.spawn(RunAutoTushitaLoop) end

task.spawn(function() while Core.Alive() do task.wait(10); pcall(Core.SaveConfig) end end)

task.spawn(function()
	while Core.Alive() do
		task.wait(0.25)
		pcall(JoinTeam, Config.JoinTeam); pcall(EnableArmamentHaki)
		local now = os.clock()

		if not HasAnyActionBarFeature() or (actionBarExpiresAt > 0 and now >= actionBarExpiresAt) then
			ClearActionBar()
		end

		local targetName = Config.HopTarget
		local isBoss, isEvent, isIsland = IsBossTarget(targetName), IsEventTarget(targetName), IsIslandTarget(targetName)
		local seaMismatch = (Config.AutoHop and isBoss) and CheckBossSeaMismatch(targetName, false) or false
		local _, isBossAlive = nil, false
		if not seaMismatch and isBoss then _, isBossAlive = FindLiveBoss(targetName) end
		local eventOk = false
		if isEvent or isIsland then eventOk = CheckEventOrNpcPresent(targetName) end
		if IsHakiColorTarget(targetName) and Config.AutoHop then eventOk, isEvent = DealerMatchesTarget(targetName), true end
		local hasTargetHere = (isBoss and isBossAlive) or ((isEvent or isIsland) and eventOk)
		SetTopBarWorking((Config.AutoHop and not hasTargetHere) or hopInFlight or Config.AutoPirate or Config.AutoFarmTarget or BoatNav.running)
		if hasTargetHere or not Config.AutoHop or seaMismatch then
			checkMissingSince = nil
		elseif not checkMissingSince then
			checkMissingSince = now
		end
		if Config.AutoHop and not seaMismatch and checkMissingSince and not hasTargetHere then
			local remain = math.max(0, math.ceil(HOP_CHECK_SECONDS - (now - checkMissingSince)))
			if remain > 0 then
				PushUINotice("Auto Hop", "Checking " .. targetName .. " in " .. tostring(remain) .. "s", 2, "Blue")
			elseif not hopInFlight and not busy and now >= noServerRetryAt and (now - lastHopTry) >= 1 then
				lastHopTry = now; checkMissingSince = now
				task.spawn(function() HopToServer(targetName, false) end)
			end
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	if not Core.Alive() then return end
	if Config.AutoYamaHop or Config.AutoTushitaHop then return end

	if Config.AutoPullLever then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then TravelToSea("Sea 3"); return end
		if CharNav.ExitCursedShipIfNeeded(dt, function(s) SetTopBarStatus(s, 3) end) then return end
		StepAutoPullLever(dt)
	elseif IsAnyIslandTweenActive() then
		if Config.UseBoatForSeaEvent then
			BoatNav.Sync()
		else
			if CharNav.ExitCursedShipIfNeeded(dt, function(s) SetTopBarStatus(s, 3) end) then return end
			local isl, goal, label = GetActiveIslandGoal()
			if not isl or not goal then
				SetHopNotice((label or "Island") .. " is not here", NOTICE_TTL)
			else
				if CharNav.TryPortal(goal, dt, function(dest) SetActionBar("tween", dest) end) then return end
				local _, _, hrp = CharNav.GetState()
				if hrp and (goal - hrp.Position).Magnitude > 950 then
					CharNav.GlideTo(goal + Vector3.new(0, 80, 0), label, dt, true, function(dest) SetActionBar("tween", dest) end)
				else
					SetActionBar("tween", label)
				end
			end
		end
	elseif Config.AutoPirate then
		if CharNav.ExitCursedShipIfNeeded(dt, function(s) SetTopBarStatus(s, 3) end) then return end
		StepCastleRaid(dt, true)
	elseif Config.AutoFarmTarget and Config.HopTarget == "Raid Castle" then
		if CharNav.ExitCursedShipIfNeeded(dt, function(s) SetTopBarStatus(s, 3) end) then return end
		StepCastleRaid(dt, Config.AutoHop == true)
	elseif Config.AutoFarmTarget then
		local bossKey = IsBossTarget(Config.HopTarget) and Config.HopTarget or (IsBossTarget(Config.ManualTarget) and Config.ManualTarget or "Dough King")
		local isCursed = string.lower(tostring(bossKey)):find("cursed captain", 1, true) ~= nil
		if not isCursed and CharNav.ExitCursedShipIfNeeded(dt, function(s) SetTopBarStatus(s, 3) end) then return end
		local bossPart, alive, model = FindLiveBoss(bossKey)
		if alive and bossPart and model then
			HookBossDeath(model, bossKey)
			StepFollowTarget(model, bossPart, bossKey, dt)
		else
			CharNav.ResetDomainState()
		end
	elseif Config.AutoBuyHakiColor then
		if CharNav.ExitCursedShipIfNeeded(dt, function(s) SetTopBarStatus(s, 3) end) then return end
		StepAutoBuyHaki(dt, false)
	end
end)
