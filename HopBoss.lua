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
local WEBHOOK_AVATAR_URL = "https://cdn.discordapp.com/attachments/1581165282922078328/1588748043384266894/file_0000000023d48211ada9f0d3d84e191e_1.png?ex=6b39b46b&is=6b3862eb&hm=741c79449b12773a953db80370a0b3a045b455065ce6632ee31c0d345ced0ac8&"
local CONFIG_FILE_PATH = "tawxm_hopboss_config.json"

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
local HOP_CHECK_SECONDS = 4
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
	["Mansion->SeaCastle"] = { Name = "MansionToSea", DestIsland = "SeaCastle", Entrance = CONG.MansionToSea, Dest = CONG.MansionToSea },
	["SeaCastle->Tiki"] = { Name = "SeaToTiki", DestIsland = "Tiki", Entrance = CONG.SeaToTiki, Dest = CONG.TikiToSea },
	["Tiki->SeaCastle"] = { Name = "TikiToSea", DestIsland = "SeaCastle", Entrance = CONG.TikiToSea, Dest = CONG.TikiToSea },
}

local HakiColorOptions = { "Pure Red", "Snow White", "Winter Sky" }
local TeamOptions = { "Marines", "Pirates" }
local LanguageOptions = { "English", "Vietnamese" }

local Config = {
	Language = "English",
	AutoHop = false,
	HopTarget = "Dough King",
	ManualTarget = "Dough King",
	HopDelay = 3,
	HopSearchTimeout = 6,

	JoinTeam = "Marines",
	AutoJoinTeam = true,
	AutoFarmTarget = false,
	AutoPirate = false,
	TweenToMirage = false,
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

local I18N = {
	English = {
		TabStatus = "Status",
		TabHop = "Auto Hop",
		TabManual = "Manual",
		TabFarm = "Farm",
		TabESP = "ESP",
		TabWebhook = "Webhook",
		TabSettings = "Settings",
		SecFarmEvent = "Farm & Event",
		SecItems = "Items",
		SecIsland = "Island",
		AutoHop = "Auto Hop",
		HopTarget = "Hop Target",
		Target = "Target",
		Server = "Server",
		RefreshServer = "Refresh Server",
		HopToServer = "Hop to Server",
		AutoFarmTarget = "Auto Farm Target",
		AutoPirate = "Auto Raid Pirate (Hop)",
		AutoYamaHop = "Auto Get Yama",
		AutoTushitaHop = "Auto Get Tushita",
		HakiColor = "Haki Color",
		AutoBuyHakiColor = "Auto Buy Haki Color",
		TweenToMirage = "Tween To Mirage Island",
		AutoPullLever = "Auto Pull Lever",
		PlayerESP = "Player ESP",
		BossESP = "Boss ESP",
		MirageESP = "Mirage & Gear ESP",
		WebhookUrl = "Webhook URL",
		TestWebhook = "Test Boss Webhook",
		WarnKillBoss = "Warn When Kill Boss",
		Language = "Language",
		JoinTeam = "Join Team",
		AutoJoinTeam = "Auto Join Team",
		AutoLoadScript = "Auto Load Script",
		UseIslandPortals = "Use Island Portals",
		UseBoat = "Use Boat (Sleigh -> Mirage)",
		WalkOnWater = "Walk on Water",
		GlideSpeed = "Glide Speed",
		FastAttack = "Fast Attack",
		AutoEquip = "Auto Equip When Farming",
		DoubleDamage = "Double Damage Melee+Fruit",
		Weapon = "Weapon",
		Range = "Attack Range",
		ScanRemotes = "Scan Attack Remotes",
		NoticeHopOn = "Hop ON: ",
		NoticeHopOff = "Hop OFF",
		NoticeFarmOn = "Farm ON (bonking boss)",
		NoticeFarmOff = "Farm OFF",
		NoticeRaidOn = "Raid ON",
		NoticeRaidOff = "Raid OFF",
		NoticeMirageOn = "Mirage ON",
		NoticeMirageOff = "Mirage OFF",
		NoticeLeverOn = "Lever ON",
		NoticeLeverOff = "Lever OFF",
		NoticeBoatOn = "Boat ON",
		NoticeBoatOff = "Boat OFF",
		NoticeTeam = "Team: ",
		NoticeLang = "Lang: EN",
		NoticeWebhookTest = "Webhook sent",
	},
	Vietnamese = {
		TabStatus = "Trạng thái",
		TabHop = "Auto Hop",
		TabManual = "Chọn tay",
		TabFarm = "Cày cuốc",
		TabESP = "Soi map",
		TabWebhook = "Webhook",
		TabSettings = "Cài đặt",
		SecFarmEvent = "Farm & Event",
		SecItems = "Items",
		SecIsland = "Island",
		AutoHop = "Tự động nhảy sv",
		HopTarget = "Mục tiêu nhảy",
		Target = "Mục tiêu",
		Server = "Danh sách sv",
		RefreshServer = "Quét lại sv",
		HopToServer = "Nhảy vào sv này",
		AutoFarmTarget = "Tự động nắc boss",
		AutoPirate = "Cân hải tặc giữ đảo",
		AutoYamaHop = "Săn Yama điên cuồng",
		AutoTushitaHop = "Săn Tushita nhức đầu",
		HakiColor = "Màu Haki",
		AutoBuyHakiColor = "Canh mua màu Haki",
		TweenToMirage = "Bay tới Đảo Bí Ẩn",
		AutoPullLever = "Tự gạt cần gạt",
		PlayerESP = "Soi người chơi",
		BossESP = "Soi boss",
		MirageESP = "Soi đảo & bánh răng",
		WebhookUrl = "Link Webhook",
		TestWebhook = "Bắn thử Webhook",
		WarnKillBoss = "Báo khi hạ boss",
		Language = "Ngôn ngữ",
		JoinTeam = "Phe tham gia",
		AutoJoinTeam = "Tự vào phe",
		AutoLoadScript = "Tự chạy lại script",
		UseIslandPortals = "Đi cổng đảo cho lẹ",
		UseBoat = "Dùng thuyền (Sleigh -> Đảo)",
		WalkOnWater = "Đi bộ trên mặt nước",
		GlideSpeed = "Tốc độ lướt",
		FastAttack = "Đấm lướt siêu nhanh",
		AutoEquip = "Tự cầm đồ khi nắc",
		DoubleDamage = "Dồn dam Đấm + Trái",
		Weapon = "Hệ vũ khí",
		Range = "Tầm đánh",
		ScanRemotes = "Quét lại Remote",
		NoticeHopOn = "Bật Hop: ",
		NoticeHopOff = "Tắt Hop",
		NoticeFarmOn = "Nắc boss ON",
		NoticeFarmOff = "Nắc boss OFF",
		NoticeRaidOn = "Chống raid ON",
		NoticeRaidOff = "Chống raid OFF",
		NoticeMirageOn = "Săn đảo ON",
		NoticeMirageOff = "Săn đảo OFF",
		NoticeLeverOn = "Gạt cần ON",
		NoticeLeverOff = "Gạt cần OFF",
		NoticeBoatOn = "Lái thuyền ON",
		NoticeBoatOff = "Lái thuyền OFF",
		NoticeTeam = "Vào phe: ",
		NoticeLang = "Ngôn ngữ: VI",
		NoticeWebhookTest = "Đã bắn Webhook",
	},
}

local function T(key)
	local dict = I18N[Config.Language] or I18N.English
	return dict[key] or I18N.English[key] or key
end

-- ============================================================================
-- MODULE 1: CORE (GUI parent, IO, Net, Gen Guard)
-- ============================================================================
local Core = {}

function Core.Alive()
	return envStore.__TAWXM_GEN__ == MY_GEN
end

function Core.GetGuiParent()
	local ok, g = pcall(function() return gethui and gethui() end)
	if ok and typeof(g) == "Instance" then return g end
	local ok2, cg = pcall(function() return CoreGui end)
	if ok2 and typeof(cg) == "Instance" then
		local testOk = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = cg
			f:Destroy()
		end)
		if testOk then return cg end
	end
	return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
end

pcall(function()
	for _, root in ipairs({ LocalPlayer:FindFirstChild("PlayerGui"), CoreGui, (gethui and gethui()) }) do
		if typeof(root) == "Instance" then
			for _, name in ipairs({ "TawxmTopBar", "TawxmESP", "AutoThuyen", "TawxmFallbackUI" }) do
				local old = root:FindFirstChild(name)
				if old then pcall(function() old:Destroy() end) end
			end
		end
	end
end)

local function CanFileIO()
	return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
end

function Core.SaveConfig()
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
		if v ~= nil and type(v) == type(defaultVal) then
			Config[k] = v
		end
	end
	if Config.JoinTeam ~= "Pirates" and Config.JoinTeam ~= "Marines" then Config.JoinTeam = "Marines" end
	if Config.Language ~= "Vietnamese" and Config.Language ~= "English" then Config.Language = "English" end
	return true
end
pcall(Core.LoadConfig)

local lastConfigSaveAt = 0
function Core.MarkConfigDirty(immediate)
	local now = os.clock()
	if immediate or (now - lastConfigSaveAt) >= 0.35 then
		lastConfigSaveAt = now
		pcall(Core.SaveConfig)
	end
end

function Core.HttpGet(url)
	local ok, raw = pcall(function() return game:HttpGet(url, true) end)
	if ok and type(raw) == "string" and raw ~= "" then return raw end
	local ok2, raw2 = pcall(function() return game:HttpGet(url) end)
	if ok2 and type(raw2) == "string" and raw2 ~= "" then return raw2 end
	for _, fn in ipairs({
		type(syn) == "table" and syn.request,
		type(http) == "table" and http.request,
		request,
		http_request,
	}) do
		if type(fn) == "function" then
			local okR, r = pcall(fn, { Url = url, Method = "GET", Headers = { ["User-Agent"] = "Mozilla/5.0" } })
			if okR and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then
				return r.Body
			end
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
	local SeaByPlaceId = { [2753915549] = "Sea 1", [4442272183] = "Sea 2", [7449423635] = "Sea 3" }
	if SeaByPlaceId[game.PlaceId] then return SeaByPlaceId[game.PlaceId] end
	local map = workspace:FindFirstChild("Map")
	if map then
		if map:FindFirstChild("Turtle") or map:FindFirstChild("TikiOutpost") or map:FindFirstChild("Castle on the Sea") then return "Sea 3" end
		if map:FindFirstChild("Dressrosa") or map:FindFirstChild("Cafe") or map:FindFirstChild("Swan") then return "Sea 2" end
		if map:FindFirstChild("Jungle") or map:FindFirstChild("MarineStarter") or map:FindFirstChild("Prison") then return "Sea 1" end
	end
	return "Unknown Sea"
