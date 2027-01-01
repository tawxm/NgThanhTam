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

local Core = {}
Core.Services = {
	Players = Players,
	ReplicatedStorage = ReplicatedStorage,
	Lighting = Lighting,
	RunService = RunService,
	HttpService = HttpService,
	TeleportService = TeleportService,
	GuiService = GuiService,
	UserInputService = UserInputService,
	LocalPlayer = LocalPlayer,
}

Core.ConfigFile = "tawxm_config.json"
Core.FOUR_HOURS = 4 * 3600
Core.CASTLE_POS = Vector3.new(-5060.4, 317.0, -3193.2)
Core.CASTLE_RADIUS = 1000
Core.CAKE_PRINCE_DOUGH_POS = Vector3.new(-2134.81, 70.46, -12400.38)
Core.CAKE_QUEEN_SLEIGH_DIST = 420
Core.CAKE_QUEEN_TWEEN_DIRECT_DIST = 260
Core.CAKE_QUEEN_SPAWN_DELAY = 30
Core.CAKE_QUEEN_CUTSCENE_WAIT = 8
Core.HYDRA_PORTAL_POS = Vector3.new(5714.06, 19.27, 255.34)
Core.WATERFALL_PORTAL_POS = Vector3.new(-5092.0, 314.5, -3155.0)
Core.YAMA_SHRINE_POS = Vector3.new(7527.0, 338.0, -2865.0)
Core.YAMA_KATANA_POS = Vector3.new(5251.9, 18, 453.7)
Core.TUSHITA_DOOR_POS = Vector3.new(5148.0, 162.4, 910.5)
Core.TUSHITA_TORCHES = {
	Vector3.new(-10752, 417, -9366),
	Vector3.new(-11672, 334, -9474),
	Vector3.new(-12132, 521, -10655),
	Vector3.new(-13336, 486, -6985),
	Vector3.new(-13489, 332, -7925),
}
Core.CURSED_SHIP_ENTER_POS = Vector3.new(-6501.80, 85.01, -123.81)
Core.CURSED_SHIP_EXIT_POS = Vector3.new(921.78, 125.54, 32843.11)
Core.BLUE_GEAR_MESH_ID = "10153114969"
Core.ELITE_NAMES = { "Diablo", "Deandre", "Urban" }

Core.ISLAND_PORTALS = {
	{ Name = "Castle", Pos = Vector3.new(-5092.0, 314.5, -3155.0) },
	{ Name = "Hydra", Pos = Vector3.new(5714.06, 19.27, 255.34) },
	{ Name = "Turtle", Pos = Vector3.new(-12462.0, 374.0, -7552.0) },
	{ Name = "Mansion", Pos = Vector3.new(-12550.0, 337.0, -7425.0) },
	{ Name = "Port", Pos = Vector3.new(-289.0, 43.0, 5580.0) },
	{ Name = "SeaOfTreats", Pos = Vector3.new(-2095.0, 70.0, -12395.0) },
	{ Name = "Cafe", Pos = Vector3.new(-382.0, 73.0, 290.0) },
	{ Name = "Jungle", Pos = Vector3.new(-1249.0, 12.0, 342.0) },
}

Core.Config = {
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
	Range = 175,
	MaxHits = 24,
	BurstInterval = 0.015,
	GunInterval = 0.018,
	FruitInterval = 0.016,
	RescanInterval = 4.0,
	SendValidator2Extra = true,
	Validator2Cooldown = 0.06,
	UseIslandPortals = true,
	PortalMinDist = 1800,
}

