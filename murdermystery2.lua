local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
if not LP then
	repeat
		task.wait(0.1)
		LP = Players.LocalPlayer
	until LP ~= nil
end
local PlayerGui = LP:WaitForChild("PlayerGui")

print("[h4xah] v10.49 loading...")

local M = {
	alive = true,
	guis = {},
	conns = {},
	painters = {},
	themeListeners = {},
	binds = {},
}

local VERSION = {}
local BG_IMAGE_ID = "rbxassetid://107438288510893"

local function track(conn)
	table.insert(M.conns, conn)
	return conn
end

local function new(class, props, parent)
	local inst = Instance.new(class)
	if props then
		for k, v in pairs(props) do
			inst[k] = v
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = inst
	return c
end

local function getGuiParent()
	local ok, res = pcall(function()
		local test = Instance.new("Folder")
		test.Parent = CoreGui
		test:Destroy()
		return CoreGui
	end)
	return (ok and res) and CoreGui or PlayerGui
end

local function executor(name)
	local ok, fn = pcall(function()
		return rawget(_G, name)
	end)
	if ok and type(fn) == "function" then
		return fn
	end
	ok, fn = pcall(function()
		local env = getgenv and getgenv() or nil
		return env and env[name]
	end)
	if ok and type(fn) == "function" then
		return fn
	end
	return nil
end

local function httpGetSafe(url)
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and #res > 200 then
		return res
	end
	local req = executor("request") or executor("http_request")
	if not req then
		pcall(function()
			if syn and type(syn.request) == "function" then
				req = syn.request
			end
		end)
	end
	if req then
		local okR, resp = pcall(function()
			return req({ Url = url, Method = "GET" })
		end)
		if okR and type(resp) == "table" and type(resp.Body) == "string" and #resp.Body > 200 then
			return resp.Body
		end
	end
	return nil
end

if _G.__H4XAH_UNINJECT then
	pcall(_G.__H4XAH_UNINJECT)
end
if _G.__BESTCLIENT_UNINJECT then
	pcall(_G.__BESTCLIENT_UNINJECT)
end
_G.__H4XAHVersion = VERSION

do
	local restore = executor("restorefunction")
	if _G.__AUTOMATION_SILENT_OLD and restore then
		pcall(function()
			restore(_G.__AUTOMATION_SILENT_OLD)
		end)
	end
	_G.__AUTOMATION_SILENT_OLD = nil
	_G.__AUTOMATION_OLD_DRAWINGS = nil

	for _, obj in pairs(workspace:GetDescendants()) do
		if obj:IsA("Highlight") and (obj.Name:match("^ESP_") or obj.Name == "GunESP") then
			pcall(function() obj:Destroy() end)
		elseif obj:IsA("SelectionBox") and obj.Name == "h4xah_XRayEdge" then
			pcall(function() obj:Destroy() end)
		end
	end
	for _, name in ipairs({
		"BestClientMenu", "BestClientNotifs", "BestClientWatermark",
		"BestClientAdmin", "BestClientESP", "AutomationMenu", "AutomationNotifs",
		"BestClientWindToggle", "H4AXH_BgOverlay", "H4XAH_FPSBar", "H4XAH_Intro", "H4XAH_FallbackUI"
	}) do
		local old = PlayerGui:FindFirstChild(name)
		if old then old:Destroy() end
		local okC, oldCore = pcall(function() return CoreGui:FindFirstChild(name) end)
		if okC and oldCore then oldCore:Destroy() end
	end
	for _, obj in pairs(workspace:GetChildren()) do
		if obj.Name == "HB_Real" or obj.Name:match("^HB_") then
			obj:Destroy()
		end
	end
end

M.Config = {
	theme = "Midnight",
	activeTab = "esp",
	killauraMode = "medium",
	language = "en",
	toggles = {},
	sliders = {},
	binds = {},
	windowPos = nil,
	watermark = { visible = true, pos = nil },
}

do
	local FILE = "h4xah_v2.json"
	local writefile = executor("writefile")
	local readfile = executor("readfile")
	local isfile = executor("isfile")
	local delfile = executor("delfile")

	function M.saveConfig()
		if not writefile then return end
		local ok, encoded = pcall(function()
			return HttpService:JSONEncode(M.Config)
		end)
		if ok and type(encoded) == "string" then
			pcall(writefile, FILE, encoded)
		end
	end

	local scheduled = false
	function M.saveDebounced()
		if scheduled then return end
		scheduled = true
		task.delay(0.35, function()
			scheduled = false
			M.saveConfig()
		end)
	end

	function M.deleteConfig()
		if delfile then
			pcall(delfile, FILE)
		elseif writefile then
			pcall(writefile, FILE, "{}")
		end
	end

	if readfile and isfile then
		local okExists, exists = pcall(isfile, FILE)
		if okExists and exists then
			local okRead, content = pcall(readfile, FILE)
			if okRead and type(content) == "string" then
				local okDecode, data = pcall(function()
					return HttpService:JSONDecode(content)
				end)
				if okDecode and type(data) == "table" then
					local C = M.Config
					C.theme = "Midnight"
					C.language = "en"
					if type(data.activeTab) == "string" then C.activeTab = data.activeTab end
					if type(data.killauraMode) == "string" then C.killauraMode = string.gsub(string.lower(data.killauraMode), "%s+", "") end
					if type(data.toggles) == "table" then C.toggles = data.toggles end
					if type(data.sliders) == "table" then C.sliders = data.sliders end
					if type(data.binds) == "table" then C.binds = data.binds end
					if type(data.windowPos) == "table" then C.windowPos = data.windowPos end
					if type(data.watermark) == "table" then
						if type(data.watermark.visible) == "boolean" then C.watermark.visible = data.watermark.visible end
						if type(data.watermark.pos) == "table" then C.watermark.pos = data.watermark.pos end
					end
				end
			end
		end
	end
end

do
	local Midnight = {
		title = "Midnight",
		preview = Color3.fromRGB(140, 110, 255),
		bg = Color3.fromRGB(14, 14, 20),
		bgDeep = Color3.fromRGB(9, 9, 14),
		bgLight = Color3.fromRGB(20, 20, 28),
		card = Color3.fromRGB(24, 24, 34),
		cardHover = Color3.fromRGB(34, 34, 46),
		cardActive = Color3.fromRGB(45, 40, 70),
		accent = Color3.fromRGB(140, 110, 255),
		accentSoft = Color3.fromRGB(180, 155, 255),
		accentDim = Color3.fromRGB(90, 70, 170),
		text = Color3.fromRGB(240, 240, 250),
		textDim = Color3.fromRGB(170, 170, 190),
		textMuted = Color3.fromRGB(105, 105, 125),
		success = Color3.fromRGB(85, 220, 130),
		danger = Color3.fromRGB(255, 90, 110),
		warning = Color3.fromRGB(255, 200, 80),
		info = Color3.fromRGB(90, 175, 255),
		stroke = Color3.fromRGB(45, 45, 60),
		strokeSoft = Color3.fromRGB(32, 32, 45),
	}

	M.Themes = { Midnight = Midnight }
	M.ThemeOrder = { "Midnight" }
	M.Theme = Midnight
	M.Config.theme = "Midnight"

	function M.paint(inst, prop, role)
		table.insert(M.painters, { inst = inst, prop = prop, role = role })
	end

	function M.onTheme(fn)
		table.insert(M.themeListeners, fn)
	end

	function M.setTheme()
		M.Theme = Midnight
		M.Config.theme = "Midnight"
	end
end

do
	local PACK = {
		tab_visual = "Visual", tab_combat = "Combat", tab_teleport = "Teleport",
		tab_hvh = "HVH", tab_farm = "Farm", tab_move = "Movement", tab_misc = "Misc",
		show_fps = "Show FPS & Ping",
		esp_players = "Player ESP",
		esp_tags = "Name Tags",
		gun_esp = "Gun ESP",
		esp_tracers = "Role Tracers",
		auto_chat = "Auto chat Sheriff, Murder",
		spectate_role = "Spectate Role",
		spectate_target = "Spectate Target",
		killaura = "Kill By Mode",
		killaura_mode = "Kill Mode",
		xray = "X-Ray",
		aim_shoot = "Auto Shoot Murder",
		aim_wall = "Wall Check",
		auto_grab = "Auto Grab Gun",
		murder_evade = "Murder Evade",
		aim_fov = "FOV (degrees)", aim_cd = "Shot Cooldown", aim_pred = "Prediction (sec)",
		melee_enable = "Murderer Aura",
		auto_throw = "Auto Throw",
		melee_tp = "Melee Teleport",
		melee_range = "Melee / Aura Range", melee_cd = "Stab Delay",
		tp_gun = "Teleport to gun and back", tp_murd = "Teleport to Murderer", tp_sher = "Teleport to Sheriff",
		tp_lobby = "Teleport to Lobby",
		anti_fling = "Anti-Fling",
		anti_void = "Anti-Void",
		hb_size = "Hitbox Size (1-20x)", remove_hb = "Remove hitboxes", diag = "Diagnostics (F9)",
		autofarm = "Auto Farm Coins",
		autofarm_all = "Auto Farm All",
		autofarm_all_desc = "Innocent: grab gun & farm coins | Sheriff: tween to Murderer & shoot | Murderer: auto kill all",
		farm_tp_method = "Teleport method",
		farm_tween_method = "Tween method",
		tween_speed = "Tween Speed",
		attempts = "Attempts per coin", reset_coins = "Reset coin memory",
		fly = "Fly (WASD)",
		noclip = "Noclip",
		inf_jump = "Infinite Jump",
		auto_sprint = "Auto Sprint",
		walkspeed = "WalkSpeed", speed_val = "Speed Value",
		jump_power = "JumpPower", jump_val = "Jump Value",
		fly_speed = "Fly Speed",
		fullbright = "Fullbright",
		anti_afk = "Anti-AFK",
		refresh_roles = "Refresh roles", fix_col = "Fix collisions", copy_job = "Copy JobId",
		server_hop = "Server Hop", rejoin = "Rejoin Server", save_cfg = "Save config",
		reset_cfg = "Reset settings",
	}

	M.Config.language = "en"

	function M.t(key)
		return PACK[key] or tostring(key)
	end

	function M.getLang()
		return "en"
	end

	function M.setLang()
		M.Config.language = "en"
		M.saveConfig()
	end
end