end

function Core.SendBossWebhook(bossName)
	local url = tostring(Config.WebhookUrl or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if url == "" then return false, "Webhook URL empty" end
	local cleanBoss = tostring(bossName or "Boss")
	local jobId = tostring(game.JobId or "Unknown")
	local sea = GetCurrentSea()
	local payload = {
		username = "tawxm",
		avatar_url = WEBHOOK_AVATAR_URL,
		embeds = {{
			author = { name = "tawxm • Boss Tracker", icon_url = WEBHOOK_AVATAR_URL },
			title = "Boss Defeated",
			description = "Target eliminated in the current session.",
			color = 0x0EA5E9,
			thumbnail = { url = WEBHOOK_AVATAR_URL },
			image = { url = WEBHOOK_AVATAR_URL },
			fields = {
				{ name = "Player", value = "`" .. LocalPlayer.Name .. "`", inline = true },
				{ name = "Boss", value = "`" .. cleanBoss .. "`", inline = true },
				{ name = "Sea / Place", value = "`" .. sea .. " / " .. tostring(game.PlaceId) .. "`", inline = false },
				{ name = "Server JobId", value = "`" .. jobId .. "`", inline = false },
			},
			footer = { text = "tawxm • " .. os.date("!%d/%m/%Y %H:%M UTC"), icon_url = WEBHOOK_AVATAR_URL },
			timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
		}},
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
	return okPost and true or false, okPost and "OK" or "Request failed"
end

-- ============================================================================
-- DATA & TARGETS (giữ nguyên danh sách & alias cho Auto Hop)
-- ============================================================================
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

-- ============================================================================
-- MODULE 2: CHAR, NAV & WORLD GUARDS
-- ============================================================================
local CharNav = {}
local cachedChar, cachedHum, cachedHrp, cachedParts, lastPartCacheAt = nil, nil, nil, {}, 0
local waterWalkPart = nil
local portalState = { lastUseAt = 0, holdUntil = 0, lastPos = nil, lastRouteName = nil, stuckCount = 0 }
local cakeDomainEntered, cakeDomainCooldownUntil, cakeQueenSleighCalled, cakeQueenCutsceneUntil = false, 0, false, 0

function CharNav.IsAlive(inst)
	return typeof(inst) == "Instance" and inst.Parent ~= nil
end

function CharNav.GetHRP(model)
	if not CharNav.IsAlive(model) then return nil end
	return model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("UpperTorso")
		or model:FindFirstChild("Torso")
		or model:FindFirstChild("Head")
		or model.PrimaryPart
end

function CharNav.GetState()
	local char = LocalPlayer.Character
	if char ~= cachedChar then
		cachedChar = char
		cachedHum = char and char:FindFirstChildOfClass("Humanoid") or nil
		cachedHrp = char and CharNav.GetHRP(char) or nil
		lastPartCacheAt = 0
	end
	if not CharNav.IsAlive(cachedChar) or not cachedHum or not cachedHrp or cachedHum.Health <= 0 then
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
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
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

function CharNav.FindPortalRoute(fromPos, targetPos)
	local fromIsland = CharNav.NearestIsland(fromPos)
	local toIsland, distToCenter = CharNav.NearestIsland(targetPos)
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

function CharNav.TryPortal(targetPos, dt, onStatus)
	if not Config.UseIslandPortals or not targetPos then return false end
	local _, _, hrp = CharNav.GetState()
	if not hrp then return false end
	local now = os.clock()

	if now < portalState.holdUntil then
		local moved = portalState.lastPos and (hrp.Position - portalState.lastPos).Magnitude or 0
		if moved > 450 then
			portalState.holdUntil = 0; portalState.stuckCount = 0
			return false
		end
		CharNav.NoClip()
		hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
		if onStatus then onStatus("Portal " .. tostring(portalState.lastRouteName or "")) end
		return true
	end

	local route = CharNav.FindPortalRoute(hrp.Position, targetPos)
	if not route then return false end
	local curIsland = CharNav.NearestIsland(hrp.Position)
	if curIsland == route.DestIsland and (hrp.Position - targetPos).Magnitude < Config.PortalMinDist then return false end
	if (route.Dest - targetPos).Magnitude + 500 >= (hrp.Position - targetPos).Magnitude and curIsland ~= "SeaCastle" then return false end

	local distToPortal = (hrp.Position - route.Entrance).Magnitude
	if distToPortal > 16 then
		local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
		if onStatus then onStatus("Portal -> " .. tostring(route.DestIsland or "Island")) end
		CharNav.NoClip()
		hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
		local delta = route.Entrance - hrp.Position
		local nextPos = distToPortal > (Config.GlideSpeed * realDt) and (hrp.Position + delta.Unit * Config.GlideSpeed * realDt) or route.Entrance
		hrp.CFrame = CFrame.lookAt(nextPos, route.Entrance)
		return true
	end

	if (now - portalState.lastUseAt) >= 2.2 then
		portalState.lastUseAt = now; portalState.lastPos = hrp.Position; portalState.lastRouteName = route.Name
		portalState.holdUntil = now + 2.2
		Core.InvokeCommF("requestEntrance", route.Entrance)
		portalState.stuckCount += 1
		if portalState.stuckCount >= 3 then
			portalState.stuckCount = 0; portalState.holdUntil = 0; return false
		end
	end
	if onStatus then onStatus("Portal -> " .. tostring(route.DestIsland or "Island")) end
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
	if CharNav.TryPortal(goalPos, dt, onStatus) then return false end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	if onStatus then onStatus(tostring(label or "Moving")) end
	local targetPos = goalPos + Vector3.new(0, 3, 0)
	local delta = targetPos - hrp.Position
	local dist = delta.Magnitude
	CharNav.NoClip()
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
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
	return not CharNav.GlideTo(CURSED_SHIP_EXIT_POS, "Exit Cursed Ship", dt, false, onStatus)
end

function CharNav.ResetDomainState()
	cakeDomainEntered = false
	cakeQueenSleighCalled = false
	cakeQueenCutsceneUntil = 0
end

function CharNav.EnterCakeDomainIfNeeded(bossName, targetPos, bossAlive, onStatus)
	local _, _, hrp = CharNav.GetState()
	if not hrp then return false end
	local now = os.clock()
	if bossName == "Cake Prince" or bossName == "Dough King" then
		local distToPortal = (hrp.Position - CAKE_PRINCE_DOUGH_POS).Magnitude
		local distToBoss = targetPos and (hrp.Position - targetPos).Magnitude or math.huge
		if distToBoss <= 220 then
			cakeDomainEntered = true
			return false
		end
		if cakeDomainEntered and distToPortal > 400 and distToBoss > 600 then
			cakeDomainEntered = false
		end
		if not cakeDomainEntered and distToPortal > 120 and now >= cakeDomainCooldownUntil then
			cakeDomainEntered = true; cakeDomainCooldownUntil = now + 8
			CharNav.TeleportDirect(CAKE_PRINCE_DOUGH_POS, targetPos)
			if onStatus then onStatus("TP 1x -> " .. bossName) end
			return true
		end
		return false
	end
	if bossName == "Cake Queen" then
		if not bossAlive or not targetPos then cakeQueenSleighCalled = false; cakeQueenCutsceneUntil = 0; return false end
		local distToBoss = (hrp.Position - targetPos).Magnitude
		if distToBoss <= CAKE_QUEEN_SLEIGH_DIST or distToBoss <= CAKE_QUEEN_TWEEN_DIRECT_DIST then
			cakeQueenSleighCalled = false; cakeQueenCutsceneUntil = 0; return false
		end
		local cam = workspace.CurrentCamera
		local cutscene = cam and cam.CameraType == Enum.CameraType.Scriptable
		if cakeQueenSleighCalled and (now < cakeQueenCutsceneUntil or cutscene) then
			if onStatus then onStatus("Cutscene " .. tostring(math.max(0, math.ceil(cakeQueenCutsceneUntil - now))) .. "s") end
			return true
		end
		if not cakeQueenSleighCalled and not cutscene then
			cakeQueenSleighCalled = true; cakeQueenCutsceneUntil = now + CAKE_QUEEN_CUTSCENE_WAIT
			if onStatus then onStatus("Wait " .. CAKE_QUEEN_CUTSCENE_WAIT .. "s") end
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
					waterWalkPart = Instance.new("Part")
					waterWalkPart.Name = "TawxmWaterWalkPart"
					waterWalkPart.Size = Vector3.new(28, 1, 28)
					waterWalkPart.Anchored = true
					waterWalkPart.Transparency = 1
					waterWalkPart.CanCollide = true
					waterWalkPart.Material = Enum.Material.SmoothPlastic
					waterWalkPart.Parent = workspace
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

-- ============================================================================
-- SHARED STATUS HOOKS (Instant Priority + Auto-reset 3s -> "tawxm")
-- ============================================================================
local SetTopBarText = function(_) end
local SetTopBarWorking = function(_) end
local UpdateServerStatusTab = function() end
local ToggleWindowUI = function() end
local UI_Opts = {}
local questStatusLabel, activeFightLabel, activeBuyLabel = nil, nil, nil
local hopNoticeText, hopNoticeUntil, hopNoticePriority = nil, 0, 0
local seaNoticeText, seaNoticeUntil, lastSeaTravelAt = "", 0, 0

local function SetHopNotice(txt, dur, priority)
	local s = tostring(txt or "")
	if s == "" then
		hopNoticeText, hopNoticeUntil, hopNoticePriority = nil, 0, 0
		SetTopBarText("tawxm")
		return
	end
	local now = os.clock()
	local prio = tonumber(priority) or 20
	if hopNoticeText and now < hopNoticeUntil and prio < hopNoticePriority then
		return
	end
	hopNoticeText = s
	hopNoticeUntil = now + math.min(tonumber(dur) or NOTICE_TTL, NOTICE_TTL)
	hopNoticePriority = prio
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
	Core.MarkConfigDirty(false)
	local opt = UI_Opts[key]
	if opt and type(opt.SetValue) == "function" then pcall(function() opt:SetValue(val) end) end
end

-- ============================================================================
-- PLAYER / INVENTORY / WORLD QUERIES
-- ============================================================================
local joinServerClock = os.clock()
local lastTeamJoinAt, lastBusoToggle = 0, 0
local queuedForCurrentTeleport = false

local function JoinTeam(teamName, force)
	if not force and not Config.AutoJoinTeam then return false end
	local wanted = (teamName == "Pirates") and "Pirates" or "Marines"
	if LocalPlayer.Team and LocalPlayer.Team.Name == wanted then return true end
	local now = os.clock()
	if not force and (now - lastTeamJoinAt) < 2.0 then return false end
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
	lastBusoToggle = now
	Core.InvokeCommF("Buso")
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

LocalPlayer.OnTeleport:Connect(function(state)
	if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
		pcall(Core.SaveConfig)
		envStore.__TAWXM_RUNNING__ = false
		SyncAutoLoadQueue()
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.8)
	JoinTeam(Config.JoinTeam, false)
	EnableArmamentHaki()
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

local function FindMirageIsland()
	local map = workspace:FindFirstChild("Map")
	local locations = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
	local island = (map and map:FindFirstChild("MysticIsland")) or (locations and locations:FindFirstChild("Mirage Island"))
	if not island then return nil end
	local pivot = island:GetPivot()
	if not pivot or pivot.Position.Magnitude < 50 then return nil end
	return island
end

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

local function GetServerUptimeSec()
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

-- ============================================================================
-- MODULE 3: AUTO HOP ENGINE (GIỮ LÕI + FIX STUCK + BROWSER FALLBACK)
-- ============================================================================
local joinServerClockHop = os.clock()
local busy, hopInFlight, hopAttemptedThisServer, seaTravelAttempted = false, false, false, false
local tried, lastJobId, lastHopTry, hopGeneration = {}, nil, 0, 0
if type(game.JobId) == "string" and game.JobId ~= "" then tried[game.JobId] = true end
local checkMissingSince, noServerRetryAt, forceFreshNextHop = nil, 0, false
local tushitaTriedJobs = {}
local _ = joinServerClockHop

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
	return entries
end

local function FetchRobloxFallbackServer()
	local cursor = ""
	for _ = 1, 2 do
		local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s", game.PlaceId, cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or "")
		local raw = Core.HttpGet(url)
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
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if browser and browser:IsA("RemoteFunction") then
		for page = math.random(1, 8), 25 do
			local ok, list = pcall(function() return browser:InvokeServer(page) end)
			if ok and type(list) == "table" then
				for id, info in pairs(list) do
					if type(id) == "string" and id ~= game.JobId and not tried[id] and type(info) == "table" and (info.Count or 12) < 11 then
						return id
					end
				end
			end
		end
	end
	return nil
end

local function FetchServer(targetName, forceFresh)
	for _, s in ipairs(FetchServersForTarget(targetName, forceFresh)) do
		if not tried[s.jobId] then return s.jobId end
	end
	return FetchRobloxFallbackServer()
end

local function TravelToSea(requiredSea)
	local args = SeaTravelArgs[requiredSea]
	if not args or seaTravelAttempted then return false end
	local now = os.clock()
	if (now - lastSeaTravelAt) < 12 then return true end
	lastSeaTravelAt = now; seaTravelAttempted = true
	local msg = "TP " .. requiredSea
	seaNoticeText = msg; seaNoticeUntil = now + NOTICE_TTL; SetHopNotice(msg, NOTICE_TTL, 30)
	pcall(Core.SaveConfig); SyncAutoLoadQueue()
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
	if lastJobId and lastJobId ~= "" then tried[lastJobId] = true end
	busy, hopInFlight, hopAttemptedThisServer, queuedForCurrentTeleport = false, false, false, false
	noServerRetryAt = os.clock() + 1.5
	lastHopTry = 0
	hopGeneration = hopGeneration + 1
	SetHopNotice(reason or "Hop failed", NOTICE_TTL, 40)
end

local function TeleportToJobId(jobId, labelText)
	if type(jobId) ~= "string" or jobId == "" or tried[jobId] then return false end
	pcall(Core.SaveConfig); SyncAutoLoadQueue()
	hopAttemptedThisServer, hopInFlight, busy = true, true, true
	hopGeneration = hopGeneration + 1
	local myGen = hopGeneration
	lastJobId = jobId; tried[jobId] = true
	SetHopNotice(labelText or ("Hop -> " .. string.sub(jobId, 1, 8)), NOTICE_TTL, 50)

	local teleOk = false
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if browser and browser:IsA("RemoteFunction") then
		teleOk = pcall(function() browser:InvokeServer("teleport", jobId) end)
	end
	if not teleOk then
		pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer) end)
	end
	task.delay(8, function() if hopInFlight and myGen == hopGeneration then SkipFailedJobAndHop("Hop timeout") end end)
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
	SetHopNotice("Finding " .. targetName, NOTICE_TTL, 35)
	local deadline = os.clock() + math.max(4, Config.HopSearchTimeout or 6)
	local attempt, jobId = 0, nil
	while os.clock() < deadline and myGen == hopGeneration do
		attempt = attempt + 1
		jobId = FetchServer(targetName, useFresh or attempt > 1)
		if jobId then break end
		task.wait(0.6)
	end
	if myGen ~= hopGeneration then hopInFlight, busy = false, false; return false end
	if not jobId then
		SetHopNotice("No srv " .. targetName, NOTICE_TTL, 35)
		noServerRetryAt = os.clock() + math.max(2, Config.HopDelay or 3)
		forceFreshNextHop = true
		hopAttemptedThisServer, hopInFlight, busy = false, false, false; return false
	end
	hopInFlight, busy = false, false
	return TeleportToJobId(jobId, "Hop -> " .. string.sub(jobId, 1, 8))