Core.BossList = {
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

Core.HopTargets = {
	"Dough King",
	"Cake Prince",
	"Cake Queen",
	"Tyrant of the Skies",
	"Soul Reaper",
	"rip_indra True Form",
	"Longma",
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

Core.HakiColorTargets = {
	["Pure Red"] = true,
	["Snow White"] = true,
	["Winter Sky"] = true,
}

Core.EventTargets = {
	["FullMoon"] = true,
	["NearFullMoon"] = true,
	["Mirage"] = true,
	["Raid Castle"] = true,
	["Near4Hours"] = true,
}

Core.CakeBossTargets = {
	["Cake Prince"] = true,
	["Cake Queen"] = true,
	["Dough King"] = true,
}

Core.SeaByPlaceId = {
	[2753915549] = "Sea 1",
	[4442272183] = "Sea 2",
	[7449423635] = "Sea 3",
}

Core.SeaTravelArgs = {
	["Sea 1"] = { "TravelMainland" },
	["Sea 2"] = { "TravelDressrosa" },
	["Sea 3"] = { "TravelZou" },
}

Core.ApiTargetAliases = {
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

Core.BossTargets, Core.BossSeaMap = {}, {}
for _, b in ipairs(Core.BossList) do
	Core.BossTargets[b.Name] = true
	Core.BossSeaMap[b.Name] = b.Sea
end
Core.BossTargets["rip_indra"] = true
Core.BossSeaMap["rip_indra"] = "Sea 3"

Core.State = {
	joinServerClock = os.clock(),
	busy = false,
	hopInFlight = false,
	hopAttemptedThisServer = false,
	seaTravelAttempted = false,
	tried = {},
	lastJobId = nil,
	lastHopTry = 0,
	hopGeneration = 0,
	checkMissingSince = nil,
	noServerRetryAt = 0,
	forceFreshNextHop = false,
	activeFightLabel = nil,
	activeBuyLabel = nil,
	questStatusLabel = nil,
	seaNoticeUntil = 0,
	seaNoticeText = "",
	lastSeaTravelAt = 0,
	cakeDomainEntered = false,
	cakeDomainCooldownUntil = 0,
	cakeQueenSleighCalled = false,
	cakeQueenCutsceneUntil = 0,
	hopStatusOverride = nil,
	hopStatusUntil = 0,
	tushitaPortalEntered = false,
	lastPortalPromptAt = 0,
	lastPortalUseAt = 0,
	lastKatanaClickAt = 0,
	lastTorchInvokeAt = 0,
	lockedBossPart = nil,
	boughtHakiSession = {},
	UI_Toggles = {},
	FluentWindow = nil,
	SetTopBarText = function(_) end,
	SetTopBarWorking = function(_) end,
	UpdateServerStatusTab = function() end,
}

function Core.GetGuiParent()
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and typeof(h) == "Instance" then return h end
	end
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
	if pg then return pg end
	local okCore, core = pcall(function() return game:GetService("CoreGui") end)
	return (okCore and core) or nil
end

function Core.IsAlive(inst)
	return typeof(inst) == "Instance" and inst.Parent ~= nil
end

function Core.GetHRP(model)
	if not Core.IsAlive(model) then return nil end
	return model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("UpperTorso")
		or model:FindFirstChild("Torso")
		or model.PrimaryPart
end

function Core.GetCommF()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_")
	return (commF and commF:IsA("RemoteFunction")) and commF or nil
end

function Core.GetCommE()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commE = remotes and remotes:FindFirstChild("CommE")
	return (commE and commE:IsA("RemoteEvent")) and commE or nil
end

function Core.GetCurrentSea()
	if Core.SeaByPlaceId[game.PlaceId] then return Core.SeaByPlaceId[game.PlaceId] end
	local map = workspace:FindFirstChild("Map")
	if map then
		if map:FindFirstChild("Turtle") or map:FindFirstChild("TikiOutpost") or map:FindFirstChild("Castle on the Sea") then return "Sea 3" end
		if map:FindFirstChild("Dressrosa") or map:FindFirstChild("Cafe") or map:FindFirstChild("Swan") then return "Sea 2" end
		if map:FindFirstChild("Jungle") or map:FindFirstChild("MarineStarter") or map:FindFirstChild("Prison") then return "Sea 1" end
	end
	return "Unknown Sea"
end

function Core.SaveConfig()
	if type(writefile) == "function" then
		pcall(function() writefile(Core.ConfigFile, HttpService:JSONEncode(Core.Config)) end)
	end
end

function Core.LoadConfig()
	if type(isfile) == "function" and type(readfile) == "function" and isfile(Core.ConfigFile) then
		local ok, raw = pcall(readfile, Core.ConfigFile)
		if ok and type(raw) == "string" and raw ~= "" then
			local okDec, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
			if okDec and type(decoded) == "table" then
				for k, v in pairs(decoded) do
					if Core.Config[k] ~= nil and typeof(v) == typeof(Core.Config[k]) then
						Core.Config[k] = v
					end
				end
			end
		end
	end
	Core.Config.AutoHop = false
	Core.Config.AutoYamaHop = false
	Core.Config.AutoTushitaHop = false
	Core.Config.AutoPullLever = false
end

function Core.SetToggleValue(key, val)
	Core.Config[key] = val
	Core.SaveConfig()
	local t = Core.State.UI_Toggles[key]
	if t and t.SetValue then pcall(function() t:SetValue(val) end) end
end

function Core.SetTopBarStatus(txt, dur)
	Core.State.hopStatusOverride = tostring(txt or "")
	Core.State.hopStatusUntil = os.clock() + (dur or 5)
	Core.State.SetTopBarText(Core.State.hopStatusOverride)
end

function Core.GetBackpack()
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:FindFirstChild("Backpack")
	return Core.IsAlive(bp) and bp or nil
end

function Core.FindToolAnywhere(name)
	local needle = string.lower(tostring(name or ""))
	if needle == "" then return nil end
	for _, place in ipairs({ LocalPlayer.Character, Core.GetBackpack() }) do
		if place then
			for _, t in ipairs(place:GetChildren()) do
				if t:IsA("Tool") and string.lower(t.Name):find(needle, 1, true) then return t end
			end
		end
	end
	return nil
end

Core.LoadConfig()

local Combat = {}
do
	local Config, State = Core.Config, Core.State
	local cachedChar, cachedHum, cachedHrp = nil, nil, nil
	local cachedParts, lastPartCacheAt = {}, 0
	local lastBusoToggle, lastEquipTry = 0, 0
	local remAttack, remHit, remShootGun, remVal2 = nil, nil, nil, nil
	local lastRemoteScan = 0
	local lastAtk, lastFruit, lastGun, lastVal2, lastFallbackClick = 0, 0, 0, 0, 0
	local toolClassCache = setmetatable({}, { __mode = "k" })
	local fruitRemoteCache = setmetatable({}, { __mode = "k" })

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

	function Combat.GetCharState()
		local char = LocalPlayer.Character
		if char ~= cachedChar then
			cachedChar = char
			cachedHum = char and char:FindFirstChildOfClass("Humanoid") or nil
			cachedHrp = char and Core.GetHRP(char) or nil
			lastPartCacheAt = 0
		end
		if not Core.IsAlive(cachedChar) or not cachedHum or not cachedHrp or cachedHum.Health <= 0 then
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

	function Combat.SetNoClipCached()
		for i = 1, #cachedParts do
			local p = cachedParts[i]
			if Core.IsAlive(p) then p.CanCollide = false end
		end
	end

	function Combat.EnableArmamentHaki()
		local char = LocalPlayer.Character
		if not char or char:FindFirstChild("HasBuso") then return end
		local now = os.clock()
		if (now - lastBusoToggle) < 1.5 then return end
		lastBusoToggle = now
		local commF = Core.GetCommF()
		if commF then pcall(function() commF:InvokeServer("Buso") end) end
	end

	function Combat.FindLeftClickRemote(tool)
		if not Core.IsAlive(tool) or not tool:IsA("Tool") then return nil end
		local c = fruitRemoteCache[tool]
		if Core.IsAlive(c) and c:IsA("RemoteEvent") then return c end
		local direct = tool:FindFirstChild("LeftClickRemote")
		if direct and direct:IsA("RemoteEvent") then fruitRemoteCache[tool] = direct; return direct end
		for _, d in ipairs(tool:GetDescendants()) do
			if d:IsA("RemoteEvent") and string.lower(d.Name):find("leftclick", 1, true) then
				fruitRemoteCache[tool] = d; return d
			end
		end
		return nil
	end

	function Combat.ClassifyTool(tool)
		if not Core.IsAlive(tool) or not tool:IsA("Tool") then return nil end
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
			elseif Combat.FindLeftClickRemote(tool) then kind = "Fruit"
			else kind = "Melee" end
		end
		toolClassCache[tool] = kind
		return kind
	end

	function Combat.FindTool(wantedType)
		for _, place in ipairs({ LocalPlayer.Character, Core.GetBackpack() }) do
			if place then
				for _, t in ipairs(place:GetChildren()) do
					if t:IsA("Tool") and Combat.ClassifyTool(t) == wantedType then return t end
				end
			end
		end
		return nil
	end

	function Combat.EquipSpecificTool(tool)
		local char, hum = Combat.GetCharState()
		if not char or not hum or not Core.IsAlive(tool) then return nil end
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

	function Combat.EquipToolByName(name)
		local tool = Core.FindToolAnywhere(name)
		return tool and Combat.EquipSpecificTool(tool) or nil
	end

	function Combat.EnsureWeaponEquipped()
		local char, hum = Combat.GetCharState()
		if not char or not hum then return nil end
		local current = char:FindFirstChildOfClass("Tool")
		if current and Combat.ClassifyTool(current) == Config.WeaponType then return current end
		local wanted = Combat.FindTool(Config.WeaponType)
		return wanted and Combat.EquipSpecificTool(wanted) or current
	end

	function Combat.StageFruitEquipped(fruitTool)
		local char = LocalPlayer.Character
		if not Core.IsAlive(char) or not Core.IsAlive(fruitTool) or fruitTool.Parent == char then return end
		local commF = Core.GetCommF()
		if commF then pcall(function() commF:InvokeServer("EquipFruit", fruitTool.Name) end) end
	end

	local function ScanRemotesOnce(force)
		local now = os.clock()
		if not force and (now - lastRemoteScan) < Config.RescanInterval and (remAttack or remHit or remShootGun) then return end
		lastRemoteScan = now
		local function scanContainer(container)
			if not container then return end
			for _, obj in ipairs(container:GetDescendants()) do
				if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
					local n = string.lower(obj.Name)
					if n:find("registerattack", 1, true) then remAttack = obj
					elseif n:find("registerhit", 1, true) then remHit = obj
					elseif n:find("shootgun", 1, true) then remShootGun = obj
					elseif n:find("validator2", 1, true) then remVal2 = obj end
				end
			end
		end
		local net = ReplicatedStorage:FindFirstChild("Modules")
		net = net and net:FindFirstChild("Net")
		scanContainer(net)
		if not remAttack or not remHit then scanContainer(ReplicatedStorage:FindFirstChild("Remotes")) end
	end

	local function FireOrInvoke(rem, ...)
		if not Core.IsAlive(rem) then return false end
		local args = { ... }
		if rem:IsA("RemoteEvent") then return pcall(function() rem:FireServer(table.unpack(args)) end) end
		if rem:IsA("RemoteFunction") then return pcall(function() rem:InvokeServer(table.unpack(args)) end) end
		return false
	end

	local function CollectNearbyEnemies(hrp)
		local enemies = workspace:FindFirstChild("Enemies")
		local models, parts = {}, {}
		if not enemies then return models, parts end
		local r2 = Config.Range * Config.Range
		local hp = hrp.Position
		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") then
				local mh = m:FindFirstChildOfClass("Humanoid")
				local mp = Core.GetHRP(m)
				if mh and mp and mh.Health > 0 then
					local d = mp.Position - hp
					if (d.X * d.X + d.Y * d.Y + d.Z * d.Z) <= r2 then
						table.insert(models, m); table.insert(parts, mp)
						if #parts >= Config.MaxHits then break end
					end
				end
			end
		end
		return models, parts
	end

	local function TryFallbackClick(now)
		if (now - lastFallbackClick) < 0.08 then return end
		lastFallbackClick = now
		if type(mouse1click) == "function" then pcall(mouse1click); return end
		local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
		if okVim and vim then
			pcall(function()
				vim:SendMouseButtonEvent(0, 0, 0, true, game, 0)
				vim:SendMouseButtonEvent(0, 0, 0, false, game, 0)
			end)
		end
	end

	local function FireMeleeOrSword(tool, target, models, parts, now)
		if not Core.IsAlive(tool) or (now - lastAtk) < Config.BurstInterval then return end
		lastAtk = now
		ScanRemotesOnce(not remAttack and not remHit)
		local sent = false
		if Core.IsAlive(remAttack) then sent = FireOrInvoke(remAttack, Config.BurstInterval) or sent end
		if Core.IsAlive(remHit) and target then
			local extra = {}
			for i = 2, #parts do table.insert(extra, { models[i], parts[i] }) end
			sent = FireOrInvoke(remHit, target, extra) or sent
		end
		if not sent then TryFallbackClick(now) end
	end

	local function FireFruit(tool, hrp, target, models, parts, now)
		if (now - lastFruit) < Config.FruitInterval then return end
		lastFruit = now
		local lc = Combat.FindLeftClickRemote(tool)
		ScanRemotesOnce(not remAttack and not remHit)
		local dir = target and ((target.Position - hrp.Position).Magnitude > 0.001 and (target.Position - hrp.Position).Unit or hrp.CFrame.LookVector) or hrp.CFrame.LookVector
		if Core.IsAlive(lc) then
			if target then pcall(function() lc:FireServer(dir, 1, target.Position); lc:FireServer(target.Position) end)
			else pcall(function() lc:FireServer(dir, 1) end) end
		else
			pcall(function() tool:Activate() end)
		end
		if Core.IsAlive(remAttack) then FireOrInvoke(remAttack, Config.FruitInterval) end
		if Core.IsAlive(remHit) and target then
			local extra = {}
			for i = 2, #parts do table.insert(extra, { models[i], parts[i] }) end
			FireOrInvoke(remHit, target, extra)
		end
	end

	local function FireGun(tool, target, parts, now)
		if (now - lastGun) < Config.GunInterval then return end
		lastGun = now
		ScanRemotesOnce(not remShootGun)
		local token = tool:GetAttribute("Token") or tool:GetAttribute("ValidatorToken")
		if Core.IsAlive(remShootGun) then
			if token ~= nil then FireOrInvoke(remShootGun, target.Position, parts, token)
			else FireOrInvoke(remShootGun, target.Position, parts) end
		else
			pcall(function() tool:Activate() end)
		end
		if Config.SendValidator2Extra and Core.IsAlive(remVal2) and (now - lastVal2) >= Config.Validator2Cooldown then
			lastVal2 = now
			FireOrInvoke(remVal2, tool, target.Position, token)
		end
	end

	function Combat.AttackStep()
		local char, hum, hrp = Combat.GetCharState()
		if not char or not hum or not hrp then return end
		local models, parts = CollectNearbyEnemies(hrp)
		if #parts == 0 then return end
		local target, now = parts[1], os.clock()
		if Config.DoubleDamage then
			local melee, fruit = Combat.FindTool("Melee"), Combat.FindTool("Fruit")
			if melee then Combat.EquipSpecificTool(melee) end
			if fruit then Combat.StageFruitEquipped(fruit) end
			if Config.FastAttack then
				if melee then FireMeleeOrSword(melee, target, models, parts, now) end
				if fruit then FireFruit(fruit, hrp, target, models, parts, now) end
			end
			return
		end
		local tool = Combat.EnsureWeaponEquipped()
		if not Config.FastAttack or not Core.IsAlive(tool) then return end
		local kind = Combat.ClassifyTool(tool) or Config.WeaponType
		if kind == "Fruit" then FireFruit(tool, hrp, target, models, parts, now)
		elseif kind == "Gun" then FireGun(tool, target, parts, now)
		else FireMeleeOrSword(tool, target, models, parts, now) end
	end
end

local Modules = {}
do
	local Config, State = Core.Config, Core.State
	local ITEM_IDS = { [135] = "Yama", [1202] = "Yama", [136] = "Tushita", [1203] = "Tushita", [555] = "Mirror Fractal" }
	local itemValuesCache = { data = {}, ok = false, at = 0, fetching = false }
	local leverState = { checkedAt = 0, pulled = false, lastMirageCheck = 0, arrivedAt = 0, v3Fired = false, forceFirstPersonDone = false }
	local lastEliteCheckAt, cachedEliteProgress, cachedEliteTargetName = 0, 0, nil
	local lastCakeSpawnerCheck, cachedCakeSpawnerText = 0, "Unknown"
	local lastBuyInvoke, lastDealerCheck = 0, 0

	function Modules.RefreshItemValues(force)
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
					if v.Key == "IsOwned" then items[name].IsOwned = (items[name].IsOwned == true) or (v.Value == true) end
				end
			end
			itemValuesCache.data, itemValuesCache.ok = items, true
		else
			itemValuesCache.ok = false
		end
		itemValuesCache.at, itemValuesCache.fetching = os.clock(), false
		return itemValuesCache.data, itemValuesCache.ok
	end

	function Modules.HasItemFromRemote(itemName, force)
		if Core.FindToolAnywhere(itemName) then return true end
		local items, ok = Modules.RefreshItemValues(force)
		return ok and items[itemName] and items[itemName].IsOwned == true or false
	end

	function Modules.ResetItemCache() itemValuesCache.at = 0 end

	function Modules.QueueScriptOnTeleport(code)
		if type(code) ~= "string" or code == "" then return end
		local q = (typeof(queue_on_teleport) == "function" and queue_on_teleport)
			or (typeof(syn) == "table" and typeof(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
			or (typeof(fluxus) == "table" and typeof(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
		if q then pcall(q, code) end
	end

	function Modules.SyncAutoLoadQueue()
		if not Config.AutoLoadScript then return end
		if Config.ScriptUrl ~= "" then
			Modules.QueueScriptOnTeleport(string.format("loadstring(game:HttpGet(%q))()", Config.ScriptUrl))
		elseif type(isfile) == "function" and type(readfile) == "function" and isfile("tawxm.lua") then
			local ok, src = pcall(readfile, "tawxm.lua")
			if ok and type(src) == "string" and src ~= "" then Modules.QueueScriptOnTeleport(src) end
		end
	end

	function Modules.TryFirePortalAt(pos)
		local now = os.clock()
		if (now - State.lastPortalPromptAt) < 2.0 then return false end
		State.lastPortalPromptAt = now
		local fired = false
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("BasePart") and (d.Position - pos).Magnitude <= 55 then
				for _, child in ipairs(d:GetDescendants()) do
					if child:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then pcall(fireproximityprompt, child); fired = true
					elseif child:IsA("ClickDetector") and type(fireclickdetector) == "function" then pcall(fireclickdetector, child); fired = true end
				end
			end
		end
		return fired
	end

	function Modules.TrySmartPortalTravel(targetPos, label, dt)
		if not Config.UseIslandPortals or not targetPos then return false end
		local _, _, hrp = Combat.GetCharState()
		if not hrp or (hrp.Position - targetPos).Magnitude < Config.PortalMinDist then return false end
		local bestPortal, bestDist = nil, math.huge
		for _, p in ipairs(Core.ISLAND_PORTALS) do
			local dT = (p.Pos - targetPos).Magnitude
			local dS = (p.Pos - hrp.Position).Magnitude
			if dT < bestDist and (dT + 350) < (hrp.Position - targetPos).Magnitude and dS > 120 then bestDist, bestPortal = dT, p end
		end
		if not bestPortal then return false end
		local distToPortal = (hrp.Position - bestPortal.Pos).Magnitude
		if distToPortal > 14 then
			local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
			State.questStatusLabel = (label or "Portal") .. " -> " .. bestPortal.Name
			State.SetTopBarText(State.questStatusLabel)
			Combat.SetNoClipCached()
			hrp.AssemblyLinearVelocity = Vector3.zero
			local delta = bestPortal.Pos - hrp.Position
			local stepLen = Config.GlideSpeed * realDt
			hrp.CFrame = CFrame.lookAt(distToPortal > stepLen and (hrp.Position + delta.Unit * stepLen) or bestPortal.Pos, bestPortal.Pos)
			return true
		end
		local now = os.clock()
		if (now - State.lastPortalUseAt) >= 4.0 then
			State.lastPortalUseAt = now
			Modules.TryFirePortalAt(bestPortal.Pos)
			local commF = Core.GetCommF()
			if commF then pcall(function() commF:InvokeServer("requestEntrance", bestPortal.Pos) end) end
		end
		return true
	end

	function Modules.StepGlideToPos(pos, label, dt)
		local char, hum, hrp = Combat.GetCharState()
		if not char or not hum or not hrp then return false end
		if Modules.TrySmartPortalTravel(pos, label, dt) then return false end
		local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
		State.questStatusLabel = tostring(label or "Moving")
		State.SetTopBarText(State.questStatusLabel)
		local targetPos = pos + Vector3.new(0, 3, 0)
		local delta = targetPos - hrp.Position
		Combat.SetNoClipCached()
		hrp.AssemblyLinearVelocity = Vector3.zero
		if delta.Magnitude <= 8 then return true end
		local stepLen = Config.GlideSpeed * realDt
		hrp.CFrame = CFrame.lookAt(delta.Magnitude > stepLen and (hrp.Position + delta.Unit * stepLen) or targetPos, pos)
		return false
	end

	function Modules.IsInsideCursedShip()
		local _, _, hrp = Combat.GetCharState()
		return hrp and hrp.Position.Z > 25000 or false
	end

	function Modules.StepExitCursedShipIfNeeded(dt)
		if not Modules.IsInsideCursedShip() then return false end
		return not Modules.StepGlideToPos(Core.CURSED_SHIP_EXIT_POS, "Exit Cursed Ship", dt)
	end

	function Modules.IsModelAlive(part)
		if not Core.IsAlive(part) or not part:IsA("BasePart") then return false end
		local model = part:FindFirstAncestorOfClass("Model")
		local hum = model and model:FindFirstChildOfClass("Humanoid")
		return hum ~= nil and hum.Health > 0
	end

	function Modules.FindLiveBoss(bossName)
		if not bossName or bossName == "" then return nil, false, nil end
		local aliases = Core.ApiTargetAliases[bossName] or { bossName }
		local enemies = workspace:FindFirstChild("Enemies")
		for _, candidate in ipairs(aliases) do
			local boss = (enemies and enemies:FindFirstChild(candidate)) or ReplicatedStorage:FindFirstChild(candidate)
			if not boss and enemies then
				local needle = string.lower(candidate)
				for _, obj in ipairs(enemies:GetChildren()) do
					if obj:IsA("Model") and string.lower(obj.Name):find(needle, 1, true) then boss = obj; break end
				end
			end
			local hum = boss and boss:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local hrp = Core.GetHRP(boss)
				if hrp then return hrp, true, boss end
			end
		end
		return nil, false, nil
	end

	function Modules.EnterCakeDomainIfNeeded(bossName, targetPos, bossAlive)
		local _, _, hrp = Combat.GetCharState()
		if not hrp then return false end
		local now = os.clock()
		if bossName == "Cake Prince" or bossName == "Dough King" then
			local distToPortal = (hrp.Position - Core.CAKE_PRINCE_DOUGH_POS).Magnitude
			local distToBoss = targetPos and (hrp.Position - targetPos).Magnitude or math.huge
			if distToBoss <= 180 or State.cakeDomainEntered then return false end
			if distToPortal > 120 and now >= State.cakeDomainCooldownUntil then
				State.cakeDomainEntered = true
				State.cakeDomainCooldownUntil = now + 15
				Combat.SetNoClipCached()
				hrp.CFrame = CFrame.new(Core.CAKE_PRINCE_DOUGH_POS)
				return true
			end
		elseif bossName == "Cake Queen" and bossAlive and targetPos then
			local distToBoss = (hrp.Position - targetPos).Magnitude
			if distToBoss <= Core.CAKE_QUEEN_TWEEN_DIRECT_DIST then return false end
			if State.cakeQueenSleighCalled and (now < State.cakeQueenCutsceneUntil) then return true end
			if distToBoss > Core.CAKE_QUEEN_SLEIGH_DIST and not State.cakeQueenSleighCalled then
				if (now - State.joinServerClock) < Core.CAKE_QUEEN_SPAWN_DELAY then return true end
				State.cakeQueenSleighCalled = true
				State.cakeQueenCutsceneUntil = now + Core.CAKE_QUEEN_CUTSCENE_WAIT
				local sleigh = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("ChristmasSleigh")
				if sleigh and sleigh:IsA("RemoteEvent") then pcall(function() sleigh:FireServer("Call") end) end
				return true
			end
		end
		return false
	end

	function Modules.StepFollowTarget(targetPart, label, dt)
		if not Modules.IsModelAlive(targetPart) then return end
		local char, hum, hrp = Combat.GetCharState()
		if not char or not hum or not hrp then return end
		State.activeFightLabel = tostring(label or "Boss")
		State.SetTopBarText(State.activeFightLabel)
		local cleanBoss = State.activeFightLabel:gsub("^Fight Boss ", "")
		if Core.CakeBossTargets[cleanBoss] and Modules.EnterCakeDomainIfNeeded(cleanBoss, targetPart.Position, true) then return end
		if string.lower(cleanBoss):find("cursed captain", 1, true) and not Modules.IsInsideCursedShip() then
			Modules.StepGlideToPos(Core.CURSED_SHIP_ENTER_POS, "Enter Cursed Ship", dt)
			return
		end
		if Modules.TrySmartPortalTravel(targetPart.Position, State.activeFightLabel, dt) then return end
		local realDt = math.clamp((dt and dt > 0 and dt) or 0.016, 0.001, 0.05)
		local targetPos = targetPart.Position + Vector3.new(0, Config.HoverHeight, 0)
		local delta = targetPos - hrp.Position
		Combat.SetNoClipCached()
		hrp.AssemblyLinearVelocity = Vector3.zero
		local stepLen = Config.GlideSpeed * realDt
		hrp.CFrame = CFrame.lookAt(delta.Magnitude > stepLen and (hrp.Position + delta.Unit * stepLen) or targetPos, targetPart.Position)
	end

	function Modules.TravelToSea(requiredSea)
		local args = Core.SeaTravelArgs[requiredSea]
		if not args or State.seaTravelAttempted then return false end
		local now = os.clock()
		if (now - State.lastSeaTravelAt) < 12 then return true end
		State.lastSeaTravelAt, State.seaTravelAttempted = now, true
		State.seaNoticeText = "Teleport to " .. requiredSea
		State.seaNoticeUntil = now + 10
		State.SetTopBarText(State.seaNoticeText)
		Modules.SyncAutoLoadQueue()
		task.spawn(function()
			local commF = Core.GetCommF()
			if commF then pcall(function() commF:InvokeServer(table.unpack(args)) end) end
		end)
		return true
	end

	function Modules.CheckBossSeaMismatch(targetName, immediate)
		if not Core.BossTargets[targetName] then return false end
		local req = Core.BossSeaMap[targetName]
		local cur = Core.GetCurrentSea()
		if req and cur ~= "Unknown Sea" and cur ~= req and (immediate == true or (Config.AutoHop and Config.HopTarget == targetName)) then
			Modules.TravelToSea(req)
			return true
		end
		return false
	end

	function Modules.GetMoonState()
		local isFull, minsLeft = false, nil
		local m = string.lower(tostring(Lighting.MoonTextureId or ""))
		if m:find("9709149431", 1, true) or m:find("full", 1, true) then isFull = true end
		for _, k in ipairs({ "MoonMinutes", "FullMoonMinutes", "TimeToFullMoon" }) do
			local v = workspace:GetAttribute(k) or Lighting:GetAttribute(k)
			if type(v) == "number" and v >= 0 then minsLeft = v; break end
		end
		return isFull, minsLeft
	end

	function Modules.GetMoonPercent()
		if Modules.GetMoonState() then return 100 end
		local mins = Lighting:GetMinutesAfterMidnight() or 0
		local map = { [0] = 0, [1] = 25, [2] = 50, [3] = 75 }
		return map[math.floor((mins / 1440) * 4) % 4] or 0
	end

	function Modules.GetServerUptimeSec()
		local d = tonumber(workspace.DistributedGameTime) or 0
		return d > 0 and math.floor(d) or math.max(0, math.floor(os.clock() - State.joinServerClock))
	end

	function Modules.IsRaidActive()
		local enemies = workspace:FindFirstChild("Enemies")
		if not Core.IsAlive(enemies) then return false, 0 end
		local c = 0
		for _, m in ipairs(enemies:GetChildren()) do
			local hum, hrp = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 and (hrp.Position - Core.CASTLE_POS).Magnitude < Core.CASTLE_RADIUS then c += 1 end
		end
		return c > 0, c
	end

	function Modules.GetCastleRaidStatus()
		local enemies = workspace:FindFirstChild("Enemies")
		if not Core.IsAlive(enemies) then return 0, nil, nil end
		local _, _, hrp = Combat.GetCharState()
		local refPos = hrp and hrp.Position or Core.CASTLE_POS
		local count, bestPart, bestName, bestDist = 0, nil, nil, math.huge
		for _, m in ipairs(enemies:GetChildren()) do
			if m:IsA("Model") then
				local hum, mp = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart") or Core.GetHRP(m)
				if hum and mp and hum.Health > 0 and (mp.Position - Core.CASTLE_POS).Magnitude < Core.CASTLE_RADIUS then
					count += 1
					local d = (mp.Position - refPos).Magnitude
					if d < bestDist then bestDist, bestPart, bestName = d, mp, m.Name end
				end
			end
		end
		return count, bestPart, bestName
	end

	function Modules.CheckEventOrNpcPresent(targetName)
		local isFull, minsLeft = Modules.GetMoonState()
		if targetName == "FullMoon" then return isFull or (minsLeft and minsLeft <= 5), "Full Moon"
		elseif targetName == "NearFullMoon" then return isFull or (minsLeft and minsLeft <= 10), "Near Full Moon"
		elseif targetName == "Mirage" then
			local map = workspace:FindFirstChild("Map")
			local m = map and map:FindFirstChild("MysticIsland")
			return m ~= nil, "Mirage Island"
		elseif targetName == "Raid Castle" then
			local ok = Modules.IsRaidActive()
			return ok, "Raid Castle"
		elseif targetName == "Near4Hours" then
			local rem = Core.FOUR_HOURS - (Modules.GetServerUptimeSec() % Core.FOUR_HOURS)
			return rem <= 600, "Near 4 Hours"
		end
		return false, nil
	end

	function Modules.FetchServer(targetName, forceFresh)
		local aliases = Core.ApiTargetAliases[targetName] or { targetName }
		local candidates = {}
		for _, apiName in ipairs(aliases) do
			local url = "https://raw.banana-hub.xyz/api/data/recent?name=" .. HttpService:UrlEncode(apiName)
			if forceFresh then url ..= "&_t=" .. tostring(math.floor(os.clock())) end
			local okGet, raw = pcall(function() return game:HttpGet(url) end)
			if okGet and type(raw) == "string" and raw ~= "" then
				local okDec, result = pcall(function() return HttpService:JSONDecode(raw) end)
				local list = (okDec and type(result) == "table") and (type(result.data) == "table" and result.data or result) or nil
				if type(list) == "table" then
					for _, s in ipairs(list) do
						local jobId = type(s) == "table" and (s.jobid or s.jobId or s.id) or nil
						if type(jobId) == "string" and jobId ~= "" and jobId ~= game.JobId and not State.tried[jobId] then
							table.insert(candidates, jobId)
						end
					end
				end
			end
		end
		if candidates[1] then return candidates[1] end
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
				if type(id) == "string" and id ~= game.JobId and (tonumber(s.playing) or 12) < (tonumber(s.maxPlayers) or 12) and not State.tried[id] then
					return id
				end
			end
			cursor = type(data.nextPageCursor) == "string" and data.nextPageCursor or ""
			if cursor == "" then break end
		end
		return nil
	end

	function Modules.SkipFailedJobAndHop(reason)
		if State.lastJobId then State.tried[State.lastJobId] = true end
		State.busy, State.hopInFlight, State.hopAttemptedThisServer = false, false, false
		State.hopGeneration += 1
		Core.SetTopBarStatus(reason or "Hop failed", 4)
	end

	function Modules.HopToServer(targetName, immediate)
		if not immediate and not Config.AutoHop then return false end
		if immediate then State.hopAttemptedThisServer, State.hopInFlight, State.busy = false, false, false; State.hopGeneration += 1 end
		if State.hopInFlight or State.busy or (not immediate and State.hopAttemptedThisServer) then return false end
		if Modules.CheckBossSeaMismatch(targetName, immediate) then return false end
		State.hopAttemptedThisServer, State.hopInFlight, State.busy = true, true, true
		State.hopGeneration += 1
		local myGen = State.hopGeneration
		local jobId = Modules.FetchServer(targetName, State.forceFreshNextHop)
		State.forceFreshNextHop = false
		if myGen ~= State.hopGeneration then State.hopInFlight, State.busy = false, false; return false end
		if not jobId then
			Core.SetTopBarStatus("No server (" .. targetName .. ")", 6)
			State.noServerRetryAt, State.forceFreshNextHop = os.clock() + 8, true
			table.clear(State.tried)
			State.hopAttemptedThisServer, State.hopInFlight, State.busy = false, false, false
			return false
		end
		State.lastJobId, State.tried[jobId] = jobId, true
		Core.SetTopBarStatus("Hop -> " .. jobId, 12)
		local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
		if browser and browser:IsA("RemoteFunction") then pcall(function() browser:InvokeServer("teleport", jobId) end)
		else pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer) end) end
		task.delay(12, function() if State.hopInFlight and myGen == State.hopGeneration then Modules.SkipFailedJobAndHop("Hop timeout") end end)
		return true
	end

	function Modules.StepAutoYamaHop(dt)
		if not Config.AutoYamaHop then return end
		if Modules.HasItemFromRemote("Yama", false) then
			Core.SetToggleValue("AutoYamaHop", false)
			State.questStatusLabel = "Yama Owned"; State.SetTopBarText(State.questStatusLabel); return
		end
		local now = os.clock()
		if (now - lastEliteCheckAt) >= 2.5 then
			lastEliteCheckAt = now
			local commF = Core.GetCommF()
			if commF then
				local okQ, qRes = pcall(function() return commF:InvokeServer("EliteHunter") end)
				if okQ and qRes then
					for _, ename in ipairs(Core.ELITE_NAMES) do
						if string.lower(tostring(qRes)):find(string.lower(ename), 1, true) then cachedEliteTargetName = ename; break end
					end
				end
				local okP, pRes = pcall(function() return commF:InvokeServer("EliteHunter", "Progress") end)
				if okP and tonumber(pRes) then cachedEliteProgress = tonumber(pRes) end
			end
		end
		if cachedEliteProgress >= 30 then
			local reached = Modules.StepGlideToPos(Core.YAMA_KATANA_POS, "Get Yama (" .. cachedEliteProgress .. "/30)", dt)
			if reached and (now - State.lastKatanaClickAt) >= 1.0 then
				State.lastKatanaClickAt = now
				local map = workspace:FindFirstChild("Map")
				local katana = map and map:FindFirstChild("SealedKatana", true)
				local click = katana and katana:FindFirstChildWhichIsA("ClickDetector", true)
				if click and type(fireclickdetector) == "function" then pcall(fireclickdetector, click) end
			end
			return
		end
		local enemies = workspace:FindFirstChild("Enemies")
		if enemies then
			for _, obj in ipairs(enemies:GetChildren()) do
				if obj:IsA("Model") then
					for _, ename in ipairs(Core.ELITE_NAMES) do
						if string.lower(obj.Name):find(string.lower(ename), 1, true) then
							local hum, hrp = obj:FindFirstChildOfClass("Humanoid"), Core.GetHRP(obj)
							if hum and hrp and hum.Health > 0 then
								Combat.EnsureWeaponEquipped()
								Modules.StepFollowTarget(hrp, "Elite " .. obj.Name .. " (" .. cachedEliteProgress .. "/30)", dt)
								return
							end
						end
					end
				end
			end
		end
		State.questStatusLabel = "Elite " .. cachedEliteProgress .. "/30"
		State.SetTopBarText(State.questStatusLabel)
	end

	function Modules.StepAutoTushitaHop(dt)
		if not Config.AutoTushitaHop then return end
		if Modules.HasItemFromRemote("Tushita", false) then
			Core.SetToggleValue("AutoTushitaHop", false)
			State.questStatusLabel = "Tushita Owned"; State.SetTopBarText(State.questStatusLabel); return
		end
		local commF = Core.GetCommF()
		local progress = commF and select(2, pcall(function() return commF:InvokeServer("TushitaProgress") end)) or nil
		local map = workspace:FindFirstChild("Map")
		local qt = map and map:FindFirstChild("QuestTorches", true)
		local done = 0
		for i = 1, 5 do
			local t = qt and qt:FindFirstChild("Torch" .. i)
			if (type(progress) == "table" and progress.Torches and progress.Torches[i]) or (t and (t:GetAttribute("Lit") == true or t:GetAttribute("Active") == true)) then
				done += 1
			end
		end
		if done == 5 then
			local longmaPart, alive = Modules.FindLiveBoss("Longma")
			if alive then Combat.EnsureWeaponEquipped(); Modules.StepFollowTarget(longmaPart, "Fight Longma", dt)
			else State.questStatusLabel = "Wait Longma"; State.SetTopBarText(State.questStatusLabel) end
			return
		end
		if (type(progress) == "table" and progress.OpenedDoor) or Core.FindToolAnywhere("Holy Torch") then
			for i = 1, 5 do
				local lit = type(progress) == "table" and progress.Torches and progress.Torches[i]
				if not lit then
					local t = qt and qt:FindFirstChild("Torch" .. i)
					local pos = t and t:GetPivot().Position or Core.TUSHITA_TORCHES[i]
					Combat.EquipToolByName("Holy Torch")
					if Modules.StepGlideToPos(pos, "Torch " .. i .. "/5", dt) and commF and (os.clock() - State.lastTorchInvokeAt) >= 1.2 then
						State.lastTorchInvokeAt = os.clock()
						pcall(function() commF:InvokeServer("TushitaProgress", "Torch", i) end)
					end
					return
				end
			end
		end
		local _, ripAlive = Modules.FindLiveBoss("rip_indra True Form")
		if ripAlive and not State.tushitaPortalEntered then
			if Modules.StepGlideToPos(Core.TUSHITA_DOOR_POS, "Open Tushita Door", dt) then
				Modules.TryFirePortalAt(Core.TUSHITA_DOOR_POS)
				State.tushitaPortalEntered = true
			end
		else
			State.questStatusLabel = "Wait rip_indra"
			State.SetTopBarText(State.questStatusLabel)
		end
	end

	function Modules.StepAutoBuyHakiColor(dt)
		State.activeBuyLabel = nil
		if not Config.AutoBuyHakiColor then return end
		local colorName = Config.HopTarget
		if not Core.HakiColorTargets[colorName] or State.boughtHakiSession[colorName] then return end
		local npc
		for _, loc in ipairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
			if loc then npc = npc or loc:FindFirstChild("Barista Cousin") or loc:FindFirstChild("Barista") end
		end
		if not npc then return end
		local npcPos = npc:GetPivot().Position
		if Modules.StepGlideToPos(npcPos, "Buy " .. colorName, dt) then
			local now = os.clock()
			if (now - lastDealerCheck) >= 2.5 and (now - lastBuyInvoke) >= 2 then
				lastDealerCheck, lastBuyInvoke = now, now
				local commF = Core.GetCommF()
				if commF then
					pcall(function() commF:InvokeServer("ColorsDealer", "1") end)
					pcall(function() commF:InvokeServer("ColorsDealer", "2") end)
					State.boughtHakiSession[colorName] = true
					State.activeBuyLabel = "Bought " .. colorName
				end
			end
		end
	end

	function Modules.StepAutoPullLever(dt)
		if not Config.AutoPullLever then return end
		if not Modules.HasItemFromRemote("Mirror Fractal", false) then Core.SetToggleValue("AutoPullLever", false); return end
		local map = workspace:FindFirstChild("Map")
		local island = map and map:FindFirstChild("MysticIsland")
		if not island then State.questStatusLabel = "No mirage"; State.SetTopBarText(State.questStatusLabel); return end
		local gear
		for _, v in ipairs(island:GetDescendants()) do
			if v:IsA("MeshPart") and string.find(tostring(v.MeshId or ""), Core.BLUE_GEAR_MESH_ID, 1, true) and v.Transparency < 1 then gear = v; break end
		end
		if gear then Modules.StepGlideToPos(gear.Position, "Tween Blue Gear", dt); return end
		local pos = island:GetPivot().Position + Vector3.new(0, 60, 0)
		if Modules.StepGlideToPos(pos, "Tween Mirage", dt) then
			local now = os.clock()
			if leverState.arrivedAt == 0 then leverState.arrivedAt = now end
			LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
			if not leverState.v3Fired and (now - leverState.arrivedAt) >= 3 then
				leverState.v3Fired = true
				local commE = Core.GetCommE()
				if commE then pcall(function() commE:FireServer("ActivateAbility") end) end
			end
		else
			leverState.arrivedAt, leverState.v3Fired = 0, false
		end
	end

	function Modules.GetCakeSpawnerStatus()
		local now = os.clock()
		if (now - lastCakeSpawnerCheck) < 2.5 then return cachedCakeSpawnerText end
		lastCakeSpawnerCheck = now
		local commF = Core.GetCommF()
		if commF then
			local ok, res = pcall(function() return commF:InvokeServer("CakePrinceSpawner") end)
			if ok and res ~= nil then cachedCakeSpawnerText = tostring(res) end
		end
		return cachedCakeSpawnerText
	end
end

pcall(function()
	local parentGui = Core.GetGuiParent()
	if not parentGui then return end
	local old = parentGui:FindFirstChild("TawxmTopBar")
	if old then old:Destroy() end
	local sg = Instance.new("ScreenGui")
	sg.Name = "TawxmTopBar"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 999
	sg.Parent = parentGui
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0); frame.Position = UDim2.new(0.5, 0, 0, 8); frame.Size = UDim2.fromOffset(250, 28)
	frame.BackgroundColor3 = Color3.fromRGB(10, 18, 30); frame.Parent = sg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 1, 0); lbl.Position = UDim2.new(0, 8, 0, 0); lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.TextColor3 = Color3.fromRGB(224, 242, 254); lbl.Text = "tawxm"
	lbl.Parent = frame
	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Position = UDim2.new(0, 12, 0.5, -19); toggleBtn.Size = UDim2.fromOffset(42, 38)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(8, 20, 36); toggleBtn.Font = Enum.Font.GothamBold; toggleBtn.TextSize = 11
	toggleBtn.TextColor3 = Color3.fromRGB(186, 230, 253); toggleBtn.Text = "UI"; toggleBtn.Parent = sg
	Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)
	Core.State.SetTopBarText = function(txt) lbl.Text = tostring(txt or "tawxm") end
	Core.State.SetTopBarWorking = function(w) frame.BackgroundColor3 = w and Color3.fromRGB(55, 40, 10) or Color3.fromRGB(10, 18, 30) end
	toggleBtn.Activated:Connect(function()
		if Core.State.FluentWindow and Core.State.FluentWindow.Minimize then pcall(function() Core.State.FluentWindow:Minimize() end) end
		local fb = parentGui:FindFirstChild("TawxmFallbackUI")
		if fb then fb.Enabled = not fb.Enabled end
	end)
end)

local function CreateFallbackUI()
	local pg = Core.GetGuiParent()
	if not pg then return end
	local old = pg:FindFirstChild("TawxmFallbackUI"); if old then old:Destroy() end
	local sg = Instance.new("ScreenGui"); sg.Name = "TawxmFallbackUI"; sg.ResetOnSpawn = false; sg.Parent = pg
	local frame = Instance.new("Frame"); frame.Size = UDim2.fromOffset(220, 220); frame.Position = UDim2.new(0, 16, 0.5, -110)
	frame.BackgroundColor3 = Color3.fromRGB(15, 23, 42); frame.Active = true; frame.Draggable = true; frame.Parent = sg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
	local function Btn(txt, y, fn)
		local b = Instance.new("TextButton"); b.Size = UDim2.new(1, -16, 0, 28); b.Position = UDim2.new(0, 8, 0, y)
		b.BackgroundColor3 = Color3.fromRGB(30, 41, 59); b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.TextColor3 = Color3.new(1, 1, 1); b.Text = txt; b.Parent = frame
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		b.MouseButton1Click:Connect(function() fn(b) end)
	end
	Btn("AutoFarm: OFF", 8, function(b) Core.Config.AutoFarmTarget = not Core.Config.AutoFarmTarget; b.Text = "AutoFarm: " .. (Core.Config.AutoFarmTarget and "ON" or "OFF") end)
	Btn("AutoPirate: OFF", 42, function(b) Core.Config.AutoPirate = not Core.Config.AutoPirate; b.Text = "AutoPirate: " .. (Core.Config.AutoPirate and "ON" or "OFF") end)
	Btn("AutoYama: OFF", 76, function(b) Core.Config.AutoYamaHop = not Core.Config.AutoYamaHop; b.Text = "AutoYama: " .. (Core.Config.AutoYamaHop and "ON" or "OFF") end)
	Btn("AutoTushita: OFF", 110, function(b) Core.Config.AutoTushitaHop = not Core.Config.AutoTushitaHop; b.Text = "AutoTushita: " .. (Core.Config.AutoTushitaHop and "ON" or "OFF") end)
	Btn("FastAttack: ON", 144, function(b) Core.Config.FastAttack = not Core.Config.FastAttack; b.Text = "FastAttack: " .. (Core.Config.FastAttack and "ON" or "OFF") end)
	Btn("Hop Now", 178, function() task.spawn(function() Modules.HopToServer(Core.Config.HopTarget, true) end) end)
end

CreateFallbackUI()

task.spawn(function()
	local okFetch, fluentSrc = pcall(function() return game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua") end)
	if not okFetch or type(fluentSrc) ~= "string" or #fluentSrc < 100 then return end
	local okLoad, Fluent = pcall(function() return loadstring(fluentSrc)() end)
	if not okLoad or type(Fluent) ~= "table" or not Fluent.CreateWindow then return end
	local okWin, win = pcall(function()
		return Fluent:CreateWindow({ Title = "tawxm", SubTitle = "Fluent", TabWidth = 105, Size = UDim2.fromOffset(440, 290), Acrylic = false, Theme = "Dark", MinimizeKey = Enum.KeyCode.LeftControl })
	end)
	if not okWin or not win then return end
	Core.State.FluentWindow = win
	local Tabs = {
		Status = win:AddTab({ Title = "Server Status" }),
		Hop = win:AddTab({ Title = "Auto Hop" }),
		Farm = win:AddTab({ Title = "Farm" }),
		Setting = win:AddTab({ Title = "Setting" }),
	}
	local MoonPara = Tabs.Status:AddParagraph({ Title = "Moon", Content = "0%" })
	local TimePara = Tabs.Status:AddParagraph({ Title = "Server Uptime", Content = "00:00:00" })
	local RaidPara = Tabs.Status:AddParagraph({ Title = "Raid Castle", Content = "None" })
	local CakePara = Tabs.Status:AddParagraph({ Title = "Cake Spawner", Content = "Unknown" })
	Core.State.UpdateServerStatusTab = function()
		local up = Modules.GetServerUptimeSec()
		local raid, c = Modules.IsRaidActive()
		pcall(function() MoonPara:SetDesc(Modules.GetMoonPercent() .. "%") end)
		pcall(function() TimePara:SetDesc(string.format("%02d:%02d:%02d", math.floor(up / 3600), math.floor((up % 3600) / 60), up % 60)) end)
		pcall(function() RaidPara:SetDesc(raid and ("Active: " .. c .. " mobs") or "No raid") end)
		pcall(function() CakePara:SetDesc(Modules.GetCakeSpawnerStatus()) end)
	end
	Tabs.Hop:AddDropdown("HopTarget", { Title = "Hop Target", Values = Core.HopTargets, Multi = false, Default = Core.Config.HopTarget, Callback = function(v) Core.Config.HopTarget = v; Core.SaveConfig() end })
	Core.State.UI_Toggles.AutoHop = Tabs.Hop:AddToggle("AutoHop", { Title = "Auto Hop", Default = Core.Config.AutoHop, Callback = function(v) Core.Config.AutoHop = v; Core.SaveConfig() end })
	Tabs.Hop:AddButton({ Title = "Hop Now", Callback = function() task.spawn(function() Modules.HopToServer(Core.Config.HopTarget, true) end) end })
	Core.State.UI_Toggles.AutoFarmTarget = Tabs.Farm:AddToggle("AutoFarmTarget", { Title = "Auto Farm Target", Default = Core.Config.AutoFarmTarget, Callback = function(v) Core.Config.AutoFarmTarget = v; Core.SaveConfig() end })
	Core.State.UI_Toggles.AutoPirate = Tabs.Farm:AddToggle("AutoPirate", { Title = "Auto Pirate", Default = Core.Config.AutoPirate, Callback = function(v) Core.Config.AutoPirate = v; Core.SaveConfig() end })
	Core.State.UI_Toggles.AutoBuyHakiColor = Tabs.Farm:AddToggle("AutoBuyHakiColor", { Title = "Auto Buy Haki Color", Default = Core.Config.AutoBuyHakiColor, Callback = function(v) Core.Config.AutoBuyHakiColor = v; Core.SaveConfig() end })
	Core.State.UI_Toggles.AutoYamaHop = Tabs.Farm:AddToggle("AutoYamaHop", { Title = "Auto Yama (Hop)", Default = Core.Config.AutoYamaHop, Callback = function(v) Core.Config.AutoYamaHop = v; Modules.ResetItemCache(); Core.SaveConfig() end })
	Core.State.UI_Toggles.AutoTushitaHop = Tabs.Farm:AddToggle("AutoTushitaHop", { Title = "Auto Tushita (Hop)", Default = Core.Config.AutoTushitaHop, Callback = function(v) Core.Config.AutoTushitaHop = v; Core.State.tushitaPortalEntered = false; Modules.ResetItemCache(); Core.SaveConfig() end })
	Core.State.UI_Toggles.AutoPullLever = Tabs.Farm:AddToggle("AutoPullLever", { Title = "Auto Pull Lever", Default = Core.Config.AutoPullLever, Callback = function(v) Core.Config.AutoPullLever = v; Core.SaveConfig() end })
	Tabs.Setting:AddToggle("AutoLoadScript", { Title = "Auto Load Script", Default = Core.Config.AutoLoadScript, Callback = function(v) Core.Config.AutoLoadScript = v; Core.SaveConfig(); Modules.SyncAutoLoadQueue() end })
	Tabs.Setting:AddInput("ScriptUrl", { Title = "Script URL", Default = Core.Config.ScriptUrl, Placeholder = "https://...", Finished = true, Callback = function(v) Core.Config.ScriptUrl = tostring(v or ""); Core.SaveConfig(); Modules.SyncAutoLoadQueue() end })
	Tabs.Setting:AddToggle("UseIslandPortals", { Title = "Use Island Portals", Default = Core.Config.UseIslandPortals, Callback = function(v) Core.Config.UseIslandPortals = v; Core.SaveConfig() end })
	Tabs.Setting:AddToggle("FastAttack", { Title = "Fast Attack", Default = Core.Config.FastAttack, Callback = function(v) Core.Config.FastAttack = v; Core.SaveConfig() end })
	Tabs.Setting:AddToggle("DoubleDamage", { Title = "Double Damage", Default = Core.Config.DoubleDamage, Callback = function(v) Core.Config.DoubleDamage = v; Core.SaveConfig() end })
	Tabs.Setting:AddDropdown("WeaponType", { Title = "Weapon", Values = { "Melee", "Sword", "Gun", "Fruit" }, Multi = false, Default = Core.Config.WeaponType, Callback = function(v) Core.Config.WeaponType = v; Core.SaveConfig() end })
	Tabs.Setting:AddSlider("GlideSpeed", { Title = "Glide Speed", Min = 60, Max = 250, Default = Core.Config.GlideSpeed, Rounding = 0, Callback = function(v) Core.Config.GlideSpeed = tonumber(v) or Core.Config.GlideSpeed; Core.SaveConfig() end })
	local fb = Core.GetGuiParent() and Core.GetGuiParent():FindFirstChild("TawxmFallbackUI")
	if fb then fb.Enabled = false end
end)

LocalPlayer.OnTeleport:Connect(function(state)
	if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
		Modules.SyncAutoLoadQueue()
	end
end)
LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.8)
	Combat.EnableArmamentHaki()
end)
TeleportService.TeleportInitFailed:Connect(function(who) if who == LocalPlayer and Core.State.hopInFlight then Modules.SkipFailedJobAndHop("Hop failed") end end)
GuiService.ErrorMessageChanged:Connect(function(msg) if Core.State.hopInFlight and type(msg) == "string" and msg ~= "" then Modules.SkipFailedJobAndHop("Hop error") end end)
UserInputService.InputBegan:Connect(function(input, gp)
	if not gp and input.KeyCode == Enum.KeyCode.LeftControl and Core.State.FluentWindow and Core.State.FluentWindow.Minimize then pcall(function() Core.State.FluentWindow:Minimize() end) end
end)

Modules.SyncAutoLoadQueue()

task.spawn(function()
	while true do
		task.wait(0.6)
		pcall(Core.State.UpdateServerStatusTab)
		pcall(Combat.EnableArmamentHaki)
		local now, targetName = os.clock(), Core.Config.HopTarget
		local isBoss, isEvent, isHaki = Core.BossTargets[targetName], Core.EventTargets[targetName], Core.HakiColorTargets[targetName]
		local seaMismatch = Core.Config.AutoHop and isBoss and Modules.CheckBossSeaMismatch(targetName, false) or false
		local _, isBossAlive = nil, false
		if not seaMismatch and isBoss then _, isBossAlive = Modules.FindLiveBoss(targetName) end
		local eventOk, eventLabel = false, nil
		if isEvent then eventOk, eventLabel = Modules.CheckEventOrNpcPresent(targetName) end
		Core.State.SetTopBarWorking(Core.Config.AutoHop or Core.State.hopInFlight)
		local hasTargetHere = (isBoss and isBossAlive) or (isEvent and eventOk) or isHaki
		if hasTargetHere or not Core.Config.AutoHop or seaMismatch then Core.State.checkMissingSince = nil elseif not Core.State.checkMissingSince then Core.State.checkMissingSince = now end
		if not seaMismatch then
			if now < Core.State.seaNoticeUntil and Core.State.seaNoticeText ~= "" then Core.State.SetTopBarText(Core.State.seaNoticeText)
			elseif Core.State.questStatusLabel then Core.State.SetTopBarText(Core.State.questStatusLabel)
			elseif Core.State.hopStatusOverride and now < Core.State.hopStatusUntil then Core.State.SetTopBarText(Core.State.hopStatusOverride)
			elseif Core.State.activeBuyLabel then Core.State.SetTopBarText(Core.State.activeBuyLabel)
			elseif isBoss and isBossAlive then Core.State.SetTopBarText("Fight Boss " .. targetName)
			elseif isEvent and eventOk then Core.State.SetTopBarText(eventLabel or targetName)
			elseif Core.Config.AutoHop and (isHaki or (Core.State.checkMissingSince and (now - Core.State.checkMissingSince) >= 5)) then
				if not Core.State.hopInFlight and not Core.State.hopAttemptedThisServer and now >= Core.State.noServerRetryAt and (now - Core.State.lastHopTry) >= Core.Config.HopDelay then
					Core.State.lastHopTry = now; task.spawn(function() Modules.HopToServer(targetName, false) end)
				end
			elseif Core.State.activeFightLabel then Core.State.SetTopBarText(Core.State.activeFightLabel)
			else Core.State.SetTopBarText("tawxm") end
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	Core.State.activeFightLabel, Core.State.questStatusLabel = nil, nil
	if Core.Config.AutoPullLever then
		if Core.GetCurrentSea() ~= "Sea 3" and Core.GetCurrentSea() ~= "Unknown Sea" then Modules.TravelToSea("Sea 3"); return end
		if Modules.StepExitCursedShipIfNeeded(dt) then return end
		Modules.StepAutoPullLever(dt)
	elseif Core.Config.AutoYamaHop then
		if Core.GetCurrentSea() ~= "Sea 3" and Core.GetCurrentSea() ~= "Unknown Sea" then Modules.TravelToSea("Sea 3"); return end
		if Modules.StepExitCursedShipIfNeeded(dt) then return end
		Modules.StepAutoYamaHop(dt)
	elseif Core.Config.AutoTushitaHop then
		if Core.GetCurrentSea() ~= "Sea 3" and Core.GetCurrentSea() ~= "Unknown Sea" then Modules.TravelToSea("Sea 3"); return end
		if Modules.StepExitCursedShipIfNeeded(dt) then return end
		Modules.StepAutoTushitaHop(dt)
	elseif Core.Config.AutoFarmTarget and Core.BossTargets[Core.Config.HopTarget] then
		if Modules.StepExitCursedShipIfNeeded(dt) then return end
		Combat.EnsureWeaponEquipped()
		local bossPart, alive = Modules.FindLiveBoss(Core.Config.HopTarget)
		if alive and Modules.IsModelAlive(bossPart) then Core.State.lockedBossPart = bossPart; Modules.StepFollowTarget(bossPart, "Fight Boss " .. Core.Config.HopTarget, dt)
		else Core.State.lockedBossPart = nil end
	elseif Core.Config.AutoPirate then
		if Modules.StepExitCursedShipIfNeeded(dt) then return end
		Combat.EnsureWeaponEquipped()
		local count, raidPart, raidName = Modules.GetCastleRaidStatus()
		if count > 0 and Modules.IsModelAlive(raidPart) then Modules.StepFollowTarget(raidPart, "Fight " .. (raidName or "Raid"), dt) end
	elseif Core.Config.AutoBuyHakiColor and Core.HakiColorTargets[Core.Config.HopTarget] then
		if Modules.StepExitCursedShipIfNeeded(dt) then return end
		Modules.StepAutoBuyHakiColor(dt)
	end
	pcall(Combat.AttackStep)
end)