local SHERIFF_KEYS = { "gun", "revolver", "pistol", "firearm" }
local MURDERER_KEYS = {
	"knife", "bat", "axe", "chainsaw", "sword", "cleaver", "machete",
	"scythe", "pickaxe", "wrench", "crowbar", "screwdriver", "hammer", "sabre", "spiked", "dagger"
}

local function containsAny(str, list)
	local lower = string.lower(str)
	for _, key in ipairs(list) do
		if string.find(lower, key, 1, true) then return true end
	end
	return false
end

local Controls = {}
local Runtime = {
	badCoins = {},
	coinTries = {},
	coinCache = {},
	coinContainerRef = nil,
	coinWatchConns = {},
	farmTween = nil,
	farmTweenBusy = false,
	farmTweenPart = nil,
	farmVel = nil,
	farmGyro = nil,
	farmActiveTarget = nil,
	farmActiveKind = nil,
	farmMoveConn = nil,
	farmNoclipActive = false,
	flying = false,
	flyVel = nil,
	flyGyro = nil,
	noclipConn = nil,
	antiFlingConn = nil,
	antiVoidConn = nil,
	spectateConn = nil,
	spectateTarget = "Murderer",
	lastShot = 0,
	lastStab = 0,
	lastThrow = 0,
	lastEvade = 0,
	lastGrab = 0,
	killAllIndex = 1,
	roundChatSent = false,
	roundActive = false,
	sheriffAlive = false,
	sheriffDeadNotified = false,
	heroPlayer = nil,
	heroNotified = false,
	heroChatSent = false,
	lastSafeCf = nil,
	origLighting = nil,
	hbParts = {},
	espData = {},
	gunEsp = {},
	tracerData = {},
	xrayParts = {},
	xrayAddConn = nil,
	xrayActive = false,
	winBgImg = nil,
	uiWindow = nil,
	fallbackGui = nil,
	rebuildingUI = false,
	fpsGui = nil,
	fpsBar = nil,
	fpsLabel = nil,
	fpsFrames = 0,
	fpsLastTime = os.clock(),
	fpsConn = nil,
	notify = function(title, content)
		print(string.format("[h4xah] %s: %s", tostring(title or ""), tostring(content or "")))
	end,
}

local function sendChatMessage(msg)
	if type(msg) ~= "string" or msg == "" then return end
	local sent = false
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local channels = TextChatService:FindFirstChild("TextChannels")
			local general = channels and (channels:FindFirstChild("RBXGeneral") or channels:GetChildren()[1])
			if general and general.SendAsync then
				general:SendAsync(msg)
				sent = true
			end
		end
	end)
	if sent then return end
	pcall(function()
		local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		local say = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
		if say then
			say:FireServer(msg, "All")
		end
	end)
end

function M.setToggle(id, val)
	M.Config.toggles[id] = val
	M.saveDebounced()
	local fn = Controls[id]
	if fn then pcall(fn, val) end
end

function M.getToggle(id, default)
	local v = M.Config.toggles[id]
	if v == nil then return default == true end
	return v == true
end

function M.setSlider(id, val)
	M.Config.sliders[id] = val
	M.saveDebounced()
end

function M.getSlider(id, default)
	local v = M.Config.sliders[id]
	if type(v) == "number" then return v end
	return default
end

local function getChar(plr)
	local p = plr or LP
	local char = p.Character
	if not char then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 then return nil end
	return char, hum, hrp
end

local function findLobbyPart()
	local spawnLoc = workspace:FindFirstChildOfClass("SpawnLocation")
	if spawnLoc then return spawnLoc end

	for _, name in ipairs({ "LobbySpawn", "Lobby", "Spawn", "LobbyPart" }) do
		local found = workspace:FindFirstChild(name, true)
		if found then
			if found:IsA("BasePart") then return found end
			if found:IsA("Model") then
				return found.PrimaryPart or found:FindFirstChildWhichIsA("BasePart", true)
			end
		end
	end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			local low = string.lower(obj.Name)
			if low:find("lobby", 1, true) or low:find("spawn", 1, true) then
				return obj
			end
		end
	end
	return nil
end

local function isNearLobby(pos)
	local lobby = findLobbyPart()
	if lobby then
		local lPos = lobby:IsA("Model") and lobby:GetPivot().Position or lobby.Position
		if (pos - lPos).Magnitude < 65 then
			return true
		end
	end
	return false
end

local function isPlayerInMatch(plr)
	local _, _, hrp = getChar(plr)
	if not hrp then return false end
	local y = hrp.Position.Y
	if y < -120 or y > 600 then return false end
	if isNearLobby(hrp.Position) then return false end
	return true
end

local function countAliveMatchRoles()
	local roles = M.roleCache
	local hasMurderer = false
	local hasSheriffOrHero = false
	for _, plr in ipairs(Players:GetPlayers()) do
		if isPlayerInMatch(plr) then
			local r = roles[plr]
			if r == "Murderer" then
				hasMurderer = true
			elseif r == "Sheriff" or r == "Hero" then
				hasSheriffOrHero = true
			end
		end
	end
	return hasMurderer, hasSheriffOrHero
end

local function isInMatch()
	if not isPlayerInMatch(LP) then return false end
	local container = workspace:FindFirstChild("CoinContainer", true)
	if not container then return false end
	local hasMurderer, hasSheriffOrHero = countAliveMatchRoles()
	if not hasMurderer and not hasSheriffOrHero then
		return false
	end
	return true
end

local function clearCoinWatchers()
	for _, c in ipairs(Runtime.coinWatchConns) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(Runtime.coinWatchConns)
	table.clear(Runtime.coinCache)
	Runtime.coinContainerRef = nil
end

local function isValidCoinPart(obj)
	if not obj or not obj:IsA("BasePart") then return false end
	if obj.Transparency >= 0.98 then return false end
	if isNearLobby(obj.Position) then return false end
	return true
end

local function ensureCoinCache()
	local container = workspace:FindFirstChild("CoinContainer", true)
	if not container then
		if Runtime.coinContainerRef then clearCoinWatchers() end
		return nil
	end
	if Runtime.coinContainerRef ~= container then
		clearCoinWatchers()
		Runtime.coinContainerRef = container
		for _, obj in ipairs(container:GetDescendants()) do
			if isValidCoinPart(obj) then
				Runtime.coinCache[obj] = true
			end
		end
		table.insert(Runtime.coinWatchConns, container.DescendantAdded:Connect(function(obj)
			if isValidCoinPart(obj) then
				Runtime.coinCache[obj] = true
			end
		end))
		table.insert(Runtime.coinWatchConns, container.DescendantRemoving:Connect(function(obj)
			Runtime.coinCache[obj] = nil
			Runtime.badCoins[obj] = nil
			Runtime.coinTries[obj] = nil
		end))
	end
	return container
end

do
	local cache = {}
	local lastFetch = 0

	M.roleCache = cache
	M.ROLE_COLORS = {
		Murderer = Color3.fromRGB(255, 80, 100),
		Sheriff = Color3.fromRGB(80, 155, 255),
		Hero = Color3.fromRGB(255, 235, 40),
		Innocent = Color3.fromRGB(90, 220, 130),
		Unknown = Color3.fromRGB(160, 165, 185),
	}

	local function classifyTool(tool)
		if not tool or not tool:IsA("Tool") then return nil end
		local name = tool.Name
		if containsAny(name, MURDERER_KEYS) then return "Murderer" end
		if containsAny(name, SHERIFF_KEYS) then return "Sheriff" end
		return nil
	end

	local function hasGun(plr)
		local pools = { plr.Character, plr:FindFirstChild("Backpack") }
		for _, pool in ipairs(pools) do
			if pool then
				for _, item in ipairs(pool:GetChildren()) do
					if item:IsA("Tool") and containsAny(item.Name, SHERIFF_KEYS) then
						return true
					end
				end
			end
		end
		return false
	end

	function M.refreshRoles(force)
		local now = os.clock()
		if not force and now - lastFetch < 0.35 then
			if Runtime.heroPlayer and Runtime.heroPlayer.Parent == Players then
				local hHum = Runtime.heroPlayer.Character and Runtime.heroPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hHum and hHum.Health > 0 and cache[Runtime.heroPlayer] ~= "Murderer" then
					cache[Runtime.heroPlayer] = "Hero"
				end
			end
			return cache
		end
		lastFetch = now

		local foundMurderer = false
		local foundSheriffAlive = nil
		local sheriffDiedThisRound = false

		for _, plr in ipairs(Players:GetPlayers()) do
			local role = "Innocent"
			local char = plr.Character
			local bp = plr:FindFirstChild("Backpack")

			local attr = plr:GetAttribute("Role") or (char and char:GetAttribute("Role"))
			if type(attr) == "string" then
				local low = string.lower(attr)
				if low:find("hero", 1, true) then role = "Hero"
				elseif low:find("murd", 1, true) then role = "Murderer"
				elseif low:find("sher", 1, true) then role = "Sheriff"
				end
			end

			if role == "Innocent" then
				for _, container in ipairs({ char, bp }) do
					if container then
						for _, item in ipairs(container:GetChildren()) do
							local found = classifyTool(item)
							if found then role = found; break end
						end
					end
					if role ~= "Innocent" then break end
				end
			end

			if role == "Murderer" then foundMurderer = true end
			if role == "Sheriff" then
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					foundSheriffAlive = plr
				else
					sheriffDiedThisRound = true
				end
			end

			cache[plr] = role
		end

		if not foundMurderer and not foundSheriffAlive then
			Runtime.roundActive = false
			Runtime.roundChatSent = false
			Runtime.sheriffAlive = false
			Runtime.sheriffDeadNotified = false
			Runtime.heroPlayer = nil
			Runtime.heroNotified = false
			Runtime.heroChatSent = false
		else
			Runtime.roundActive = true
			if foundSheriffAlive then
				Runtime.sheriffAlive = true
			elseif Runtime.sheriffAlive or sheriffDiedThisRound then
				Runtime.sheriffAlive = false
				if not Runtime.sheriffDeadNotified then
					Runtime.sheriffDeadNotified = true
					Runtime.notify("Alert", "Sheriff is dead")
				end
			end

			if not foundSheriffAlive and Runtime.sheriffDeadNotified then
				for _, plr in ipairs(Players:GetPlayers()) do
					local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
					if cache[plr] ~= "Murderer" and hum and hum.Health > 0 and hasGun(plr) then
						cache[plr] = "Hero"
						Runtime.heroPlayer = plr
						if not Runtime.heroNotified then
							Runtime.heroNotified = true
							Runtime.notify("Hero", plr.Name .. " is Hero")
						end
						if not Runtime.heroChatSent then
							Runtime.heroChatSent = true
							sendChatMessage(plr.Name .. " is Hero")
						end
						break
					end
				end
			end

			if Runtime.heroPlayer and Runtime.heroPlayer.Parent == Players then
				local hHum = Runtime.heroPlayer.Character and Runtime.heroPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hHum and hHum.Health > 0 and cache[Runtime.heroPlayer] ~= "Murderer" then
					cache[Runtime.heroPlayer] = "Hero"
				else
					Runtime.heroPlayer = nil
				end
			end
		end

		return cache
	end

	function M.getRole(plr)
		if plr == Runtime.heroPlayer and cache[plr] ~= "Murderer" then
			return "Hero"
		end
		return cache[plr] or "Innocent"
	end