end

TeleportService.TeleportInitFailed:Connect(function(who) if who == LocalPlayer and hopInFlight then SkipFailedJobAndHop("Hop failed") end end)
GuiService.ErrorMessageChanged:Connect(function(msg) if hopInFlight and type(msg) == "string" and msg ~= "" then SkipFailedJobAndHop("Hop error") end end)

-- ============================================================================
-- MODULE 4: COMBAT ENGINE
-- ============================================================================
local function IsFarmingActive()
	return Config.AutoFarmTarget or Config.AutoPirate or Config.TweenToMirage or Config.AutoYamaHop or Config.AutoTushitaHop or Config.AutoPullLever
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

	function AttackEngine.AutoEquip(desiredType)
		local char, hum = CharNav.GetState()
		if not char or not hum then return nil end
		local wanted = desiredType or Config.WeaponType
		local current = char:FindFirstChildOfClass("Tool")
		if current and AttackEngine.ClassifyTool(current) == wanted then return current end
		local bp = GetBackpack()
		if bp then
			for _, item in ipairs(bp:GetChildren()) do
				if item:IsA("Tool") and AttackEngine.ClassifyTool(item) == wanted then
					pcall(function() hum:EquipTool(item) end)
					return item
				end
			end
		end
		return current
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

	local function Burst(tool, targetPart, models, parts, dir)
		hitSeq += 1
		local lc = tool:FindFirstChild("LeftClickRemote")
		if lc and lc:IsA("RemoteEvent") then pcall(function() lc:FireServer(dir, hitSeq) end) end
		pcall(function() tool:Activate() end)
		for _, r in ipairs(registerAttackRemotes) do if r.Parent then pcall(function() r:FireServer(0) end) end end
		if targetPart and #parts > 0 then
			local extra = {}
			for i = 2, #parts do table.insert(extra, { models[i], parts[i] }) end
			for _, r in ipairs(registerHitRemotes) do if r.Parent then pcall(function() r:FireServer(targetPart, extra) end) end end
		end
	end

	function AttackEngine.AttackModel(targetModel, targetRoot, rangeOverride)
		local char, hum, hrp = CharNav.GetState()
		if not char or not hum or not targetRoot or not targetRoot.Parent then return end
		if (targetRoot.Position - hrp.Position).Magnitude > (rangeOverride or Config.Range or 185) then return end
		hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(targetRoot.Position.X, hrp.Position.Y, targetRoot.Position.Z))
		local tool = char:FindFirstChildOfClass("Tool") or AttackEngine.AutoEquip()
		if not tool then return end
		local now = os.clock()
		if (now - lastAttackAt) < math.max(0.05, Config.BurstInterval or 0.06) then return end
		lastAttackAt = now
		AttackEngine.ScanRemotes(false)
		local models, parts = CollectTargets(hrp.Position)
		if #parts == 0 then table.insert(models, targetModel); table.insert(parts, targetRoot) end
		local dir = (targetRoot.Position - hrp.Position).Magnitude > 0.001 and (targetRoot.Position - hrp.Position).Unit or hrp.CFrame.LookVector
		Burst(tool, targetRoot, models, parts, dir)
	end

	function AttackEngine.Step()
		if not Config.FastAttack then return end
		local char, hum, hrp = CharNav.GetState()
		if not char or not hum then return end
		local tool = (IsFarmingActive() and Config.AutoEquipWhenFarming) and AttackEngine.AutoEquip() or char:FindFirstChildOfClass("Tool")
		if not tool then return end
		local models, parts = CollectTargets(hrp.Position)
		if #parts == 0 then return end
		local kind = AttackEngine.ClassifyTool(tool)
		local target = parts[1]
		local dir = (target.Position - hrp.Position).Magnitude > 0.001 and (target.Position - hrp.Position).Unit or hrp.CFrame.LookVector
		local now = os.clock()
		AttackEngine.ScanRemotes(false)
		if kind == "Fruit" then
			if (now - lastFruitAt) < math.max(0.05, Config.FruitInterval or 0.06) then return end
			lastFruitAt = now
			hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(target.Position.X, hrp.Position.Y, target.Position.Z))
			Burst(tool, target, models, parts, dir)
			return
		end
		if kind == "Gun" then
			if now < gunReloadUntil or (now - lastGunAt) < math.max(0.10, Config.GunInterval or 0.12) then return end
			lastGunAt = now
			for _, r in ipairs(gunRemotes) do if r.Parent then pcall(function() r:FireServer(target.Position, parts) end) end end
			pcall(function() tool:Activate() end)
			return
		end
		if (now - lastAttackAt) < math.max(0.05, Config.BurstInterval or 0.06) then return end
		lastAttackAt = now
		Burst(tool, target, models, parts, dir)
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