end

local function isPlayerPart(part)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and part:IsDescendantOf(plr.Character) then
			return true
		end
	end
	return false
end

local function isExcludedXRayPart(part)
	if not part or not part:IsA("BasePart") then return true end
	if isPlayerPart(part) then return true end
	local name = part.Name
	if name == "GunDrop" or name:match("^HB_") then return true end
	local parent = part.Parent
	while parent and parent ~= workspace do
		if parent.Name == "CoinContainer" then return true end
		parent = parent.Parent
	end
	return false
end

local function clearXRay()
	Runtime.xrayActive = false
	if Runtime.xrayAddConn then
		Runtime.xrayAddConn:Disconnect()
		Runtime.xrayAddConn = nil
	end
	for part, oldMod in pairs(Runtime.xrayParts) do
		if part and part.Parent then
			pcall(function()
				part.LocalTransparencyModifier = oldMod or 0
			end)
		end
		Runtime.xrayParts[part] = nil
	end
end

local function applyXRayPart(part)
	if isExcludedXRayPart(part) then return end
	if Runtime.xrayParts[part] == nil then
		Runtime.xrayParts[part] = part.LocalTransparencyModifier
	end
	pcall(function()
		part.LocalTransparencyModifier = math.max(part.LocalTransparencyModifier, 0.7)
	end)
end

local function setXRay(enabled)
	if not enabled then
		clearXRay()
		return
	end
	clearXRay()
	Runtime.xrayActive = true

	task.spawn(function()
		local count = 0
		for _, obj in ipairs(workspace:GetDescendants()) do
			if not Runtime.xrayActive then return end
			if obj:IsA("BasePart") then
				applyXRayPart(obj)
				count += 1
				if count % 200 == 0 then task.wait() end
			end
		end
	end)

	Runtime.xrayAddConn = track(workspace.DescendantAdded:Connect(function(obj)
		if Runtime.xrayActive and obj:IsA("BasePart") then
			task.defer(function()
				if Runtime.xrayActive then applyXRayPart(obj) end
			end)
		end
	end))
end

local function getPingMs()
	local ping = 0
	pcall(function()
		local net = Stats and Stats:FindFirstChild("Network")
		local item = net and net:FindFirstChild("ServerStatsItem") and net.ServerStatsItem:FindFirstChild("Data Ping")
		if item and item.GetValue then
			ping = math.max(0, math.floor(item:GetValue() + 0.5))
		end
	end)
	return ping
end

local function setFpsUI(enabled)
	if Runtime.fpsConn then
		Runtime.fpsConn:Disconnect()
		Runtime.fpsConn = nil
	end
	if Runtime.fpsGui then
		pcall(function() Runtime.fpsGui:Destroy() end)
		Runtime.fpsGui = nil
		Runtime.fpsBar = nil
		Runtime.fpsLabel = nil
	end
	if not enabled then return end

	local gui = new("ScreenGui", {
		Name = "H4XAH_FPSBar",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, getGuiParent())
	table.insert(M.guis, gui)

	local pos = M.Config.watermark.pos
	local barPos = (type(pos) == "table" and type(pos[1]) == "number" and type(pos[2]) == "number")
		and UDim2.fromOffset(pos[1], pos[2])
		or UDim2.new(0.5, -88, 0, 12)

	local bar = new("Frame", {
		Size = UDim2.fromOffset(176, 28),
		Position = barPos,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Active = true,
	}, gui)
	corner(bar, 8)

	local lbl = new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.Cartoon,
		TextSize = 14,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Text = "FPS: 60 | Ping: 0ms",
	}, bar)

	do
		local dragging, dragStart, startPos
		bar.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = inp.Position
				startPos = bar.Position
			end
		end)
		track(UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local d = inp.Position - dragStart
				local nx = startPos.X.Offset + d.X
				local ny = startPos.Y.Offset + d.Y
				bar.Position = UDim2.fromOffset(nx, ny)
				M.Config.watermark.pos = { nx, ny }
			end
		end))
		track(UserInputService.InputEnded:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
				M.saveDebounced()
			end
		end))
	end

	Runtime.fpsGui = gui
	Runtime.fpsBar = bar
	Runtime.fpsLabel = lbl
	Runtime.fpsFrames = 0
	Runtime.fpsLastTime = os.clock()

	Runtime.fpsConn = track(RunService.RenderStepped:Connect(function()
		Runtime.fpsFrames += 1
		local now = os.clock()
		local dt = now - Runtime.fpsLastTime
		if dt >= 0.5 then
			local fps = math.floor(Runtime.fpsFrames / dt + 0.5)
			local ping = getPingMs()
			if Runtime.fpsLabel then
				Runtime.fpsLabel.Text = string.format("FPS: %d | Ping: %dms", fps, ping)
			end
			Runtime.fpsFrames = 0
			Runtime.fpsLastTime = now
		end
	end))
end

local function stepAutoChatRoles()
	if not M.getToggle("auto_chat_roles", false) then return end
	if not Runtime.roundActive or Runtime.roundChatSent then return end

	local roles = M.refreshRoles(false)
	local murName, sherName = nil, nil
	for _, plr in ipairs(Players:GetPlayers()) do
		local r = roles[plr]
		if r == "Murderer" and not murName then
			murName = plr.Name
		elseif r == "Sheriff" and not sherName then
			sherName = plr.Name
		end
	end

	if murName and sherName then
		Runtime.roundChatSent = true
		sendChatMessage(string.format("%s is Murder, %s is Sheriff", murName, sherName))
	end
end

local function captureLighting()
	if Runtime.origLighting then return end
	Runtime.origLighting = {
		Brightness = Lighting.Brightness,
		ClockTime = Lighting.ClockTime,
		FogEnd = Lighting.FogEnd,
		GlobalShadows = Lighting.GlobalShadows,
		Ambient = Lighting.Ambient,
	}
end

local function restoreLighting()
	local o = Runtime.origLighting
	if not o then return end
	pcall(function()
		Lighting.Brightness = o.Brightness
		Lighting.ClockTime = o.ClockTime
		Lighting.FogEnd = o.FogEnd
		Lighting.GlobalShadows = o.GlobalShadows
		Lighting.Ambient = o.Ambient
	end)
end

local function setAntiFling(enabled)
	if Runtime.antiFlingConn then
		Runtime.antiFlingConn:Disconnect()
		Runtime.antiFlingConn = nil
	end
	if enabled then
		Runtime.antiFlingConn = track(RunService.Stepped:Connect(function()
			local char, _, hrp = getChar()
			if not char or not hrp then return end
			if hrp.AssemblyLinearVelocity.Magnitude > 140 then
				pcall(function()
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
				end)
			end
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LP and plr.Character then
					for _, part in ipairs(plr.Character:GetDescendants()) do
						if part:IsA("BasePart") then part.CanCollide = false end
					end
				end
			end
		end))
	end
end

local function setAntiVoid(enabled)
	if Runtime.antiVoidConn then
		Runtime.antiVoidConn:Disconnect()
		Runtime.antiVoidConn = nil
	end
	if enabled then
		Runtime.antiVoidConn = track(RunService.Heartbeat:Connect(function()
			if Runtime.farmTweenBusy then return end
			local char, _, hrp = getChar()
			if not char or not hrp then return end
			if hrp.Position.Y > -40 and hrp.AssemblyLinearVelocity.Magnitude < 65 then
				Runtime.lastSafeCf = hrp.CFrame
			elseif hrp.Position.Y < -45 and Runtime.lastSafeCf then
				pcall(function()
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = Runtime.lastSafeCf + Vector3.new(0, 3, 0)
				end)
			end
		end))
	end
end

local function setSpectate(enabled)
	if Runtime.spectateConn then
		Runtime.spectateConn:Disconnect()
		Runtime.spectateConn = nil
	end
	if not enabled then
		local char, hum = getChar()
		if hum and workspace.CurrentCamera then
			workspace.CurrentCamera.CameraSubject = hum
		end
		return
	end
	Runtime.spectateConn = track(RunService.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local roles = M.refreshRoles(false)
		local targetPlr = nil
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and roles[plr] == Runtime.spectateTarget then
				targetPlr = plr
				break
			end
		end
		if targetPlr and targetPlr.Character then
			local hum = targetPlr.Character:FindFirstChildOfClass("Humanoid")
			if hum then cam.CameraSubject = hum end
		end
	end))
end

local function setNoclip(enabled)
	if Runtime.noclipConn then
		Runtime.noclipConn:Disconnect()
		Runtime.noclipConn = nil
	end
	if enabled then
		Runtime.noclipConn = track(RunService.Stepped:Connect(function()
			local char = LP.Character
			if not char then return end
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end))
	end
end

local function stopFly()
	Runtime.flying = false
	if Runtime.flyVel then pcall(function() Runtime.flyVel:Destroy() end) Runtime.flyVel = nil end
	if Runtime.flyGyro then pcall(function() Runtime.flyGyro:Destroy() end) Runtime.flyGyro = nil end
end

local function startFly()
	local char, hum, hrp = getChar()
	if not char or not hum or not hrp then return end
	stopFly()
	Runtime.flying = true
	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	bv.Velocity = Vector3.zero
	bv.Parent = hrp
	Runtime.flyVel = bv
	local bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	bg.P = 5000
	bg.CFrame = hrp.CFrame
	bg.Parent = hrp
	Runtime.flyGyro = bg
end

local function clearESP()
	for plr, data in pairs(Runtime.espData) do
		if data.highlight then pcall(function() data.highlight:Destroy() end) end
		if data.billboard then pcall(function() data.billboard:Destroy() end) end
		Runtime.espData[plr] = nil
	end
	for obj, hl in pairs(Runtime.gunEsp) do
		if hl then pcall(function() hl:Destroy() end) end
		Runtime.gunEsp[obj] = nil
	end
	for plr, beam in pairs(Runtime.tracerData) do
		if beam then pcall(function() beam:Destroy() end) end
		Runtime.tracerData[plr] = nil
	end
end

local function updateESP()
	local showPlayers = M.getToggle("esp_players", false)
	local showTags = M.getToggle("esp_tags", false)
	local showGuns = M.getToggle("gun_esp", false)
	local showTracers = M.getToggle("esp_tracers", false)
	local roles = M.refreshRoles(false)
	local _, _, myHrp = getChar()

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local char, hum, hrp = getChar(plr)
			local data = Runtime.espData[plr]
			if char and hum and hrp and (showPlayers or showTags) then
				if not data then data = {}; Runtime.espData[plr] = data end
				local role = M.getRole(plr)
				if roles[plr] == "Hero" then role = "Hero" end
				local col = M.ROLE_COLORS[role] or M.ROLE_COLORS.Unknown

				if showPlayers then
					if not data.highlight or data.highlight.Parent ~= char then
						if data.highlight then pcall(function() data.highlight:Destroy() end) end
						local hl = Instance.new("Highlight")
						hl.Name = "ESP_" .. plr.Name
						hl.FillTransparency = 0.55
						hl.OutlineTransparency = 0
						hl.Adornee = char
						hl.Parent = char
						data.highlight = hl
					end
					data.highlight.FillColor = col
					data.highlight.OutlineColor = col
				elseif data.highlight then
					pcall(function() data.highlight:Destroy() end)
					data.highlight = nil
				end

				if showTags then
					local head = char:FindFirstChild("Head") or hrp
					if not data.billboard or data.billboard.Adornee ~= head then
						if data.billboard then pcall(function() data.billboard:Destroy() end) end
						local bb = Instance.new("BillboardGui")
						bb.Name = "ESP_Tag"
						bb.Adornee = head
						bb.AlwaysOnTop = true
						bb.Size = UDim2.fromOffset(150, 34)
						bb.StudsOffset = Vector3.new(0, 2.5, 0)
						bb.Parent = getGuiParent()
						local lbl = Instance.new("TextLabel")
						lbl.Size = UDim2.fromScale(1, 1)
						lbl.BackgroundTransparency = 1
						lbl.Font = Enum.Font.Cartoon
						lbl.TextSize = 13
						lbl.TextStrokeTransparency = 0.2
						lbl.Parent = bb
						data.billboard = bb
						data.label = lbl
					end
					if data.label then
						local dist = myHrp and math.floor((hrp.Position - myHrp.Position).Magnitude) or 0
						data.label.TextColor3 = col
						data.label.Text = string.format("%s [%s] %dm", plr.Name, role, dist)
					end
				elseif data.billboard then
					pcall(function() data.billboard:Destroy() end)
					data.billboard = nil
				end
			elseif data then
				if data.highlight then pcall(function() data.highlight:Destroy() end) end
				if data.billboard then pcall(function() data.billboard:Destroy() end) end
				Runtime.espData[plr] = nil
			end

			local role = M.getRole(plr)
			local beam = Runtime.tracerData[plr]
			if showTracers and myHrp and hrp and (role == "Murderer" or role == "Sheriff" or role == "Hero") then
				if not beam then
					local a0 = myHrp:FindFirstChild("h4xah_A0") or Instance.new("Attachment", myHrp)
					a0.Name = "h4xah_A0"
					local a1 = hrp:FindFirstChild("h4xah_A1") or Instance.new("Attachment", hrp)
					a1.Name = "h4xah_A1"
					beam = Instance.new("Beam")
					beam.Name = "ESP_Tracer"
					beam.Attachment0 = a0
					beam.Attachment1 = a1
					beam.FaceCamera = true
					beam.Width0 = 0.12
					beam.Width1 = 0.12
					beam.Parent = myHrp
					Runtime.tracerData[plr] = beam
				end
				beam.Color = ColorSequence.new(M.ROLE_COLORS[role] or Color3.fromRGB(255, 255, 255))
			elseif beam then
				pcall(function() beam:Destroy() end)
				Runtime.tracerData[plr] = nil
			end
		end
	end

	if showGuns then
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj.Name == "GunDrop" and (obj:IsA("BasePart") or obj:IsA("Model")) then
				if not Runtime.gunEsp[obj] then
					local hl = Instance.new("Highlight")
					hl.Name = "GunESP"
					hl.FillColor = Color3.fromRGB(255, 220, 60)
					hl.OutlineColor = Color3.fromRGB(255, 255, 255)
					hl.Adornee = obj
					hl.Parent = obj
					Runtime.gunEsp[obj] = hl
				end
			end
		end
	else
		for obj, hl in pairs(Runtime.gunEsp) do
			if hl then pcall(function() hl:Destroy() end) end
			Runtime.gunEsp[obj] = nil
		end
	end
end

local function applyHitboxes()
	local sizeMult = M.getSlider("hitbox_size", 1)
	if sizeMult <= 1 then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp and hrp:IsA("BasePart") and not Runtime.hbParts[hrp] then
				Runtime.hbParts[hrp] = hrp.Size
				pcall(function()
					hrp.Size = Vector3.new(2 * sizeMult, 2 * sizeMult, 2 * sizeMult)
					hrp.Transparency = 0.75
					hrp.CanCollide = false
				end)
			end
		end
	end
end

local function removeHitboxes()
	for part, origSize in pairs(Runtime.hbParts) do
		if part and part.Parent then
			pcall(function()
				part.Size = origSize
				part.Transparency = 0
			end)
		end
	end
	table.clear(Runtime.hbParts)
end

local function hasWallBetween(fromPos, targetPos, ignoreChar)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local list = { workspace:FindFirstChild("Camera") }
	if LP.Character then table.insert(list, LP.Character) end
	if ignoreChar then table.insert(list, ignoreChar) end
	params.FilterDescendantsInstances = list
	local res = workspace:Raycast(fromPos, targetPos - fromPos, params)
	return res ~= nil
end

local function findGunDrop()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj.Name == "GunDrop" then
			if obj:IsA("BasePart") and not isNearLobby(obj.Position) then
				return obj, obj.Position
			end
			if obj:IsA("Model") then
				local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
				if part and not isNearLobby(part.Position) then
					return obj, part.Position
				end
			end
		end
	end
	return nil, nil
end

local function grabGunDrop(hrp, gunObj)
	if not isInMatch() then return end
	local touchFn = executor("firetouchinterest")
	if touchFn and gunObj then
		pcall(function()
			if gunObj:IsA("BasePart") then
				touchFn(hrp, gunObj, 0)
				touchFn(hrp, gunObj, 1)
			else
				for _, part in ipairs(gunObj:GetDescendants()) do
					if part:IsA("BasePart") then
						touchFn(hrp, part, 0)
						touchFn(hrp, part, 1)
					end
				end
			end
		end)
	end
end

local function tpToGunAndBack()
	if not isInMatch() then return end
	local char, _, hrp = getChar()
	local gun, gunPos = findGunDrop()
	if not char or not hrp or not gun or not gunPos then return end
	local oldCf = hrp.CFrame
	pcall(function() hrp.CFrame = CFrame.new(gunPos + Vector3.new(0, 2, 0)) end)
	grabGunDrop(hrp, gun)
	task.wait(0.28)
	pcall(function() hrp.CFrame = oldCf end)
end

local function tpToRole(roleName)
	local char, _, hrp = getChar()
	if not char or not hrp then return end
	local roles = M.refreshRoles(false)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and roles[plr] == roleName then
			local _, _, tHrp = getChar(plr)
			if tHrp then
				pcall(function() hrp.CFrame = tHrp.CFrame * CFrame.new(0, 0, 4) end)
				Runtime.notify("Teleport", "Teleported to " .. roleName .. ": " .. plr.Name)
				return
			end
		end
	end
	Runtime.notify("Teleport", roleName .. " not found")
end

local function setFarmNoclip(enabled)
	if enabled then
		if Runtime.farmMoveConn then return end
		Runtime.farmNoclipActive = true
		Runtime.farmMoveConn = RunService.Stepped:Connect(function()
			if not M.alive or not Runtime.farmNoclipActive then return end
			local char = LP.Character
			if not char then return end
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end)
	else
		Runtime.farmNoclipActive = false
		if Runtime.farmMoveConn then
			Runtime.farmMoveConn:Disconnect()
			Runtime.farmMoveConn = nil
		end
	end
end

local function cleanupFarmBodyMovers()
	if Runtime.farmVel then pcall(function() Runtime.farmVel:Destroy() end) Runtime.farmVel = nil end
	if Runtime.farmGyro then pcall(function() Runtime.farmGyro:Destroy() end) Runtime.farmGyro = nil end
end

local function stopFarmTween()
	if Runtime.farmMoveConn then
		Runtime.farmMoveConn:Disconnect()
		Runtime.farmMoveConn = nil
	end
	Runtime.farmNoclipActive = false
	if Runtime.farmTween then
		pcall(function() Runtime.farmTween:Cancel() end)
		Runtime.farmTween = nil
	end
	cleanupFarmBodyMovers()
	if Runtime.farmTweenPart and Runtime.farmTweenPart.Parent then
		pcall(function() Runtime.farmTweenPart.Anchored = false end)
	end
	local char, hum = getChar()
	if hum then
		pcall(function()
			hum.PlatformStand = false
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end)
	end
	Runtime.farmTweenPart = nil
	Runtime.farmTweenBusy = false
	Runtime.farmActiveTarget = nil
	Runtime.farmActiveKind = nil
end

local function tpToLobby()
	local char, hum, hrp = getChar()
	if not char or not hum or not hrp then return end

	stopFarmTween()
	stopFly()
	setNoclip(false)

	local targetCf = nil
	local lobby = findLobbyPart()
	if lobby then
		local baseCf = lobby:IsA("Model") and lobby:GetPivot() or lobby.CFrame
		targetCf = baseCf + Vector3.new(0, 5, 0)
	end

	pcall(function()
		hum.Sit = false
		hum.PlatformStand = false
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.AssemblyLinearVelocity = Vector3.zero
				part.AssemblyAngularVelocity = Vector3.zero
				part.CanCollide = true
			end
		end
		if targetCf then
			char:PivotTo(targetCf)
			hrp.CFrame = targetCf
			Runtime.notify("Teleport", "Teleported to Lobby")
		else
			LP:LoadCharacter()
			Runtime.notify("Teleport", "Respawned to Lobby")
		end
	end)

	if M.getToggle("noclip", false) then
		setNoclip(true)
	end