-- ============================================================================
-- MODULE 5: USE BOAT (Sleigh -> Mirage Island + né thông minh)
-- ============================================================================
local BoatNav = { lastAngle = 0, dropped = {}, running = false, throttle = 0, steer = 0, override = false }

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
	if orig then
		pcall(function()
			local Input = require(ReplicatedStorage.Controllers.BoatController.Input)
			if Input then Input.sampleAxes = orig end
		end)
	end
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
		if owner and seat and hrp and not BoatNav.dropped[b] and tostring(owner.Value) == LocalPlayer.Name then
			return b
		end
	end
	return nil
end

local function FlyBoatTo(goal, maxSec)
	local deadline = maxSec and (os.clock() + maxSec) or nil
	while Core.Alive() and Config.UseBoatForSeaEvent and Config.TweenToMirage do
		if deadline and os.clock() > deadline then return false end
		local dt = RunService.Heartbeat:Wait()
		local _, _, hrp = CharNav.GetState()
		if not hrp then return false end
		local target = (typeof(goal) == "Instance" and goal.Position or goal) + Vector3.new(0, 3, 0)
		local d = target - hrp.Position
		if d.Magnitude < 5 then return true end
		CharNav.NoClip()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = CFrame.new(hrp.Position + d.Unit * math.min(d.Magnitude, math.max(Config.GlideSpeed, 170) * dt))
	end
	return false
end

local function SteerBoatSmart(boat, cf, goal)
	local flatFwd = cf.LookVector * Vector3.new(1, 0, 1)
	local fwd = flatFwd.Magnitude > 0.01 and flatFwd.Unit or OUT_DIR
	local flatWant = (goal - cf.Position) * Vector3.new(1, 0, 1)
	local want = flatWant.Magnitude > 0.01 and flatWant.Unit or fwd

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { boat, LocalPlayer.Character, waterWalkPart }
	params.IgnoreWater = true
	params.RespectCanCollide = true

	local threats = {}
	for _, folderName in ipairs({ "SeaBeasts", "Enemies" }) do
		local folder = workspace:FindFirstChild(folderName)
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				if m:IsA("Model") then
					local rel = (m:GetPivot().Position - cf.Position) * Vector3.new(1, 0, 1)
					if rel.Magnitude > 1 and rel.Magnitude < 950 then
						table.insert(threats, { vec = rel, dist = rel.Magnitude })
					end
				end
			end
		end
	end

	local best, bestScore, bestClear = 0, -math.huge, 780
	for angle = -135, 135, 15 do
		local dir = CFrame.Angles(0, math.rad(angle), 0):VectorToWorldSpace(fwd)
		local side = Vector3.new(-dir.Z, 0, dir.X) * 26
		local clear = 780
		for _, off in ipairs({ -1.2, -0.5, 0, 0.5, 1.2 }) do
			local hit = workspace:Raycast(cf.Position + side * off + Vector3.new(0, 5, 0), dir * 780, params)
			if hit then clear = math.min(clear, hit.Distance) end
		end
		local threatPenalty = 0
		for _, t in ipairs(threats) do
			local toward = dir:Dot(t.vec.Unit)
			if toward > 0.35 then
				threatPenalty += toward * (950 - t.dist) / 140
			end
		end
		local score = (clear / 780) * 2.6 + dir:Dot(want) * 1.6 - math.abs(angle - BoatNav.lastAngle) / 360 - threatPenalty
		if clear < 140 then score -= 5.0 end
		if score > bestScore then best, bestScore, bestClear = angle, score, clear end
	end
	BoatNav.lastAngle = best
	return math.clamp(-best / 42, -1, 1), bestClear
end

function BoatNav.RunLoop()
	if BoatNav.running then return end
	BoatNav.running = true
	BoatNav.HookInput()
	BoatNav.override = true
	local boat, lastPos, lastCheck, reverseUntil = nil, nil, 0, 0
	pcall(function()
		while Core.Alive() and Config.UseBoatForSeaEvent and Config.TweenToMirage do
			local mirage = FindMirageIsland()
			local _, hum, hrp = CharNav.GetState()
			if not mirage then
				BoatNav.throttle, BoatNav.steer = 0, 0
				questStatusLabel = "Wait Mirage"; SetTopBarStatus(questStatusLabel, 3); task.wait(1)
			elseif hrp and (mirage:GetPivot().Position - hrp.Position).Magnitude <= 950 then
				BoatNav.throttle, BoatNav.steer = 0, 0
				questStatusLabel = "Arrived Mirage"; SetTopBarStatus(questStatusLabel, 3); task.wait(0.5)
			elseif not boat or not boat.Parent or not boat:FindFirstChild("VehicleSeat") then
				boat = FindNewestOwnedBoat()
				if not boat or (boat.VehicleSeat.Position - hrp.Position).Magnitude > BOAT_FAR then
					if boat then BoatNav.dropped[boat] = true end
					questStatusLabel = "Fly To Boat Dealer"; SetTopBarStatus(questStatusLabel, 3)
					if FlyBoatTo(DEALER) then
						questStatusLabel = "Buy Sleigh"; SetTopBarStatus(questStatusLabel, 3)
						Core.InvokeCommF("BuyBoat", "Sleigh")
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
						questStatusLabel = "Sit Boat"; SetTopBarStatus(questStatusLabel, 3)
						if FlyBoatTo(seat.Position, BOAT_MAX_FLY) then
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
					local goal = mirage:GetPivot().Position
					local turn, clear = SteerBoatSmart(boat, seat.CFrame, goal)
					local now = os.clock()
					if not lastPos then lastPos, lastCheck = seat.Position, now end
					if now - lastCheck > 4 then
						if (seat.Position - lastPos).Magnitude < 20 then reverseUntil = now + 3 end
						lastPos, lastCheck = seat.Position, now
					end
					if now < reverseUntil or clear < 65 then
						BoatNav.throttle, BoatNav.steer = -1, -turn; questStatusLabel = "Avoid / Reverse"
					else
						BoatNav.throttle, BoatNav.steer = 1, turn; questStatusLabel = "Boat -> Mirage"
					end
					SetTopBarStatus(questStatusLabel, 3); task.wait(0.15)
				end
			end
		end
	end)
	BoatNav.RestoreInput()
	BoatNav.running = false
end

function BoatNav.Sync()
	if Config.UseBoatForSeaEvent and Config.TweenToMirage and not BoatNav.running then
		task.spawn(BoatNav.RunLoop)
	elseif not (Config.UseBoatForSeaEvent and Config.TweenToMirage) then
		BoatNav.RestoreInput()
	end
end

-- ============================================================================
-- MODULE 6: BOSS, QUESTS & ESP
-- ============================================================================
local trackedBossModels, reportedBossKills = {}, {}

local function NotifyBossKilled(bossName)
	if not Config.WarnWhenKillBoss then return end
	local clean = tostring(bossName or "Boss")
	local key = clean .. "|" .. tostring(game.JobId)
	if reportedBossKills[key] then return end
	reportedBossKills[key] = true
	task.spawn(function() Core.SendBossWebhook(clean) end)
end

local function FindLiveBoss(bossName)
	if not bossName or bossName == "" then return nil, false, nil end
	local enemies = workspace:FindFirstChild("Enemies")
	for _, candidate in ipairs(ApiTargetAliases[bossName] or { bossName }) do
		local boss = (enemies and enemies:FindFirstChild(candidate)) or ReplicatedStorage:FindFirstChild(candidate)
		if not boss and enemies then
			local needle = string.lower(candidate)
			for _, obj in ipairs(enemies:GetChildren()) do
				if obj:IsA("Model") and string.lower(obj.Name):find(needle, 1, true) then boss = obj; break end
			end
		end
		local hum = boss and boss:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			local hrp = CharNav.GetHRP(boss)
			if hrp then return hrp, true, boss end
		end
	end
	return nil, false, nil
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

local function StepFollowTarget(targetPart, label, dt)
	local char, hum, hrp = CharNav.GetState()
	if not char or not hum or not CharNav.IsAlive(targetPart) then return end
	local model = targetPart:FindFirstAncestorOfClass("Model")
	local mHum = model and model:FindFirstChildOfClass("Humanoid")
	if not mHum or mHum.Health <= 0 then return end
	activeFightLabel = tostring(label or "Boss"); SetTopBarStatus(activeFightLabel, 3)
	local clean = activeFightLabel:gsub("^Fight Boss ", "")
	local lower = string.lower(clean)
	if lower:find("cake prince", 1, true) or lower:find("dough king", 1, true) or lower:find("cake queen", 1, true) then
		if CharNav.EnterCakeDomainIfNeeded(clean, targetPart.Position, true, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) then return end
	elseif lower:find("cursed captain", 1, true) and not CharNav.IsInsideCursedShip() then
		CharNav.GlideTo(CURSED_SHIP_ENTER_POS, "Enter Cursed Ship", dt, false, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end); return
	end
	if CharNav.TryPortal(targetPart.Position, dt, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) then return end
	local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
	local targetPos = targetPart.Position + Vector3.new(0, Config.HoverHeight, 0)
	local delta = targetPos - hrp.Position
	local maxStep = Config.GlideSpeed * realDt
	CharNav.NoClip()
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(delta.Magnitude > maxStep and (hrp.Position + delta.Unit * maxStep) or targetPos, targetPart.Position)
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
	activeBuyLabel = nil
	if not forceOnce and not Config.AutoBuyHakiColor then return end
	local colorName = Config.SelectedHakiColor
	if not IsHakiColorTarget(colorName) then return end
	if boughtHakiSession[colorName] and not forceOnce then activeBuyLabel = "Bought " .. colorName; SetTopBarStatus(activeBuyLabel, 3); return end
	local now = os.clock()
	if not forceOnce and (now - lastDealerCheck) < 2.0 then return end
	lastDealerCheck = now
	local matched = DealerMatchesTarget(colorName)
	if not matched then activeBuyLabel = "No " .. colorName; SetTopBarStatus(activeBuyLabel, 3); return end
	local char, hum, hrp = CharNav.GetState()
	if not char or not hum then return end
	if CharNav.TryPortal(BARISTA_COUSIN_POS, dt, function(s) activeBuyLabel = s; SetTopBarStatus(s, 3) end) then return end
	local delta = (BARISTA_COUSIN_POS + Vector3.new(0, 4, 0)) - hrp.Position
	if delta.Magnitude > 9 then
		CharNav.GlideTo(BARISTA_COUSIN_POS, "Barista Cousin", dt, false, function(s) activeBuyLabel = s; SetTopBarStatus(s, 3) end)
		return
	end
	if forceOnce or (now - lastBuyInvoke) >= 2.0 then
		lastBuyInvoke = now
		local commE = Core.CommE()
		if commE then pcall(function() commE:FireServer("ColorChange", colorName) end) end
		if Core.InvokeCommF("ColorsDealer", "2") == true then boughtHakiSession[colorName] = true; activeBuyLabel = "Learned " .. colorName; SetTopBarStatus(activeBuyLabel, 3) end
	end
end

local function RunAutoBuyHakiLoop()
	if hakiRunning then return end
	hakiRunning = true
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

local lastRaidHopAt = 0
local function StepCastleRaid(dt, allowHop)
	local char, hum, hrp = CharNav.GetState()
	if not char or not hum then return end
	if (hrp.Position - CASTLE_POS).Magnitude > 140 then
		CharNav.GlideTo(CASTLE_POS, "Center Castle", dt, false, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end); return
	end
	local enemies = workspace:FindFirstChild("Enemies")
	local bestPart, bestName, bestDist = nil, nil, math.huge
	if enemies then
		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") then
				local mHum, mp = m:FindFirstChildOfClass("Humanoid"), CharNav.GetHRP(m)
				if mHum and mp and mHum.Health > 0 and (mp.Position - CASTLE_POS).Magnitude < CASTLE_RADIUS then
					local d = (mp.Position - hrp.Position).Magnitude
					if d < bestDist then bestDist = d; bestPart = mp; bestName = m.Name end
				end
			end
		end
	end
	if bestPart then StepFollowTarget(bestPart, "Raid " .. tostring(bestName or "Castle"), dt); return end
	if not allowHop then questStatusLabel = "Wait Raid"; SetTopBarStatus(questStatusLabel, 3); return end
	local now = os.clock()
	if not hopInFlight and not busy and (now - lastRaidHopAt) >= 6 then
		lastRaidHopAt = now
		SetHopNotice("No raid, hop...", NOTICE_TTL, 35)
		task.spawn(function()
			local jobId = FetchServer("Raid Castle", true)
			if jobId then TeleportToJobId(jobId, "RaidHop -> " .. string.sub(jobId, 1, 8)) end
		end)
	end
end

local ELITES = { "Diablo", "Deandre", "Urban" }
local yamaRunning, tushitaRunning = false, false

local function HopEliteBrowser()
	SetHopNotice("No Elite, hop", NOTICE_TTL, 35)
	local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if not browser then return end
	for page = math.random(1, 10), 40 do
		if not Config.AutoYamaHop then return end
		local ok, list = pcall(function() return browser:InvokeServer(page) end)
		if ok and type(list) == "table" then
			for id, info in pairs(list) do
				if id ~= game.JobId and not tried[id] and type(info) == "table" and (info.Count or 12) < 11 then
					tried[id] = true; SetHopNotice("Hop -> " .. string.sub(id, 1, 8), NOTICE_TTL, 50)
					pcall(Core.SaveConfig); SyncAutoLoadQueue()
					pcall(function() browser:InvokeServer("teleport", id) end); task.wait(8)
				end
				if not Config.AutoYamaHop then return end
			end
		end
	end
end

local function RunAutoYamaLoop()
	if yamaRunning then return end; yamaRunning = true
	while Config.AutoYamaHop do
		if HasItemFromRemote("Yama", false) then SetToggleValue("AutoYamaHop", false); break end
		local progress = tonumber(Core.InvokeCommF("EliteHunter", "Progress")) or 0
		if progress >= 30 then
			while Config.AutoYamaHop and not HasItemFromRemote("Yama", false) do
				local dt = RunService.Heartbeat:Wait()
				if CharNav.GlideTo(YAMA_KATANA_POS, "Claim Yama", dt, false, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) then
					local click = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("SealedKatana", true)
					click = click and click:FindFirstChildWhichIsA("ClickDetector", true)
					if click and fireclickdetector then pcall(fireclickdetector, click) end
					task.wait(1)
				end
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
				while Config.AutoYamaHop and foundModel.Parent and foundHum.Health > 0 and foundRoot.Parent do
					local dt = RunService.Heartbeat:Wait()
					CharNav.GlideTo(foundRoot.Position + Vector3.new(0, 8, 0), "Elite " .. foundModel.Name, dt, false, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end)
					EnableArmamentHaki(); AttackEngine.AttackModel(foundModel, foundRoot, Config.Range)
				end
			else
				questStatusLabel = "Elite " .. progress .. "/30"; SetTopBarStatus(questStatusLabel, 3); task.wait(8)
				if Config.AutoYamaHop then HopEliteBrowser() end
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
		for _, s in ipairs(result.data) do
			if not Config.AutoTushitaHop then return end
			if s.placeid == game.PlaceId and s.jobid ~= game.JobId and (s.Players or 12) < 12 and not tried[s.jobid] and not tushitaTriedJobs[s.jobid] then
				tushitaTriedJobs[s.jobid] = true; tried[s.jobid] = true
				SetHopNotice("Hop rip_indra", NOTICE_TTL, 50)
				pcall(Core.SaveConfig); SyncAutoLoadQueue()
				pcall(function() browser:InvokeServer("teleport", s.jobid) end); task.wait(8)
			end
		end
	end
	SetHopNotice("No rip_indra srv", NOTICE_TTL, 35); task.wait(30)
end

local function RunAutoTushitaLoop()
	if tushitaRunning then return end; tushitaRunning = true
	while Config.AutoTushitaHop do
		if HasItemFromRemote("Tushita", false) then SetToggleValue("AutoTushitaHop", false); break end
		local progress = Core.InvokeCommF("TushitaProgress")
		if type(progress) ~= "table" then break end
		local done = 0
		for i = 1, 5 do if progress.Torches and progress.Torches[i] then done += 1 end end
		if done == 5 and not progress.KilledLongma then
			local hrpBoss, alive, model = FindLiveBoss("Longma")
			if alive and model and hrpBoss then
				local hum = model:FindFirstChildOfClass("Humanoid")
				while Config.AutoTushitaHop and model.Parent and hum and hum.Health > 0 and hrpBoss.Parent do
					local dt = RunService.Heartbeat:Wait()
					CharNav.GlideTo(hrpBoss.Position + Vector3.new(0, 8, 0), "Fight Longma", dt, false, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end)
					EnableArmamentHaki(); AttackEngine.AttackModel(model, hrpBoss, Config.Range)
				end
			end
		elseif progress.OpenedDoor or (GetBackpack() and GetBackpack():FindFirstChild("Holy Torch")) then
			for i = 1, 5 do
				if not Config.AutoTushitaHop then break end
				local p2 = Core.InvokeCommF("TushitaProgress")
				if type(p2) ~= "table" then break end
				if not (p2.Torches and p2.Torches[i]) then
					local _, hum = CharNav.GetState()
					local torch = GetBackpack() and GetBackpack():FindFirstChild("Holy Torch")
					if hum and torch then pcall(function() hum:EquipTool(torch) end) end
					while Config.AutoTushitaHop and not CharNav.GlideTo(TUSHITA_TORCHES[i], "Torch " .. i .. "/5", RunService.Heartbeat:Wait(), false, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) do end
					Core.InvokeCommF("TushitaProgress", "Torch", i); task.wait(0.5)
				end
			end
		elseif select(2, FindLiveBoss("rip_indra True Form")) then
			while Config.AutoTushitaHop and not CharNav.GlideTo(TUSHITA_DOOR_POS, "Torch room", RunService.Heartbeat:Wait(), false, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) do end
			task.wait(3)
		else HopToIndraTushita() end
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
	if leverState.pulled then SetToggleValue("AutoPullLever", false); return end
	local island = FindMirageIsland()
	if not island then questStatusLabel = "No mirage"; SetTopBarStatus(questStatusLabel, 3); return end
	local gear = FindBlueGear(island)
	if gear then CharNav.GlideTo(gear.Position, "Blue Gear", dt, true, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end); return end
	local reached = CharNav.GlideTo(island:GetPivot().Position + Vector3.new(0, 80, 0), "Mirage", dt, true, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end)
	if not reached then leverState.arrivedAt = 0; leverState.v3Fired = false; return end
	if not leverState.fpDone then leverState.fpDone = true; leverState.arrivedAt = now end
	LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	if not leverState.v3Fired and (now - leverState.arrivedAt) >= 3 then
		leverState.v3Fired = true
		local commE = Core.CommE()
		if commE then pcall(function() commE:FireServer("ActivateAbility") end) end
	end
end

-- ============================================================================
-- MODULE 7: ESP
-- ============================================================================
local espFolder = Instance.new("Folder")
espFolder.Name = "TawxmESP"
espFolder.Parent = Core.GetGuiParent()
local espObjects = {}

local function ClearESP()
	for k, gui in pairs(espObjects) do
		if typeof(gui) == "Instance" then pcall(function() gui:Destroy() end) end
		espObjects[k] = nil
	end
end