end

local function serverHop()
	local body = httpGetSafe(string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId))
	if not body then Runtime.notify("Server", "Server hop failed"); return end
	local okDec, data = pcall(function() return HttpService:JSONDecode(body) end)
	if okDec and data and type(data.data) == "table" then
		for _, srv in ipairs(data.data) do
			if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
				pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP) end)
				return
			end
		end
	end
	Runtime.notify("Server", "No alternate server found")
end

local function findTool(keys)
	local pools = { LP.Character, LP:FindFirstChild("Backpack") }
	for _, pool in ipairs(pools) do
		if pool then
			for _, item in ipairs(pool:GetChildren()) do
				if item:IsA("Tool") and containsAny(item.Name, keys) then return item end
			end
		end
	end
	return nil
end

local function getMurdererTarget(fovDeg)
	local cam = workspace.CurrentCamera
	local _, _, myHrp = getChar()
	if not cam or not myHrp then return nil end
	local roles = M.refreshRoles(false)
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local best, bestScore = nil, math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and roles[plr] == "Murderer" then
			local tChar, _, tHrp = getChar(plr)
			local head = tChar and tChar:FindFirstChild("Head") or tHrp
			if tChar and head then
				local dist = (head.Position - myHrp.Position).Magnitude
				local screenPos, onScreen = cam:WorldToViewportPoint(head.Position)
				local ang = 999
				if onScreen then
					local distPx = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
					ang = distPx / math.max(cam.ViewportSize.Y * 0.5, 1) * 55
				end
				local clear = not (M.getToggle("aim_wall", true) and hasWallBetween(cam.CFrame.Position, head.Position, tChar))
				if ang <= fovDeg or dist <= 45 then
					local score = dist + ang * 0.5
					if score < bestScore then
						bestScore = score
						best = { plr = plr, char = tChar, hrp = tHrp, head = head, dist = dist, clear = clear }
					end
				end
			end
		end
	end
	return best
end

local function fireGunAtMurderer(char, hum, hrp, target, pred)
	local gun = findTool(SHERIFF_KEYS)
	if not gun then return false end
	if gun.Parent ~= char then
		pcall(function() hum:EquipTool(gun) end)
	end
	local shootRemote = gun:FindFirstChild("Shoot")
	local targetPos = target.head.Position + target.hrp.AssemblyLinearVelocity * pred
	local originPos = hrp.Position + Vector3.new(0, 1.5, 0)
	local originCf = CFrame.lookAt(originPos, targetPos)
	local targetCf = CFrame.new(targetPos)

	if shootRemote and shootRemote:IsA("RemoteEvent") then
		pcall(function()
			shootRemote:FireServer(originCf, targetCf)
		end)
		return true
	end
	pcall(function() gun:Activate() end)
	return true
end

local function getKnifeThrowTarget(hrp, roles, maxRange)
	local originPos = hrp.Position + Vector3.new(0, 1.5, 0)
	local bestSheriff, bestDistSheriff = nil, math.huge
	local bestInnocent, bestDistInnocent = nil, math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and isPlayerInMatch(plr) then
			local role = roles[plr]
			local tChar, _, tHrp = getChar(plr)
			if tChar and tHrp then
				local dist = (tHrp.Position - hrp.Position).Magnitude
				if dist <= maxRange and not hasWallBetween(originPos, tHrp.Position, tChar) then
					if (role == "Sheriff" or role == "Hero") and dist < bestDistSheriff then
						bestDistSheriff = dist
						bestSheriff = { plr = plr, char = tChar, hrp = tHrp, dist = dist }
					elseif role == "Innocent" and dist < bestDistInnocent then
						bestDistInnocent = dist
						bestInnocent = { plr = plr, char = tChar, hrp = tHrp, dist = dist }
					end
				end
			end
		end
	end
	return bestSheriff or bestInnocent
end

local function throwKnifeAtTarget(char, hum, hrp, knife, target, pred)
	if knife.Parent ~= char then
		pcall(function() hum:EquipTool(knife) end)
	end
	local targetPos = target.hrp.Position + target.hrp.AssemblyLinearVelocity * pred
	local originPos = hrp.Position + Vector3.new(0, 1.5, 0)
	if hasWallBetween(originPos, targetPos, target.char) then return end

	pcall(function()
		hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(targetPos.X, hrp.Position.Y, targetPos.Z))
	end)

	local thrown = false
	for _, obj in ipairs(knife:GetDescendants()) do
		if obj:IsA("RemoteEvent") and (string.lower(obj.Name):find("throw", 1, true) or string.lower(obj.Name):find("toss", 1, true)) then
			pcall(function()
				obj:FireServer(CFrame.lookAt(originPos, targetPos), CFrame.new(targetPos))
			end)
			thrown = true
			break
		end
	end
	if not thrown then
		pcall(function() knife:Activate() end)
	end
end