local function AttachESP(key, adornee, text, color)
	if not CharNav.IsAlive(adornee) then return end
	local gui = espObjects[key]
	if not gui or not gui.Parent then
		gui = Instance.new("BillboardGui")
		gui.Name = "EspTag"; gui.AlwaysOnTop = true; gui.Size = UDim2.fromOffset(140, 20)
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
	local _, _, myHrp = CharNav.GetState()
	local myPos = myHrp and myHrp.Position or Vector3.zero
	if Config.EspPlayers then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local hrp, hum = CharNav.GetHRP(plr.Character), plr.Character:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.Health > 0 then
					local k = "P_" .. plr.UserId; seen[k] = true
					AttachESP(k, hrp, string.format("%s [%dm]", plr.Name, math.floor((hrp.Position - myPos).Magnitude)), Color3.fromRGB(255, 90, 90))
				end
			end
		end
	end
	if Config.EspBosses then
		for _, b in ipairs(BossList) do
			local hrp, alive = FindLiveBoss(b.Name)
			if alive and hrp then
				local k = "B_" .. b.Name; seen[k] = true
				AttachESP(k, hrp, string.format("%s [%dm]", b.Name, math.floor((hrp.Position - myPos).Magnitude)), Color3.fromRGB(250, 204, 21))
			end
		end
	end
	if Config.EspMirageGear then
		local isl = FindMirageIsland()
		if isl then
			local part = isl:FindFirstChildWhichIsA("BasePart", true)
			if part then
				local k = "M_Island"; seen[k] = true
				AttachESP(k, part, string.format("Mirage [%dm]", math.floor((isl:GetPivot().Position - myPos).Magnitude)), Color3.fromRGB(56, 189, 248))
			end
			local gear = FindBlueGear(isl)
			if gear then
				local gk = "M_Gear"; seen[gk] = true
				AttachESP(gk, gear, string.format("Gear [%dm]", math.floor((gear.Position - myPos).Magnitude)), Color3.fromRGB(34, 211, 238))
			end
		end
	end
	for k, gui in pairs(espObjects) do
		if not seen[k] then pcall(function() gui:Destroy() end); espObjects[k] = nil end
	end
end

Players.PlayerRemoving:Connect(function(plr)
	local gui = espObjects["P_" .. plr.UserId]
	if gui then pcall(function() gui:Destroy() end); espObjects["P_" .. plr.UserId] = nil end
end)

task.spawn(function()
	while Core.Alive() do task.wait(0.8); pcall(RefreshESP) end
end)

-- ============================================================================
-- MODULE 8: BIG TOGGLE + COMPACT TOPBAR + FLUENT UI (3 SECTIONS + EN/VI)
-- ============================================================================
local TopHudLabel = nil
local UpdatePillWidthByText = function(_) end
do
	local sg = Instance.new("ScreenGui")
	sg.Name = "TawxmTopBar"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 999
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; sg.Parent = Core.GetGuiParent()

	local toggleBtn = Instance.new("ImageButton")
	toggleBtn.Name = "TawxmToggleBtn"; toggleBtn.AnchorPoint = Vector2.new(0, 0.5)
	toggleBtn.Position = UDim2.new(0, 8, 0.5, 0); toggleBtn.Size = UDim2.fromOffset(56, 56)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(8, 20, 36); toggleBtn.AutoButtonColor = false
	toggleBtn.ScaleType = Enum.ScaleType.Crop; toggleBtn.Active = true; toggleBtn.ZIndex = 5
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
	local btnStroke = Instance.new("UIStroke"); btnStroke.Thickness = 2.2; btnStroke.Color = Color3.new(1, 1, 1); btnStroke.Parent = toggleBtn
	local borderGrad = Instance.new("UIGradient"); borderGrad.Color = idleGrad; borderGrad.Parent = btnStroke

	local frame = Instance.new("Frame"); frame.Name = "Pill"; frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 4); frame.Size = UDim2.fromOffset(120, 28); frame.ClipsDescendants = true
	frame.BackgroundColor3 = Color3.fromRGB(10, 18, 30); frame.BackgroundTransparency = 0.08; frame.Parent = sg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

	local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 10); pad.Parent = frame
	local lay = Instance.new("UIListLayout"); lay.FillDirection = Enum.FillDirection.Horizontal; lay.VerticalAlignment = Enum.VerticalAlignment.Center; lay.Padding = UDim.new(0, 6); lay.Parent = frame
	local pillStroke = Instance.new("UIStroke"); pillStroke.Thickness = 1.6; pillStroke.Color = Color3.new(1, 1, 1); pillStroke.Parent = frame
	local pillGrad = Instance.new("UIGradient"); pillGrad.Color = idleGrad; pillGrad.Parent = pillStroke

	local dot = Instance.new("Frame"); dot.Size = UDim2.fromOffset(7, 7); dot.BackgroundColor3 = Color3.fromRGB(120, 125, 135); dot.BorderSizePixel = 0; dot.Parent = frame
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromOffset(90, 22); lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ClipsDescendants = true
	lbl.TextColor3 = Color3.fromRGB(224, 242, 254); lbl.Text = "tawxm"; lbl.Parent = frame
	TopHudLabel = lbl

	local pillTweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local activeFrameTween, activeLabelTween, lastTargetW = nil, nil, -1
	UpdatePillWidthByText = function(txt)
		local s = tostring(txt or "tawxm")
		local ok, bounds = pcall(function() return TextService:GetTextSize(s, lbl.TextSize, lbl.Font, Vector2.new(2000, 28)) end)
		local textW = (ok and bounds and bounds.X) or (#s * 7)
		local vpW = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X) or 1280
		local clamped = math.clamp(math.ceil(textW) + 10, 56, math.max(120, vpW - 140))
		if clamped == lastTargetW then return end
		lastTargetW = clamped
		if activeFrameTween then activeFrameTween:Cancel() end
		if activeLabelTween then activeLabelTween:Cancel() end
		activeLabelTween = TweenService:Create(lbl, pillTweenInfo, { Size = UDim2.fromOffset(clamped, 22) })
		activeFrameTween = TweenService:Create(frame, pillTweenInfo, { Size = UDim2.fromOffset(clamped + 38, 28) })
		activeLabelTween:Play(); activeFrameTween:Play()
	end

	local activeInput, dragStart, btnStart, isDragging = nil, Vector2.zero, UDim2.new(), false
	toggleBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeInput = input; dragStart = input.Position; btnStart = toggleBtn.Position; isDragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if activeInput and input == activeInput then
			local delta = input.Position - dragStart
			if not isDragging and delta.Magnitude >= 5 then isDragging = true end
			if isDragging then toggleBtn.Position = UDim2.new(btnStart.X.Scale, btnStart.X.Offset + delta.X, btnStart.Y.Scale, btnStart.Y.Offset + delta.Y) end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if activeInput and input == activeInput then
			local wasDragging = isDragging; activeInput = nil; isDragging = false
			if not wasDragging then pcall(ToggleWindowUI) end
		end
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
SetTopBarText = function(txt) local s = tostring(txt or "tawxm"); if TopHudLabel then TopHudLabel.Text = s end; UpdatePillWidthByText(s) end

local function LoadRemoteLua(url)
	local raw = Core.HttpGet(url)
	if not raw or raw == "" then return nil end
	local fn = loadstring(raw)
	if not fn then return nil end
	local ok, res = pcall(fn)
	return ok and res or nil
end

local Fluent = LoadRemoteLua("https://cdn.rblxscripts.net/ui-libraries/fluent/5a7c879f7d0e7454.lua")
local statusParagraphs, Window, fallbackFrame = {}, nil, nil
if Fluent and type(Fluent.CreateWindow) == "function" then
	local okWin, win = pcall(function()
		return Fluent:CreateWindow({ Title = "tawxm", SubTitle = "NgThanhTam", TabWidth = 132, Size = UDim2.fromOffset(480, 370), Acrylic = false, Theme = "Dark", MinimizeKey = Enum.KeyCode.LeftControl })
	end)
	if okWin and win then Window = win end
end

if Window then
	local Options = Fluent.Options or {}
	local function MakeTab(t, i) local ok, tab = pcall(function() return Window:AddTab({ Title = t, Icon = i }) end); return ok and tab or nil end
	local Tabs = {
		Status = MakeTab(T("TabStatus"), "activity"),
		Hop = MakeTab(T("TabHop"), "compass"),
		ManualHop = MakeTab(T("TabManual"), "search"),
		Farm = MakeTab(T("TabFarm"), "home"),
		ESP = MakeTab(T("TabESP"), "eye"),
		Webhook = MakeTab(T("TabWebhook"), "bell"),
		Setting = MakeTab(T("TabSettings"), "settings"),
	}
	local function AddSec(tab, title)
		if tab and tab.AddSection then pcall(function() tab:AddSection(title) end) end
	end
	local function AddPara(tab, key, title, content)
		if not tab or not tab.AddParagraph then return end
		local ok, p = pcall(function() return tab:AddParagraph({ Title = title, Content = content }) end)
		if ok and p then statusParagraphs[key] = p end
	end
	AddPara(Tabs.Status, "Moon", "Moon", "0%"); AddPara(Tabs.Status, "Time", "Server Uptime", "00:00:00")
	AddPara(Tabs.Status, "Chalice", "Fist / Chalice Prediction", "04:00:00"); AddPara(Tabs.Status, "Raid", "Raid Castle", "Checking...")
	AddPara(Tabs.Status, "Cake", "Cake Prince Spawner", "Checking..."); AddPara(Tabs.Status, "Players", "Players", tostring(#Players:GetPlayers()) .. "/12")

	local function AddToggle(tab, key, title, def, cb)
		if not tab or not tab.AddToggle then return end
		local ok, ctrl = pcall(function() return tab:AddToggle(key, { Title = title, Default = def }) end)
		local opt = Options[key] or ctrl; if opt then UI_Opts[key] = opt end
		if opt and type(opt.OnChanged) == "function" then opt:OnChanged(function(v) cb((v ~= nil and v or opt.Value) == true) end) end
	end
	local function AddDropdown(tab, key, title, vals, def, cb)
		if not tab or not tab.AddDropdown then return end
		local ok, ctrl = pcall(function() return tab:AddDropdown(key, { Title = title, Values = vals, Multi = false, Default = def }) end)
		local opt = Options[key] or ctrl; if opt then UI_Opts[key] = opt end
		if opt and type(opt.OnChanged) == "function" then opt:OnChanged(function(v) cb(v ~= nil and v or opt.Value) end) end
	end
	local function AddSlider(tab, key, title, minV, maxV, rnd, def, cb)
		if not tab or not tab.AddSlider then return end
		pcall(function() tab:AddSlider(key, { Title = title, Default = def, Min = minV, Max = maxV, Rounding = rnd }) end)
		local opt = Options[key]
		if opt and type(opt.OnChanged) == "function" then opt:OnChanged(function(v) cb(tonumber(v ~= nil and v or opt.Value) or def) end) end
	end

	if Tabs.Hop then
		AddDropdown(Tabs.Hop, "HopTarget", T("HopTarget"), HopTargets, Config.HopTarget, function(v)
			Config.HopTarget = tostring(v or Config.HopTarget); Core.MarkConfigDirty(false)
			CharNav.ResetDomainState(); checkMissingSince = nil; noServerRetryAt = 0; hopAttemptedThisServer = false
			SetHopNotice("Target: " .. Config.HopTarget, NOTICE_TTL, 20)
		end)
		AddToggle(Tabs.Hop, "AutoHop", T("AutoHop"), Config.AutoHop, function(v)
			Config.AutoHop = v
			checkMissingSince = v and (os.clock() - HOP_CHECK_SECONDS) or nil
			noServerRetryAt = 0; lastHopTry = 0; hopAttemptedThisServer = false; hopInFlight = false; busy = false
			Core.MarkConfigDirty(false); SetTopBarWorking(Config.AutoHop or hopInFlight)
			SetHopNotice(v and (T("NoticeHopOn") .. Config.HopTarget) or T("NoticeHopOff"), NOTICE_TTL, 25)
			if Config.AutoHop then
				if not CheckBossSeaMismatch(Config.HopTarget, true) then
					task.spawn(function() HopToServer(Config.HopTarget, true) end)
				end
			end
		end)
	end

	local manualServerMap, selectedManualLabel, ServerDropdownOpt = {}, nil, nil
	if Tabs.ManualHop then
		AddDropdown(Tabs.ManualHop, "ManualTarget", T("Target"), HopTargets, Config.ManualTarget, function(v) Config.ManualTarget = tostring(v or Config.ManualTarget); Core.MarkConfigDirty(false) end)
		pcall(function() ServerDropdownOpt = Tabs.ManualHop:AddDropdown("ManualServer", { Title = T("Server"), Values = { "Press Refresh Server" }, Multi = false, Default = 1 }) end)
		if ServerDropdownOpt and type(ServerDropdownOpt.OnChanged) == "function" then ServerDropdownOpt:OnChanged(function(v) selectedManualLabel = tostring(v or "") end) end
		pcall(function()
			Tabs.ManualHop:AddButton({
				Title = T("RefreshServer"),
				Callback = function()
					task.spawn(function()
						SetHopNotice("Scanning...", NOTICE_TTL, 20)
						local tName = tostring(Config.ManualTarget or "Dough King")
						local entries = FetchServersForTarget(tName, true)
						table.clear(manualServerMap); local labels = {}
						for i, e in ipairs(entries) do
							local l = string.format("#%d | %s/%d | %s", i, tostring(e.players or "?"), e.maxPlayers or 12, string.sub(e.jobId, 1, 8))
							manualServerMap[l] = e; table.insert(labels, l)
						end
						if #labels == 0 then labels = { "No server " .. tName }; selectedManualLabel = nil
						else selectedManualLabel = labels[1] end
						if ServerDropdownOpt and ServerDropdownOpt.SetValues then pcall(function() ServerDropdownOpt:SetValues(labels) end) end
						if ServerDropdownOpt and ServerDropdownOpt.SetValue and selectedManualLabel then pcall(function() ServerDropdownOpt:SetValue(selectedManualLabel) end) end
					end)
				end,
			})
			Tabs.ManualHop:AddButton({
				Title = T("HopToServer"),
				Callback = function()
					local e = selectedManualLabel and manualServerMap[selectedManualLabel]
					if e and e.jobId then TeleportToJobId(e.jobId, "Hop -> " .. string.sub(e.jobId, 1, 8)) end
				end,
			})
		end)
	end

	if Tabs.Farm then
		AddSec(Tabs.Farm, T("SecFarmEvent"))
		AddToggle(Tabs.Farm, "AutoFarmTarget", T("AutoFarmTarget"), Config.AutoFarmTarget, function(v)
			Config.AutoFarmTarget = v; Core.MarkConfigDirty(false)
			SetHopNotice(v and T("NoticeFarmOn") or T("NoticeFarmOff"), NOTICE_TTL, 18)
		end)
		AddToggle(Tabs.Farm, "AutoPirate", T("AutoPirate"), Config.AutoPirate, function(v)
			Config.AutoPirate = v; lastRaidHopAt = 0; Core.MarkConfigDirty(false)
			SetHopNotice(v and T("NoticeRaidOn") or T("NoticeRaidOff"), NOTICE_TTL, 18)
		end)

		AddSec(Tabs.Farm, T("SecItems"))
		AddToggle(Tabs.Farm, "AutoYamaHop", T("AutoYamaHop"), Config.AutoYamaHop, function(v)
			Config.AutoYamaHop = v; Core.MarkConfigDirty(false)
			SetHopNotice(v and "Yama ON" or "Yama OFF", NOTICE_TTL, 18)
			if v then task.spawn(RunAutoYamaLoop) end
		end)
		AddToggle(Tabs.Farm, "AutoTushitaHop", T("AutoTushitaHop"), Config.AutoTushitaHop, function(v)
			Config.AutoTushitaHop = v; Core.MarkConfigDirty(false)
			SetHopNotice(v and "Tushita ON" or "Tushita OFF", NOTICE_TTL, 18)
			if v then task.spawn(RunAutoTushitaLoop) end
		end)
		AddDropdown(Tabs.Farm, "SelectedHakiColor", T("HakiColor"), HakiColorOptions, Config.SelectedHakiColor, function(v)
			Config.SelectedHakiColor = tostring(v or Config.SelectedHakiColor); lastDealerCheck = 0; Core.MarkConfigDirty(false)
			SetHopNotice("Haki: " .. Config.SelectedHakiColor, NOTICE_TTL, 18)
		end)
		AddToggle(Tabs.Farm, "AutoBuyHakiColor", T("AutoBuyHakiColor"), Config.AutoBuyHakiColor, function(v)
			Config.AutoBuyHakiColor = v; lastDealerCheck = 0; lastBuyInvoke = 0; Core.MarkConfigDirty(false)
			SetHopNotice(v and "Haki Buy ON" or "Haki Buy OFF", NOTICE_TTL, 18)
			if v then task.spawn(RunAutoBuyHakiLoop) end
		end)

		AddSec(Tabs.Farm, T("SecIsland"))
		AddToggle(Tabs.Farm, "TweenToMirage", T("TweenToMirage"), Config.TweenToMirage, function(v)
			Config.TweenToMirage = v; Core.MarkConfigDirty(false); BoatNav.Sync()
			SetHopNotice(v and T("NoticeMirageOn") or T("NoticeMirageOff"), NOTICE_TTL, 18)
		end)
		AddToggle(Tabs.Farm, "AutoPullLever", T("AutoPullLever"), Config.AutoPullLever, function(v)
			Config.AutoPullLever = v; Core.MarkConfigDirty(false)
			SetHopNotice(v and T("NoticeLeverOn") or T("NoticeLeverOff"), NOTICE_TTL, 18)
		end)
	end

	if Tabs.ESP then
		AddToggle(Tabs.ESP, "EspPlayers", T("PlayerESP"), Config.EspPlayers, function(v) Config.EspPlayers = v; RefreshESP(); Core.MarkConfigDirty(false); SetHopNotice(v and "ESP Plr ON" or "ESP Plr OFF", NOTICE_TTL, 15) end)
		AddToggle(Tabs.ESP, "EspBosses", T("BossESP"), Config.EspBosses, function(v) Config.EspBosses = v; RefreshESP(); Core.MarkConfigDirty(false); SetHopNotice(v and "ESP Boss ON" or "ESP Boss OFF", NOTICE_TTL, 15) end)
		AddToggle(Tabs.ESP, "EspMirageGear", T("MirageESP"), Config.EspMirageGear, function(v) Config.EspMirageGear = v; RefreshESP(); Core.MarkConfigDirty(false); SetHopNotice(v and "ESP Gear ON" or "ESP Gear OFF", NOTICE_TTL, 15) end)
	end

	if Tabs.Webhook then
		pcall(function()
			Tabs.Webhook:AddInput("WebhookUrl", { Title = T("WebhookUrl"), Default = Config.WebhookUrl, Callback = function(v) Config.WebhookUrl = tostring(v or ""); Core.MarkConfigDirty(true) end })
			Tabs.Webhook:AddButton({ Title = T("TestWebhook"), Callback = function() task.spawn(function() Core.SendBossWebhook("Test Boss"); SetHopNotice(T("NoticeWebhookTest"), NOTICE_TTL, 20) end) end })
		end)
		AddToggle(Tabs.Webhook, "WarnWhenKillBoss", T("WarnKillBoss"), Config.WarnWhenKillBoss, function(v) Config.WarnWhenKillBoss = v; Core.MarkConfigDirty(true); SetHopNotice(v and "Webhook ON" or "Webhook OFF", NOTICE_TTL, 18) end)
	end

	if Tabs.Setting then
		AddDropdown(Tabs.Setting, "Language", T("Language"), LanguageOptions, Config.Language, function(v)
			Config.Language = (v == "Vietnamese") and "Vietnamese" or "English"
			Core.MarkConfigDirty(true)
			SetHopNotice(T("NoticeLang"), NOTICE_TTL, 25)
		end)
		AddDropdown(Tabs.Setting, "JoinTeam", T("JoinTeam"), TeamOptions, Config.JoinTeam, function(v)
			Config.JoinTeam = (v == "Pirates") and "Pirates" or "Marines"
			Core.MarkConfigDirty(true)
			SetHopNotice(T("NoticeTeam") .. Config.JoinTeam, NOTICE_TTL, 22)
			task.spawn(function() JoinTeam(Config.JoinTeam, true) end)
		end)
		AddToggle(Tabs.Setting, "AutoJoinTeam", T("AutoJoinTeam"), Config.AutoJoinTeam, function(v)
			Config.AutoJoinTeam = v; Core.MarkConfigDirty(true)
			SetHopNotice(v and "Auto Team ON" or "Auto Team OFF", NOTICE_TTL, 18)
			if v then task.spawn(function() JoinTeam(Config.JoinTeam, true) end) end
		end)
		AddToggle(Tabs.Setting, "AutoLoadScript", T("AutoLoadScript"), Config.AutoLoadScript, function(v) Config.AutoLoadScript = v; SyncAutoLoadQueue(); Core.MarkConfigDirty(false) end)
		AddToggle(Tabs.Setting, "UseIslandPortals", T("UseIslandPortals"), Config.UseIslandPortals, function(v) Config.UseIslandPortals = v; Core.MarkConfigDirty(false) end)
		AddToggle(Tabs.Setting, "UseBoatForSeaEvent", T("UseBoat"), Config.UseBoatForSeaEvent, function(v)
			Config.UseBoatForSeaEvent = v; Core.MarkConfigDirty(false); BoatNav.Sync()
			SetHopNotice(v and T("NoticeBoatOn") or T("NoticeBoatOff"), NOTICE_TTL, 18)
		end)
		AddToggle(Tabs.Setting, "WalkOnWater", T("WalkOnWater"), Config.WalkOnWater, function(v) Config.WalkOnWater = v; Core.MarkConfigDirty(false) end)
		AddSlider(Tabs.Setting, "GlideSpeed", T("GlideSpeed"), 60, 250, 0, Config.GlideSpeed, function(v) Config.GlideSpeed = v; Core.MarkConfigDirty(false) end)
		AddToggle(Tabs.Setting, "FastAttack", T("FastAttack"), Config.FastAttack, function(v) Config.FastAttack = v; Core.MarkConfigDirty(false) end)
		AddToggle(Tabs.Setting, "AutoEquipWhenFarming", T("AutoEquip"), Config.AutoEquipWhenFarming, function(v) Config.AutoEquipWhenFarming = v; Core.MarkConfigDirty(false) end)
		AddToggle(Tabs.Setting, "DoubleDamage", T("DoubleDamage"), Config.DoubleDamage, function(v) Config.DoubleDamage = v; Core.MarkConfigDirty(false) end)
		AddDropdown(Tabs.Setting, "WeaponType", T("Weapon"), { "Melee", "Sword", "Gun", "Fruit" }, Config.WeaponType, function(v) Config.WeaponType = tostring(v or Config.WeaponType); Core.MarkConfigDirty(false) end)
		AddSlider(Tabs.Setting, "Range", T("Range"), 50, 260, 0, Config.Range, function(v) Config.Range = v; Core.MarkConfigDirty(false) end)
		pcall(function() Tabs.Setting:AddButton({ Title = T("ScanRemotes"), Callback = function() AttackEngine.ScanRemotes(true); SetHopNotice("Scanned", NOTICE_TTL, 18) end }) end)
	end
	pcall(function() Window:SelectTab(1) end)
else
	local sg = Instance.new("ScreenGui"); sg.Name = "TawxmFallbackUI"; sg.ResetOnSpawn = false; sg.Parent = Core.GetGuiParent()
	local box = Instance.new("Frame"); box.Size = UDim2.fromOffset(260, 180); box.Position = UDim2.new(0, 72, 0.5, -90); box.BackgroundColor3 = Color3.fromRGB(14, 20, 32); box.Parent = sg
	fallbackFrame = box
end

ToggleWindowUI = function()
	if fallbackFrame then fallbackFrame.Visible = not fallbackFrame.Visible
	elseif Window and Window.Minimize then pcall(function() Window:Minimize() end) end
end

local function FormatHMS(sec)
	sec = math.max(0, math.floor(sec or 0))
	return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
end

UpdateServerStatusTab = function()
	local up = GetServerUptimeSec()
	local rem4h = FOUR_HOURS - (up % FOUR_HOURS); if rem4h >= FOUR_HOURS then rem4h = 0 end
	local isFull, minsLeft = GetMoonState()
	local vals = {
		Moon = tostring(GetMoonPercent()) .. "%" .. (isFull and " (Full)" or (minsLeft and (" ~" .. tostring(math.floor(minsLeft)) .. "m") or "")),
		Time = FormatHMS(up), Chalice = FormatHMS(rem4h),
		Raid = select(1, CheckEventOrNpcPresent("Raid Castle")) and "Active" or "No raid",
		Cake = tostring(Core.InvokeCommF("CakePrinceSpawner") or "Checking..."),
		Players = tostring(#Players:GetPlayers()) .. "/" .. tostring(tonumber(Players.MaxPlayers) or 12),
	}
	for k, v in pairs(vals) do local p = statusParagraphs[k]; if p and p.SetDesc then pcall(function() p:SetDesc(v) end) end end
end

-- ============================================================================
-- RUNTIME LOOPS
-- ============================================================================
SyncAutoLoadQueue(); BoatNav.Sync()
if Config.AutoJoinTeam then task.spawn(function() JoinTeam(Config.JoinTeam, true) end) end
if Config.AutoBuyHakiColor then task.spawn(RunAutoBuyHakiLoop) end
if Config.AutoYamaHop then task.spawn(RunAutoYamaLoop) end
if Config.AutoTushitaHop then task.spawn(RunAutoTushitaLoop) end

task.spawn(function() while Core.Alive() do task.wait(10); pcall(Core.SaveConfig) end end)
UserInputService.InputBegan:Connect(function(input, gp) if not gp and input.KeyCode == Enum.KeyCode.LeftControl then pcall(ToggleWindowUI) end end)

task.spawn(function()
	while Core.Alive() do
		task.wait(0.5)
		pcall(UpdateServerStatusTab); pcall(JoinTeam, Config.JoinTeam, false); pcall(EnableArmamentHaki)
		local now = os.clock()
		if hopNoticeText and now >= hopNoticeUntil then
			hopNoticeText, hopNoticePriority = nil, 0
			SetTopBarText("tawxm")
		end
		if seaNoticeText ~= "" and now >= seaNoticeUntil then seaNoticeText = "" end
		local targetName = Config.HopTarget
		local isBoss, isEvent, isIsland = IsBossTarget(targetName), IsEventTarget(targetName), IsIslandTarget(targetName)
		local seaMismatch = (Config.AutoHop and isBoss) and CheckBossSeaMismatch(targetName, false) or false
		local _, isBossAlive = nil, false
		if not seaMismatch and isBoss then _, isBossAlive = FindLiveBoss(targetName) end
		local eventOk = false
		if isEvent or isIsland then eventOk = CheckEventOrNpcPresent(targetName) end
		local hasTargetHere = (isBoss and isBossAlive) or ((isEvent or isIsland) and eventOk)
		SetTopBarWorking((Config.AutoHop and not hasTargetHere) or hopInFlight or Config.AutoPirate or BoatNav.running)
		if hasTargetHere or not Config.AutoHop or seaMismatch then checkMissingSince = nil elseif not checkMissingSince then checkMissingSince = now end
		if hopNoticeText and now < hopNoticeUntil then
			SetTopBarText(hopNoticeText)
		elseif Config.AutoHop and not seaMismatch and checkMissingSince and not hasTargetHere then
			local remain = math.max(0, math.ceil(HOP_CHECK_SECONDS - (now - checkMissingSince)))
			if remain <= 0 and not hopInFlight and not busy and now >= noServerRetryAt and (now - lastHopTry) >= math.max(2, Config.HopDelay or 3) then
				lastHopTry = now; task.spawn(function() HopToServer(targetName, false) end)
			end
		else
			SetTopBarText("tawxm")
		end
	end
end)

local lastSwapAt, swapPhase = 0, "Melee"
RunService.Heartbeat:Connect(function(dt)
	if not Core.Alive() then return end
	activeFightLabel, questStatusLabel = nil, nil
	if Config.AutoYamaHop or Config.AutoTushitaHop then return end
	if Config.AutoPullLever then
		if GetCurrentSea() ~= "Sea 3" and GetCurrentSea() ~= "Unknown Sea" then TravelToSea("Sea 3"); return end
		if CharNav.ExitCursedShipIfNeeded(dt, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) then return end
		StepAutoPullLever(dt)
	elseif Config.TweenToMirage then
		if Config.UseBoatForSeaEvent then
			BoatNav.Sync()
		else
			if CharNav.ExitCursedShipIfNeeded(dt, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) then return end
			local isl = FindMirageIsland()
			if isl and (CharNav.GetState() and select(3, CharNav.GetState()).Position - isl:GetPivot().Position).Magnitude > 950 then
				CharNav.GlideTo(isl:GetPivot().Position + Vector3.new(0, 80, 0), "Mirage", dt, true, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end)
			end
		end
	elseif Config.AutoPirate then
		if CharNav.ExitCursedShipIfNeeded(dt, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) then return end
		StepCastleRaid(dt, true)
	elseif Config.AutoFarmTarget and Config.HopTarget == "Raid Castle" then
		if CharNav.ExitCursedShipIfNeeded(dt, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) then return end
		StepCastleRaid(dt, Config.AutoHop == true)
	elseif Config.AutoFarmTarget and IsBossTarget(Config.HopTarget) then
		local isCursed = string.lower(tostring(Config.HopTarget)):find("cursed captain", 1, true) ~= nil
		if not isCursed and CharNav.ExitCursedShipIfNeeded(dt, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) then return end
		local bossPart, alive, model = FindLiveBoss(Config.HopTarget)
		if alive and bossPart then
			HookBossDeath(model, Config.HopTarget)
			StepFollowTarget(bossPart, "Fight Boss " .. tostring(Config.HopTarget), dt)
		else
			CharNav.ResetDomainState()
		end
	elseif Config.AutoBuyHakiColor then
		if CharNav.ExitCursedShipIfNeeded(dt, function(s) questStatusLabel = s; SetTopBarStatus(s, 3) end) then return end
		StepAutoBuyHaki(dt, false)
	end

	if Config.DoubleDamage and Config.FastAttack and IsFarmingActive() then
		local now = os.clock()
		if (now - lastSwapAt) >= 1.2 then
			local char, hum = CharNav.GetState()
			local bp = GetBackpack()
			if char and hum and bp then
				local melee, fruit
				for _, place in ipairs({ char, bp }) do
					for _, t in ipairs(place:GetChildren()) do
						if t:IsA("Tool") then
							local k = AttackEngine.ClassifyTool(t)
							if not melee and k == "Melee" then melee = t elseif not fruit and k == "Fruit" then fruit = t end
						end
					end
				end
				if melee and fruit then
					lastSwapAt = now
					local pick = (swapPhase == "Melee") and melee or fruit
					swapPhase = (swapPhase == "Melee") and "Fruit" or "Melee"
					if pick.Parent ~= char then pcall(function() hum:EquipTool(pick) end) end
					pcall(function() pick:Activate() end)
				end
			end
		end
	end
end)