local function stepCombat()
	local inMatch = isInMatch()
	local mode = string.gsub(string.lower(tostring(M.Config.killauraMode or "medium")), "%s+", "")
	local roles = M.refreshRoles(false)
	local myRole = roles[LP] or "Innocent"
	local char, hum, hrp = getChar()
	if not char or not hum or not hrp then return end

	local cam = workspace.CurrentCamera
	local fov = M.getSlider("aim_fov", 90)
	local pred = M.getSlider("aim_pred", 0.12)
	local shootCd = M.getSlider("aim_cd", 0.25)
	local farmAll = M.getToggle("autofarm_all", false) and inMatch

	local murTarget = getMurdererTarget(fov)
	if murTarget and cam and inMatch then
		local shouldShoot = M.getToggle("aim_shoot", false)
			or (M.getToggle("killaura", false) and findTool(SHERIFF_KEYS) ~= nil)
			or (farmAll and (myRole == "Sheriff" or myRole == "Hero"))
		if shouldShoot and murTarget.dist <= 45 and murTarget.clear and (os.clock() - Runtime.lastShot >= shootCd) then
			if fireGunAtMurderer(char, hum, hrp, murTarget, pred) then
				Runtime.lastShot = os.clock()
			end
		end
	end

	local knife = findTool(MURDERER_KEYS)
	local holdingKnife = knife and (knife.Parent == char)
	if knife and inMatch and (M.getToggle("melee_enable", false) or M.getToggle("killaura", false) or (farmAll and myRole == "Murderer")) then
		local auraRange = math.max(M.getSlider("melee_range", 18), 18)
		local stabCd = M.getSlider("melee_cd", M.getSlider("kill_cd", 0.25))
		local handle = knife:FindFirstChild("Handle")
		local touchFn = executor("firetouchinterest")
		local activeMode = (farmAll and myRole == "Murderer") and "killall" or mode

		if activeMode == "aura" and holdingKnife then
			local hitAny = false
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LP then
					local tChar, _, tHrp = getChar(plr)
					if tHrp and (tHrp.Position - hrp.Position).Magnitude <= auraRange then
						hitAny = true
						if handle and touchFn then
							pcall(function()
								touchFn(handle, tHrp, 0)
								touchFn(handle, tHrp, 1)
								for _, part in ipairs(tChar:GetDescendants()) do
									if part:IsA("BasePart") then
										touchFn(handle, part, 0)
										touchFn(handle, part, 1)
									end
								end
							end)
						end
					end
				end
			end
			if hitAny and os.clock() - Runtime.lastStab >= stabCd then
				Runtime.lastStab = os.clock()
				pcall(function() knife:Activate() end)
			end
		elseif activeMode == "killall" then
			if knife.Parent ~= char then
				pcall(function() hum:EquipTool(knife) end)
			end
			local hitAny = false
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LP and isPlayerInMatch(plr) then
					local tChar, _, tHrp = getChar(plr)
					if tChar and tHrp then
						hitAny = true
						if handle and touchFn then
							pcall(function()
								touchFn(handle, tHrp, 0)
								touchFn(handle, tHrp, 1)
								for _, part in ipairs(tChar:GetDescendants()) do
									if part:IsA("BasePart") then
										touchFn(handle, part, 0)
										touchFn(handle, part, 1)
									end
								end
							end)
						end
					end
				end
			end
			if hitAny and os.clock() - Runtime.lastStab >= stabCd then
				Runtime.lastStab = os.clock()
				pcall(function() knife:Activate() end)
			end
		else
			local range = M.getSlider("melee_range", 12)
			local bestPlr, bestDist = nil, math.huge
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LP then
					local _, _, tHrp = getChar(plr)
					if tHrp then
						local d = (tHrp.Position - hrp.Position).Magnitude
						if d < bestDist then bestDist = d; bestPlr = { plr = plr, hrp = tHrp, dist = d } end
					end
				end
			end
			if bestPlr then
				if M.getToggle("melee_tp", mode == "hvh") or (M.getToggle("killaura", false) and mode == "medium") then
					local spd = M.getSlider("fly_speed", 45)
					local dir = (bestPlr.hrp.Position - hrp.Position)
					if dir.Magnitude > 3 then
						hrp.CFrame = hrp.CFrame:Lerp(CFrame.new(bestPlr.hrp.Position - dir.Unit * 3), math.clamp(spd * 0.015, 0.1, 0.9))
					end
				end
				if bestPlr.dist <= range and os.clock() - Runtime.lastStab >= stabCd then
					Runtime.lastStab = os.clock()
					if knife.Parent ~= char then pcall(function() hum:EquipTool(knife) end) end
					pcall(function() knife:Activate() end)
				end
			end
		end
	end

	if knife and M.getToggle("auto_throw", false) and inMatch and (os.clock() - Runtime.lastThrow >= 1.1) then
		local throwRange = math.max(M.getSlider("melee_range", 18) * 3.5, 65)
		local target = getKnifeThrowTarget(hrp, roles, throwRange)
		if target then
			Runtime.lastThrow = os.clock()
			throwKnifeAtTarget(char, hum, hrp, knife, target, pred)
		end
	end

	if inMatch and myRole ~= "Murderer" and (M.getToggle("auto_grab", false) or farmAll) and os.clock() - Runtime.lastGrab >= 0.15 then
		local gunDrop, gunPos = findGunDrop()
		if gunDrop and gunPos and not isNearLobby(gunPos) then
			Runtime.lastGrab = os.clock()
			grabGunDrop(hrp, gunDrop)
			if (gunPos - hrp.Position).Magnitude <= 8 then
				pcall(function()
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.CFrame = CFrame.new(gunPos + Vector3.new(0, 1.5, 0))
				end)
			end
		end
	end

	if M.getToggle("murder_evade", false) and inMatch and os.clock() - Runtime.lastEvade >= 0.85 then
		local nearMurdHrp = nil
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and roles[plr] == "Murderer" then
				local _, _, mHrp = getChar(plr)
				if mHrp and (mHrp.Position - hrp.Position).Magnitude <= 22 then
					nearMurdHrp = mHrp
					break
				end
			end
		end
		if nearMurdHrp then
			local innocents, fallback = {}, {}
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LP and isPlayerInMatch(plr) then
					local _, _, iHrp = getChar(plr)
					if iHrp then
						local entry = {
							plr = plr,
							hrp = iHrp,
							distFromMurd = (iHrp.Position - nearMurdHrp.Position).Magnitude,
						}
						if roles[plr] == "Innocent" then
							table.insert(innocents, entry)
						elseif roles[plr] ~= "Murderer" then
							table.insert(fallback, entry)
						end
					end
				end
			end
			local pool = #innocents > 0 and innocents or fallback
			table.sort(pool, function(a, b) return a.distFromMurd > b.distFromMurd end)
			if #pool > 0 then
				local pick = pool[math.random(1, math.min(2, #pool))]
				Runtime.lastEvade = os.clock()
				pcall(function()
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = pick.hrp.CFrame * CFrame.new(0, 0, -3) + Vector3.new(0, 1.5, 0)
				end)
				Runtime.notify("Evade", "TP -> " .. pick.plr.Name)
			end
		end
	end
end

local function ensureFarmBodyMovers(hrp)
	if not Runtime.farmVel or Runtime.farmVel.Parent ~= hrp then
		cleanupFarmBodyMovers()
		local bv = Instance.new("BodyVelocity")
		bv.Name = "h4xah_FarmVel"
		bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		bv.Velocity = Vector3.zero
		bv.Parent = hrp
		Runtime.farmVel = bv

		local bg = Instance.new("BodyGyro")
		bg.Name = "h4xah_FarmGyro"
		bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		bg.P = 5000
		bg.CFrame = hrp.CFrame
		bg.Parent = hrp
		Runtime.farmGyro = bg
	end
end

local function startTweenServiceToPos(hrp, targetObj, goalPos, maxTries, kind)
	if Runtime.farmTween then
		pcall(function() Runtime.farmTween:Cancel() end)
		Runtime.farmTween = nil
	end
	setFarmNoclip(true)

	local char, hum = getChar()
	pcall(function()
		if hum then
			hum.PlatformStand = true
			hum:ChangeState(Enum.HumanoidStateType.Physics)
		end
		hrp.Anchored = false
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
	end)
	ensureFarmBodyMovers(hrp)

	-- Giữ nguyên cao độ gần mục tiêu để không bị ép bay vọt lên trước khi tween
	local safeGoal = Vector3.new(goalPos.X, math.clamp(goalPos.Y, hrp.Position.Y - 6, goalPos.Y + 2), goalPos.Z)
	if kind == "coin" then
		safeGoal = Vector3.new(goalPos.X, goalPos.Y, goalPos.Z)
	end

	Runtime.farmTweenBusy = true
	Runtime.farmActiveTarget = targetObj
	Runtime.farmActiveKind = kind or "coin"
	if kind == "coin" and targetObj then
		Runtime.coinTries[targetObj] = (Runtime.coinTries[targetObj] or 0) + 1
	end

	local speed = math.clamp(M.getSlider("tween_speed", 58), 45, 70)
	local dist = (safeGoal - hrp.Position).Magnitude
	local duration = math.clamp(dist / speed, 0.04, 6)

	local tw = TweenService:Create(
		hrp,
		TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		{ CFrame = CFrame.new(safeGoal) }
	)
	Runtime.farmTween = tw

	tw.Completed:Connect(function()
		if Runtime.farmTween == tw then
			Runtime.farmTween = nil
		end
		if hrp and hrp.Parent then
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end)
		end
		if kind == "gun" and isInMatch() then
			grabGunDrop(hrp, targetObj)
		end
		Runtime.farmTweenBusy = false
		Runtime.farmActiveTarget = nil
		Runtime.farmActiveKind = nil
		if kind == "coin" and targetObj and targetObj.Parent and maxTries and (Runtime.coinTries[targetObj] or 0) >= maxTries then
			Runtime.badCoins[targetObj] = true
			Runtime.coinCache[targetObj] = nil
		end
	end)

	tw:Play()
end

local function findNearestCoinFast(hrpPos, maxTries)
	local container = ensureCoinCache()
	if not container then return nil end

	local bestCoin, bestDist = nil, math.huge
	for obj in pairs(Runtime.coinCache) do
		if obj and obj.Parent and obj:IsDescendantOf(container) and not Runtime.badCoins[obj] then
			if obj.Transparency >= 0.98 then
				Runtime.coinCache[obj] = nil
			else
				local tries = Runtime.coinTries[obj] or 0
				if tries < maxTries then
					local d = (obj.Position - hrpPos).Magnitude
					if d < bestDist then
						bestDist = d
						bestCoin = obj
					end
				end
			end
		else
			Runtime.coinCache[obj] = nil
		end
	end
	return bestCoin
end

local function stepCoinFarm()
	local farmCoins = M.getToggle("autofarm", false)
	local farmAll = M.getToggle("autofarm_all", false)
	if (not farmCoins and not farmAll) or not isInMatch() then
		stopFarmTween()
		return
	end
	local char, _, hrp = getChar()
	if not char or not hrp then
		stopFarmTween()
		return
	end

	local roles = M.refreshRoles(false)
	local myRole = roles[LP] or "Innocent"
	local maxTries = math.max(5, math.floor(M.getSlider("attempts", 5)))
	local useTween = M.getToggle("farm_tween_method", false)
	local useTp = M.getToggle("farm_tp_method", not useTween)
	if not useTween and not useTp then useTp = true end

	if farmAll and myRole ~= "Murderer" then
		local gunDrop, gunPos = findGunDrop()
		if gunDrop and gunPos and not isNearLobby(gunPos) then
			grabGunDrop(hrp, gunDrop)
			if Runtime.farmActiveKind ~= "gun" or not Runtime.farmTweenBusy then
				if useTween then
					startTweenServiceToPos(hrp, gunDrop, gunPos + Vector3.new(0, 1.5, 0), nil, "gun")
				else
					pcall(function() hrp.CFrame = CFrame.new(gunPos + Vector3.new(0, 1.5, 0)) end)
					grabGunDrop(hrp, gunDrop)
				end
			end
			return
		elseif Runtime.farmActiveKind == "gun" then
			stopFarmTween()
		end
	end

	if farmAll and (myRole == "Sheriff" or myRole == "Hero") then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and roles[plr] == "Murderer" and isPlayerInMatch(plr) then
				local _, _, mHrp = getChar(plr)
				if mHrp then
					local goalPos = mHrp.Position + Vector3.new(0, 1.5, 0)
					if (mHrp.Position - hrp.Position).Magnitude > 10 then
						startTweenServiceToPos(hrp, mHrp, goalPos, nil, "role")
					end
					return
				end
			end
		end
	end

	if farmAll and myRole == "Murderer" then
		local bestPlr, bestDist = nil, math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and isPlayerInMatch(plr) then
				local _, _, tHrp = getChar(plr)
				if tHrp then
					local d = (tHrp.Position - hrp.Position).Magnitude
					if d < bestDist then bestDist = d; bestPlr = { plr = plr, hrp = tHrp } end
				end
			end
		end
		if bestPlr then
			startTweenServiceToPos(hrp, bestPlr.hrp, bestPlr.hrp.Position + Vector3.new(0, 1.2, 0), nil, "role")
			return
		end
	end

	if useTween and Runtime.farmTweenBusy and Runtime.farmActiveTarget and Runtime.farmActiveTarget.Parent then
		if Runtime.farmActiveTarget:IsA("BasePart") and Runtime.farmActiveTarget.Transparency >= 0.98 then
			stopFarmTween()
		else
			return
		end
	end

	local bestCoin = findNearestCoinFast(hrp.Position, maxTries)
	if not bestCoin then
		stopFarmTween()
		return
	end

	if useTween then
		startTweenServiceToPos(hrp, bestCoin, bestCoin.Position, maxTries, "coin")
	else
		Runtime.coinTries[bestCoin] = (Runtime.coinTries[bestCoin] or 0) + 1
		pcall(function()
			hrp.CFrame = CFrame.new(bestCoin.Position)
		end)
		task.delay(0.8, function()
			if bestCoin and bestCoin.Parent and (Runtime.coinTries[bestCoin] or 0) >= maxTries then
				Runtime.badCoins[bestCoin] = true
				Runtime.coinCache[bestCoin] = nil
			end
		end)
	end
end

local function stepMovement()
	local char, hum, hrp = getChar()
	if not char or not hum or not hrp then return end

	if M.getToggle("walkspeed", false) then hum.WalkSpeed = M.getSlider("speed_value", 24) end
	if M.getToggle("jump_power", false) then hum.UseJumpPower = true; hum.JumpPower = M.getSlider("jump_value", 65) end
	if M.getToggle("inf_jump", false) then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end
	if M.getToggle("auto_sprint", false) and hum.MoveDirection.Magnitude > 0.1 then
		hum.WalkSpeed = math.max(hum.WalkSpeed, M.getSlider("speed_value", 28))
	end

	if M.getToggle("fly", false) then
		if not Runtime.flying then startFly() end
		local cam = workspace.CurrentCamera
		if cam and Runtime.flyVel and Runtime.flyGyro then
			local dir = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
			local spd = M.getSlider("fly_speed", 45)
			local targetVel = dir.Magnitude > 0 and dir.Unit * spd or Vector3.zero
			Runtime.flyVel.Velocity = Runtime.flyVel.Velocity:Lerp(targetVel, 0.25)
			Runtime.flyGyro.CFrame = Runtime.flyGyro.CFrame:Lerp(cam.CFrame, 0.25)
		end
	elseif Runtime.flying then
		stopFly()
	end

	if M.getToggle("fullbright", false) then
		captureLighting()
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.FogEnd = 1e5
		Lighting.GlobalShadows = false
	end
end

local function printDiagnostics()
	print("=== [h4xah v10.49 Diagnostics] ===")
	print("PlaceId:", game.PlaceId, "JobId:", game.JobId)
	print("InMatch:", tostring(isInMatch()))
	print("CoinContainer:", tostring(workspace:FindFirstChild("CoinContainer", true)))
	print("GunDrop:", tostring(findGunDrop()))
	for _, plr in ipairs(Players:GetPlayers()) do
		print("Role:", plr.Name, "->", M.getRole(plr))
	end
end

local function attachWindWindowBackground(window)
	pcall(function()
		local root = window and (window.UIInstance or window.Root or window.Frame)
		if not root then return end
		local old = root:FindFirstChild("h4xah_WinBg")
		if old then old:Destroy() end
		local bgImg = new("ImageLabel", {
			Name = "h4xah_WinBg",
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0, 0),
			BackgroundTransparency = 1,
			Image = BG_IMAGE_ID,
			ImageTransparency = 0.25,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 0,
		}, root)
		corner(bgImg, 12)
		Runtime.winBgImg = bgImg
	end)
end

local function loadWindUI()
	local urls = {
		"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
		"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
	}
	for _, url in ipairs(urls) do
		local src = httpGetSafe(url)
		if src then
			local fn, loadErr = loadstring(src)
			if fn then
				local ok, lib = pcall(fn)
				if ok and type(lib) == "table" and lib.CreateWindow then
					return lib
				end
			else
				warn("[h4xah] loadstring err:", tostring(loadErr))
			end
		end
	end
	return nil
end

local function destroyWindUI()
	local w = Runtime.uiWindow
	Runtime.uiWindow = nil
	if w then
		pcall(function()
			if w.Destroy then w:Destroy()
			elseif w.Close then w:Close()
			elseif w.UIInstance then w.UIInstance:Destroy() end
		end)
	end
	if Runtime.fallbackGui then
		pcall(function() Runtime.fallbackGui:Destroy() end)
		Runtime.fallbackGui = nil
	end
end

local function buildFallbackUI()
	local gui = new("ScreenGui", {
		Name = "H4XAH_FallbackUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, getGuiParent())
	table.insert(M.guis, gui)
	Runtime.fallbackGui = gui

	local frame = new("Frame", {
		Size = UDim2.fromOffset(250, 290),
		Position = UDim2.new(0.5, -125, 0.5, -145),
		BackgroundColor3 = Color3.fromRGB(16, 16, 24),
		BorderSizePixel = 0,
		Active = true,
	}, gui)
	corner(frame, 10)

	new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		Font = Enum.Font.Cartoon,
		TextSize = 16,
		TextColor3 = Color3.fromRGB(180, 155, 255),
		Text = "h4xah v10.49 (Fallback)",
	}, frame)

	local y = 40
	local function addBtn(key, defaultVal, onClick)
		local btn = new("TextButton", {
			Size = UDim2.new(1, -20, 0, 32),
			Position = UDim2.fromOffset(10, y),
			BackgroundColor3 = Color3.fromRGB(30, 30, 44),
			Font = Enum.Font.Cartoon,
			TextSize = 13,
			TextColor3 = Color3.fromRGB(240, 240, 250),
			Text = M.t(key) .. ": " .. (M.getToggle(key, defaultVal) and "ON" or "OFF"),
		}, frame)
		corner(btn, 6)
		btn.MouseButton1Click:Connect(function()
			local nv = not M.getToggle(key, defaultVal)
			M.setToggle(key, nv)
			if onClick then onClick(nv) end
			btn.Text = M.t(key) .. ": " .. (nv and "ON" or "OFF")
		end)
		y += 38
	end

	addBtn("autofarm", false, function(v)
		if not v then stopFarmTween() end
	end)
	addBtn("autofarm_all", false, function(v)
		if not v then stopFarmTween() end
	end)
	addBtn("farm_tp_method", true, function(v)
		if v then M.Config.toggles.farm_tween_method = false; stopFarmTween() end
	end)
	addBtn("farm_tween_method", false, function(v)
		if v then M.Config.toggles.farm_tp_method = false; stopFarmTween() end
	end)
	addBtn("auto_grab", false)
	addBtn("show_fps", false, function(v) setFpsUI(v) end)
end

local function buildWindUI()
	local WindUI = loadWindUI()
	if not WindUI then
		warn("[h4xah] WindUI load failed -> opening fallback UI")
		destroyWindUI()
		buildFallbackUI()
		return
	end

	destroyWindUI()

	local okWin, Window = pcall(function()
		return WindUI:CreateWindow({
			Title = "h4xah",
			Icon = "shield",
			Author = "by ngthanhtam",
			Folder = "h4xah_MM2",
			Size = UDim2.fromOffset(620, 440),
			Transparent = true,
			Theme = "Midnight",
			SideBarWidth = 180,
			HasOutline = true,
			BackgroundImage = BG_IMAGE_ID,
		})
	end)
	if not okWin or not Window then
		warn("[h4xah] CreateWindow failed -> opening fallback UI")
		buildFallbackUI()
		return
	end
	Runtime.uiWindow = Window

	pcall(function()
		Window:Tag({
			Title = "v1.0",
			Icon = "",
			Color = Color3.fromHex("#30ff6a"),
			Radius = 12,
		})
	end)

	attachWindWindowBackground(Window)

	Runtime.notify = function(title, content)
		pcall(function()
			WindUI:Notify({ Title = title or "h4xah", Content = content or "", Duration = 3 })
		end)
	end

	local TabVisual = Window:Tab({ Title = M.t("tab_visual"), Icon = "eye" })
	local TabCombat = Window:Tab({ Title = M.t("tab_combat"), Icon = "swords" })
	local TabTeleport = Window:Tab({ Title = M.t("tab_teleport"), Icon = "map-pin" })
	local TabHVH = Window:Tab({ Title = M.t("tab_hvh"), Icon = "flame" })
	local TabFarm = Window:Tab({ Title = M.t("tab_farm"), Icon = "coins" })
	local TabMove = Window:Tab({ Title = M.t("tab_move"), Icon = "wind" })
	local TabUtil = Window:Tab({ Title = M.t("tab_misc"), Icon = "wrench" })

	Controls.show_fps = function(v) setFpsUI(v) end
	TabVisual:Toggle({ Title = M.t("show_fps"), Value = M.getToggle("show_fps", false), Callback = function(v) M.setToggle("show_fps", v) end })
	TabVisual:Toggle({ Title = M.t("esp_players"), Value = M.getToggle("esp_players", false), Callback = function(v) M.setToggle("esp_players", v) end })
	TabVisual:Toggle({ Title = M.t("esp_tags"), Value = M.getToggle("esp_tags", false), Callback = function(v) M.setToggle("esp_tags", v) end })
	TabVisual:Toggle({ Title = M.t("gun_esp"), Value = M.getToggle("gun_esp", false), Callback = function(v) M.setToggle("gun_esp", v) end })
	TabVisual:Toggle({ Title = M.t("esp_tracers"), Value = M.getToggle("esp_tracers", false), Callback = function(v) M.setToggle("esp_tracers", v) end })
	TabVisual:Toggle({ Title = M.t("auto_chat"), Value = M.getToggle("auto_chat_roles", false), Callback = function(v)
		M.setToggle("auto_chat_roles", v)
		Runtime.roundChatSent = false
	end })
	TabVisual:Toggle({ Title = M.t("spectate_role"), Value = M.getToggle("spectate_role", false), Callback = function(v) M.setToggle("spectate_role", v); setSpectate(v) end })
	TabVisual:Dropdown({ Title = M.t("spectate_target"), Values = { "Murderer", "Sheriff", "Hero" }, Value = Runtime.spectateTarget, Callback = function(v) Runtime.spectateTarget = v end })

	TabCombat:Toggle({ Title = M.t("killaura"), Value = M.getToggle("killaura", false), Callback = function(v) M.setToggle("killaura", v) end })
	TabCombat:Dropdown({ Title = M.t("killaura_mode"), Values = { "legit", "medium", "hvh", "Aura", "Kill All" }, Value = M.Config.killauraMode, Callback = function(v)
		M.Config.killauraMode = string.gsub(string.lower(tostring(v)), "%s+", "")
		Runtime.killAllIndex = 1
		M.saveDebounced()
		Runtime.notify(M.t("killaura_mode"), string.upper(tostring(v)))
	end })
	Controls.xray = function(v) setXRay(v) end
	TabCombat:Toggle({ Title = M.t("xray"), Value = M.getToggle("xray", false), Callback = function(v) M.setToggle("xray", v) end })
	TabCombat:Toggle({ Title = M.t("aim_shoot"), Value = M.getToggle("aim_shoot", false), Callback = function(v) M.setToggle("aim_shoot", v) end })
	TabCombat:Toggle({ Title = M.t("aim_wall"), Value = M.getToggle("aim_wall", true), Callback = function(v) M.setToggle("aim_wall", v) end })
	TabCombat:Toggle({ Title = M.t("auto_grab"), Value = M.getToggle("auto_grab", false), Callback = function(v) M.setToggle("auto_grab", v) end })
	TabCombat:Toggle({ Title = M.t("murder_evade"), Value = M.getToggle("murder_evade", false), Callback = function(v) M.setToggle("murder_evade", v) end })
	TabCombat:Slider({ Title = M.t("aim_fov"), Step = 5, Value = { Min = 15, Max = 180, Default = M.getSlider("aim_fov", 90) }, Callback = function(v) M.setSlider("aim_fov", v) end })
	TabCombat:Slider({ Title = M.t("aim_cd"), Step = 0.05, Value = { Min = 0.05, Max = 1.5, Default = M.getSlider("aim_cd", 0.25) }, Callback = function(v) M.setSlider("aim_cd", v) end })
	TabCombat:Slider({ Title = M.t("aim_pred"), Step = 0.01, Value = { Min = 0, Max = 0.5, Default = M.getSlider("aim_pred", 0.12) }, Callback = function(v) M.setSlider("aim_pred", v) end })
	TabCombat:Toggle({ Title = M.t("melee_enable"), Value = M.getToggle("melee_enable", false), Callback = function(v) M.setToggle("melee_enable", v) end })
	TabCombat:Toggle({ Title = M.t("auto_throw"), Value = M.getToggle("auto_throw", false), Callback = function(v) M.setToggle("auto_throw", v) end })
	TabCombat:Toggle({ Title = M.t("melee_tp"), Value = M.getToggle("melee_tp", false), Callback = function(v) M.setToggle("melee_tp", v) end })
	TabCombat:Slider({ Title = M.t("melee_range"), Step = 1, Value = { Min = 5, Max = 45, Default = M.getSlider("melee_range", 18) }, Callback = function(v) M.setSlider("melee_range", v) end })
	TabCombat:Slider({ Title = M.t("melee_cd"), Step = 0.05, Value = { Min = 0.1, Max = 1.5, Default = M.getSlider("melee_cd", 0.25) }, Callback = function(v) M.setSlider("melee_cd", v) end })

	TabTeleport:Button({ Title = M.t("tp_gun"), Callback = tpToGunAndBack })
	TabTeleport:Button({ Title = M.t("tp_murd"), Callback = function() tpToRole("Murderer") end })
	TabTeleport:Button({ Title = M.t("tp_sher"), Callback = function() tpToRole("Sheriff") end })
	TabTeleport:Button({ Title = M.t("tp_lobby"), Callback = tpToLobby })

	Controls.anti_fling = function(v) setAntiFling(v) end
	Controls.anti_void = function(v) setAntiVoid(v) end
	TabHVH:Toggle({ Title = M.t("anti_fling"), Value = M.getToggle("anti_fling", true), Callback = function(v) M.setToggle("anti_fling", v) end })
	TabHVH:Toggle({ Title = M.t("anti_void"), Value = M.getToggle("anti_void", true), Callback = function(v) M.setToggle("anti_void", v) end })
	TabHVH:Slider({ Title = M.t("hb_size"), Step = 1, Value = { Min = 1, Max = 20, Default = M.getSlider("hitbox_size", 1) }, Callback = function(v) M.setSlider("hitbox_size", v); applyHitboxes() end })
	TabHVH:Button({ Title = M.t("remove_hb"), Callback = function() removeHitboxes(); Runtime.notify("HVH", M.t("remove_hb")) end })
	TabHVH:Button({ Title = M.t("diag"), Callback = function() printDiagnostics(); Runtime.notify("DEV", "F9") end })

	local farmSyncing = false
	local tpToggle, tweenToggle
	TabFarm:Toggle({ Title = M.t("autofarm"), Value = M.getToggle("autofarm", false), Callback = function(v)
		M.setToggle("autofarm", v)
		if not v and not M.getToggle("autofarm_all", false) then stopFarmTween() end
	end })
	TabFarm:Toggle({
		Title = M.t("autofarm_all"),
		Desc = M.t("autofarm_all_desc"),
		SubTitle = M.t("autofarm_all_desc"),
		Value = M.getToggle("autofarm_all", false),
		Callback = function(v)
			M.setToggle("autofarm_all", v)
			if not v and not M.getToggle("autofarm", false) then stopFarmTween() end
		end,
	})
	tpToggle = TabFarm:Toggle({ Title = M.t("farm_tp_method"), Value = M.getToggle("farm_tp_method", true), Callback = function(v)
		if farmSyncing then return end
		farmSyncing = true
		M.Config.toggles.farm_tp_method = v
		if v then
			M.Config.toggles.farm_tween_method = false
			if tweenToggle and tweenToggle.Set then pcall(function() tweenToggle:Set(false) end) end
		elseif not M.Config.toggles.farm_tween_method then
			M.Config.toggles.farm_tween_method = true
			if tweenToggle and tweenToggle.Set then pcall(function() tweenToggle:Set(true) end) end
		end
		stopFarmTween()
		M.saveDebounced()
		farmSyncing = false
	end })
	tweenToggle = TabFarm:Toggle({ Title = M.t("farm_tween_method"), Value = M.getToggle("farm_tween_method", false), Callback = function(v)
		if farmSyncing then return end
		farmSyncing = true
		M.Config.toggles.farm_tween_method = v
		if v then
			M.Config.toggles.farm_tp_method = false
			if tpToggle and tpToggle.Set then pcall(function() tpToggle:Set(false) end) end
		elseif not M.Config.toggles.farm_tp_method then
			M.Config.toggles.farm_tp_method = true
			if tpToggle and tpToggle.Set then pcall(function() tpToggle:Set(true) end) end
		end
		stopFarmTween()
		M.saveDebounced()
		farmSyncing = false
	end })
	TabFarm:Slider({ Title = M.t("tween_speed"), Step = 1, Value = { Min = 45, Max = 70, Default = math.clamp(M.getSlider("tween_speed", 58), 45, 70) }, Callback = function(v) M.setSlider("tween_speed", math.clamp(v, 45, 70)) end })
	TabFarm:Slider({ Title = M.t("attempts"), Step = 1, Value = { Min = 5, Max = 15, Default = math.clamp(M.getSlider("attempts", 5), 5, 15) }, Callback = function(v) M.setSlider("attempts", math.max(5, v)) end })
	TabFarm:Button({ Title = M.t("reset_coins"), Callback = function() table.clear(Runtime.badCoins); table.clear(Runtime.coinTries); clearCoinWatchers(); Runtime.notify("Farm", M.t("reset_coins")) end })

	TabMove:Toggle({ Title = M.t("fly"), Value = M.getToggle("fly", false), Callback = function(v) M.setToggle("fly", v); if not v then stopFly() end end })
	Controls.noclip = function(v) setNoclip(v) end
	TabMove:Toggle({ Title = M.t("noclip"), Value = M.getToggle("noclip", false), Callback = function(v) M.setToggle("noclip", v) end })
	TabMove:Toggle({ Title = M.t("inf_jump"), Value = M.getToggle("inf_jump", false), Callback = function(v) M.setToggle("inf_jump", v) end })
	TabMove:Toggle({ Title = M.t("auto_sprint"), Value = M.getToggle("auto_sprint", false), Callback = function(v) M.setToggle("auto_sprint", v) end })
	TabMove:Toggle({ Title = M.t("walkspeed"), Value = M.getToggle("walkspeed", false), Callback = function(v) M.setToggle("walkspeed", v) end })
	TabMove:Slider({ Title = M.t("speed_val"), Step = 1, Value = { Min = 16, Max = 100, Default = M.getSlider("speed_value", 24) }, Callback = function(v) M.setSlider("speed_value", v) end })
	TabMove:Toggle({ Title = M.t("jump_power"), Value = M.getToggle("jump_power", false), Callback = function(v) M.setToggle("jump_power", v) end })
	TabMove:Slider({ Title = M.t("jump_val"), Step = 1, Value = { Min = 50, Max = 160, Default = M.getSlider("jump_value", 65) }, Callback = function(v) M.setSlider("jump_value", v) end })
	TabMove:Slider({ Title = M.t("fly_speed"), Step = 1, Value = { Min = 16, Max = 140, Default = M.getSlider("fly_speed", 45) }, Callback = function(v) M.setSlider("fly_speed", v) end })

	TabUtil:Toggle({ Title = M.t("fullbright"), Value = M.getToggle("fullbright", false), Callback = function(v)
		M.setToggle("fullbright", v)
		if not v then restoreLighting() end
	end })
	TabUtil:Toggle({ Title = M.t("anti_afk"), Value = M.getToggle("anti_afk", true), Callback = function(v) M.setToggle("anti_afk", v) end })
	TabUtil:Button({ Title = M.t("refresh_roles"), Callback = function() M.refreshRoles(true); updateESP(); Runtime.notify("Roles", M.t("refresh_roles")) end })
	TabUtil:Button({ Title = M.t("fix_col"), Callback = function() setNoclip(false); setAntiFling(false); Runtime.notify("Util", M.t("fix_col")) end })
	TabUtil:Button({ Title = M.t("copy_job"), Callback = function()
		if setclipboard then pcall(setclipboard, tostring(game.JobId)) end
		Runtime.notify("Misc", M.t("copy_job"))
	end })
	TabUtil:Button({ Title = M.t("server_hop"), Callback = serverHop })
	TabUtil:Button({ Title = M.t("rejoin"), Callback = function() pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end) end })
	TabUtil:Button({ Title = M.t("save_cfg"), Callback = function() M.saveConfig(); Runtime.notify("Config", M.t("save_cfg")) end })
	TabUtil:Button({ Title = M.t("reset_cfg"), Callback = function() M.deleteConfig(); Runtime.notify("Config", M.t("reset_cfg")) end })

	Runtime.notify("h4xah", "by ngthanhtam")
end

track(LP.Idled:Connect(function()
	if M.getToggle("anti_afk", true) then
		pcall(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.zero)
		end)
	end
end))

_G.__H4XAH_UNINJECT = function()
	M.alive = false
	stopFarmTween()
	clearCoinWatchers()
	destroyWindUI()
	stopFly()
	clearXRay()
	setFpsUI(false)
	setNoclip(false)
	setAntiFling(false)
	setAntiVoid(false)
	setSpectate(false)
	restoreLighting()
	removeHitboxes()
	clearESP()
	for _, conn in ipairs(M.conns) do pcall(function() conn:Disconnect() end) end
	table.clear(M.conns)
	for _, gui in ipairs(M.guis) do pcall(function() gui:Destroy() end) end
	table.clear(M.guis)
end
_G.__BESTCLIENT_UNINJECT = _G.__H4XAH_UNINJECT

buildWindUI()

if M.getToggle("show_fps", false) then setFpsUI(true) end
if M.getToggle("xray", false) then setXRay(true) end
if M.getToggle("noclip", false) then setNoclip(true) end
if M.getToggle("anti_fling", true) then setAntiFling(true) end
if M.getToggle("anti_void", true) then setAntiVoid(true) end
if M.getToggle("spectate_role", false) then setSpectate(true) end

task.spawn(function()
	while M.alive do
		pcall(function()
			updateESP()
			stepMovement()
			stepCombat()
			stepAutoChatRoles()
			if M.getSlider("hitbox_size", 1) > 1 then applyHitboxes() end
		end)
		task.wait(0.08)
	end
end)

task.spawn(function()
	while M.alive do
		pcall(stepCoinFarm)
		task.wait(0.12)
	end
end)
