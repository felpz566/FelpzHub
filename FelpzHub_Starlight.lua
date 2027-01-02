--// Felpz Hub - Roblox (Delta / Xeno / Solara)
--// Menu proprio (sem libs externas). RightShift ou botao "FH" abre/fecha.

local genv = (getgenv and getgenv()) or _G
if genv.FH_Unload then pcall(genv.FH_Unload) end
genv.FH_NoQueue = nil

local cloneref = cloneref or function(i) return i end
local function svc(n) return cloneref(game:GetService(n)) end

local Players = svc("Players")
local RunService = svc("RunService")
local UIS = svc("UserInputService")
local Lighting = svc("Lighting")
local TeleportService = svc("TeleportService")
local HttpService = svc("HttpService")
local VirtualUser = svc("VirtualUser")
local CoreGui = svc("CoreGui")
local TeamsSvc = svc("Teams")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

local HAS_DRAWING = false
if Drawing and Drawing.new then
	HAS_DRAWING = pcall(function()
		local d = Drawing.new("Line")
		d:Remove()
	end)
end

local Unloaded = false
local conns = {}
local function track(c) conns[#conns + 1] = c return c end

local Errs = {}
local function guard(name, fn, ...)
	local ok, err = pcall(fn, ...)
	if ok then Errs[name] = nil else Errs[name] = tostring(err) end
end
local AimHeld = false
local AimToggled = false

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

------------------------------------------------------------------
-- SETTINGS
------------------------------------------------------------------
local S = {
	-- combate
	Aimbot = false, AimKey = (UIS.TouchEnabled and not UIS.KeyboardEnabled) and "Button" or "Right Click",
	AimMethod = "Camera", AimPart = "Head", AimSmooth = 4, AimPredict = 0,
	AimMaxDist = 1500, Sticky = true, WallCheck = false, TeamCheck = false, Bots = false,
	Silent = false, SilentChance = 100, SilentMethod = "All",
	SilentPart = "Head", SilentSmart = true, SilentClosest = false, SilentMaxDist = 2000,
	FovShow = true, FovRadius = 120, FovOrigin = "Center", FovThick = 1, FovSides = 48,
	FovFilled = false, FovAlpha = 0.9,
	FovColor = Color3.fromRGB(255, 255, 255), FovLockColor = Color3.fromRGB(255, 60, 60),
	FovLine = false, FovLineColor = Color3.fromRGB(255, 60, 60), FovLineThick = 1,
	Hitbox = false, HitboxPart = "HumanoidRootPart", HitboxSize = 8, HitboxTrans = 0.6,
	HitboxColor = Color3.fromRGB(255, 60, 60),
	Trigger = false, TriggerDelay = 0.1, TriggerRange = 1000,
	-- visual
	EspEnabled = false, EspTeamCheck = false, EspMaxDist = 2500,
	EspColor = Color3.fromRGB(255, 255, 255), EspRainbow = false, EspTextSize = 13,
	EspUnified = true, EspBoxColor = Color3.fromRGB(255, 255, 255), EspSkelColor = Color3.fromRGB(255, 255, 255),
	EspTracerColor = Color3.fromRGB(255, 255, 255), EspNameColor = Color3.fromRGB(255, 255, 255),
	EspDistColor = Color3.fromRGB(255, 255, 255), EspItemColor = Color3.fromRGB(255, 255, 255),
	HealthGradient = true, EspHealthColor = Color3.fromRGB(70, 255, 110),
	EspBox = true, EspBoxType = "Outline", EspFillAlpha = 0.25,
	EspTracer = false, EspTracerOrigin = "Bottom",
	EspHealth = true, EspHealthSide = "Left",
	EspSkeleton = false,
	EspName = true, EspNameMode = "DisplayName", EspNamePos = "Top",
	EspDist = true, EspDistPos = "Bottom",
	EspItemName = false, EspItemPos = "Bottom",
	EspItemIcon = false, EspIconSize = 28,
	EspChams = false, ChamsFill = Color3.fromRGB(255, 60, 60), ChamsOutline = Color3.fromRGB(255, 255, 255),
	ChamsFillT = 0.5, ChamsOutT = 0, ChamsVisOnly = false,
	DrawOffX = 0, DrawOffY = 0, DrawScaleX = 1, DrawScaleY = 1, CalCross = false,
	HideGameNames = true, RevealInvis = false,
	-- player
	Speed = false, SpeedMode = "WalkSpeed", SpeedValue = 50,
	Jump = false, JumpValue = 100,
	Noclip = false, InfJump = false, Fly = false, FlySpeed = 60,
	God = false, Spin = false, SpinSpeed = 20, Ghost = false,
	AimPriority = "Mira", WlAim = false, WlSilent = false, WlEsp = false,
	AntiVoid = false, AvDrop = 200, SvCrit = "Menos pessoas", SvMin = 0, Theme = "Escuro",
	Watermark = true, ArrayList = false, AccentCustom = Color3.fromRGB(110, 170, 255),
	IgnoreFF = true, SilentWall = true,
	MvRoleEsp = true, MvOpposite = false, MvMurdColor = Color3.fromRGB(255, 70, 70), MvSherColor = Color3.fromRGB(70, 140, 255),
	VisOnlyAim = false, VisOnlyEsp = false, FocusColor = Color3.fromRGB(255, 220, 60), KeyCard = true,
	-- misc
	AntiAFK = true, Fullbright = false, CamFov = false, CamFovValue = 90,
	MaxZoom = false, ClickTP = false,
	TimeLock = false, TimeValue = 14, GravityOn = false, GravityValue = 196,
	Xray = false, XrayAlpha = 0.6, SelPlayer = "", Spectate = false, FpsCap = 60, UiScale = 1,
	OptQuality = false, OptShadows = false, OptEffects = false, OptTextures = false, OptWater = false, OptMute = false,
	AutoQueue = true, GameAuto = true,
}

local PALETTE = {
	{ "White", Color3.fromRGB(255, 255, 255) }, { "Red", Color3.fromRGB(255, 60, 60) },
	{ "Green", Color3.fromRGB(70, 255, 110) }, { "Blue", Color3.fromRGB(70, 120, 255) },
	{ "Yellow", Color3.fromRGB(255, 230, 70) }, { "Cyan", Color3.fromRGB(70, 240, 255) },
	{ "Magenta", Color3.fromRGB(255, 70, 220) }, { "Orange", Color3.fromRGB(255, 150, 50) },
	{ "Purple", Color3.fromRGB(160, 90, 255) }, { "Pink", Color3.fromRGB(255, 130, 190) },
}

local notify = function() end
local NoteLog = { items = {} }

------------------------------------------------------------------
-- GUI ROOTS
------------------------------------------------------------------
local function guiParent()
	if gethui then
		local ok, h = pcall(gethui)
		if ok and h then return h end
	end
	local ok = pcall(function() local _ = CoreGui.Name end)
	if ok then return CoreGui end
	return LocalPlayer:WaitForChild("PlayerGui")
end
local ROOT = guiParent()

------------------------------------------------------------------
-- KEY SYSTEM
------------------------------------------------------------------
local KeyCheck, KeyInfo = nil, nil
do
	local KEY_URL = "https://key-manager-fawn.vercel.app/api/keys/validate"
	local KEY_FILE = "FelpzHub_key.txt"
	local req = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)
	local MSG = {
		invalid_key = "Key invalida",
		expired = "Key expirada",
		revoked = "Key revogada",
		wrong_product = "Key de outro produto",
		user_limit_reached = "Limite de usuarios dessa key atingido",
		missing_device_id = "Falha ao identificar o dispositivo",
	}

	local function validate(k)
		if not req then return false, "Executor sem suporte a request" end
		local ok, res = pcall(req, {
			Url = KEY_URL, Method = "POST", Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode({ key = k, deviceId = tostring(LocalPlayer.UserId) }),
		})
		if not ok or type(res) ~= "table" or not res.Body then return false, "Sem conexao com o servidor" end
		local ok2, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
		if not ok2 or type(data) ~= "table" then return false, "Resposta invalida do servidor" end
		if data.valid == true then return true, data end
		return false, MSG[data.code] or tostring(data.error or data.code or "Key invalida"), data.code
	end

	local key, info, good = nil, nil, false
	if readfile and isfile then
		local ok, v = pcall(function()
			if isfile(KEY_FILE) then return readfile(KEY_FILE) end
		end)
		if ok and type(v) == "string" then key = (v:gsub("%s+", "")) end
	end
	if key and key ~= "" then
		local ok, r = validate(key)
		if ok then good, info = true, r end
	end

	if not good then
		local gui = make("ScreenGui", { Name = "FH_Key", ResetOnSpawn = false, DisplayOrder = 200, IgnoreGuiInset = true }, ROOT)
		local card = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(330, 214),
			BackgroundColor3 = Color3.fromRGB(17, 17, 18), BorderSizePixel = 0,
		}, gui)
		make("UICorner", { CornerRadius = UDim.new(0, 12) }, card)
		make("UIStroke", { Color = Color3.fromRGB(42, 42, 46), Thickness = 1 }, card)
		make("TextLabel", {
			Position = UDim2.fromOffset(18, 14), Size = UDim2.new(1, -36, 0, 24), BackgroundTransparency = 1, Text = "Felpz Hub",
			TextColor3 = Color3.fromRGB(238, 238, 240), Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
		}, card)
		make("TextLabel", {
			Position = UDim2.fromOffset(18, 40), Size = UDim2.new(1, -36, 0, 18), BackgroundTransparency = 1,
			Text = "Digite sua key para acessar as funcoes", TextColor3 = Color3.fromRGB(130, 130, 138),
			Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
		}, card)
		local box = make("TextBox", {
			Position = UDim2.fromOffset(18, 70), Size = UDim2.new(1, -36, 0, 36), BackgroundColor3 = Color3.fromRGB(28, 28, 31),
			Text = "", PlaceholderText = "flp-xxxxxx-xxxxxx-xxxxxx", PlaceholderColor3 = Color3.fromRGB(110, 110, 118),
			TextColor3 = Color3.fromRGB(238, 238, 240), Font = Enum.Font.GothamMedium, TextSize = 13, ClearTextOnFocus = false,
			BorderSizePixel = 0,
		}, card)
		make("UICorner", { CornerRadius = UDim.new(0, 8) }, box)
		make("UIStroke", { Color = Color3.fromRGB(42, 42, 46), Thickness = 1 }, box)
		make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, box)
		local status = make("TextLabel", {
			Position = UDim2.fromOffset(18, 112), Size = UDim2.new(1, -36, 0, 20), BackgroundTransparency = 1, Text = "",
			TextColor3 = Color3.fromRGB(130, 130, 138), Font = Enum.Font.GothamMedium, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, card)
		local ok1 = make("TextButton", {
			Position = UDim2.fromOffset(18, 146), Size = UDim2.new(0.6, -22, 0, 40), BackgroundColor3 = Color3.fromRGB(240, 240, 242),
			Text = "Validar", TextColor3 = Color3.fromRGB(18, 18, 20), Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0,
		}, card)
		make("UICorner", { CornerRadius = UDim.new(0, 8) }, ok1)
		local exit = make("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 146), Size = UDim2.new(0.4, -22, 0, 40),
			BackgroundColor3 = Color3.fromRGB(28, 28, 31), Text = "Sair", TextColor3 = Color3.fromRGB(238, 238, 240),
			Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0,
		}, card)
		make("UICorner", { CornerRadius = UDim.new(0, 8) }, exit)
		make("UIStroke", { Color = Color3.fromRGB(42, 42, 46), Thickness = 1 }, exit)

		local done, busy = nil, false
		local function try()
			if busy then return end
			local k = (box.Text:gsub("%s+", ""))
			if k == "" then
				status.TextColor3 = Color3.fromRGB(255, 130, 130)
				status.Text = "Digite sua key"
				return
			end
			busy = true
			status.TextColor3 = Color3.fromRGB(130, 130, 138)
			status.Text = "Validando..."
			local ok, r = validate(k)
			busy = false
			if ok then
				key, info = k, r
				if writefile then pcall(writefile, KEY_FILE, k) end
				status.TextColor3 = Color3.fromRGB(110, 230, 150)
				status.Text = "Key valida"
				done = "ok"
			else
				status.TextColor3 = Color3.fromRGB(255, 130, 130)
				status.Text = tostring(r)
			end
		end
		ok1.MouseButton1Click:Connect(try)
		box.FocusLost:Connect(function(enter)
			if enter then try() end
		end)
		exit.MouseButton1Click:Connect(function() done = "exit" end)
		repeat task.wait(0.1) until done
		task.wait(0.15)
		gui:Destroy()
		if done ~= "ok" then return end
	end

	KeyInfo = info
	KeyCheck = function() return validate(key) end
end
local espGui = make("ScreenGui", { Name = "FH_ESP", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10 }, ROOT)
local mainGui = make("ScreenGui", { Name = "FH_Main", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, ROOT)
local chamFolder = make("Folder", { Name = "FH_Chams" }, ROOT)

------------------------------------------------------------------
-- HELPERS
------------------------------------------------------------------
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function getChar()
	local c = LocalPlayer.Character
	if not c then return nil end
	return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart")
end

local WL = {}

local function hasFF(char)
	return char:FindFirstChildOfClass("ForceField") ~= nil
end

local function isRendered(char)
	for _, p in ipairs(char:GetChildren()) do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			local eff = 1 - (1 - p.Transparency) * (1 - p.LocalTransparencyModifier)
			if eff < 0.9 then return true end
		end
	end
	return false
end

local function isTeammate(plr)
	if plr.IsBot then
		-- alguns jogos marcam o time do bot por atributo
		local mine = LocalPlayer.Team
		if not mine then return false end
		local t = plr.Character:GetAttribute("Team") or plr.Character:GetAttribute("TeamName")
		return t ~= nil and (t == mine or t == mine.Name)
	end
	if LocalPlayer.Team == nil or plr.Team ~= LocalPlayer.Team then return false end
	return #TeamsSvc:GetTeams() > 1
end

local function espColor()
	if S.EspRainbow then return Color3.fromHSV((tick() % 5) / 5, 1, 1) end
	return S.EspColor
end

local function ec(key)
	if S.EspRainbow then return Color3.fromHSV((tick() % 5) / 5, 1, 1) end
	if S.EspUnified then return S.EspColor end
	return S[key]
end

local function fovOrigin()
	if S.FovOrigin == "Mouse" then return UIS:GetMouseLocation() end
	local vp = Camera.ViewportSize
	return Vector2.new(vp.X / 2, vp.Y / 2)
end

local function viewCenter()
	local vp = Camera.ViewportSize
	return Vector2.new(vp.X / 2, vp.Y / 2)
end

local function httpGet(url)
	if request then
		local r = request({ Url = url, Method = "GET" })
		return r and r.Body
	end
	return game:HttpGet(url)
end

------------------------------------------------------------------
-- BOTS / NPCs: viram "jogadores falsos" usados por ESP, aim, hitbox...
------------------------------------------------------------------
local Bots = { hums = {}, objs = setmetatable({}, { __mode = "k" }), list = {}, nextList = 0, nextScan = 0, on = false }

local function noChild() return nil end

function Bots.refresh()
	if not S.Bots then
		if Bots.on then
			Bots.on = false
			Bots.hums, Bots.list = {}, {}
			if Bots.conn then Bots.conn:Disconnect() Bots.conn = nil end
		end
		return
	end
	local now = tick()
	if not Bots.on then
		Bots.on, Bots.nextScan, Bots.nextList = true, 0, 0
		Bots.conn = track(workspace.DescendantAdded:Connect(function(d)
			if d:IsA("Humanoid") then Bots.hums[d] = true end
		end))
	end
	if now < Bots.nextList then return end
	Bots.nextList = now + 0.25
	-- varredura completa de vez em quando, por garantia
	if now >= Bots.nextScan then
		Bots.nextScan = now + 8
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("Humanoid") then Bots.hums[d] = true end
		end
	end
	local names, chars = {}, {}
	for _, p in ipairs(Players:GetPlayers()) do
		names[p.Name] = true
		if p.Character then chars[p.Character] = true end
	end
	local list = {}
	for hum in pairs(Bots.hums) do
		local m = hum.Parent
		if not (m and hum:IsDescendantOf(workspace)) then
			Bots.hums[hum] = nil
		elseif m:IsA("Model") and not chars[m] and not names[m.Name]
			and (m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart")) then
			local o = Bots.objs[m]
			if not o then
				o = { IsBot = true, Character = m, Name = m.Name, DisplayName = m.Name, FindFirstChildOfClass = noChild }
				Bots.objs[m] = o
			end
			list[#list + 1] = o
		end
	end
	Bots.list = list
end

-- jogadores reais + bots (quando ligado)
function Bots.targets()
	local players = Players:GetPlayers()
	Bots.refresh()
	if not S.Bots then return players end
	local all = {}
	for _, p in ipairs(players) do all[#all + 1] = p end
	for _, b in ipairs(Bots.list) do all[#all + 1] = b end
	return all
end

-- bot dono da peca atingida (trigger bot)
function Bots.of(inst)
	if not S.Bots then return nil end
	Bots.refresh()
	for _, b in ipairs(Bots.list) do
		if inst:IsDescendantOf(b.Character) then return b end
	end
	return nil
end

function Bots.root(char)
	return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChild("Torso")
		or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head")
end

------------------------------------------------------------------
-- TARGETING (aimbot / silent / fov line compartilham o MESMO alvo)
------------------------------------------------------------------
local Target = nil -- { Player, Part, Screen }
local STarget = nil -- alvo do Silent / snap line
local FocusPlr = nil -- jogador em foco (brilho do ESP)
local ExtraSkip, ExtraColor = nil, nil -- ganchos dos modulos de jogo
local PART_LIST = { "Head", "UpperTorso", "Torso", "HumanoidRootPart", "LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg" }

local function partNames()
	local m = S.AimPart
	if m == "Head" then return { "Head" }
	elseif m == "Torso" then return { "UpperTorso", "Torso" }
	elseif m == "Root" then return { "HumanoidRootPart" }
	end
	return PART_LIST
end

local function canSee(part, char)
	local origin = Camera.CFrame.Position
	local ignore = { char }
	if LocalPlayer.Character then ignore[2] = LocalPlayer.Character end
	rayParams.FilterDescendantsInstances = ignore
	return workspace:Raycast(origin, part.Position - origin, rayParams) == nil
end

local function screenOf(part)
	local sp = Camera:WorldToViewportPoint(part.Position)
	if sp.Z <= 0 then return nil end
	return Vector2.new(sp.X, sp.Y)
end

local function prioScore(sd, dist, hum)
	local p = S.AimPriority
	if p == "Distancia" then return dist + sd * 0.001 end
	if p == "Vida baixa" then return hum.Health + sd * 0.001 end
	if p == "Vida alta" then return -hum.Health + sd * 0.001 end
	return sd
end

local function findTarget(center)
	local best, bestSc = nil, math.huge
	local camPos = Camera.CFrame.Position
	for _, plr in ipairs(Bots.targets()) do
		if plr ~= LocalPlayer and not (S.TeamCheck and isTeammate(plr)) and not (S.WlAim and WL[plr.Name]) and not (ExtraSkip and ExtraSkip(plr)) then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and Bots.root(char)
			if hum and hrp and hum.Health > 0 and (not S.VisOnlyAim or isRendered(char)) and not (S.IgnoreFF and hasFF(char)) then
				local dist = (hrp.Position - camPos).Magnitude
				if dist <= S.AimMaxDist then
					for _, n in ipairs(partNames()) do
						local part = char:FindFirstChild(n)
						if part then
							local s2 = screenOf(part)
							if s2 then
								local d = (s2 - center).Magnitude
								if d <= S.FovRadius then
									local sc = prioScore(d, dist, hum)
									if sc < bestSc and (not S.WallCheck or canSee(part, char)) then
										bestSc = sc
										best = { Player = plr, Part = part, Screen = s2 }
									end
								end
							end
						end
					end
				end
			end
		end
	end
	return best
end

local function stillValid(t, center)
	local char = t.Player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hum and hum.Health > 0 and t.Part and t.Part.Parent) then return false end
	if S.VisOnlyAim and not isRendered(char) then return false end
	if S.IgnoreFF and hasFF(char) then return false end
	local s2 = screenOf(t.Part)
	if not s2 or (s2 - center).Magnitude > S.FovRadius * 1.25 then return false end
	if S.WallCheck and not canSee(t.Part, char) then return false end
	t.Screen = s2
	return true
end

local SILENT_ORDER = {
	"Head", "UpperTorso", "Torso", "HumanoidRootPart", "LowerTorso",
	"LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg",
	"Left Arm", "Right Arm", "Left Leg", "Right Leg",
}

local function silentPartList()
	local first
	if S.SilentPart == "Torso" then first = { "UpperTorso", "Torso" }
	elseif S.SilentPart == "Root" then first = { "HumanoidRootPart" }
	else first = { "Head" } end
	local list = {}
	for _, n in ipairs(first) do list[#list + 1] = n end
	for _, n in ipairs(SILENT_ORDER) do
		local dup = false
		for _, f in ipairs(first) do
			if f == n then dup = true end
		end
		if not dup then list[#list + 1] = n end
	end
	return list
end

local function findSilentTarget(center)
	local cands = {}
	local camPos = Camera.CFrame.Position
	for _, plr in ipairs(Bots.targets()) do
		if plr ~= LocalPlayer and not (S.TeamCheck and isTeammate(plr)) and not (S.WlSilent and WL[plr.Name]) and not (ExtraSkip and ExtraSkip(plr)) then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and Bots.root(char)
			if hum and hrp and hum.Health > 0 and (not S.VisOnlyAim or isRendered(char)) and not (S.IgnoreFF and hasFF(char)) then
				local dist = (hrp.Position - camPos).Magnitude
				if dist <= S.SilentMaxDist then
					local ref = char:FindFirstChild("Head") or hrp
					local s2 = screenOf(ref)
					if s2 then
						local sd = (s2 - center).Magnitude
						if sd <= S.FovRadius then
							cands[#cands + 1] = { plr = plr, char = char, dist = dist, sd = sd, ref2 = s2, sc = S.SilentClosest and dist or prioScore(sd, dist, hum) }
						end
					end
				end
			end
		end
	end
	if #cands == 0 then return nil end
	table.sort(cands, function(a, b) return a.sc < b.sc end)
	local list = silentPartList()
	for _, c in ipairs(cands) do
		local pick = nil
		for _, n in ipairs(list) do
			local part = c.char:FindFirstChild(n)
			if part and part:IsA("BasePart") then
				if not (S.SilentSmart or S.SilentWall) or canSee(part, c.char) then
					pick = part
					break
				end
				if not S.SilentSmart then break end
			end
		end
		if pick then
			return { Player = c.plr, Part = pick, Screen = screenOf(pick) or c.ref2 }
		end
	end
	return nil
end

local function aimActive()
	if not S.Aimbot then return false end
	local k = S.AimKey
	if k == "Always" then return true end
	if k == "Button" then return AimHeld end
	if k == "Button Toggle" then return AimToggled end
	if k == "Right Click" then return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end
	if k == "Left Click" then return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) end
	return false
end

------------------------------------------------------------------
-- SILENT AIM (hookmetamethod: __namecall + __index)
------------------------------------------------------------------
local hooked = { Namecall = false, Index = false }
local function methodOn(name) return S.SilentMethod == "All" or S.SilentMethod == name end

local function shouldRedirect()
	if Unloaded or not S.Silent then return false end
	local t = STarget
	if not (t and t.Part and t.Part.Parent) then return false end
	if math.random(1, 100) > S.SilentChance then return false end
	return not checkcaller()
end

local function ensureHooks()
	if not (hookmetamethod and getnamecallmethod and checkcaller) then
		notify("Executor sem hookmetamethod: Silent Aim indisponivel")
		return false
	end
	local nc = newcclosure or function(f) return f end
	if not hooked.Namecall then
		local ok = pcall(function()
			local old
			old = hookmetamethod(game, "__namecall", nc(function(self, ...)
				local method = getnamecallmethod()
				if Unloaded or not S.Silent or not STarget then return old(self, ...) end
				if method == "Raycast" and self == workspace and methodOn("Raycast") then
					if shouldRedirect() then
						local a = table.pack(...)
						local o, d = a[1], a[2]
						if typeof(o) == "Vector3" and typeof(d) == "Vector3" and (o - Camera.CFrame.Position).Magnitude < 30 then
							a[2] = (STarget.Part.Position - o).Unit * d.Magnitude
							return old(self, table.unpack(a, 1, a.n))
						end
					end
				elseif (method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay" or method == "findPartOnRay" or method == "FindPartOnRayWithWhitelist")
					and self == workspace and methodOn("Raycast") then
					if shouldRedirect() then
						local a = table.pack(...)
						local ray = a[1]
						if typeof(ray) == "Ray" then
							a[1] = Ray.new(ray.Origin, (STarget.Part.Position - ray.Origin).Unit * ray.Direction.Magnitude)
							return old(self, table.unpack(a, 1, a.n))
						end
					end
				elseif (method == "ViewportPointToRay" or method == "ScreenPointToRay") and self == Camera and methodOn("Camera") then
					if shouldRedirect() then
						local origin = Camera.CFrame.Position
						return Ray.new(origin, (STarget.Part.Position - origin).Unit)
					end
				end
				return old(self, ...)
			end))
		end)
		hooked.Namecall = ok
	end
	if not hooked.Index then
		local ok = pcall(function()
			local old
			old = hookmetamethod(game, "__index", nc(function(self, key)
				if self == Mouse and (key == "Hit" or key == "Target") and S.Silent and STarget and methodOn("Mouse") then
					if shouldRedirect() then
						if key == "Hit" then return CFrame.new(STarget.Part.Position) end
						return STarget.Part
					end
				end
				return old(self, key)
			end))
		end)
		hooked.Index = ok
	end
	if not (hooked.Namecall or hooked.Index) then
		notify("Falha ao instalar hooks do Silent Aim")
		return false
	end
	return true
end

------------------------------------------------------------------
-- DRAWING OBJECTS (FOV / ESP)
------------------------------------------------------------------
local function newDraw(class, props)
	local d = Drawing.new(class)
	for k, v in pairs(props) do
		pcall(function() d[k] = v end)
	end
	return d
end

local FovCircle, FovLineObj, CalH, CalV
if HAS_DRAWING then
	CalH = newDraw("Line", { Visible = false, ZIndex = 9, Thickness = 1.5, Color = Color3.fromRGB(255, 60, 255) })
	CalV = newDraw("Line", { Visible = false, ZIndex = 9, Thickness = 1.5, Color = Color3.fromRGB(255, 60, 255) })
	FovCircle = newDraw("Circle", { Visible = false, ZIndex = 5 })
	FovLineObj = newDraw("Line", { Visible = false, ZIndex = 5 })
end

local ESP = {}
local R15 = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}

-- View: calibracao (Drawing = viewport * escala + offset) e leitura dos personagens
local View = { inset = Vector2.new(0, 0), revealed = {}, FILE = "FelpzHub_calib.txt" }

function View.draw(v)
	return Vector2.new(v.X * S.DrawScaleX + S.DrawOffX, v.Y * S.DrawScaleY + S.DrawOffY)
end

function View.undraw(d)
	return Vector2.new((d.X - S.DrawOffX) / S.DrawScaleX, (d.Y - S.DrawOffY) / S.DrawScaleY)
end

function View.scale()
	return (S.DrawScaleX + S.DrawScaleY) / 2
end

function View.set(x, y, sx, sy)
	S.DrawOffX = math.clamp(math.floor(x * 10 + 0.5) / 10, -3000, 3000)
	S.DrawOffY = math.clamp(math.floor(y * 10 + 0.5) / 10, -3000, 3000)
	S.DrawScaleX = math.clamp(math.floor(sx * 1000 + 0.5) / 1000, 0.4, 2.5)
	S.DrawScaleY = math.clamp(math.floor(sy * 1000 + 0.5) / 1000, 0.4, 2.5)
	if writefile then
		pcall(writefile, View.FILE, table.concat({ S.DrawOffX, S.DrawOffY, S.DrawScaleX, S.DrawScaleY }, ";"))
	end
end

function View.load()
	if not (readfile and isfile) then return end
	pcall(function()
		if not isfile(View.FILE) then return end
		local n = {}
		for part in string.gmatch(readfile(View.FILE), "[^;]+") do n[#n + 1] = tonumber(part) end
		if #n == 4 then View.set(n[1], n[2], n[3], n[4]) end
	end)
end
View.load()

-- diferenca entre coordenada da viewport e coordenada de toque/GUI
function View.refresh()
	pcall(function()
		local point = Camera.CFrame.Position + Camera.CFrame.LookVector * 10
		local d = Camera:WorldToViewportPoint(point) - Camera:WorldToScreenPoint(point)
		View.inset = Vector2.new(d.X, d.Y)
	end)
end

function View.gui(v)
	local origin = espGui.AbsolutePosition
	return UDim2.fromOffset(v.X - View.inset.X - origin.X, v.Y - View.inset.Y - origin.Y)
end

function View.rootOf(char)
	return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChild("Torso")
		or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head") or char:FindFirstChildWhichIsA("BasePart")
end

function View.charOf(plr)
	local char = plr.Character
	if plr.IsBot or (char and View.rootOf(char)) then return char end
	-- alguns jogos usam um modelo proprio no workspace em vez do Character
	local alt = workspace:FindFirstChild(plr.Name)
	if alt and alt:IsA("Model") and alt:FindFirstChild("Head") then return alt end
	return char
end

-- retorna o motivo de nao desenhar, ou nil + dados do alvo
function View.status(plr)
	local char = View.charOf(plr)
	if not char then return "sem personagem" end
	local root = View.rootOf(char)
	if not root then return "personagem sem partes (longe demais / nao carregou)" end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health <= 0 then return "morto (vida 0)" end
	if S.EspTeamCheck and isTeammate(plr) then return "mesmo time (Team Check)" end
	if S.WlEsp and WL[plr.Name] then return "na whitelist" end
	if S.VisOnlyEsp and not isRendered(char) then return "invisivel (Somente visiveis ligado)" end
	local dist = (root.Position - Camera.CFrame.Position).Magnitude
	if dist > S.EspMaxDist then return "alem da Max Distance" end
	return nil, char, root, hum, dist
end

View.BODY = {
	"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "UpperTorso", "LowerTorso",
	"LeftHand", "RightHand", "LeftLowerArm", "RightLowerArm", "LeftFoot", "RightFoot",
}

-- retangulo na viewport que envolve o corpo (nil se nao der pra calcular)
function View.bounds(char)
	local cam = Camera.CFrame
	local right, up = cam.RightVector, cam.UpVector
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	local core = false
	for _, name in ipairs(View.BODY) do
		local part = char:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			local size = part.Size
			-- limite de 2.5 ignora o tamanho aumentado pelo Hitbox Expander
			local hx, hy, hz = math.min(size.X, 2.5) / 2, math.min(size.Y, 2.5) / 2, math.min(size.Z, 2.5) / 2
			if name == "Head" then hx, hy, hz = 0.65, 0.65, 0.65 end
			local cf = part.CFrame
			local a, b, c = cf.RightVector * hx, cf.UpVector * hy, cf.LookVector * hz
			local ex = math.abs(a:Dot(right)) + math.abs(b:Dot(right)) + math.abs(c:Dot(right))
			local ey = math.abs(a:Dot(up)) + math.abs(b:Dot(up)) + math.abs(c:Dot(up))
			local p1 = Camera:WorldToViewportPoint(cf.Position - right * ex + up * ey)
			local p2 = Camera:WorldToViewportPoint(cf.Position + right * ex - up * ey)
			if p1.Z > 0 and p2.Z > 0 then
				minX, minY = math.min(minX, p1.X, p2.X), math.min(minY, p1.Y, p2.Y)
				maxX, maxY = math.max(maxX, p1.X, p2.X), math.max(maxY, p1.Y, p2.Y)
				if name == "Head" or name == "Torso" or name == "UpperTorso" then core = true end
			end
		end
	end
	if not core then return nil end
	return minX, minY, maxX, maxY
end

-- segmentos do esqueleto em coordenadas do mundo
function View.bones(char)
	local out = {}
	local function add(a, b) out[#out + 1] = { a, b } end
	local torso = char:FindFirstChild("Torso")
	if not torso then
		for _, pair in ipairs(R15) do
			local a, b = char:FindFirstChild(pair[1]), char:FindFirstChild(pair[2])
			if a and b then add(a.Position, b.Position) end
		end
		return out
	end
	-- R6: usa as juntas em vez do centro das partes
	local leg = char:FindFirstChild("Left Leg") or char:FindFirstChild("Right Leg")
	local k = leg and math.min(leg.Size.Y, 2.5) / 2 or 1
	local neck = torso.CFrame * Vector3.new(0, k, 0)
	local pelvis = torso.CFrame * Vector3.new(0, -k, 0)
	local head = char:FindFirstChild("Head")
	if head then add(head.Position, neck) end
	add(neck, pelvis)
	for _, name in ipairs({ "Left Arm", "Right Arm" }) do
		local arm = char:FindFirstChild(name)
		if arm then
			local shoulder = arm.CFrame * Vector3.new(0, k / 2, 0)
			add(neck, shoulder)
			add(shoulder, arm.CFrame * Vector3.new(0, -k, 0))
		end
	end
	for _, name in ipairs({ "Left Leg", "Right Leg" }) do
		local part = char:FindFirstChild(name)
		if part then
			local hip = part.CFrame * Vector3.new(0, k, 0)
			add(pelvis, hip)
			add(hip, part.CFrame * Vector3.new(0, -k, 0))
		end
	end
	return out
end

-- esconde o nome que o proprio jogo desenha (evita nome duplicado)
function View.hideTags(o, plr, char, hum)
	o.Tags = o.Tags or {}
	if hum then
		if o.Tags[hum] == nil then o.Tags[hum] = hum.DisplayDistanceType end
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	if o.TagChar == char and tick() < (o.TagScan or 0) then return end
	o.TagChar, o.TagScan = char, tick() + 1
	for _, gui in ipairs(char:GetDescendants()) do
		if gui:IsA("BillboardGui") and gui.Enabled then
			for _, lbl in ipairs(gui:GetDescendants()) do
				if lbl:IsA("TextLabel") and (string.find(lbl.Text, plr.Name, 1, true) or string.find(lbl.Text, plr.DisplayName, 1, true)) then
					o.Tags[gui] = true
					gui.Enabled = false
					break
				end
			end
		end
	end
end

function View.showTags(o)
	if not o.Tags then return end
	for inst, old in pairs(o.Tags) do
		pcall(function()
			if inst:IsA("Humanoid") then inst.DisplayDistanceType = old else inst.Enabled = true end
		end)
	end
	o.Tags, o.TagChar = nil, nil
end

-- deixa jogadores invisiveis semi-transparentes so na sua tela
function View.reveal(char)
	for _, part in ipairs(char:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			local saved = View.revealed[part]
			if saved and part.Transparency ~= saved.set then
				View.revealed[part], saved = nil, nil
			end
			local t, m = part.Transparency, part.LocalTransparencyModifier
			if 1 - (1 - t) * (1 - m) >= 0.95 then
				if not saved then View.revealed[part] = { t = t, m = m, set = math.min(t, 0.6) } end
				part.Transparency = math.min(t, 0.6)
				part.LocalTransparencyModifier = 0
			end
		end
	end
end

function View.unreveal()
	for part, saved in pairs(View.revealed) do
		pcall(function()
			if part.Transparency == saved.set then
				part.Transparency = saved.t
				part.LocalTransparencyModifier = saved.m
			end
		end)
	end
	View.revealed = {}
end

local function createESP(plr)
	local o = { All = {} }
	local function add(class, props)
		local d = newDraw(class, props)
		o.All[#o.All + 1] = d
		return d
	end
	o.BoxOut = add("Square", { Thickness = 3, Filled = false, Color = Color3.new(0, 0, 0), ZIndex = 1 })
	o.Box = add("Square", { Thickness = 1, Filled = false, ZIndex = 2 })
	o.Fill = add("Square", { Filled = true, ZIndex = 0 })
	o.Corners = {}
	for i = 1, 8 do o.Corners[i] = add("Line", { Thickness = 2, ZIndex = 2 }) end
	o.Tracer = add("Line", { Thickness = 1, ZIndex = 2 })
	o.HpBG = add("Square", { Filled = true, Color = Color3.new(0, 0, 0), Transparency = 0.6, ZIndex = 1 })
	o.Hp = add("Square", { Filled = true, ZIndex = 2 })
	o.Name = add("Text", { Center = true, Outline = true, Font = 2, ZIndex = 3 })
	o.Dist = add("Text", { Center = true, Outline = true, Font = 2, ZIndex = 3 })
	o.Item = add("Text", { Center = true, Outline = true, Font = 2, ZIndex = 3 })
	o.Skel = {}
	for i = 1, 14 do o.Skel[i] = add("Line", { Thickness = 1, ZIndex = 2 }) end
	o.Icon = make("ImageLabel", {
		BackgroundTransparency = 1, Visible = false, ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(28, 28),
	}, espGui)
	o.VP = make("ViewportFrame", {
		BackgroundTransparency = 1, Visible = false, Size = UDim2.fromOffset(28, 28),
		Ambient = Color3.fromRGB(190, 190, 190), LightColor = Color3.new(1, 1, 1),
	}, espGui)
	o.VPCam = make("Camera", {}, o.VP)
	o.VP.CurrentCamera = o.VPCam
	ESP[plr] = o
	return o
end

local function hide2D(o)
	for _, d in ipairs(o.All) do d.Visible = false end
	o.Icon.Visible = false
	o.VP.Visible = false
end

local function destroyESP(plr)
	local o = ESP[plr]
	if not o then return end
	View.showTags(o)
	for _, d in ipairs(o.All) do pcall(function() d:Remove() end) end
	pcall(function() o.Icon:Destroy() end)
	pcall(function() o.VP:Destroy() end)
	if o.Highlight then pcall(function() o.Highlight:Destroy() end) end
	ESP[plr] = nil
end

local function setLine(l, a, b, color, thick)
	l.From = a
	l.To = b
	l.Color = color
	if thick then l.Thickness = thick end
	l.Visible = true
end

local function buildToolView(o, tool)
	if o.VPModel then
		pcall(function() o.VPModel:Destroy() end)
		o.VPModel = nil
	end
	local model = Instance.new("Model")
	local count = 0
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("BasePart") and count < 14 then
			local ok, cl = pcall(function() return d:Clone() end)
			if ok and cl then
				for _, ch in ipairs(cl:GetDescendants()) do
					if ch:IsA("LuaSourceContainer") or ch:IsA("Sound") or ch:IsA("JointInstance") or ch:IsA("Constraint") then
						pcall(function() ch:Destroy() end)
					end
				end
				cl.Anchored = true
				cl.CanCollide = false
				cl.Parent = model
				count = count + 1
			end
		end
	end
	if count == 0 then
		model:Destroy()
		return false
	end
	model.Parent = o.VP
	local cf, size = model:GetBoundingBox()
	local handle = tool:FindFirstChild("Handle")
	local right = (handle and handle:IsA("BasePart")) and handle.CFrame.RightVector or Vector3.new(1, 0, 0)
	local dist = math.max(size.X, size.Y, size.Z, 0.5) * 1.7
	o.VPCam.FieldOfView = 40
	o.VPCam.CFrame = CFrame.lookAt(cf.Position + right * dist + Vector3.new(0, dist * 0.15, 0), cf.Position)
	o.VPModel = model
	return true
end

local function renderESP(plr, o)
	local why, char, hrp, hum, dist = View.status(plr)
	local active = S.EspEnabled and not why

	local focus = (active and plr == FocusPlr) and true or false
	local pulse = 0.5 + 0.5 * math.sin(tick() * 6)

	-- chams (funciona mesmo fora da tela)
	if active and (S.EspChams or focus) then
		local h = o.Highlight
		if not h or h.Parent ~= char then
			if h then pcall(function() h:Destroy() end) end
			h = Instance.new("Highlight")
			h.Parent = char
			o.Highlight = h
		end
		h.Adornee = char
		if focus then
			h.FillColor = S.FocusColor
			h.OutlineColor = S.FocusColor:Lerp(Color3.new(1, 1, 1), 0.4)
			h.FillTransparency = 0.35 + 0.3 * pulse
			h.OutlineTransparency = 0
		else
			h.FillColor = S.ChamsFill
			h.OutlineColor = S.ChamsOutline
			h.FillTransparency = S.ChamsFillT
			h.OutlineTransparency = S.ChamsOutT
		end
		h.DepthMode = S.ChamsVisOnly and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
		h.Enabled = true
	elseif o.Highlight then
		pcall(function() o.Highlight.Enabled = false end)
	end

	if active and S.EspName and S.HideGameNames then
		View.hideTags(o, plr, char, hum)
	else
		View.showTags(o)
	end
	if not active then hide2D(o) return end

	local minX, minY, maxX, maxY = View.bounds(char)
	if not minX then
		local top = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2.8, 0))
		local bot = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.2, 0))
		if top.Z <= 0 or bot.Z <= 0 then hide2D(o) return end
		local tall = math.max(bot.Y - top.Y, 4)
		minX, maxX = top.X - tall * 0.3, top.X + tall * 0.3
		minY, maxY = top.Y, bot.Y
	end

	local color = espColor()
	local cBox, cSkel, cTrc = ec("EspBoxColor"), ec("EspSkelColor"), ec("EspTracerColor")
	local cName, cDist, cItem = ec("EspNameColor"), ec("EspDistColor"), ec("EspItemColor")
	if ExtraColor then
		local rc = ExtraColor(plr)
		if rc then cBox, cSkel, cTrc, cName, cDist, cItem = rc, rc, rc, rc, rc, rc end
	end
	if focus then
		local g = S.FocusColor:Lerp(Color3.new(1, 1, 1), pulse * 0.45)
		cBox, cSkel, cTrc, cName, cDist, cItem = g, g, g, g, g, g
	end
	local first = View.draw(Vector2.new(minX, minY))
	local last = View.draw(Vector2.new(maxX, maxY))
	local y = math.floor(first.Y)
	local h = math.max(math.ceil(last.Y) - y, 4)
	local w = math.max(math.ceil(last.X - first.X), math.floor(h * 0.25), 3)
	local cx = math.floor((first.X + last.X) / 2)
	local x = cx - math.floor(w / 2)

	-- box
	for i = 1, 8 do o.Corners[i].Visible = false end
	o.Box.Visible = false
	o.BoxOut.Visible = false
	o.Fill.Visible = false
	if S.EspBox then
		if S.EspBoxType == "Corner" then
			local lw, lh = w * 0.3, h * 0.2
			local pts = {
				{ x, y, x + lw, y }, { x, y, x, y + lh },
				{ x + w, y, x + w - lw, y }, { x + w, y, x + w, y + lh },
				{ x, y + h, x + lw, y + h }, { x, y + h, x, y + h - lh },
				{ x + w, y + h, x + w - lw, y + h }, { x + w, y + h, x + w, y + h - lh },
			}
			for i = 1, 8 do
				local p = pts[i]
				setLine(o.Corners[i], Vector2.new(p[1], p[2]), Vector2.new(p[3], p[4]), cBox)
			end
		else
			o.BoxOut.Position = Vector2.new(x, y)
			o.BoxOut.Size = Vector2.new(w, h)
			o.BoxOut.Visible = true
			o.Box.Position = Vector2.new(x, y)
			o.Box.Size = Vector2.new(w, h)
			o.Box.Color = cBox
			o.Box.Visible = true
			if S.EspBoxType == "Fill" then
				o.Fill.Position = Vector2.new(x, y)
				o.Fill.Size = Vector2.new(w, h)
				o.Fill.Color = cBox
				o.Fill.Transparency = S.EspFillAlpha
				o.Fill.Visible = true
			end
		end
	end

	-- tracer
	if S.EspTracer then
		local vp = Camera.ViewportSize
		local from
		local og = S.EspTracerOrigin
		if og == "Bottom" then from = Vector2.new(vp.X / 2, vp.Y)
		elseif og == "Top" then from = Vector2.new(vp.X / 2, 0)
		elseif og == "Center" then from = Vector2.new(vp.X / 2, vp.Y / 2)
		else from = UIS:GetMouseLocation() end
		from = View.draw(from)
		local to = (og == "Bottom") and Vector2.new(cx, y + h) or Vector2.new(cx, y + h / 2)
		setLine(o.Tracer, from, to, cTrc)
	else
		o.Tracer.Visible = false
	end

	-- vida
	if S.EspHealth and hum then
		local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
		local bx = (S.EspHealthSide == "Left") and (x - 6) or (x + w + 3)
		o.HpBG.Position = Vector2.new(bx - 1, y - 1)
		o.HpBG.Size = Vector2.new(5, h + 2)
		o.HpBG.Visible = true
		o.Hp.Position = Vector2.new(bx, y + h * (1 - pct))
		o.Hp.Size = Vector2.new(3, h * pct)
		o.Hp.Color = S.HealthGradient and Color3.fromHSV(pct * 0.33, 1, 1) or ec("EspHealthColor")
		o.Hp.Visible = true
	else
		o.HpBG.Visible = false
		o.Hp.Visible = false
	end

	-- skeleton
	local bones = S.EspSkeleton and View.bones(char) or {}
	for i = 1, #o.Skel do
		local line, bone = o.Skel[i], bones[i]
		line.Visible = false
		if bone then
			local a = Camera:WorldToViewportPoint(bone[1])
			local b = Camera:WorldToViewportPoint(bone[2])
			if a.Z > 0 and b.Z > 0 then
				setLine(line, View.draw(Vector2.new(a.X, a.Y)), View.draw(Vector2.new(b.X, b.Y)), cSkel)
			end
		end
	end

	-- textos (pilha em cima / embaixo)
	local ts = math.floor(S.EspTextSize * View.scale() + 0.5)
	local topOff, botOff = 0, 0
	local function put(t, text, where, col)
		t.Text = text
		t.Color = col or color
		t.Size = ts
		if where == "Top" then
			topOff = topOff + ts + 1
			t.Position = Vector2.new(cx, y - topOff - 2)
		else
			t.Position = Vector2.new(cx, y + h + 2 + botOff)
			botOff = botOff + ts + 1
		end
		t.Visible = true
	end

	if S.EspName then
		put(o.Name, S.EspNameMode == "DisplayName" and plr.DisplayName or plr.Name, S.EspNamePos, cName)
	else
		o.Name.Visible = false
	end
	if S.EspDist then
		put(o.Dist, "[" .. math.floor(dist) .. "]", S.EspDistPos, cDist)
	else
		o.Dist.Visible = false
	end

	local tool = char:FindFirstChildOfClass("Tool")
	if S.EspItemName and tool then
		put(o.Item, tool.Name, S.EspItemPos, cItem)
	else
		o.Item.Visible = false
	end

	if S.EspItemIcon and tool then
		local sz = S.EspIconSize
		local ix = (S.EspHealthSide == "Left") and (x + w + 5) or (x - sz * View.scale() - 8)
		local iconPos = View.gui(View.undraw(Vector2.new(ix, y)))
		if tool.TextureId ~= "" then
			o.VP.Visible = false
			o.Icon.Size = UDim2.fromOffset(sz, sz)
			o.Icon.Image = tool.TextureId
			o.Icon.Position = iconPos
			o.Icon.Visible = true
		else
			o.Icon.Visible = false
			if o.VPTool ~= tool then
				o.VPTool = tool
				o.VPOk = buildToolView(o, tool)
			end
			if o.VPOk then
				o.VP.Size = UDim2.fromOffset(sz, sz)
				o.VP.Position = iconPos
				o.VP.Visible = true
			else
				o.VP.Visible = false
			end
		end
	else
		o.Icon.Visible = false
		o.VP.Visible = false
		if o.VPTool then
			o.VPTool = nil
			o.VPOk = false
			if o.VPModel then
				pcall(function() o.VPModel:Destroy() end)
				o.VPModel = nil
			end
		end
	end
end

local function computeFocus()
	local t = (S.Silent and STarget) or Target
	if t then return t.Player end
	local vc = viewCenter()
	local camPos = Camera.CFrame.Position
	local best, bestD = nil, S.FovRadius
	for _, plr in ipairs(Bots.targets()) do
		if plr ~= LocalPlayer then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and Bots.root(char)
			if hum and root and hum.Health > 0 and (root.Position - camPos).Magnitude <= S.EspMaxDist
				and (not S.VisOnlyEsp or isRendered(char)) then
				local s2 = screenOf(char:FindFirstChild("Head") or root)
				if s2 then
					local d = (s2 - vc).Magnitude
					if d < bestD then
						bestD = d
						best = plr
					end
				end
			end
		end
	end
	return best
end

local function updateESP()
	if not HAS_DRAWING then return end
	View.refresh()
	local reveal = S.RevealInvis and S.EspEnabled and not (S.VisOnlyEsp or S.VisOnlyAim)
	if not reveal and next(View.revealed) then View.unreveal() end
	local okf, fp = pcall(computeFocus)
	FocusPlr = okf and fp or nil
	local targets = Bots.targets()
	local alive = {}
	for _, plr in ipairs(targets) do alive[plr] = true end
	-- bot que sumiu (ou opcao desligada) nao dispara PlayerRemoving
	for plr in pairs(ESP) do
		if plr.IsBot and not alive[plr] then destroyESP(plr) end
	end
	for _, plr in ipairs(targets) do
		if plr ~= LocalPlayer then
			local o = ESP[plr]
			if not o then
				local ok, res = pcall(createESP, plr)
				if not ok then
					Errs.createESP = tostring(res)
					return
				end
				Errs.createESP = nil
				o = res
			end
			if reveal then
				local char = View.charOf(plr)
				if char then pcall(View.reveal, char) end
			end
			local ok2, err2 = pcall(renderESP, plr, o)
			if ok2 then
				Errs.renderESP = nil
			else
				Errs.renderESP = tostring(err2)
				View.lastErr = plr.Name .. ": " .. tostring(err2)
				pcall(hide2D, o)
			end
		end
	end
end

track(Players.PlayerRemoving:Connect(destroyESP))

------------------------------------------------------------------
-- HITBOX / TRIGGER
------------------------------------------------------------------
local HB = setmetatable({}, { __mode = "k" })

local function restorePart(part, d)
	if part and part.Parent then
		part.Size = d.Size
		part.Transparency = d.T
		part.CanCollide = d.C
		part.Color = d.Col
		part.Massless = d.M
	end
end

local function restoreHitboxes()
	for part, d in pairs(HB) do restorePart(part, d) end
	for part in pairs(HB) do HB[part] = nil end
end

local function hitboxStep()
	if not S.Hitbox then
		if next(HB) then restoreHitboxes() end
		return
	end
	local want = {}
	for _, plr in ipairs(Bots.targets()) do
		if plr ~= LocalPlayer and not (S.TeamCheck and isTeammate(plr)) and not (S.WlAim and WL[plr.Name]) then
			local char = plr.Character
			local part = char and char:FindFirstChild(S.HitboxPart)
			if not part and plr.IsBot and S.HitboxPart == "HumanoidRootPart" then part = Bots.root(char) end
			if part and part:IsA("BasePart") then
				want[part] = true
				if not HB[part] then
					HB[part] = { Size = part.Size, T = part.Transparency, C = part.CanCollide, Col = part.Color, M = part.Massless }
				end
				local s = S.HitboxSize
				part.Size = Vector3.new(s, s, s)
				part.Transparency = S.HitboxTrans
				part.Color = S.HitboxColor
				part.CanCollide = false
			end
		end
	end
	for part, d in pairs(HB) do
		if not want[part] then
			restorePart(part, d)
			HB[part] = nil
		end
	end
end

track(RunService.Stepped:Connect(function()
	if S.Hitbox then
		for part in pairs(HB) do
			if part.Parent then part.CanCollide = false end
		end
	end
end))

local lastTrigger = 0
local function triggerStep()
	if not (S.Trigger and mouse1click) then return end
	if tick() - lastTrigger < S.TriggerDelay then return end
	local loc = fovOrigin()
	local ray = Camera:ViewportPointToRay(loc.X, loc.Y)
	local ignore = {}
	if LocalPlayer.Character then ignore[1] = LocalPlayer.Character end
	rayParams.FilterDescendantsInstances = ignore
	local res = workspace:Raycast(ray.Origin, ray.Direction * S.TriggerRange, rayParams)
	if res and res.Instance then
		local model = res.Instance:FindFirstAncestorOfClass("Model")
		local plr = model and Players:GetPlayerFromCharacter(model)
		if not plr then
			plr = Bots.of(res.Instance)
			if plr then model = plr.Character end
		end
		if plr and plr ~= LocalPlayer and not (S.TeamCheck and isTeammate(plr)) and not (S.WlAim and WL[plr.Name]) and not (ExtraSkip and ExtraSkip(plr)) then
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 and (not S.VisOnlyAim or isRendered(model)) and not (S.IgnoreFF and hasFF(model)) then
				lastTrigger = tick()
				pcall(mouse1click)
			end
		end
	end
end

------------------------------------------------------------------
-- PLAYER (speed / jump / fly / noclip / god ...)
------------------------------------------------------------------
local Orig = {}
local NoclipOrig = setmetatable({}, { __mode = "k" })
local flyBV, flyBG
local controls, controlsTried = nil, false

local function getMoveVec()
	if not controlsTried then
		controlsTried = true
		pcall(function()
			local ps = LocalPlayer:FindFirstChild("PlayerScripts")
			local pm = ps and ps:FindFirstChild("PlayerModule")
			if pm then controls = require(pm):GetControls() end
		end)
	end
	if controls then
		local ok, v = pcall(function() return controls:GetMoveVector() end)
		if ok and v then return v end
	end
	local _, hum = getChar()
	if hum then return Camera.CFrame:VectorToObjectSpace(hum.MoveDirection) end
	return Vector3.new(0, 0, 0)
end

local function stopFly()
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end
	local _, hum = getChar()
	if hum then hum.PlatformStand = false end
end

local function flyStep()
	local _, hum, hrp = getChar()
	if not (hum and hrp) then return end
	if not flyBV or flyBV.Parent ~= hrp then
		stopFly()
		flyBV = make("BodyVelocity", { MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.new(0, 0, 0) }, hrp)
		flyBG = make("BodyGyro", { MaxTorque = Vector3.new(1e9, 1e9, 1e9), P = 9e4, CFrame = hrp.CFrame }, hrp)
	end
	hum.PlatformStand = true
	local cam = Camera.CFrame
	local mv = getMoveVec()
	local dir = cam.LookVector * (-mv.Z) + cam.RightVector * mv.X
	if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
	if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q) then dir = dir - Vector3.new(0, 1, 0) end
	if dir.Magnitude > 1 then dir = dir.Unit end
	flyBV.Velocity = dir * S.FlySpeed
	local flat = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z)
	if flat.Magnitude > 0.01 then
		flyBG.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
	end
end

local function playerStep(dt)
	local _, hum, hrp = getChar()
	if not (hum and hrp) then return end

	if S.Speed then
		if not Orig.spOn then
			Orig.spOn = true
			Orig.Walk = hum.WalkSpeed
		end
		if S.SpeedMode == "WalkSpeed" then
			hum.WalkSpeed = S.SpeedValue
		else
			local md = hum.MoveDirection
			if md.Magnitude > 0 then hrp.CFrame = hrp.CFrame + md * (S.SpeedValue * dt) end
		end
	elseif Orig.spOn then
		Orig.spOn = false
		if Orig.Walk then hum.WalkSpeed = Orig.Walk end
	end
	if S.Jump then
		if not Orig.jpOn then
			Orig.jpOn = true
			Orig.Jump = hum.JumpPower
			Orig.UseJP = hum.UseJumpPower
		end
		hum.UseJumpPower = true
		hum.JumpPower = S.JumpValue
	elseif Orig.jpOn then
		Orig.jpOn = false
		if Orig.Jump then hum.JumpPower = Orig.Jump end
		if Orig.UseJP ~= nil then hum.UseJumpPower = Orig.UseJP end
	end
	if S.God then
		if not Orig.gOn then
			Orig.gOn = true
			if hum.MaxHealth ~= 1e9 then Orig.MaxHealth = hum.MaxHealth end
		end
		if hum.MaxHealth ~= 1e9 then hum.MaxHealth = 1e9 end
		hum.Health = 1e9
	elseif Orig.gOn then
		Orig.gOn = false
		hum.MaxHealth = Orig.MaxHealth or 100
		hum.Health = hum.MaxHealth
	end
	if S.Spin then
		hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(S.SpinSpeed), 0)
	end
	if S.Fly then flyStep() end
end

local function noclipStep()
	if not S.Noclip then return end
	local char = LocalPlayer.Character
	if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then
			if NoclipOrig[p] == nil then NoclipOrig[p] = p.CanCollide end
			p.CanCollide = false
		end
	end
end

local function restoreNoclip()
	for p, v in pairs(NoclipOrig) do
		if p and p.Parent then p.CanCollide = v end
		NoclipOrig[p] = nil
	end
end

track(UIS.JumpRequest:Connect(function()
	if S.InfJump then
		local _, hum = getChar()
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end))

track(LocalPlayer.Idled:Connect(function()
	if S.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end))

track(UIS.InputBegan:Connect(function(i, gp)
	if S.ClickTP and i.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
		local _, _, hrp = getChar()
		if hrp and Mouse.Hit then hrp.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0)) end
	end
end))

track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	Camera = workspace.CurrentCamera
end))

------------------------------------------------------------------
-- MISC (lighting / camera)
------------------------------------------------------------------
local LightOrig
local function applyFullbright()
	if not LightOrig then
		LightOrig = {
			Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd,
			GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
		}
	end
	Lighting.Brightness = 2
	Lighting.ClockTime = 14
	Lighting.FogEnd = 1e6
	Lighting.GlobalShadows = false
	Lighting.Ambient = Color3.fromRGB(190, 190, 190)
	Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
end
local function restoreLighting()
	if LightOrig then
		for k, v in pairs(LightOrig) do Lighting[k] = v end
		LightOrig = nil
	end
end

local XrayParts = setmetatable({}, { __mode = "k" })
local function xrayApply(on)
	if on then
		local n = 0
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("BasePart") then
				local m = d:FindFirstAncestorOfClass("Model")
				if not (m and m:FindFirstChildOfClass("Humanoid")) then
					d.LocalTransparencyModifier = S.XrayAlpha
					XrayParts[d] = true
				end
			end
			n = n + 1
			if n % 400 == 0 then task.wait() end
		end
	else
		for d in pairs(XrayParts) do
			pcall(function() d.LocalTransparencyModifier = 0 end)
			XrayParts[d] = nil
		end
	end
end

-- OTIMIZACAO
local Opt = {}
do
local OptO = {
	fx = setmetatable({}, { __mode = "k" }), atmo = setmetatable({}, { __mode = "k" }),
	tex = setmetatable({}, { __mode = "k" }), sh = setmetatable({}, { __mode = "k" }),
}

local function scanWorkspace(fn)
	local n = 0
	for _, d in ipairs(workspace:GetDescendants()) do
		pcall(fn, d)
		n = n + 1
		if n % 300 == 0 then task.wait() end
	end
end

local function inCharacter(d)
	local m = d:FindFirstAncestorOfClass("Model")
	return m ~= nil and m:FindFirstChildOfClass("Humanoid") ~= nil
end

local function optQuality(on)
	pcall(function()
		local r = settings().Rendering
		if on then
			if OptO.quality == nil then OptO.quality = r.QualityLevel end
			r.QualityLevel = Enum.QualityLevel.Level01
		elseif OptO.quality ~= nil then
			r.QualityLevel = OptO.quality
			OptO.quality = nil
		end
	end)
end

local function optShadows(on)
	if on then
		if OptO.gs == nil then OptO.gs = Lighting.GlobalShadows end
		Lighting.GlobalShadows = false
		scanWorkspace(function(d)
			if d:IsA("BasePart") and d.CastShadow then
				OptO.sh[d] = true
				d.CastShadow = false
			end
		end)
	else
		if OptO.gs ~= nil then
			Lighting.GlobalShadows = OptO.gs
			OptO.gs = nil
		end
		for d in pairs(OptO.sh) do
			pcall(function() d.CastShadow = true end)
			OptO.sh[d] = nil
		end
	end
end

local FX_CLASSES = { "ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles" }
local PE_CLASSES = { "BloomEffect", "BlurEffect", "ColorCorrectionEffect", "DepthOfFieldEffect", "SunRaysEffect" }
local function optEffects(on)
	if on then
		for _, e in ipairs(Lighting:GetChildren()) do
			for _, cn in ipairs(PE_CLASSES) do
				if e:IsA(cn) and e.Enabled then
					OptO.fx[e] = true
					e.Enabled = false
				end
			end
			if e:IsA("Atmosphere") then
				OptO.atmo[e] = e.Density
				e.Density = 0
			end
		end
		scanWorkspace(function(d)
			for _, cn in ipairs(FX_CLASSES) do
				if d:IsA(cn) and d.Enabled then
					OptO.fx[d] = true
					d.Enabled = false
				end
			end
		end)
	else
		for e in pairs(OptO.fx) do
			pcall(function() e.Enabled = true end)
			OptO.fx[e] = nil
		end
		for e, v in pairs(OptO.atmo) do
			pcall(function() e.Density = v end)
			OptO.atmo[e] = nil
		end
	end
end

local function optTextures(on)
	if on then
		scanWorkspace(function(d)
			if d:IsA("BasePart") and d ~= workspace.Terrain and d.Material ~= Enum.Material.SmoothPlastic and not inCharacter(d) then
				OptO.tex[d] = d.Material
				d.Material = Enum.Material.SmoothPlastic
			elseif (d:IsA("Decal") or d:IsA("Texture")) and d.Transparency < 1 then
				OptO.tex[d] = d.Transparency
				d.Transparency = 1
			end
		end)
	else
		for d, v in pairs(OptO.tex) do
			pcall(function()
				if typeof(v) == "EnumItem" then d.Material = v else d.Transparency = v end
			end)
			OptO.tex[d] = nil
		end
	end
end

local function optWater(on)
	pcall(function()
		local t = workspace.Terrain
		if on then
			if not OptO.water then
				OptO.water = { t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance, t.WaterTransparency }
			end
			t.WaterWaveSize = 0
			t.WaterWaveSpeed = 0
			t.WaterReflectance = 0
			t.WaterTransparency = 1
		elseif OptO.water then
			t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance, t.WaterTransparency = OptO.water[1], OptO.water[2], OptO.water[3], OptO.water[4]
			OptO.water = nil
		end
	end)
end

local function optMute(on)
	pcall(function()
		local gs = UserSettings():GetService("UserGameSettings")
		if on then
			if OptO.vol == nil then OptO.vol = gs.MasterVolume end
			gs.MasterVolume = 0
		elseif OptO.vol ~= nil then
			gs.MasterVolume = OptO.vol
			OptO.vol = nil
		end
	end)
end

function optRestoreAll()
	optQuality(false)
	optShadows(false)
	optEffects(false)
	optTextures(false)
	optWater(false)
	optMute(false)
end

Opt.quality, Opt.shadows, Opt.effects, Opt.textures, Opt.water, Opt.mute = optQuality, optShadows, optEffects, optTextures, optWater, optMute
end

local function rejoin()
	if #Players:GetPlayers() <= 1 then
		LocalPlayer:Kick("\nRejoining...")
		task.wait()
		TeleportService:Teleport(game.PlaceId, LocalPlayer)
	else
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end
end

local function serverHop()
	notify("Procurando servidor...")
	local crit = S.SvCrit
	local order = (crit == "Mais pessoas") and "Desc" or "Asc"
	local list, cursor = {}, nil
	for _ = 1, 3 do
		local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=" .. order .. "&excludeFullGames=true&limit=100"
		if cursor then url = url .. "&cursor=" .. cursor end
		local ok, body = pcall(httpGet, url)
		if not ok or not body then break end
		local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
		if not ok2 or type(data) ~= "table" or type(data.data) ~= "table" then break end
		for _, sv in ipairs(data.data) do
			if sv.id ~= game.JobId and sv.playing and sv.maxPlayers and sv.playing < sv.maxPlayers and sv.playing >= S.SvMin then
				list[#list + 1] = sv
			end
		end
		cursor = data.nextPageCursor
		if not cursor then break end
	end
	if #list == 0 then notify("Nenhum servidor encontrado com esse filtro") return end
	if crit == "Ping menor" then
		table.sort(list, function(a, b) return (a.ping or 99999) < (b.ping or 99999) end)
	elseif crit == "Ping maior" then
		table.sort(list, function(a, b) return (a.ping or -1) > (b.ping or -1) end)
	elseif crit == "Aleatorio" then
		for i = #list, 2, -1 do
			local j = math.random(i)
			list[i], list[j] = list[j], list[i]
		end
	end
	local sv = list[math.random(math.min(3, #list))]
	notify("Indo: " .. sv.playing .. "/" .. sv.maxPlayers .. " jogadores" .. (sv.ping and (" | ping " .. sv.ping) or ""))
	TeleportService:TeleportToPlaceInstance(game.PlaceId, sv.id, LocalPlayer)
end

------------------------------------------------------------------
-- UNLOAD
------------------------------------------------------------------
local ghostOff = nil
local LU = { O = {}, CT = setmetatable({}, { __mode = "k" }), n = 0 }

local function unload()
	if Unloaded then return end
	Unloaded = true
	if ghostOff then pcall(ghostOff) end
	pcall(function() RunService:UnbindFromRenderStep("FH_Main") end)
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	for plr in pairs(ESP) do destroyESP(plr) end
	if FovCircle then pcall(function() FovCircle:Remove() end) end
	if FovLineObj then pcall(function() FovLineObj:Remove() end) end
	if CalH then pcall(function() CalH:Remove() end) end
	if CalV then pcall(function() CalV:Remove() end) end
	if LU.lib then pcall(function() LU.lib:Destroy() end) end
	restoreHitboxes()
	restoreNoclip()
	stopFly()
	restoreLighting()
	pcall(xrayApply, false)
	pcall(optRestoreAll)
	if Orig.Gravity then workspace.Gravity = Orig.Gravity end
	if Orig.Clock then Lighting.ClockTime = Orig.Clock end
	if S.CamFov then Camera.FieldOfView = 70 end
	local _, hum = getChar()
	if hum then
		if Orig.Walk then hum.WalkSpeed = Orig.Walk end
		if Orig.Jump then hum.JumpPower = Orig.Jump end
		if Orig.MaxHealth then hum.MaxHealth = Orig.MaxHealth hum.Health = Orig.MaxHealth end
	end
	if Orig.Zoom then LocalPlayer.CameraMaxZoomDistance = Orig.Zoom end
	pcall(function()
		local _, h = getChar()
		if h then Camera.CameraSubject = h end
	end)
	pcall(View.unreveal)
	if View.closeCalib then pcall(View.closeCalib) end
	pcall(function() mainGui:Destroy() end)
	pcall(function() espGui:Destroy() end)
	pcall(function() chamFolder:Destroy() end)
	genv.FH_Unload = nil
	genv.FH_NoQueue = true
end
genv.FH_Unload = unload

------------------------------------------------------------------
-- UI (Felpz Hub)
------------------------------------------------------------------
do
	local UI_NAME = "FelpzHubStar"
	pcall(function() getgenv().InterfaceName = UI_NAME end)
	local function snap()
		local t, list = {}, { ROOT }
		pcall(function() list[#list + 1] = game:GetService("CoreGui") end)
		pcall(function() list[#list + 1] = LocalPlayer:FindFirstChildOfClass("PlayerGui") end)
		pcall(function() if gethui then list[#list + 1] = gethui() end end)
		for _, p in ipairs(list) do
			pcall(function()
				for _, ch in ipairs(p:GetChildren()) do t[ch] = true end
			end)
		end
		return t, list
	end
	local before = snap()
	local ok, lib = pcall(function()
		return loadstring(game:HttpGet("https://raw.nebulasoftworks.xyz/starlight"))()
	end)
	if ok and type(lib) == "table" then
		pcall(function() LU.icons = loadstring(game:HttpGet("https://raw.nebulasoftworks.xyz/nebula-icon-library-loader"))() end)
		local ok2, w = pcall(function()
			return lib:CreateWindow({
				Name = "Felpz Hub", Subtitle = "Universal", LoadingEnabled = false,
				LoadingSettings = { Title = "Felpz Hub" },
				FileSettings = { ConfigFolder = "FelpzHubStar" },
			})
		end)
		if ok2 and w then
			LU.lib, LU.win = lib, w
			local ok3, sec = pcall(function() return w:CreateTabSection("Felpz Hub") end)
			LU.sec = ok3 and sec or nil
			if not LU.sec then LU.lib = nil end
			local _, list = snap()
			for _, p in ipairs(list) do
				pcall(function()
					for _, ch in ipairs(p:GetChildren()) do
						if ch:IsA("ScreenGui") and (ch.Name == UI_NAME or (not before[ch] and not LU.gui)) then LU.gui = ch end
					end
				end)
			end
		end
	end
	LU.iconNames = {
		Combate = "gps_fixed", Visual = "visibility", Jogador = "person", Mundo = "public", Teleport = "place", Misc = "apps",
		Otimizacao = "speed", Keybinds = "keyboard", Config = "settings", ["Game Preset"] = "sports_esports", MVSD = "shield",
		Gunfight = "gps_fixed", Tema = "palette",
	}
end

local C = {
	bg = Color3.fromRGB(14, 14, 15), top = Color3.fromRGB(17, 17, 18), card = Color3.fromRGB(21, 21, 23),
	stroke = Color3.fromRGB(38, 38, 42), line = Color3.fromRGB(30, 30, 33), chip = Color3.fromRGB(28, 28, 31),
	off = Color3.fromRGB(48, 48, 53), accent = Color3.fromRGB(240, 240, 242), accentDim = Color3.fromRGB(34, 34, 37),
	text = Color3.fromRGB(238, 238, 240), sub = Color3.fromRGB(130, 130, 138),
	onAccent = Color3.fromRGB(18, 18, 20),
}
local DARKTXT = Color3.fromRGB(18, 18, 20)
local FONT, FONT_B = Enum.Font.GothamMedium, Enum.Font.GothamBold
C.fsz = 13
pcall(function()
	FONT, FONT_B = Enum.Font.BuilderSansMedium, Enum.Font.BuilderSansBold
	C.fsz = 14
end)

local function tw(o, t, props, style, dir)
	local tween = svc("TweenService"):Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tween:Play()
	return tween
end

local function corner(o, r)
	make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
end
local function stroke(o, col, th)
	make("UIStroke", { Color = col or C.stroke, Thickness = th or 1 }, o)
end
local function label(parent, text, props)
	local l = make("TextLabel", {
		BackgroundTransparency = 1, Text = text, TextColor3 = C.text, Font = FONT, TextSize = C.fsz,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	if props then
		for k, v in pairs(props) do l[k] = v end
	end
	return l
end

local order = 0
local function nextOrder()
	order = order + 1
	return order
end

local Registry = {}
local refreshers = {}
local Toggles = {}
local ToggleOrder = {}
local Binds = {}
local listeningBind = nil
local sliderDrag, sliderScroll = nil, nil
local searching = false

------------------------------------------------------------------
-- janela
------------------------------------------------------------------
local vp = Camera.ViewportSize
local winW = math.min(620, vp.X - 20)
local winH = math.min(400, vp.Y - 20)

local win = make("Frame", {
	Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(winW, winH), BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true,
	ClipsDescendants = true,
}, mainGui)
corner(win, 12)
stroke(win)
local uiScale = make("UIScale", { Scale = S.UiScale }, win)

local topbar = make("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.top, BorderSizePixel = 0 }, win)
make("Frame", { Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.stroke, BorderSizePixel = 0 }, topbar)
local dot = make("Frame", { Position = UDim2.fromOffset(14, 8), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.accent, BorderSizePixel = 0 }, topbar)
corner(dot, 4)
svc("TweenService"):Create(dot, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.75 }):Play()
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(222, 222, 222)) }, topbar)
label(topbar, "Felpz Hub", { Position = UDim2.fromOffset(28, 4), Size = UDim2.fromOffset(120, 16), Font = FONT_B, TextSize = 15 })
local statusLbl = label(topbar, "Conectado", { Position = UDim2.fromOffset(28, 21), Size = UDim2.fromOffset(150, 14), TextColor3 = C.sub, TextSize = 10 })

local closeBtn = make("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(26, 26),
	BackgroundColor3 = C.chip, Text = "X", TextColor3 = C.sub, Font = FONT_B, TextSize = 12, BorderSizePixel = 0,
}, topbar)
corner(closeBtn, 13)

local searchW = (winW < 460) and 110 or 150
local searchBox = make("TextBox", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44, 0.5, 0), Size = UDim2.fromOffset(searchW, 26),
	BackgroundColor3 = C.chip, Text = "", PlaceholderText = "Pesquisar", PlaceholderColor3 = C.sub,
	TextColor3 = C.text, Font = FONT, TextSize = 12, ClearTextOnFocus = false, BorderSizePixel = 0,
	TextXAlignment = Enum.TextXAlignment.Left,
}, topbar)
corner(searchBox, 13)
stroke(searchBox)
make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 28) }, searchBox)
do
	local st = searchBox:FindFirstChildOfClass("UIStroke")
	searchBox.Focused:Connect(function() tw(st, 0.15, { Color = C.accent }) end)
	searchBox.FocusLost:Connect(function() tw(st, 0.15, { Color = C.stroke }) end)
end
do
	local mg = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -63, 0.5, -1), Size = UDim2.fromOffset(9, 9),
		BackgroundTransparency = 1,
	}, topbar)
	corner(mg, 5)
	stroke(mg, C.sub, 1.5)
	make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -54, 0.5, 5), Size = UDim2.fromOffset(2, 5),
		Rotation = -45, BackgroundColor3 = C.sub, BorderSizePixel = 0,
	}, topbar)
end

local content = make("Frame", {
	Position = UDim2.fromOffset(10, 72), Size = UDim2.new(1, -20, 1, -120), BackgroundTransparency = 1,
}, win)

local bottom = make("Frame", {
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 46),
	BackgroundColor3 = C.top, BorderSizePixel = 0,
}, win)
make("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.stroke, BorderSizePixel = 0 }, bottom)
local navScroll = make("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 1), Size = UDim2.new(1, 0, 1, -1), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollingDirection = Enum.ScrollingDirection.X,
}, bottom)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4),
}, navScroll)
make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, navScroll)

-- pagina de resultados da pesquisa
local resPage = make("ScrollingFrame", {
	Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.card, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = C.off, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
}, content)
corner(resPage, 10)
stroke(resPage)
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, resPage)
make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, resPage)
local noRes = label(content, "Nada encontrado", {
	Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = C.sub, Visible = false,
})

-- botao flutuante (mobile)
local floatBtn = make("TextButton", {
	Position = UDim2.fromOffset(10, 60), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = C.accent,
	Text = "FH", TextColor3 = DARKTXT, Font = FONT_B, TextSize = 14, ZIndex = 50,
}, mainGui)
corner(floatBtn, 20)

function LU.isOpen()
	if LU.gui then return LU.gui.Enabled end
	return win.Visible
end
local function setVisible(v)
	if LU.lib then
		win.Visible = false
		if LU.gui then LU.gui.Enabled = v and true or false end
		return
	end
	if v and not win.Visible then
		uiScale.Scale = S.UiScale * 0.93
		win.Visible = true
		tw(uiScale, 0.2, { Scale = S.UiScale }, Enum.EasingStyle.Back)
	else
		win.Visible = v
	end
end
closeBtn.MouseButton1Click:Connect(function() setVisible(false) end)
floatBtn.MouseButton1Click:Connect(function() setVisible(not LU.isOpen()) end)
track(UIS.InputBegan:Connect(function(i, gp)
	if not gp and not listeningBind and i.KeyCode.Name == (Binds.__menu or "RightShift") then setVisible(not LU.isOpen()) end
end))

local function makeDraggable(handle, target)
	local dragging, startInput, startPos = false, nil, nil
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startInput = i.Position
			startPos = target.Position
		end
	end)
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startInput
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end
makeDraggable(topbar, win)
makeDraggable(floatBtn, floatBtn)

-- notificacao
do
local note = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 40), Size = UDim2.fromOffset(300, 38),
	BackgroundColor3 = C.top, BorderSizePixel = 0, Visible = false, ZIndex = 60,
}, mainGui)
corner(note, 10)
stroke(note, C.stroke)
local noteBar = make("Frame", {
	Position = UDim2.fromOffset(9, 8), Size = UDim2.new(0, 3, 1, -16), BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 61,
}, note)
corner(noteBar, 2)
local noteLbl = make("TextLabel", {
	Position = UDim2.fromOffset(22, 0), Size = UDim2.new(1, -30, 1, 0), BackgroundTransparency = 1, TextColor3 = C.text,
	Font = FONT_B, TextSize = C.fsz, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 61, Text = "",
	TextTruncate = Enum.TextTruncate.AtEnd,
}, note)
local noteId = 0
	local function kind(m)
	m = string.lower(m)
	for _, w in ipairs({ "erro", "nao deu", "indispon", "invalid", "falha", "expir", "revog", "bloque" }) do
		if string.find(m, w, 1, true) then return "err" end
	end
	for _, w in ipairs({ "carregad", "salv", "copiad", "instalad", "ativad", "removid", "aplicad", "criado", "importad", "renomead", "restaurad" }) do
		if string.find(m, w, 1, true) then return "ok" end
	end
	return "info"
end
notify = function(msg)
	noteId = noteId + 1
	local my = noteId
	msg = tostring(msg)
	local k = kind(msg)
	local items = NoteLog.items
	table.insert(items, 1, { text = msg, kind = k, t = os.time() })
	while #items > 60 do table.remove(items) end
	if NoteLog.hook then pcall(NoteLog.hook) end
	if LU.lib then
		LU.n = LU.n + 1
		pcall(function()
			LU.lib:Notification({ Title = "Felpz Hub", Content = msg, Icon = LU.ico("notifications"), Duration = 3 }, "n" .. LU.n)
		end)
	end
	noteBar.BackgroundColor3 = (k == "ok" and Color3.fromRGB(110, 230, 150)) or (k == "err" and Color3.fromRGB(255, 110, 110)) or C.accent
	noteLbl.Text = msg
	note.Size = UDim2.fromOffset(math.clamp(#msg * 7 + 54, 170, 400), 38)
	note.Position = UDim2.new(0.5, 0, 1, 30)
	note.Visible = (LU.lib == nil)
	tw(note, 0.25, { Position = UDim2.new(0.5, 0, 1, -22) }, Enum.EasingStyle.Back)
	task.delay(2.6, function()
		if my ~= noteId then return end
		tw(note, 0.2, { Position = UDim2.new(0.5, 0, 1, 40) })
		task.delay(0.25, function()
			if my == noteId then note.Visible = false end
		end)
	end)
end

end

-- fps no subtitulo
do
local fpsAcc, fpsN = 0, 0
track(RunService.RenderStepped:Connect(function(dt)
	fpsAcc = fpsAcc + dt
	fpsN = fpsN + 1
	if fpsAcc >= 0.5 then
		statusLbl.Text = "Conectado | " .. math.floor(fpsN / fpsAcc + 0.5) .. " fps"
		fpsAcc = 0
		fpsN = 0
	end
end))
end

-- slider global drag
track(UIS.InputChanged:Connect(function(i)
	if sliderDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		sliderDrag(i.Position.X)
	end
end))
track(UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		sliderDrag = nil
		if sliderScroll then
			sliderScroll.ScrollingEnabled = true
			sliderScroll = nil
		end
	end
end))

------------------------------------------------------------------
-- categorias (barra de baixo) / sub-abas (topo) / cards
------------------------------------------------------------------
local Cats = {}
local selCat = nil

local function refreshView()
	for _, cat in ipairs(Cats) do
		local isSel = (cat == selCat)
		local show = isSel and not searching
		cat.subBar.Visible = show
		for _, sub in ipairs(cat.subs) do
			local on = (sub == cat.selSub)
			local was = sub.page.Visible
			sub.page.Visible = show and on
			if show and on and not was then
				sub.page.Position = UDim2.fromOffset(0, 12)
				tw(sub.page, 0.22, { Position = UDim2.fromOffset(0, 0) })
			end
			tw(sub.btn, 0.16, { BackgroundTransparency = on and 0 or 1, TextColor3 = on and C.onAccent or C.sub })
		end
	tw(cat.btn, 0.16, { BackgroundTransparency = isSel and 0 or 1 })
		local ic = isSel and C.text or C.sub
		tw(cat.lbl, 0.16, { TextColor3 = ic })
		for _, f in ipairs(cat.ic.fills) do tw(f, 0.16, { BackgroundColor3 = ic }) end
		for _, st in ipairs(cat.ic.strokes) do tw(st, 0.16, { Color = ic }) end
		cat.bar.Visible = isSel
	end
	resPage.Visible = searching
end

local function selectCat(cat)
	selCat = cat
	if searching then
		searchBox.Text = ""
	end
	refreshView()
end

function LU.O.addCategory(name)
	local cat = { subs = {}, name = name, ic = { fills = {}, strokes = {} } }
	cat.btn = make("TextButton", {
		Size = UDim2.fromOffset(116, 34), BackgroundColor3 = C.chip, BackgroundTransparency = 1,
		Text = "", Font = FONT_B, BorderSizePixel = 0, AutoButtonColor = false,
		LayoutOrder = #Cats + 1,
	}, navScroll)
	corner(cat.btn, 8)
	cat.lbl = label(cat.btn, name, {
		Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -36, 1, 0), TextColor3 = C.sub, Font = FONT_B, TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	cat.bar = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(3, 14),
		BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false,
	}, cat.btn)
	corner(cat.bar, 3)
	cat.subBar = make("Frame", {
		Position = UDim2.fromOffset(12, 42), Size = UDim2.new(1, -24, 0, 30), BackgroundTransparency = 1, Visible = false,
	}, win)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
		VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
	}, cat.subBar)
	cat.btn.MouseButton1Click:Connect(function() selectCat(cat) end)
	Cats[#Cats + 1] = cat
	return cat
end

function LU.O.addSub(cat, name)
	local sub = {}
	sub.btn = make("TextButton", {
		Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.accent,
		BackgroundTransparency = 1, Text = name, TextColor3 = C.sub, Font = FONT_B, TextSize = 12,
		LayoutOrder = #cat.subs + 1, BorderSizePixel = 0, AutoButtonColor = false,
	}, cat.subBar)
	corner(sub.btn, 13)
	make("UIPadding", { PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 13) }, sub.btn)
	sub.line = make("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 3), Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false, BackgroundTransparency = 1,
	}, sub.btn)
	sub.page = make("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.off, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
	}, content)
	make("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 10), PaddingRight = UDim.new(0, 4) }, sub.page)
	local row = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, sub.page)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, row)
	local function col(i)
		local f = make("Frame", {
			Size = UDim2.new(0.5, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i,
		}, row)
		make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, f)
		return f
	end
	local left, right = col(1), col(2)
	cat.subs[#cat.subs + 1] = sub
	if not cat.selSub then cat.selSub = sub end
	sub.btn.MouseButton1Click:Connect(function()
		cat.selSub = sub
		if searching then
			searchBox.Text = ""
		end
		refreshView()
	end)
	return left, right
end

function LU.O.Card(col, title)
	local card = make("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.card,
		BorderSizePixel = 0, LayoutOrder = nextOrder(),
	}, col)
	card:SetAttribute("title", title)
	corner(card, 12)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(228, 228, 228)) }, card)
	stroke(card)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card)
	make("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingBottom = UDim.new(0, 6) }, card)
	local head = make("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = 0 }, card)
	local ring = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
	}, head)
	corner(ring, 7)
	stroke(ring, C.text, 1.5)
	local core = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4),
		BackgroundColor3 = C.text, BorderSizePixel = 0,
	}, ring)
	corner(core, 2)
	label(head, title, { Position = UDim2.fromOffset(22, 0), Size = UDim2.new(1, -22, 1, 0), Font = FONT_B, TextSize = 14 })
	make("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.line, BorderSizePixel = 0,
	}, head)
	return card
end

------------------------------------------------------------------
-- elementos
------------------------------------------------------------------
local function reg(row, name, card)
	Registry[#Registry + 1] = { row = row, name = string.lower(name), card = card }
end

local function rowBase(card, h, name)
	local r = make("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = nextOrder() }, card)
	make("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.line, BorderSizePixel = 0,
	}, r)
	reg(r, name, card)
	return r
end

function LU.O.Toggle(card, text, key, cb)
	local r = rowBase(card, 34, text)
	label(r, text, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -40, 1, 0), Font = FONT_B })
	local box = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = C.off, BorderSizePixel = 0,
	}, r)
	corner(box, 5)
	local boxStroke = make("UIStroke", { Color = C.stroke, Thickness = 1 }, box)
	local arm1 = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(6.75, 12.25), Size = UDim2.fromOffset(2, 5),
		Rotation = -45, BackgroundColor3 = DARKTXT, BorderSizePixel = 0, Visible = false,
	}, box)
	local arm2 = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(11.75, 10.5), Size = UDim2.fromOffset(2, 10),
		Rotation = 45, BackgroundColor3 = DARKTXT, BorderSizePixel = 0, Visible = false,
	}, box)
	local btn = make("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1) }, r)
	local shown = nil
	local function refresh()
		local on = S[key] and true or false
		local anim = (shown ~= nil and shown ~= on)
		shown = on
		if anim then
			tw(box, 0.14, { BackgroundColor3 = on and C.accent or C.off })
			tw(boxStroke, 0.14, { Color = on and C.accent or C.stroke })
			if on then
				box.Size = UDim2.fromOffset(15, 15)
				tw(box, 0.22, { Size = UDim2.fromOffset(20, 20) }, Enum.EasingStyle.Back)
			end
		else
			box.BackgroundColor3 = on and C.accent or C.off
			boxStroke.Color = on and C.accent or C.stroke
		end
		arm1.Visible = on
		arm2.Visible = on
	end
	local function setv(v)
		S[key] = v
		refresh()
		if cb then task.spawn(cb, v) end
	end
	btn.MouseButton1Click:Connect(function() setv(not S[key]) end)
	refresh()
	refreshers[#refreshers + 1] = refresh
	local title = card:GetAttribute("title")
	local full = (title and title ~= "" and title ~= text) and (title .. ": " .. text) or text
	if not Toggles[key] then ToggleOrder[#ToggleOrder + 1] = key end
	Toggles[key] = { text = full, set = setv }
	return function(v)
		S[key] = v
		refresh()
	end
end

function LU.O.Slider(card, text, key, min, max, step, cb)
	local r = rowBase(card, 46, text)
	label(r, text, { Position = UDim2.fromOffset(2, 4), Size = UDim2.new(1, -70, 0, 18) })
	local val = label(r, "", {
		Position = UDim2.new(1, -68, 0, 4), Size = UDim2.fromOffset(66, 18), TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = C.accent, Font = FONT_B, TextSize = 12,
	})
	local bar = make("Frame", {
		Position = UDim2.new(0, 2, 0, 31), Size = UDim2.new(1, -4, 0, 6), BackgroundColor3 = C.off, BorderSizePixel = 0,
	}, r)
	corner(bar, 3)
	local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.accent, BorderSizePixel = 0 }, bar)
	corner(fill, 3)
	local knob = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
	}, bar)
	corner(knob, 8)
	stroke(knob, C.accentDim, 2)
	local hit = make("TextButton", {
		BackgroundTransparency = 1, Text = "", Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 1, -22),
	}, r)
	local function render()
		local v = S[key]
		local rel = math.clamp((v - min) / (max - min), 0, 1)
		fill.Size = UDim2.fromScale(rel, 1)
		knob.Position = UDim2.fromScale(rel, 0.5)
		val.Text = tostring(v)
	end
	local function setX(x)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = min + (max - min) * rel
		v = math.floor(v / step + 0.5) * step
		v = tonumber(string.format("%.3f", v))
		v = math.clamp(v, min, max)
		if v ~= S[key] then
			S[key] = v
			render()
			if cb then cb(v) end
		end
	end
	refreshers[#refreshers + 1] = render
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			sliderDrag = setX
			local sf = r:FindFirstAncestorOfClass("ScrollingFrame")
			if sf then
				sf.ScrollingEnabled = false
				sliderScroll = sf
			end
			setX(i.Position.X)
		end
	end)
	render()
end

function LU.O.Dropdown(card, text, key, options, cb)
	local r = rowBase(card, 32, text)
	label(r, text, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0.55, -4, 1, 0) })
	local chip = make("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.new(0.45, -4, 0, 22),
		BackgroundColor3 = C.chip, Text = tostring(S[key]), TextColor3 = C.text, Font = FONT_B, TextSize = 11,
		BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd,
	}, r)
	corner(chip, 7)
	stroke(chip)
	local btn = make("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1) }, r)
	refreshers[#refreshers + 1] = function() chip.Text = tostring(S[key]) end
	btn.MouseButton1Click:Connect(function()
		local idx = 1
		for i, o in ipairs(options) do
			if o == S[key] then idx = i end
		end
		idx = idx % #options + 1
		S[key] = options[idx]
		chip.Text = options[idx]
		if cb then task.spawn(cb, S[key]) end
	end)
end

local ColorPick
do
local function hexOf(col)
	return string.format("#%02X%02X%02X", math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5))
end

local pickDrag = nil
track(UIS.InputChanged:Connect(function(i)
	if pickDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		pickDrag(i.Position.X, i.Position.Y)
	end
end))
track(UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		pickDrag = nil
	end
end))

local picker = nil
local function getPicker()
	if picker then return picker end
	local P = { h = 0, s = 1, v = 1, apply = nil }
	local pk = make("Frame", {
		Name = "Picker", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(212, 232), BackgroundColor3 = C.card, BorderSizePixel = 0, Visible = false,
		ZIndex = 80, Active = true,
	}, mainGui)
	corner(pk, 12)
	stroke(pk, C.accent)
	P.frame = pk
	P.title = label(pk, "Cor", { Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 20), Font = FONT_B, TextSize = 13, ZIndex = 81 })
	makeDraggable(P.title, pk)

	local sv = make("Frame", {
		Position = UDim2.fromOffset(12, 32), Size = UDim2.fromOffset(188, 110), BackgroundColor3 = Color3.fromHSV(0, 1, 1),
		BorderSizePixel = 0, ZIndex = 81,
	}, pk)
	corner(sv, 6)
	local white = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 82 }, sv)
	corner(white, 6)
	make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }, white)
	local black = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 83 }, sv)
	corner(black, 6)
	make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) }, black)
	local svCur = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, ZIndex = 85,
	}, sv)
	corner(svCur, 6)
	stroke(svCur, Color3.new(1, 1, 1), 2)
	local svHit = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 86 }, sv)

	local hue = make("Frame", {
		Position = UDim2.fromOffset(12, 150), Size = UDim2.fromOffset(188, 14), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0, ZIndex = 81,
	}, pk)
	corner(hue, 7)
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)), ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
			ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)), ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
			ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)), ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(0.999, 1, 1)),
		}),
	}, hue)
	local hueCur = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 20), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0, ZIndex = 85,
	}, hue)
	corner(hueCur, 3)
	stroke(hueCur, Color3.new(0, 0, 0), 1)
	local hueHit = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 86 }, hue)

	local prev = make("Frame", {
		Position = UDim2.fromOffset(12, 198), Size = UDim2.fromOffset(32, 24), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0, ZIndex = 81,
	}, pk)
	corner(prev, 6)
	stroke(prev, C.stroke)
	local hexLbl = label(pk, "#FFFFFF", { Position = UDim2.fromOffset(52, 198), Size = UDim2.fromOffset(90, 24), Font = FONT_B, TextSize = 12, ZIndex = 81 })
	local okBtn = make("TextButton", {
		Position = UDim2.fromOffset(148, 198), Size = UDim2.fromOffset(52, 24), BackgroundColor3 = C.accentDim, Text = "OK",
		TextColor3 = C.text, Font = FONT_B, TextSize = 12, BorderSizePixel = 0, ZIndex = 81,
	}, pk)
	corner(okBtn, 8)
	stroke(okBtn, C.accent)
	okBtn.MouseButton1Click:Connect(function() pk.Visible = false end)

	function P.update(noApply)
		local col = Color3.fromHSV(P.h, P.s, P.v)
		sv.BackgroundColor3 = Color3.fromHSV(P.h, 1, 1)
		svCur.Position = UDim2.fromScale(P.s, 1 - P.v)
		hueCur.Position = UDim2.fromScale(P.h, 0.5)
		prev.BackgroundColor3 = col
		hexLbl.Text = hexOf(col)
		if not noApply and P.apply then P.apply(col) end
	end

	svHit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local function f(x, y)
				P.s = math.clamp((x - sv.AbsolutePosition.X) / math.max(sv.AbsoluteSize.X, 1), 0, 1)
				P.v = 1 - math.clamp((y - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1)
				P.update()
			end
			pickDrag = f
			f(i.Position.X, i.Position.Y)
		end
	end)
	hueHit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local function f(x, y)
				P.h = math.clamp((x - hue.AbsolutePosition.X) / math.max(hue.AbsoluteSize.X, 1), 0, 0.999)
				P.update()
			end
			pickDrag = f
			f(i.Position.X, i.Position.Y)
		end
	end)

	for idx, pc in ipairs(PALETTE) do
		local sb = make("TextButton", {
			Position = UDim2.fromOffset(12 + (idx - 1) * 19, 170), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = pc[2],
			Text = "", BorderSizePixel = 0, ZIndex = 82,
		}, pk)
		corner(sb, 4)
		sb.MouseButton1Click:Connect(function()
			local h, ss, vv = pc[2]:ToHSV()
			P.h, P.s, P.v = h, ss, vv
			P.update()
		end)
	end

	picker = P
	return P
end

local function openPicker(title, key, onChange)
	local P = getPicker()
	local h, sat, val = S[key]:ToHSV()
	P.h, P.s, P.v = h, sat, val
	P.title.Text = title
	P.apply = function(col)
		S[key] = col
		onChange()
	end
	P.frame.Visible = true
	P.update(true)
end

function LU.O.ColorPick(card, text, key)
	local r = rowBase(card, 32, text)
	label(r, text, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0.55, -4, 1, 0) })
	local hexTxt = label(r, hexOf(S[key]), {
		Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, -28, 1, 0), TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = C.sub, TextSize = 11,
	})
	local sw = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = S[key], BorderSizePixel = 0,
	}, r)
	corner(sw, 9)
	stroke(sw, C.stroke)
	local btn = make("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1) }, r)
	local function refresh()
		sw.BackgroundColor3 = S[key]
		hexTxt.Text = hexOf(S[key])
	end
	refreshers[#refreshers + 1] = refresh
	btn.MouseButton1Click:Connect(function()
		openPicker(text, key, refresh)
	end)
end

end

function LU.O.Button(card, text, cb, style)
	local r = rowBase(card, 38, text)
	local bg, fg, sc = C.chip, C.text, C.stroke
	if style == "primary" then
		bg, fg, sc = C.accent, DARKTXT, C.accent
	elseif style == "danger" then
		bg, fg, sc = Color3.fromRGB(58, 26, 28), Color3.fromRGB(255, 130, 130), Color3.fromRGB(96, 40, 44)
	end
	local b = make("TextButton", {
		Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = bg, Text = text,
		TextColor3 = fg, Font = FONT_B, TextSize = 12, BorderSizePixel = 0,
	}, r)
	corner(b, 7)
	stroke(b, sc)
	local rest = bg
	b.MouseEnter:Connect(function()
		rest = b.BackgroundColor3
		tw(b, 0.12, { BackgroundColor3 = rest:Lerp(Color3.new(1, 1, 1), 0.1) })
	end)
	b.MouseLeave:Connect(function() tw(b, 0.12, { BackgroundColor3 = rest }) end)
	b.MouseButton1Click:Connect(function() task.spawn(cb) end)
	return b
end

function LU.O.Info(card, text, h)
	local r = rowBase(card, h or 32, text)
	return label(r, text, {
		Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -4, 1, 0), TextColor3 = C.sub, TextSize = 12, TextWrapped = true,
	})
end

------------------------------------------------------------------
-- pesquisa
------------------------------------------------------------------
------------------------------------------------------------------
-- ADAPTADOR STARLIGHT (usa a UI original se a Starlight nao carregou, e nos dialogos)
------------------------------------------------------------------
if LU.lib then
	LU.hid = make("Frame", { Visible = false, Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1 }, mainGui)
end
function LU.ico(name)
	if not (LU.icons and name) then return nil end
	local ok, v = pcall(function() return LU.icons:GetIcon(name, "Material") end)
	return ok and v or nil
end
function LU.mk(parent, method, cfg, idx)
	if not parent then return nil end
	if not idx then
		LU.n = LU.n + 1
		idx = "fh" .. LU.n
	end
	local ok, el = pcall(function() return parent[method](parent, cfg, idx) end)
	if ok and el then return el end
	return nil
end
function LU.proxy(store, el, field)
	return setmetatable({}, {
		__index = store,
		__newindex = function(_, k, v)
			if store[k] == v then return end
			store[k] = v
			if k == "Text" and el then pcall(function() el:Set(field(v)) end) end
		end,
	})
end
function LU.label(m, text)
	return LU.mk(m.gb, "CreateLabel", { Name = text })
end

local function addCategory(name)
	if not LU.lib then return LU.O.addCategory(name) end
	local cat = { subs = {}, name = name, ic = { fills = {}, strokes = {} } }
	cat.btn = make("Frame", { Visible = false, Size = UDim2.fromOffset(1, 1) }, LU.hid)
	cat.bar, cat.subBar = cat.btn, cat.btn
	cat.tab = LU.mk(LU.sec, "CreateTab", { Name = name, Icon = LU.ico(LU.iconNames[name]), Columns = 2 })
	cat.starOk = cat.tab ~= nil
	return cat
end

local function addSub(cat, name)
	if not cat.starOk then return LU.O.addSub(cat, name) end
	local page = make("Frame", {}, LU.hid)
	local row = make("Frame", {}, page)
	local L, R = make("Frame", {}, row), make("Frame", {}, row)
	LU.CT[L] = { col = 1, cat = cat, sub = name }
	LU.CT[R] = { col = 2, cat = cat, sub = name }
	return L, R
end

local function Card(col, title)
	local m = LU.CT[col]
	if not (m and m.col) then return LU.O.Card(col, title) end
	local head = (m.sub ~= title) and (m.sub .. " | " .. title) or title
	local gb = LU.mk(m.cat.tab, "CreateGroupbox", { Name = head, Column = m.col })
	if not gb then return LU.O.Card(col, title) end
	local f = make("Frame", {}, col)
	f:SetAttribute("title", title)
	LU.CT[f] = { gb = gb }
	return f
end

local function Toggle(card, text, key, cb)
	local m = LU.CT[card]
	if not (m and m.gb) then return LU.O.Toggle(card, text, key, cb) end
	local el
	local function push()
		if el then pcall(function() el:Set({ CurrentValue = S[key] and true or false }) end) end
	end
	local function setv(v)
		S[key] = v
		push()
		if cb then task.spawn(cb, v) end
	end
	el = LU.mk(m.gb, "CreateToggle", {
		Name = text, CurrentValue = S[key] and true or false, Style = 2,
		Callback = function(v)
			if (v and true or false) == (S[key] and true or false) then return end
			setv(v and true or false)
		end,
	})
	refreshers[#refreshers + 1] = push
	local title = card:GetAttribute("title")
	local full = (title and title ~= "" and title ~= text) and (title .. ": " .. text) or text
	if not Toggles[key] then ToggleOrder[#ToggleOrder + 1] = key end
	Toggles[key] = { text = full, set = setv }
	return function(v)
		S[key] = v
		push()
	end
end

local function Slider(card, text, key, min, max, step, cb)
	local m = LU.CT[card]
	if not (m and m.gb) then return LU.O.Slider(card, text, key, min, max, step, cb) end
	local el = LU.mk(m.gb, "CreateSlider", {
		Name = text, Range = { min, max }, Increment = step, CurrentValue = S[key],
		Callback = function(v)
			v = tonumber(v)
			if not v or v == S[key] then return end
			S[key] = v
			if cb then cb(v) end
		end,
	})
	refreshers[#refreshers + 1] = function()
		if el then pcall(function() el:Set({ CurrentValue = S[key] }) end) end
	end
end

function LU.dropdown(m, text, options, current, onPick)
	local lb = LU.label(m, text)
	if not lb then return nil end
	return LU.mk(lb, "AddDropdown", {
		Options = options, CurrentOption = current and { current } or {}, MultipleOptions = false, Placeholder = "--",
		Callback = function(o)
			if type(o) == "table" then o = o[1] end
			if o ~= nil then onPick(o) end
		end,
	}, "Dropdown")
end

local function Dropdown(card, text, key, options, cb)
	local m = LU.CT[card]
	if not (m and m.gb) then return LU.O.Dropdown(card, text, key, options, cb) end
	local dd = LU.dropdown(m, text, options, S[key], function(o)
		if o == S[key] then return end
		S[key] = o
		if cb then task.spawn(cb, o) end
	end)
	refreshers[#refreshers + 1] = function()
		if dd then pcall(function() dd:Set({ CurrentOption = { S[key] } }) end) end
	end
end

ColorPick = function(card, text, key)
	local m = LU.CT[card]
	if not (m and m.gb) then return LU.O.ColorPick(card, text, key) end
	local lb = LU.label(m, text)
	local el = lb and LU.mk(lb, "AddColorPicker", {
		CurrentValue = S[key],
		Callback = function(c)
			if typeof(c) == "Color3" and c ~= S[key] then S[key] = c end
		end,
	}, "Color")
	refreshers[#refreshers + 1] = function()
		if el then pcall(function() el:Set({ CurrentValue = S[key] }) end) end
	end
end

local function Button(card, text, cb, style)
	local m = LU.CT[card]
	if not (m and m.gb) then return LU.O.Button(card, text, cb, style) end
	return LU.mk(m.gb, "CreateButton", { Name = text, Callback = function() task.spawn(cb) end })
end

local function Info(card, text, h)
	local m = LU.CT[card]
	if not (m and m.gb) then return LU.O.Info(card, text, h) end
	local el = LU.mk(m.gb, "CreateParagraph", { Name = "Info", Content = text })
	return LU.proxy({ Text = text }, el, function(v) return { Content = tostring(v) } end)
end

local function runSearch(raw)
	local q = string.lower(raw or "")
	q = q:match("^%s*(.-)%s*$")
	if q == "" then
		if searching then
			searching = false
			for _, e in ipairs(Registry) do
				if e.row.Parent ~= e.card then e.row.Parent = e.card end
			end
			noRes.Visible = false
			refreshView()
		end
		return
	end
	searching = true
	local any = false
	for _, e in ipairs(Registry) do
		if string.find(e.name, q, 1, true) then
			e.row.Parent = resPage
			any = true
		elseif e.row.Parent ~= e.card then
			e.row.Parent = e.card
		end
	end
	noRes.Visible = not any
	refreshView()
end
searchBox:GetPropertyChangedSignal("Text"):Connect(function() runSearch(searchBox.Text) end)

------------------------------------------------------------------
-- BOTAO AIM (mobile)
------------------------------------------------------------------
local aimBtn = make("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -20, 0.5, 0), Size = UDim2.fromOffset(60, 60),
	BackgroundColor3 = C.accent, Text = "AIM", TextColor3 = DARKTXT, Font = FONT_B,
	TextSize = 15, Visible = false, ZIndex = 40, AutoButtonColor = false,
}, mainGui)
corner(aimBtn, 30)
aimBtn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		if S.AimKey == "Button Toggle" then
			AimToggled = not AimToggled
			aimBtn.BackgroundColor3 = AimToggled and Color3.fromRGB(70, 200, 110) or C.accent
		else
			AimHeld = true
		end
	end
end)
track(UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		AimHeld = false
	end
end))

local function selPlayer()
	if S.SelPlayer == "" then return nil end
	return Players:FindFirstChild(S.SelPlayer)
end

------------------------------------------------------------------
-- DADOS / PRESETS / KEYBINDS / JOGO
------------------------------------------------------------------
local FH = {
	FILE = "FelpzHub_data.json",
	LOADER_URL = "https://raw.githubusercontent.com/felpz566/FelpzHub/refs/heads/main/FelpzHub.lua",
	PID = tostring(game.PlaceId),
	GameName = tostring(game.Name),
	Data = { presets = {}, order = {}, games = {} },
	SKIP = { KeyCard = true, SelPlayer = true, WlPick = true, Spectate = true, GameAuto = true, AutoQueue = true, Ghost = true, CalCross = true, DrawOffX = true, DrawOffY = true, DrawScaleX = true, DrawScaleY = true },
	chips = {},
	pins = {},
	lists = {},
	edit = false,
}
FH.LOADER = 'loadstring(game:HttpGet("' .. FH.LOADER_URL .. '"))()'
FH.LOADER_FILE = 'if not game:IsLoaded() then game.Loaded:Wait() end\nrepeat task.wait() until game:GetService("Players").LocalPlayer\n' .. FH.LOADER

task.spawn(function()
	local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
	if ok and type(info) == "table" and info.Name and info.Name ~= "" then
		FH.GameName = tostring(info.Name)
		if FH.refreshGame then pcall(FH.refreshGame) end
	end
end)

function FH.save()
	if not writefile then return false end
	local out = { presets = FH.Data.presets, order = FH.Data.order, games = FH.Data.games, binds = Binds, autoq = S.AutoQueue, theme = S.Theme, wl = FH.wlList(), pins = FH.pinList() }
	return (pcall(function() writefile(FH.FILE, HttpService:JSONEncode(out)) end))
end

function FH.load()
	local d
	if readfile and isfile then
		local ok, r = pcall(function()
			if isfile(FH.FILE) then return HttpService:JSONDecode(readfile(FH.FILE)) end
		end)
		if ok and type(r) == "table" then d = r end
	end
	if d then
		FH.Data.presets = type(d.presets) == "table" and d.presets or {}
		FH.Data.games = type(d.games) == "table" and d.games or {}
		if type(d.binds) == "table" then
			for k, v in pairs(d.binds) do Binds[k] = v end
		end
		if d.autoq ~= nil then S.AutoQueue = d.autoq and true or false end
		if type(d.theme) == "string" then S.Theme = d.theme end
		if type(d.pins) == "table" then
			for _, k in ipairs(d.pins) do
				if type(k) == "string" then FH.pins[k] = true end
			end
		end
		if type(d.wl) == "table" then
			for _, n in ipairs(d.wl) do
				if type(n) == "string" then WL[n] = true end
			end
		end
	end
	local o = {}
	if d and type(d.order) == "table" then
		for _, n in ipairs(d.order) do
			if FH.Data.presets[n] then o[#o + 1] = n end
		end
	end
	FH.Data.order = o
	if not Binds.__menu then Binds.__menu = "RightShift" end
	local g = FH.Data.games[FH.PID]
	if type(g) == "table" and g.auto ~= nil then S.GameAuto = g.auto and true or false end
end

function FH.snapshot()
	local out = {}
	for k, v in pairs(S) do
		if not FH.SKIP[k] then
			if typeof(v) == "Color3" then
				out[k] = { __c = { v.R, v.G, v.B } }
			elseif type(v) == "boolean" or type(v) == "number" or type(v) == "string" then
				out[k] = v
			end
		end
	end
	return out
end

function FH.apply(snap)
	if type(snap) ~= "table" then return end
	for k, v in pairs(snap) do
		if S[k] ~= nil and not FH.SKIP[k] then
			if type(v) == "table" and v.__c then
				if typeof(S[k]) == "Color3" then S[k] = Color3.new(v.__c[1], v.__c[2], v.__c[3]) end
			elseif type(v) == type(S[k]) then
				if type(v) == "boolean" and Toggles[k] then
					if S[k] ~= v then Toggles[k].set(v) end
				else
					S[k] = v
				end
			end
		end
	end
	uiScale.Scale = S.UiScale
	if FH.Themes and FH.Themes[S.Theme] then FH.applyTheme(S.Theme) end
	for _, f in ipairs(refreshers) do pcall(f) end
	if setfpscap then pcall(setfpscap, S.FpsCap) end
	if S.Silent then pcall(ensureHooks) end
end

function FH.trim(t)
	return (tostring(t or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

function FH.checkName(name, except)
	name = FH.trim(name)
	if name == "" then return nil, "Digite um nome" end
	if #name > 30 then return nil, "Nome muito longo (max 30)" end
	local low = name:lower()
	for n in pairs(FH.Data.presets) do
		if n:lower() == low and n ~= except then return nil, "Ja existe um preset com esse nome" end
	end
	return name
end

function FH.refreshLists()
	if not FH.Data.presets[FH.pick] then FH.pick = FH.Data.order[1] end
	if FH.wlSel and not WL[FH.wlSel] then FH.wlSel = nil end
	if FH.wlPick and not Players:FindFirstChild(FH.wlPick) then FH.wlPick = nil end
	for _, f in ipairs(FH.lists) do pcall(f) end
end

function FH.create(name)
	local n, err = FH.checkName(name)
	if not n then return nil, err end
	FH.Data.presets[n] = FH.snapshot()
	table.insert(FH.Data.order, n)
	FH.save()
	return n
end

function FH.overwrite(n)
	if not FH.Data.presets[n] then return false end
	FH.Data.presets[n] = FH.snapshot()
	FH.save()
	return true
end

function FH.delete(n)
	if not FH.Data.presets[n] then return end
	FH.Data.presets[n] = nil
	for i, v in ipairs(FH.Data.order) do
		if v == n then table.remove(FH.Data.order, i) break end
	end
	for _, g in pairs(FH.Data.games) do
		if type(g) == "table" and g.preset == n then g.preset = nil end
	end
	FH.save()
end

function FH.rename(old, new)
	if not (old and FH.Data.presets[old]) then return nil, "Selecione um preset" end
	local n, err = FH.checkName(new, old)
	if not n then return nil, err end
	if n == old then return n end
	FH.Data.presets[n] = FH.Data.presets[old]
	FH.Data.presets[old] = nil
	for i, v in ipairs(FH.Data.order) do
		if v == old then FH.Data.order[i] = n end
	end
	for _, g in pairs(FH.Data.games) do
		if type(g) == "table" and g.preset == old then g.preset = n end
	end
	FH.save()
	return n
end

-- elementos extras
function FH.U(x)
	Registry[#Registry] = nil
	return x
end

function LU.O.Selector(card, text, getList, getSel, setSel)
	local r = rowBase(card, 36, text)
	label(r, text, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0.28, 0, 1, 0), Font = FONT_B })
	local box = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.new(0.72, -4, 0, 26),
		BackgroundTransparency = 1,
	}, r)
	local function arrow(txt, right)
		local b = make("TextButton", {
			AnchorPoint = Vector2.new(right and 1 or 0, 0), Position = UDim2.new(right and 1 or 0, 0, 0, 0),
			Size = UDim2.fromOffset(26, 26), BackgroundColor3 = C.chip, Text = txt, TextColor3 = C.text,
			Font = FONT_B, TextSize = 13, BorderSizePixel = 0,
		}, box)
		corner(b, 7)
		stroke(b)
		return b
	end
	local prev, nxt = arrow("<", false), arrow(">", true)
	local chip = make("TextLabel", {
		Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1, Text = "",
		TextColor3 = C.text, Font = FONT_B, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
	}, box)
	local function refresh()
		local list, sel = getList(), getSel()
		chip.Text = sel or ((#list == 0) and "(vazio)" or "(nenhum)")
	end
	local function step(d)
		local list = getList()
		if #list == 0 then return end
		local idx, sel = 0, getSel()
		for i, v in ipairs(list) do
			if v == sel then idx = i end
		end
		if idx == 0 then idx = d > 0 and 1 or #list else idx = (idx - 1 + d) % #list + 1 end
		setSel(list[idx])
		FH.refreshLists()
	end
	prev.MouseButton1Click:Connect(function() step(-1) end)
	nxt.MouseButton1Click:Connect(function() step(1) end)
	FH.lists[#FH.lists + 1] = refresh
	refresh()
	return refresh
end

function LU.O.TextInput(card, text, placeholder)
	local r = rowBase(card, 38, text)
	local box = make("TextBox", {
		Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.chip, Text = "",
		PlaceholderText = placeholder or text, PlaceholderColor3 = C.sub, TextColor3 = C.text, Font = FONT, TextSize = 12,
		ClearTextOnFocus = false, BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left,
	}, r)
	corner(box, 7)
	stroke(box)
	make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, box)
	return box
end

function FH.Selector(card, text, getList, getSel, setSel)
	local m = LU.CT[card]
	if not (m and m.gb) then return LU.O.Selector(card, text, getList, getSel, setSel) end
	local el
	local function nm()
		local sel, list = getSel(), getList()
		return text .. ": " .. (sel or ((#list == 0) and "(vazio)" or "(nenhum)"))
	end
	local function refresh()
		if el then pcall(function() el:Set({ Name = nm() }) end) end
	end
	el = LU.mk(m.gb, "CreateButton", {
		Name = nm(),
		Callback = function()
			local list = getList()
			if #list == 0 then return end
			local idx, sel = 0, getSel()
			for i, v in ipairs(list) do
				if v == sel then idx = i end
			end
			setSel(list[idx % #list + 1])
			FH.refreshLists()
		end,
	})
	FH.lists[#FH.lists + 1] = refresh
	return refresh
end

function FH.Drop(card, text, getList, getSel, setSel)
	local m = LU.CT[card]
	if not (m and m.gb) then return FH.Selector(card, text, getList, getSel, setSel) end
	LU.dropdown(m, text, getList(), getSel(), function(o)
		if o ~= getSel() then setSel(o) end
	end)
end

function FH.TextInput(card, text, placeholder)
	local m = LU.CT[card]
	if not (m and m.gb) then return LU.O.TextInput(card, text, placeholder) end
	local store = { Text = "" }
	local el = LU.mk(m.gb, "CreateInput", {
		Name = text, PlaceholderText = placeholder or text, CurrentValue = "",
		Callback = function(t) store.Text = tostring(t or "") end,
	})
	return LU.proxy(store, el, function(v) return { CurrentValue = tostring(v) } end)
end

-- jogo
function FH.entry()
	local g = FH.Data.games[FH.PID]
	return type(g) == "table" and g or nil
end

function FH.statusText()
	local g = FH.entry()
	if not g then return "nao salvo" end
	if g.preset and FH.Data.presets[g.preset] then
		return "preset '" .. g.preset .. "'" .. (g.auto == false and " (auto desligado)" or "")
	end
	return "salvo, sem preset"
end

function FH.bind(preset)
	FH.Data.games[FH.PID] = { name = FH.GameName, preset = preset, auto = S.GameAuto and true or false }
	FH.save()
	if FH.refreshGame then pcall(FH.refreshGame) end
end

function FH.loadGame(silent)
	local g = FH.entry()
	if not (g and g.preset and FH.Data.presets[g.preset]) then
		if not silent then notify("Nenhum preset salvo para este jogo") end
		return false
	end
	FH.apply(FH.Data.presets[g.preset])
	notify("Preset '" .. g.preset .. "' carregado")
	return true
end

function FH.autoName()
	local base = FH.trim(FH.GameName):sub(1, 24)
	if base == "" then base = "Jogo " .. FH.PID:sub(1, 12) end
	local n, i = base, 2
	while not FH.checkName(n) do
		n = base .. " (" .. i .. ")"
		i = i + 1
	end
	return n
end

function FH.saveForGame()
	local n = FH.create(FH.autoName())
	if not n then notify("Falha ao criar preset") return end
	FH.bind(n)
	FH.refreshLists()
	notify("Jogo salvo com o preset '" .. n .. "'")
end

function FH.queue()
	if not S.AutoQueue then return end
	local q = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
	if q then pcall(q, "if not getgenv().FH_NoQueue then " .. FH.LOADER .. " end") end
end

function FH.gameLoader()
	return "-- Felpz Hub | so executa neste jogo (GameId " .. tostring(game.GameId) .. ")\nif game.GameId ~= " .. tostring(game.GameId) .. " then return end\n" .. FH.LOADER_FILE
end

function FH.autoexec(name, content)
	if type(name) ~= "string" then name = "FelpzHub.lua" end
	if type(content) ~= "string" then content = FH.LOADER_FILE end
	if not (writefile and isfile) then notify("writefile indisponivel") return end
	local okDirs = {}
	for _, d in ipairs({ "../Autoexecute/", "../autoexecute/", "../autoexec/", "../Autoexec/" }) do
		local path = d .. name
		pcall(writefile, path, content)
		local e = false
		pcall(function() e = isfile(path) end)
		if e then okDirs[#okDirs + 1] = d end
	end
	if #okDirs > 0 then
		notify("Instalado em " .. table.concat(okDirs, ", "))
	else
		notify("Nao deu. Use 'Copiar loader' e salve na pasta autoexec")
	end
end

FH.load()

-- WHITELIST / TEMAS / ANTI VOID
function FH.wlList()
	local t = {}
	for n in pairs(WL) do t[#t + 1] = n end
	table.sort(t)
	return t
end

FH.Themes = {}
FH.ThemeNames = { "Escuro", "Roxo", "Azul", "Vermelho", "Verde", "Rosa", "Claro", "Personalizado" }
FH.curTheme = "Escuro"
do
	local base = {}
	for k, v in pairs(C) do base[k] = v end
	FH.Themes.Escuro = base
	local function T(name, a)
		local th = {}
		for k, v in pairs(a) do th[k] = Color3.fromRGB(v[1], v[2], v[3]) end
		FH.Themes[name] = th
	end
	T("Roxo", { bg = {13, 12, 18}, top = {17, 15, 24}, card = {21, 19, 30}, stroke = {44, 38, 66}, line = {33, 29, 48}, chip = {30, 27, 44}, off = {52, 47, 76}, accent = {160, 120, 255}, accentDim = {50, 40, 88}, text = {238, 236, 248}, sub = {135, 130, 160}, onAccent = {18, 14, 30} })
	T("Azul", { bg = {11, 14, 20}, top = {14, 18, 26}, card = {18, 23, 33}, stroke = {34, 46, 66}, line = {27, 36, 52}, chip = {24, 32, 47}, off = {44, 58, 82}, accent = {70, 150, 255}, accentDim = {26, 44, 78}, text = {234, 240, 250}, sub = {122, 136, 160}, onAccent = {8, 16, 30} })
	T("Vermelho", { bg = {16, 12, 12}, top = {21, 15, 15}, card = {26, 19, 19}, stroke = {56, 34, 34}, line = {42, 27, 27}, chip = {38, 26, 26}, off = {68, 44, 44}, accent = {255, 80, 90}, accentDim = {74, 28, 32}, text = {248, 236, 236}, sub = {156, 128, 128}, onAccent = {30, 8, 10} })
	T("Verde", { bg = {11, 15, 13}, top = {14, 19, 16}, card = {18, 24, 20}, stroke = {34, 56, 44}, line = {27, 42, 33}, chip = {24, 38, 30}, off = {44, 70, 56}, accent = {80, 220, 130}, accentDim = {26, 70, 44}, text = {234, 248, 240}, sub = {120, 152, 134}, onAccent = {6, 28, 16} })
	T("Rosa", { bg = {17, 12, 15}, top = {22, 15, 19}, card = {27, 19, 24}, stroke = {62, 36, 50}, line = {46, 28, 38}, chip = {40, 26, 34}, off = {72, 44, 60}, accent = {255, 110, 180}, accentDim = {80, 30, 56}, text = {250, 236, 244}, sub = {160, 128, 146}, onAccent = {34, 8, 22} })
	T("Claro", { bg = {240, 240, 243}, top = {248, 248, 250}, card = {255, 255, 255}, stroke = {214, 214, 222}, line = {232, 232, 238}, chip = {238, 238, 244}, off = {206, 206, 218}, accent = {30, 30, 36}, accentDim = {225, 225, 232}, text = {24, 24, 28}, sub = {110, 110, 122}, onAccent = {250, 250, 252} })
end

function FH.applyTheme(name, force)
	local th = FH.Themes[name]
	if not th or (name == FH.curTheme and not force) then return end
	local old = {}
	for k, v in pairs(C) do old[k] = v end
	local function fix(d, prop)
		local cur = d[prop]
		for k, v in pairs(old) do
			if v == cur then
				d[prop] = th[k]
				return
			end
		end
	end
	for _, d in ipairs(mainGui:GetDescendants()) do
		if d:IsA("GuiObject") then
			fix(d, "BackgroundColor3")
			if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then fix(d, "TextColor3") end
			if d:IsA("TextBox") then fix(d, "PlaceholderColor3") end
			if d:IsA("ScrollingFrame") then fix(d, "ScrollBarImageColor3") end
		elseif d:IsA("UIStroke") then
			fix(d, "Color")
		end
	end
	for k, v in pairs(th) do C[k] = v end
	FH.curTheme = name
	for _, f in ipairs(refreshers) do pcall(f) end
end

FH.avAcc, FH.avCool = 0, 0
track(LocalPlayer.CharacterAdded:Connect(function() FH.safe = nil end))
track(RunService.Heartbeat:Connect(function(dt)
	if Unloaded or not S.AntiVoid or FH.ghost then return end
	local ch = LocalPlayer.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not (hum and root) or hum.Health <= 0 then return end
	local y = root.Position.Y
	local kill = workspace.FallenPartsDestroyHeight
	if hum.FloorMaterial ~= Enum.Material.Air and y > kill + 100 then
		FH.avAcc = FH.avAcc + dt
		if FH.avAcc >= 0.3 then
			FH.avAcc = 0
			FH.safe = root.CFrame
		end
	end
	if tick() < FH.avCool then return end
	local limit = kill + 60
	if FH.safe then limit = math.max(limit, FH.safe.Position.Y - S.AvDrop) end
	if y < limit then
		FH.avCool = tick() + 1.5
		local dest = FH.safe
		if dest then
			dest = dest + Vector3.new(0, 4, 0)
		else
			local sp = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
			dest = sp and (sp.CFrame + Vector3.new(0, 6, 0)) or CFrame.new(0, 100, 0)
		end
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = dest
		notify("Anti Void: voltou para a posicao segura")
	end
end))

-- MODO GHOST
function FH.ghostOn()
	if FH.ghost then return true end
	local ch = LocalPlayer.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not (hum and root) then return false end
	local wasArch = ch.Archivable
	ch.Archivable = true
	local ok, clone = pcall(function() return ch:Clone() end)
	ch.Archivable = wasArch
	if not ok or not clone then return false end
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("LocalScript") or d:IsA("Script") then d:Destroy() end
	end
	local cr = clone:FindFirstChild("HumanoidRootPart")
	local chum = clone:FindFirstChildOfClass("Humanoid")
	if not (cr and chum) then clone:Destroy() return false end
	clone.Name = "FH_Ghost"
	chum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	cr.Anchored = false
	clone.Parent = workspace
	local home = root.CFrame
	local hide = Vector3.new(home.X, 6000, home.Z)
	local g = { clone = clone, chum = chum, croot = cr, hum = hum, root = root, hide = hide }
	FH.ghost = g
	root.Anchored = true
	root.CFrame = CFrame.new(hide)
	Camera.CameraSubject = chum
	g.conn = RunService.Heartbeat:Connect(function()
		if Unloaded or not (g.clone.Parent and g.root.Parent) then
			FH.ghostOff()
			return
		end
		pcall(function()
			g.chum.WalkSpeed = g.hum.WalkSpeed
			g.chum.UseJumpPower = g.hum.UseJumpPower
			g.chum.JumpPower = g.hum.JumpPower
			g.chum.JumpHeight = g.hum.JumpHeight
			g.chum:Move(g.hum.MoveDirection, false)
			if g.hum.Jump then g.chum.Jump = true end
			if Camera.CameraSubject ~= g.chum then Camera.CameraSubject = g.chum end
			if (g.root.Position - g.hide).Magnitude > 20 then g.root.CFrame = CFrame.new(g.hide) end
			g.root.AssemblyLinearVelocity = Vector3.zero
		end)
	end)
	return true
end

function FH.ghostOff()
	local g = FH.ghost
	if not g then return end
	FH.ghost = nil
	if g.conn then g.conn:Disconnect() end
	pcall(function()
		local dest = (g.croot and g.croot.Parent) and (g.croot.CFrame + Vector3.new(0, 3, 0)) or CFrame.new(g.hide.X, 50, g.hide.Z)
		g.root.CFrame = dest
		g.root.AssemblyLinearVelocity = Vector3.zero
		g.root.Anchored = false
	end)
	pcall(function() Camera.CameraSubject = g.hum end)
	pcall(function() g.clone:Destroy() end)
end
ghostOff = FH.ghostOff

track(LocalPlayer.CharacterRemoving:Connect(function()
	if FH.ghost then
		FH.ghostOff()
		if Toggles.Ghost then Toggles.Ghost.set(false) end
	end
end))

-- CUSTOM / HUD / RESIZE / IMPORT
function FH.buildCustom()
	local a = S.AccentCustom
	local th = {}
	for k, v in pairs(FH.Themes.Escuro) do th[k] = v end
	th.accent = a
	th.accentDim = Color3.new(a.R * 0.25 + 0.08, a.G * 0.25 + 0.08, a.B * 0.25 + 0.08)
	local lum = 0.299 * a.R + 0.587 * a.G + 0.114 * a.B
	th.onAccent = lum > 0.55 and Color3.fromRGB(18, 18, 20) or Color3.fromRGB(250, 250, 252)
	FH.Themes.Personalizado = th
end
FH.buildCustom()
function FH.applyCustom()
	FH.buildCustom()
	FH.applyTheme("Personalizado", true)
	S.Theme = "Personalizado"
	FH.save()
end

function FH.sanitize(snap)
	local out = {}
	if type(snap) ~= "table" then return out end
	for k, v in pairs(snap) do
		if S[k] ~= nil and not FH.SKIP[k] then
			if type(v) == "table" then
				local c = v.__c
				if typeof(S[k]) == "Color3" and type(c) == "table" and type(c[1]) == "number" and type(c[2]) == "number" and type(c[3]) == "number" then
					out[k] = { __c = { c[1], c[2], c[3] } }
				end
			elseif type(v) == type(S[k]) then
				out[k] = v
			end
		end
	end
	return out
end

-- watermark
do
	local wm = make("Frame", {
		Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.top, BorderSizePixel = 0, Visible = S.Watermark,
	}, mainGui)
	corner(wm, 8)
	stroke(wm)
	make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, wm)
	local lbl = make("TextLabel", {
		Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = "Felpz Hub",
		TextColor3 = C.text, Font = FONT_B, TextSize = 12,
	}, wm)
	local acc, n = 0, 0
	track(RunService.RenderStepped:Connect(function(dt)
		acc = acc + dt
		n = n + 1
	end))
	task.spawn(function()
		while not Unloaded do
			pcall(function()
				wm.Visible = S.Watermark
				local fps = acc > 0 and math.floor(n / acc + 0.5) or 0
				acc, n = 0, 0
				local ping = 0
				pcall(function() ping = math.floor(svc("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
				lbl.Text = "Felpz Hub  |  " .. fps .. " fps  |  " .. ping .. " ms  |  " .. os.date("%H:%M")
			end)
			task.wait(0.5)
		end
	end)
end

-- lista de funcoes ativas
do
	local al = make("Frame", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(180, 0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false,
	}, mainGui)
	make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 2),
	}, al)
	local sig = ""
	task.spawn(function()
		while not Unloaded do
			pcall(function()
				al.Visible = S.ArrayList
				if not S.ArrayList then return end
				local names = {}
				for _, key in ipairs(ToggleOrder) do
					if S[key] == true and key ~= "Watermark" and key ~= "ArrayList" and key ~= "KeyCard" and Toggles[key] then
						names[#names + 1] = Toggles[key].text:match(": (.+)$") or Toggles[key].text
					end
				end
				table.sort(names, function(a, b) return #a > #b end)
				local s2 = table.concat(names, "|")
				if s2 == sig then return end
				sig = s2
				for _, ch in ipairs(al:GetChildren()) do
					if ch:IsA("TextLabel") then ch:Destroy() end
				end
				for i, nm in ipairs(names) do
					local l = make("TextLabel", {
						LayoutOrder = i, Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X,
						BackgroundColor3 = C.top, BackgroundTransparency = 0.2, BorderSizePixel = 0, Text = nm,
						TextColor3 = C.accent, Font = FONT_B, TextSize = 12,
					}, al)
					make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10) }, l)
				end
			end)
			task.wait(0.3)
		end
	end)
end

-- redimensionar janela
do
	local h = make("TextButton", {
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -50), Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1, Text = "", ZIndex = 20,
	}, win)
	for _, p in ipairs({ { 14, 14 }, { 8, 14 }, { 14, 8 }, { 2, 14 }, { 8, 8 }, { 14, 2 } }) do
		local d = make("Frame", {
			Position = UDim2.fromOffset(p[1], p[2]), Size = UDim2.fromOffset(3, 3), BackgroundColor3 = C.off,
			BorderSizePixel = 0, ZIndex = 21,
		}, h)
		corner(d, 2)
	end
	local drag, startIn, startSize, startPos = false, nil, nil, nil
	h.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = true
			startIn = i.Position
			startSize = win.AbsoluteSize / uiScale.Scale
			startPos = win.Position
		end
	end)
	track(UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startIn
			local sc = uiScale.Scale
			local vpx = Camera.ViewportSize
			local w = math.clamp(startSize.X + d.X / sc, 460, math.max(460, vpx.X / sc - 10))
			local hh = math.clamp(startSize.Y + d.Y / sc, 320, math.max(320, vpx.Y / sc - 10))
			local rw, rh = (w - startSize.X) * sc, (hh - startSize.Y) * sc
			win.Size = UDim2.fromOffset(w, hh)
			win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + rw / 2, startPos.Y.Scale, startPos.Y.Offset + rh / 2)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
	end))
end

-- CARD DE ATALHOS (centro esquerdo)
function FH.pinList()
	local t = {}
	for k in pairs(FH.pins) do t[#t + 1] = k end
	table.sort(t)
	return t
end

function FH.toggleNames()
	local t = {}
	FH.nameKey = {}
	for _, k in ipairs(ToggleOrder) do
		if not FH.SKIP[k] and Toggles[k] then
			t[#t + 1] = Toggles[k].text
			FH.nameKey[Toggles[k].text] = k
		end
	end
	return t
end

do
	local card = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(190, 0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.top, BorderSizePixel = 0, Visible = false,
	}, mainGui)
	corner(card, 10)
	stroke(card)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card)
	local head = make("TextButton", {
		Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "", LayoutOrder = 0, AutoButtonColor = false,
	}, card)
	label(head, "Atalhos", { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -40, 1, 0), Font = FONT_B, TextSize = 12 })
	local arrow = label(head, "v", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.fromOffset(14, 28),
		TextColor3 = C.sub, Font = FONT_B, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
	})
	local body = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1 }, card)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, body)
	make("UIPadding", { PaddingBottom = UDim.new(0, 6) }, body)
	local collapsed, startPos = false, card.Position
	head.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			startPos = card.Position
		end
	end)
	head.MouseButton1Click:Connect(function()
		if card.Position ~= startPos then return end
		collapsed = not collapsed
		body.Visible = not collapsed
		arrow.Text = collapsed and ">" or "v"
	end)
	makeDraggable(head, card)
	local rows, sig = {}, ""
	function FH.cardFlash(key)
		local r = rows[key]
		if r then
			r.btn.BackgroundTransparency = 0.55
			tw(r.btn, 0.5, { BackgroundTransparency = 1 })
		end
	end
	task.spawn(function()
		while not Unloaded do
			pcall(function()
				local keys = {}
				for _, k in ipairs(ToggleOrder) do
					if not FH.SKIP[k] and Toggles[k] and (FH.pins[k] or Binds[k]) then keys[#keys + 1] = k end
				end
				card.Visible = S.KeyCard and #keys > 0
				local s2 = table.concat(keys, "|")
				if s2 ~= sig then
					sig = s2
					for _, r in pairs(rows) do r.btn:Destroy() end
					rows = {}
					for i, k in ipairs(keys) do
						local btn = make("TextButton", {
							Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = C.accentDim, BackgroundTransparency = 1,
							BorderSizePixel = 0, Text = "", AutoButtonColor = false, LayoutOrder = i,
						}, body)
						label(btn, Toggles[k].text:match(": (.+)$") or Toggles[k].text, {
							Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -96, 1, 0), Font = FONT_B, TextSize = 11,
							TextTruncate = Enum.TextTruncate.AtEnd,
						})
						local st = label(btn, "", {
							AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.fromOffset(80, 24),
							TextXAlignment = Enum.TextXAlignment.Right, Font = FONT_B, TextSize = 11,
						})
						btn.MouseButton1Click:Connect(function()
							Toggles[k].set(not S[k])
							FH.cardFlash(k)
						end)
						rows[k] = { btn = btn, st = st }
					end
				end
				for k, r in pairs(rows) do
					local on = S[k] and true or false
					local kn = Binds[k]
					r.st.Text = (kn and (kn .. "  ") or "") .. (on and "ON" or "OFF")
					r.st.TextColor3 = on and C.accent or C.sub
				end
			end)
			task.wait(0.15)
		end
	end)
end

-- botao "Salvar no jogo" (topo) e dialogo
FH.saveBtn = make("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44 - searchW - 8, 0.5, 0), Size = UDim2.fromOffset(104, 26),
	BackgroundColor3 = C.accent, Text = "Salvar no jogo", TextColor3 = DARKTXT, Font = FONT_B, TextSize = 11,
	BorderSizePixel = 0, Visible = false,
}, topbar)
corner(FH.saveBtn, 13)
function FH.setEdit(on)
	FH.edit = on
	FH.saveBtn.Visible = on
	if on then notify("Configure e toque em 'Salvar no jogo' (topo)") end
end
FH.saveBtn.MouseButton1Click:Connect(function()
	FH.saveForGame()
	FH.setEdit(false)
end)

do
	local ov = make("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
		BorderSizePixel = 0, Active = true, Visible = false, ZIndex = 60,
	}, win)
	local holder = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.min(300, winW - 30), 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
	}, ov)
	local dc = Card(holder, "Salvar jogo")
	FH.dlgInfo = FH.U(Info(dc, "", 30))
	FH.U(FH.Selector(dc, "Preset", function() return FH.Data.order end, function() return FH.pick end, function(v) FH.pick = v end))
	local function close() ov.Visible = false end
	ov.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then close() end
	end)
	FH.U(Button(dc, "Usar preset selecionado", function()
		if not (FH.pick and FH.Data.presets[FH.pick]) then notify("Nenhum preset salvo") return end
		FH.bind(FH.pick)
		FH.apply(FH.Data.presets[FH.pick])
		notify("Jogo salvo com '" .. FH.pick .. "'")
		close()
	end, "primary"))
	FH.U(Button(dc, "Usar configuracao atual", function()
		FH.saveForGame()
		close()
	end))
	FH.U(Button(dc, "Criar novo (configurar agora)", function()
		close()
		FH.setEdit(true)
	end))
	FH.U(Button(dc, "Cancelar", close))
	function FH.openDialog()
		FH.dlgInfo.Text = "Jogo: " .. FH.GameName .. " (" .. FH.PID .. ")"
		FH.refreshLists()
		ov.Visible = true
	end
end

------------------------------------------------------------------
-- CONTEUDO
------------------------------------------------------------------
local K = {}
K.Combat = addCategory("Combate")
K.Visual = addCategory("Visual")
K.Player = addCategory("Jogador")
K.World = addCategory("Mundo")
K.Tp = addCategory("Teleport")
K.Misc = addCategory("Misc")
K.Opt = addCategory("Otimizacao")
K.Bind = addCategory("Keybinds")
K.Cfg = addCategory("Config")
K.Game = addCategory("Game Preset")

local L, R, c

-- COMBATE / Aimbot
L, R = addSub(K.Combat, "Aimbot")
c = Card(L, "Aimbot")
Toggle(c, "Aimbot", "Aimbot")
Toggle(c, "Contar bots/NPCs (ESP, aim, silent, hitbox)", "Bots")
Dropdown(c, "Aim Key", "AimKey", { "Right Click", "Left Click", "Always", "Button", "Button Toggle" })
Dropdown(c, "Aim Method", "AimMethod", { "Camera", "Mouse" })
Dropdown(c, "Aim Part", "AimPart", { "Head", "Torso", "Root", "Closest" })
Toggle(c, "Sticky Target", "Sticky")
Toggle(c, "Wall Check", "WallCheck")
Toggle(c, "Team Check", "TeamCheck")
Dropdown(c, "Prioridade de alvo", "AimPriority", { "Mira", "Distancia", "Vida baixa", "Vida alta" })
Toggle(c, "Somente jogadores visiveis", "VisOnlyAim")
Toggle(c, "Ignorar quem tem ForceField", "IgnoreFF")
c = Card(R, "Ajustes")
Slider(c, "Smoothness (1 = instant)", "AimSmooth", 1, 20, 1)
Slider(c, "Prediction", "AimPredict", 0, 0.3, 0.01)
Slider(c, "Max Distance", "AimMaxDist", 100, 5000, 50)

-- COMBATE / Silent
L, R = addSub(K.Combat, "Silent")
c = Card(L, "Silent Aim")
local setSilent
setSilent = Toggle(c, "Silent Aim", "Silent", function(v)
	if v and not ensureHooks() then setSilent(false) end
end)
Dropdown(c, "Silent Method", "SilentMethod", { "All", "Raycast", "Mouse", "Camera" })
Dropdown(c, "Silent Part (foco)", "SilentPart", { "Head", "Torso", "Root" })
Toggle(c, "Smart Part (escondido -> outra parte)", "SilentSmart")
Toggle(c, "Nao pegar atraves de parede", "SilentWall")
Toggle(c, "Closest Enemy Only (Silent + Line)", "SilentClosest")
c = Card(R, "Ajustes")
Slider(c, "Hit Chance %", "SilentChance", 1, 100, 1)
Slider(c, "Silent Max Distance", "SilentMaxDist", 50, 5000, 50)

-- COMBATE / FOV
L, R = addSub(K.Combat, "FOV")
c = Card(L, "Circulo FOV")
Toggle(c, "Show FOV", "FovShow")
Slider(c, "FOV Radius", "FovRadius", 20, 600, 5)
Dropdown(c, "FOV Origin", "FovOrigin", { "Center", "Mouse" })
Slider(c, "FOV Thickness", "FovThick", 1, 5, 1)
Slider(c, "FOV Sides", "FovSides", 12, 64, 4)
Toggle(c, "FOV Filled", "FovFilled")
Slider(c, "FOV Opacity", "FovAlpha", 0.1, 1, 0.05)
c = Card(R, "Cores e Snap Line")
ColorPick(c, "FOV Color", "FovColor")
ColorPick(c, "FOV Locked Color", "FovLockColor")
Toggle(c, "FOV Line (snap line)", "FovLine")
ColorPick(c, "Line Color", "FovLineColor")
Slider(c, "Line Thickness", "FovLineThick", 1, 5, 1)

-- COMBATE / Hitbox
L, R = addSub(K.Combat, "Hitbox")
c = Card(L, "Hitbox Expander")
Toggle(c, "Hitbox Expander", "Hitbox", function(v)
	if not v then restoreHitboxes() end
end)
Dropdown(c, "Hitbox Part", "HitboxPart", { "HumanoidRootPart", "Head" }, function() restoreHitboxes() end)
Slider(c, "Hitbox Size", "HitboxSize", 2, 40, 1)
Slider(c, "Hitbox Transparency", "HitboxTrans", 0, 1, 0.05)
ColorPick(c, "Hitbox Color", "HitboxColor")
c = Card(R, "Trigger Bot")
Toggle(c, "Trigger Bot (PC)", "Trigger")
Slider(c, "Trigger Delay (s)", "TriggerDelay", 0, 0.5, 0.01)
Slider(c, "Trigger Range", "TriggerRange", 50, 2000, 50)

-- VISUAL / ESP
L, R = addSub(K.Visual, "ESP")
c = Card(L, "ESP")
Toggle(c, "Ativar ESP", "EspEnabled")
Toggle(c, "Team Check", "EspTeamCheck")
Toggle(c, "Somente jogadores visiveis", "VisOnlyEsp")
Toggle(c, "Revelar invisiveis (so na sua tela)", "RevealInvis")
Toggle(c, "Esconder nome original do jogo", "HideGameNames")
Toggle(c, "Show Box", "EspBox")
Dropdown(c, "Box Type", "EspBoxType", { "Outline", "Corner", "Fill" })
Toggle(c, "Show HealthBar", "EspHealth")
Dropdown(c, "Health Side", "EspHealthSide", { "Left", "Right" })
Toggle(c, "Show Skeleton", "EspSkeleton")
Toggle(c, "Show Tracer", "EspTracer")
Dropdown(c, "Tracer Origin", "EspTracerOrigin", { "Bottom", "Center", "Top", "Mouse" })
c = Card(R, "Ajustes")
Slider(c, "Max Distance", "EspMaxDist", 100, 5000, 50)
Slider(c, "Fill Opacity", "EspFillAlpha", 0.05, 1, 0.05)
Slider(c, "Text Size", "EspTextSize", 10, 20, 1)
c = Card(R, "Calibrar offset")
do
	Info(c, "Automatico: toque no centro dos 4 alvos rosa. Ajuste fino: digite os valores e toque em Aplicar.", 48)

	-- ajusta desenho = toque * escala + offset (minimos quadrados por eixo)
	local function fit(taps, targets, axis)
		local n, mt, md = #taps, 0, 0
		for i = 1, n do
			mt = mt + taps[i][axis] / n
			md = md + targets[i][axis] / n
		end
		local num, den = 0, 0
		for i = 1, n do
			local dt = taps[i][axis] - mt
			num = num + dt * (targets[i][axis] - md)
			den = den + dt * dt
		end
		if den < 1 then return nil end
		local a = num / den
		if math.abs(a - 1) < 0.04 then a = 1 end
		if a < 0.4 or a > 2.5 then return nil end
		local b = md - a * mt
		for i = 1, n do
			if math.abs(a * taps[i][axis] + b - targets[i][axis]) > 40 then return nil end
		end
		return a, b
	end

	function View.calibrate()
		if not HAS_DRAWING then notify("Erro: Drawing indisponivel neste executor") return end
		if View.busy then return end
		View.busy = true
		setVisible(false)

		local pink = Color3.fromRGB(255, 60, 255)
		local vp = Camera.ViewportSize
		local spots = { { 0.3, 0.3 }, { 0.7, 0.3 }, { 0.7, 0.7 }, { 0.3, 0.7 } }
		local ring = newDraw("Circle", { Thickness = 2, Radius = 14, NumSides = 32, Filled = false, Color = pink, ZIndex = 20 })
		local hor = newDraw("Line", { Thickness = 2, Color = pink, ZIndex = 20 })
		local ver = newDraw("Line", { Thickness = 2, Color = pink, ZIndex = 20 })

		local gui = make("ScreenGui", { Name = "FH_Calib", ResetOnSpawn = false, DisplayOrder = 999, IgnoreGuiInset = true }, ROOT)
		local shade = make("TextButton", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, Text = "",
			AutoButtonColor = false, BorderSizePixel = 0,
		}, gui)
		local tip = make("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 30),
			BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), Font = FONT_B, TextSize = 15,
		}, shade)
		local cancel = make("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 24), Size = UDim2.fromOffset(120, 34),
			BackgroundColor3 = Color3.fromRGB(28, 28, 31), Text = "Cancelar", TextColor3 = Color3.new(1, 1, 1), Font = FONT_B,
			TextSize = 13, BorderSizePixel = 0,
		}, shade)
		corner(cancel, 8)

		local taps, targets, conns = {}, {}, {}
		local step, lastTap = 1, 0

		local function place()
			local t = Vector2.new(vp.X * spots[step][1], vp.Y * spots[step][2])
			targets[step] = t
			ring.Position = t
			hor.From, hor.To = t - Vector2.new(22, 0), t + Vector2.new(22, 0)
			ver.From, ver.To = t - Vector2.new(0, 22), t + Vector2.new(0, 22)
			ring.Visible, hor.Visible, ver.Visible = true, true, true
			tip.Text = "Toque no centro do alvo rosa (" .. step .. "/" .. #spots .. ")"
		end

		local function close()
			View.closeCalib = nil
			for _, conn in ipairs(conns) do conn:Disconnect() end
			for _, d in ipairs({ ring, hor, ver }) do pcall(function() d:Remove() end) end
			gui:Destroy()
			View.busy = false
			if not Unloaded then setVisible(true) end
		end
		View.closeCalib = close

		conns[1] = shade.InputBegan:Connect(function(input)
			local kind = input.UserInputType
			if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
			local p = input.Position
			local cp, cs = cancel.AbsolutePosition, cancel.AbsoluteSize
			if p.X >= cp.X and p.X <= cp.X + cs.X and p.Y >= cp.Y and p.Y <= cp.Y + cs.Y then return end
			if tick() - lastTap < 0.3 then return end
			lastTap = tick()
			View.refresh()
			taps[step] = Vector2.new(p.X + View.inset.X, p.Y + View.inset.Y)
			step = step + 1
			if step <= #spots then place() return end

			local ax, bx = fit(taps, targets, "X")
			local ay, by = fit(taps, targets, "Y")
			close()
			if ax and ay then
				View.set(bx, by, ax, ay)
				View.show()
				notify(string.format("Calibracao aplicada: X %.1f | Y %.1f", S.DrawOffX, S.DrawOffY))
			else
				notify("Erro: os toques nao bateram com os alvos, tente de novo")
			end
		end)
		conns[2] = cancel.MouseButton1Click:Connect(close)
		place()
	end

	Button(c, "Calibrar automatico", function() View.calibrate() end, "primary")
	local inX = FH.TextInput(c, "Offset X", "Offset X (ex: 72.5)")
	local inY = FH.TextInput(c, "Offset Y", "Offset Y (ex: -20)")
	local inS = FH.TextInput(c, "Escala", "Escala (1 = normal)")
	local info = Info(c, "", 30)

	function View.show()
		info.Text = string.format("Atual: X %.1f | Y %.1f | escala %.3f x %.3f", S.DrawOffX, S.DrawOffY, S.DrawScaleX, S.DrawScaleY)
	end
	View.show()

	local function num(box)
		return tonumber((tostring(box.Text):gsub(",", "."):gsub("%s", "")))
	end

	Button(c, "Aplicar valores", function()
		local x, y, sc = num(inX), num(inY), num(inS)
		if not (x or y or sc) then
			notify("Erro: digite um numero em X, Y ou Escala")
			return
		end
		View.set(x or S.DrawOffX, y or S.DrawOffY, sc or S.DrawScaleX, sc or S.DrawScaleY)
		View.show()
		notify("Calibracao aplicada")
	end)
	Button(c, "Resetar calibracao", function()
		View.set(0, 0, 1, 1)
		View.show()
		notify("Calibracao removida")
	end)
	Toggle(c, "Mostrar cruz de calibracao", "CalCross")
end

c = Card(L, "Diagnostico")
do
	local out
	Button(c, "Por que o ESP nao aparece?", function()
		local lines, drawn, total = {}, 0, 0
		View.refresh()
		for _, plr in ipairs(Bots.targets()) do
			if plr ~= LocalPlayer then
				total = total + 1
				local why, _, root = View.status(plr)
				if not why then
					if Camera:WorldToViewportPoint(root.Position).Z <= 0 then
						why = "atras da camera"
					else
						drawn = drawn + 1
					end
				end
				lines[#lines + 1] = plr.Name .. ": " .. (why or "ok")
			end
		end
		local head = drawn .. " de " .. total .. (S.Bots and " alvos (com bots) com ESP" or " jogadores com ESP")
		if not S.EspEnabled then head = "ESP desligado | " .. head end
		if not HAS_DRAWING then head = "sem Drawing | " .. head end
		if View.lastErr then lines[#lines + 1] = "erro: " .. View.lastErr end
		out.Text = head .. "\n" .. table.concat(lines, "\n", 1, math.min(#lines, 10))
		if setclipboard then pcall(setclipboard, head .. "\n" .. table.concat(lines, "\n")) end
		notify("Diagnostico copiado: " .. head)
	end)
	out = Info(c, "Toque no botao para ver o motivo de cada jogador.", 160)
end

-- VISUAL / Previa
do
	L, R = addSub(K.Visual, "Previa")
	local page = L.Parent.Parent
	c = Card(L, "Previa ao vivo")
	local stage = make("Frame", {
		Size = UDim2.new(1, 0, 0, 330), BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = nextOrder(),
	}, c)
	corner(stage, 10)
	stroke(stage, C.line)
	local function fr(z, col)
		return make("Frame", { BackgroundColor3 = col or Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = z, Visible = false }, stage)
	end
	local function fl(f, ax, ay, bx, by, th, col)
		local dx, dy = bx - ax, by - ay
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset((ax + bx) / 2, (ay + by) / 2)
		f.Size = UDim2.fromOffset(math.max(math.sqrt(dx * dx + dy * dy), 1), th)
		f.Rotation = math.deg(math.atan2(dy, dx))
		f.BackgroundColor3 = col
		f.Visible = true
	end
	local defs = {
		{ -14, 6, 28, 28, 14 }, { -22, 38, 44, 58, 6 }, { -37, 38, 13, 56, 5 }, { 24, 38, 13, 56, 5 },
		{ -22, 98, 21, 68, 5 }, { 1, 98, 21, 68, 5 },
	}
	local parts = {}
	for i, d in ipairs(defs) do
		local f = make("Frame", {
			Size = UDim2.fromOffset(d[3], d[4]), BackgroundColor3 = C.off, BorderSizePixel = 0, ZIndex = 2,
		}, stage)
		corner(f, d[5])
		local st = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 1 }, f)
		parts[i] = { f = f, st = st, dx = d[1], dy = d[2] }
	end
	local boxF = fr(4)
	boxF.BackgroundTransparency = 1
	local boxSt = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5 }, boxF)
	local corners, skel = {}, {}
	for i = 1, 8 do
		corners[i] = fr(5)
		skel[i] = fr(6)
	end
	local tracer = fr(3)
	local hpBG, hpF = fr(5, Color3.new(0, 0, 0)), fr(6)
	hpBG.BackgroundTransparency = 0.35
	local function tl(z)
		local t = make("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(180, 16), BackgroundTransparency = 1, Font = FONT_B,
			TextSize = 13, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.4, ZIndex = z, Visible = false, Text = "",
		}, stage)
		return t
	end
	local nameL, distL, itemL = tl(7), tl(7), tl(7)
	local iconB = make("Frame", {
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 5, Visible = false,
	}, stage)
	corner(iconB, 5)
	local iconSt = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1 }, iconB)
	local blade = fr(6)
	local hint = label(stage, "ESP desligado. Ative em Visual > ESP.", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, -16, 0, 18),
		TextColor3 = C.sub, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8,
	})

	local function upd()
		local sw = stage.AbsoluteSize.X / math.max(uiScale.Scale, 0.01)
		if sw < 40 then return end
		local sh = 330
		local cx = sw / 2
		local bw, bh = 102, 170
		local x, y = cx - 51, 74
		local on = S.EspEnabled
		local pct = 0.5 + 0.5 * math.sin(tick() * 0.9)
		for _, pr in ipairs(parts) do
			pr.f.Position = UDim2.fromOffset(cx + pr.dx, y + pr.dy)
			if on and S.EspChams then
				pr.f.BackgroundColor3 = S.ChamsFill
				pr.f.BackgroundTransparency = S.ChamsFillT
				pr.st.Color = S.ChamsOutline
				pr.st.Transparency = S.ChamsOutT
			else
				pr.f.BackgroundColor3 = C.off
				pr.f.BackgroundTransparency = 0
				pr.st.Transparency = 1
			end
		end
		hint.Visible = not on
		hint.TextColor3 = C.sub
		stage.BackgroundColor3 = C.bg
		if not on then
			boxF.Visible = false
			tracer.Visible = false
			hpBG.Visible = false
			hpF.Visible = false
			nameL.Visible = false
			distL.Visible = false
			itemL.Visible = false
			iconB.Visible = false
			blade.Visible = false
			for i = 1, 8 do corners[i].Visible = false skel[i].Visible = false end
			return
		end

		for i = 1, 8 do corners[i].Visible = false end
		boxF.Visible = false
		if S.EspBox then
			local col = ec("EspBoxColor")
			if S.EspBoxType == "Corner" then
				local lw, lh = bw * 0.3, bh * 0.2
				local pts = {
					{ x, y, x + lw, y }, { x, y, x, y + lh },
					{ x + bw, y, x + bw - lw, y }, { x + bw, y, x + bw, y + lh },
					{ x, y + bh, x + lw, y + bh }, { x, y + bh, x, y + bh - lh },
					{ x + bw, y + bh, x + bw - lw, y + bh }, { x + bw, y + bh, x + bw, y + bh - lh },
				}
				for i = 1, 8 do
					local q = pts[i]
					fl(corners[i], q[1], q[2], q[3], q[4], 2, col)
				end
			else
				boxF.Position = UDim2.fromOffset(x, y)
				boxF.Size = UDim2.fromOffset(bw, bh)
				boxSt.Color = col
				boxF.BackgroundColor3 = col
				boxF.BackgroundTransparency = (S.EspBoxType == "Fill") and (1 - S.EspFillAlpha) or 1
				boxF.Visible = true
			end
		end

		if S.EspTracer then
			local og = S.EspTracerOrigin
			local fx, fy = cx, sh
			if og == "Top" then fy = 0
			elseif og == "Center" then fy = sh / 2
			elseif og ~= "Bottom" then fx, fy = sw * 0.82, sh * 0.12 end
			fl(tracer, fx, fy, cx, (og == "Bottom") and (y + bh) or (y + bh / 2), 1.5, ec("EspTracerColor"))
		else
			tracer.Visible = false
		end

		if S.EspHealth then
			local bx = (S.EspHealthSide == "Left") and (x - 6) or (x + bw + 3)
			hpBG.Position = UDim2.fromOffset(bx - 1, y - 1)
			hpBG.Size = UDim2.fromOffset(5, bh + 2)
			hpBG.Visible = true
			hpF.Position = UDim2.fromOffset(bx, y + bh * (1 - pct))
			hpF.Size = UDim2.fromOffset(3, bh * pct)
			hpF.BackgroundColor3 = S.HealthGradient and Color3.fromHSV(pct * 0.33, 1, 1) or ec("EspHealthColor")
			hpF.Visible = true
		else
			hpBG.Visible = false
			hpF.Visible = false
		end

		if S.EspSkeleton then
			local sc = ec("EspSkelColor")
			local P = {
				H = { cx, y + 20 }, N = { cx, y + 38 }, P = { cx, y + 96 }, LS = { cx - 18, y + 42 }, RS = { cx + 18, y + 42 },
				LH = { cx - 30, y + 90 }, RH = { cx + 30, y + 90 }, LF = { cx - 11, y + 164 }, RF = { cx + 11, y + 164 },
			}
			local ls = { { "H", "N" }, { "N", "P" }, { "N", "LS" }, { "N", "RS" }, { "LS", "LH" }, { "RS", "RH" }, { "P", "LF" }, { "P", "RF" } }
			for i = 1, 8 do
				local a, b = P[ls[i][1]], P[ls[i][2]]
				fl(skel[i], a[1], a[2], b[1], b[2], 1.5, sc)
			end
		else
			for i = 1, 8 do skel[i].Visible = false end
		end

		local ts = S.EspTextSize
		local topOff, botOff = 0, 0
		local function put(t, text, where, col)
			t.Text = text
			t.TextColor3 = col
			t.TextSize = ts
			t.Size = UDim2.fromOffset(180, ts + 2)
			local ty
			if where == "Top" then
				topOff = topOff + ts + 1
				ty = y - topOff - 2
			else
				ty = y + bh + 2 + botOff
				botOff = botOff + ts + 1
			end
			t.Position = UDim2.fromOffset(cx, ty)
			t.Visible = true
		end
		if S.EspName then
			put(nameL, S.EspNameMode == "DisplayName" and "Felpz" or "felpz566", S.EspNamePos, ec("EspNameColor"))
		else
			nameL.Visible = false
		end
		if S.EspDist then
			put(distL, "[42]", S.EspDistPos, ec("EspDistColor"))
		else
			distL.Visible = false
		end
		if S.EspItemName then
			put(itemL, "Faca", S.EspItemPos, ec("EspItemColor"))
		else
			itemL.Visible = false
		end

		if S.EspItemIcon then
			local sz = S.EspIconSize
			local ix = (S.EspHealthSide == "Left") and (x + bw + 5) or (x - sz - 8)
			iconB.Position = UDim2.fromOffset(ix, y)
			iconB.Size = UDim2.fromOffset(sz, sz)
			iconSt.Color = ec("EspItemColor")
			iconB.Visible = true
			fl(blade, ix + sz * 0.2, y + sz * 0.8, ix + sz * 0.8, y + sz * 0.2, math.max(2, sz / 9), ec("EspItemColor"))
		else
			iconB.Visible = false
			blade.Visible = false
		end
	end

	task.spawn(function()
		while not Unloaded do
			if page.Visible and win.Visible then pcall(upd) end
			task.wait(0.05)
		end
	end)

	c = Card(R, "Como funciona")
	Info(c, "Boneco de teste. Reflete ao vivo Box, Corner, Fill, Vida, Skeleton, Tracer, Nome, Distancia, Item, Icone, Cores e Chams.", 78)
	Info(c, "A vida sobe e desce sozinha so para mostrar o gradiente. Ajuste nas abas ESP, Texto, Cores e Chams.", 62)
end

-- VISUAL / Texto
L, R = addSub(K.Visual, "Texto")
c = Card(L, "Nome e Distancia")
Toggle(c, "Show Name", "EspName")
Dropdown(c, "Name Type", "EspNameMode", { "DisplayName", "Username" })
Dropdown(c, "Name Position", "EspNamePos", { "Top", "Bottom" })
Toggle(c, "Show Distance", "EspDist")
Dropdown(c, "Distance Position", "EspDistPos", { "Bottom", "Top" })
c = Card(R, "Item Equipado")
Toggle(c, "Show Item Name", "EspItemName")
Dropdown(c, "Item Name Position", "EspItemPos", { "Bottom", "Top" })
Toggle(c, "Show Item Icon", "EspItemIcon")
Slider(c, "Icon Size", "EspIconSize", 16, 48, 2)

-- VISUAL / Cores
L, R = addSub(K.Visual, "Cores")
c = Card(L, "Cor Geral")
Toggle(c, "Usar cor unica (todos)", "EspUnified")
ColorPick(c, "Cor geral", "EspColor")
Toggle(c, "Rainbow Color", "EspRainbow")
Button(c, "Aplicar cor geral a todos", function()
	for _, k in ipairs({ "EspBoxColor", "EspSkelColor", "EspTracerColor", "EspNameColor", "EspDistColor", "EspItemColor", "EspHealthColor" }) do
		S[k] = S.EspColor
	end
	for _, f in ipairs(refreshers) do pcall(f) end
	notify("Cor aplicada")
end)
c = Card(R, "Cores Individuais")
ColorPick(c, "Alvo em foco (brilho)", "FocusColor")
ColorPick(c, "Box", "EspBoxColor")
ColorPick(c, "Skeleton", "EspSkelColor")
ColorPick(c, "Tracer", "EspTracerColor")
ColorPick(c, "Nome", "EspNameColor")
ColorPick(c, "Distancia", "EspDistColor")
ColorPick(c, "Item", "EspItemColor")
Toggle(c, "Vida em degrade", "HealthGradient")
ColorPick(c, "Barra de vida", "EspHealthColor")

-- VISUAL / Chams
L, R = addSub(K.Visual, "Chams")
c = Card(L, "Chams")
Toggle(c, "ESP Chams", "EspChams")
Toggle(c, "Visible Only (sem wallhack)", "ChamsVisOnly")
c = Card(R, "Cores")
ColorPick(c, "Fill Color", "ChamsFill")
ColorPick(c, "Outline Color", "ChamsOutline")
Slider(c, "Fill Transparency", "ChamsFillT", 0, 1, 0.05)
Slider(c, "Outline Transparency", "ChamsOutT", 0, 1, 0.05)

-- JOGADOR / Movimento
L, R = addSub(K.Player, "Movimento")
c = Card(L, "Velocidade e Pulo")
Toggle(c, "Speed", "Speed", function(v)
	local _, hum = getChar()
	if not hum then return end
	if v then Orig.Walk = hum.WalkSpeed else hum.WalkSpeed = Orig.Walk or 16 end
end)
Dropdown(c, "Speed Mode", "SpeedMode", { "WalkSpeed", "CFrame" }, function()
	local _, hum = getChar()
	if hum and Orig.Walk then hum.WalkSpeed = Orig.Walk end
end)
Slider(c, "Speed Value", "SpeedValue", 16, 200, 1)
Toggle(c, "Jump Power", "Jump", function(v)
	local _, hum = getChar()
	if not hum then return end
	if v then Orig.Jump = hum.JumpPower else hum.JumpPower = Orig.Jump or 50 end
end)
Slider(c, "Jump Value", "JumpValue", 50, 300, 1)
c = Card(R, "Movimento")
Toggle(c, "Infinite Jump", "InfJump")
Toggle(c, "Noclip", "Noclip", function(v)
	if not v then restoreNoclip() end
end)
Toggle(c, "Spin", "Spin")
Slider(c, "Spin Speed", "SpinSpeed", 1, 60, 1)

-- JOGADOR / Fly e Extras
L, R = addSub(K.Player, "Fly e Extras")
c = Card(L, "Fly")
Toggle(c, "Fly (Space/Ctrl sobem/descem)", "Fly", function(v)
	if not v then stopFly() end
end)
Slider(c, "Fly Speed", "FlySpeed", 10, 300, 5)
c = Card(R, "Extras")
Toggle(c, "Anti Void", "AntiVoid")
Slider(c, "Queda max. (studs)", "AvDrop", 50, 1000, 10)
Toggle(c, "Modo Ghost (invisivel)", "Ghost", function(v)
	if v then
		if not FH.ghostOn() then
			notify("Ghost falhou (sem personagem)")
			Toggles.Ghost.set(false)
		else
			notify("Ghost ON: seu corpo real esta escondido")
		end
	else
		FH.ghostOff()
	end
end)
Toggle(c, "God Mode (client-side)", "God", function(v)
	local _, hum = getChar()
	if not hum then return end
	if v then
		if hum.MaxHealth ~= 1e9 then Orig.MaxHealth = hum.MaxHealth end
	else
		hum.MaxHealth = Orig.MaxHealth or 100
		hum.Health = hum.MaxHealth
	end
end)

-- MUNDO / Ambiente
L, R = addSub(K.World, "Ambiente")
c = Card(L, "Iluminacao")
Toggle(c, "Fullbright", "Fullbright", function(v)
	if not v then restoreLighting() end
end)
Toggle(c, "Time Lock", "TimeLock", function(v)
	if v then Orig.Clock = Lighting.ClockTime elseif Orig.Clock then Lighting.ClockTime = Orig.Clock end
end)
Slider(c, "Time of Day", "TimeValue", 0, 24, 0.5)
c = Card(R, "Fisica e X-Ray")
Toggle(c, "Gravity", "GravityOn", function(v)
	if v then Orig.Gravity = workspace.Gravity elseif Orig.Gravity then workspace.Gravity = Orig.Gravity end
end)
Slider(c, "Gravity Value", "GravityValue", 0, 400, 5)
Toggle(c, "X-Ray (paredes transparentes)", "Xray", function(v)
	task.spawn(xrayApply, v)
end)
Slider(c, "X-Ray Transparency", "XrayAlpha", 0.1, 0.9, 0.05, function()
	if S.Xray then task.spawn(xrayApply, true) end
end)

-- MUNDO / Camera
L, R = addSub(K.World, "Camera")
c = Card(L, "Camera")
Toggle(c, "Camera FOV", "CamFov", function(v)
	if v then Orig.Fov = Camera.FieldOfView else Camera.FieldOfView = Orig.Fov or 70 end
end)
Slider(c, "Camera FOV Value", "CamFovValue", 30, 120, 1)
Toggle(c, "Max Zoom", "MaxZoom", function(v)
	if v then
		Orig.Zoom = LocalPlayer.CameraMaxZoomDistance
		LocalPlayer.CameraMaxZoomDistance = 100000
	elseif Orig.Zoom then
		LocalPlayer.CameraMaxZoomDistance = Orig.Zoom
	end
end)

-- TELEPORT
L, R = addSub(K.Tp, "Teleport")
c = Card(L, "Jogador")
local selLbl = Info(c, "Selecionado: -")
local function refreshSel()
	selLbl.Text = "Selecionado: " .. ((S.SelPlayer ~= "" and S.SelPlayer) or "-")
end
Button(c, "Proximo jogador", function()
	local names = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then names[#names + 1] = p.Name end
	end
	table.sort(names)
	if #names == 0 then
		S.SelPlayer = ""
		refreshSel()
		notify("Sem outros jogadores")
		return
	end
	local idx = 0
	for i, n in ipairs(names) do
		if n == S.SelPlayer then idx = i end
	end
	S.SelPlayer = names[idx % #names + 1]
	refreshSel()
end)
Button(c, "Teleport para selecionado", function()
	local p = selPlayer()
	local _, _, hrp = getChar()
	local th = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if hrp and th then
		hrp.CFrame = th.CFrame * CFrame.new(0, 0, 3)
	else
		notify("Alvo invalido")
	end
end)
Button(c, "Teleport para o mais proximo", function()
	local _, _, hrp = getChar()
	if not hrp then return end
	local best, bd
	for _, p in ipairs(Players:GetPlayers()) do
		local h = p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if h then
			local d = (h.Position - hrp.Position).Magnitude
			if not bd or d < bd then
				best = h
				bd = d
			end
		end
	end
	if best then hrp.CFrame = best.CFrame * CFrame.new(0, 0, 3) else notify("Ninguem por perto") end
end)
c = Card(R, "Posicao")
local savedCF
Button(c, "Salvar posicao", function()
	local _, _, hrp = getChar()
	if hrp then
		savedCF = hrp.CFrame
		notify("Posicao salva")
	end
end)
Button(c, "Ir para posicao salva", function()
	local _, _, hrp = getChar()
	if hrp and savedCF then hrp.CFrame = savedCF else notify("Nada salvo") end
end)
c = Card(R, "Espectar")
Toggle(c, "Spectate selecionado", "Spectate", function(v)
	if not v then
		local _, hum = getChar()
		if hum then Camera.CameraSubject = hum end
	end
end)

-- MISC
L, R = addSub(K.Misc, "Utilidades")
c = Card(L, "Utilidades")
Toggle(c, "Anti AFK", "AntiAFK")
Toggle(c, "Click TP (Ctrl + Click)", "ClickTP")
Slider(c, "FPS Cap", "FpsCap", 30, 240, 10, function(v)
	if setfpscap then pcall(setfpscap, v) end
end)
c = Card(R, "Servidor")
Dropdown(c, "Criterio do hop", "SvCrit", { "Menos pessoas", "Mais pessoas", "Ping menor", "Ping maior", "Aleatorio" })
Slider(c, "Minimo de jogadores", "SvMin", 0, 50, 1)
Button(c, "Server Hop", serverHop, "primary")
Button(c, "Rejoin", rejoin)

-- WHITELIST
do
	L, R = addSub(K.Combat, "Whitelist")
	c = Card(L, "Aplicar em")
	Toggle(c, "Aimbot, Trigger e Hitbox", "WlAim")
	Toggle(c, "Aim Silent", "WlSilent")
	Toggle(c, "ESP (esconde o jogador)", "WlEsp")
	Info(c, "Quem esta na whitelist e ignorado pelas funcoes marcadas acima.", 44)
	c = Card(R, "Adicionar")
	FH.Selector(c, "Servidor", function()
		local t = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then t[#t + 1] = p.Name end
		end
		return t
	end, function() return FH.wlPick end, function(v) FH.wlPick = v end)
	Button(c, "Adicionar a whitelist", function()
		if not FH.wlPick then notify("Selecione um jogador") return end
		WL[FH.wlPick] = true
		notify(FH.wlPick .. " na whitelist")
		FH.save()
		FH.refreshLists()
	end, "primary")
	Button(c, "Adicionar amigos do Roblox", function()
		local n = 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and not WL[p.Name] then
				local ok, f = pcall(function() return LocalPlayer:IsFriendsWith(p.UserId) end)
				if ok and f then
					WL[p.Name] = true
					n = n + 1
				end
			end
		end
		notify(n .. " amigo(s) adicionado(s)")
		FH.save()
		FH.refreshLists()
	end)
	c = Card(R, "Na whitelist")
	FH.Selector(c, "Lista", function() return FH.wlList() end, function() return FH.wlSel end, function(v) FH.wlSel = v end)
	Button(c, "Remover selecionado", function()
		if not FH.wlSel then notify("Selecione alguem da lista") return end
		WL[FH.wlSel] = nil
		FH.wlSel = nil
		FH.save()
		FH.refreshLists()
	end)
	Button(c, "Limpar whitelist", function()
		for n in pairs(WL) do WL[n] = nil end
		FH.wlSel = nil
		FH.save()
		FH.refreshLists()
		notify("Whitelist limpa")
	end, "danger")
	local function later() task.defer(FH.refreshLists) end
	track(Players.PlayerAdded:Connect(later))
	track(Players.PlayerRemoving:Connect(later))
	FH.refreshLists()
end

-- OTIMIZACAO
do
	L, R = addSub(K.Opt, "Otimizar")
	c = Card(L, "Graficos")
	Toggle(c, "Qualidade minima", "OptQuality", Opt.quality)
	Toggle(c, "Sem sombras", "OptShadows", Opt.shadows)
	Toggle(c, "Sem efeitos e particulas", "OptEffects", Opt.effects)
	c = Card(L, "Cenario")
	Toggle(c, "Texturas simples", "OptTextures", Opt.textures)
	Toggle(c, "Agua simples", "OptWater", Opt.water)
	Toggle(c, "Mutar jogo", "OptMute", Opt.mute)
	c = Card(R, "Acoes rapidas")
	local keys = { "OptQuality", "OptShadows", "OptEffects", "OptTextures", "OptWater" }
	Button(c, "Boost FPS (ativar tudo)", function()
		for _, k in ipairs(keys) do
			if Toggles[k] and not S[k] then Toggles[k].set(true) end
		end
		notify("Boost FPS ativado")
	end, "primary")
	Button(c, "Restaurar tudo", function()
		for _, k in ipairs(keys) do
			if Toggles[k] and S[k] then Toggles[k].set(false) end
		end
		if S.OptMute then Toggles.OptMute.set(false) end
		notify("Restaurado")
	end)
	Button(c, "Limpar memoria (GC)", function()
		pcall(collectgarbage, "collect")
		notify("Memoria limpa")
	end)
	Info(c, "Texturas e sombras sao revertidas ao desligar ou ao dar Unload.", 40)
end

-- CONFIG: PRESETS
do
	L, R = addSub(K.Cfg, "Presets")
	c = Card(L, "Novo preset")
	local nameBox = FH.TextInput(c, "Nome do preset", "Nome (criar ou renomear)")
	Button(c, "Criar com a config atual", function()
		local n, err = FH.create(nameBox.Text)
		if not n then notify(err) return end
		FH.pick = n
		nameBox.Text = ""
		FH.refreshLists()
		notify("Preset '" .. n .. "' criado")
	end, "primary")
	Info(c, "O nome nao pode repetir. Para renomear, escreva o novo nome acima e use Renomear.", 48)
	c = Card(L, "Compartilhar")
	local codeBox = FH.TextInput(c, "Codigo", "Cole o codigo aqui")
	Button(c, "Importar (usa o nome acima)", function()
		local raw = FH.trim(codeBox.Text)
		raw = raw:gsub("^FH1:", "")
		local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if not ok or type(data) ~= "table" then notify("Codigo invalido") return end
		local n, err = FH.checkName(nameBox.Text)
		if not n then notify(err) return end
		FH.Data.presets[n] = FH.sanitize(data)
		table.insert(FH.Data.order, n)
		FH.save()
		FH.pick = n
		FH.refreshLists()
		codeBox.Text = ""
		nameBox.Text = ""
		notify("Importado como '" .. n .. "'")
	end, "primary")
	Button(c, "Exportar preset selecionado", function()
		local snap = FH.pick and FH.Data.presets[FH.pick]
		if not snap then notify("Selecione um preset") return end
		if setclipboard then
			setclipboard("FH1:" .. HttpService:JSONEncode(snap))
			notify("Codigo copiado")
		else
			notify("setclipboard indisponivel")
		end
	end)
	c = Card(R, "Meus presets")
	FH.Selector(c, "Preset", function() return FH.Data.order end, function() return FH.pick end, function(v) FH.pick = v end)
	Button(c, "Carregar", function()
		if not (FH.pick and FH.Data.presets[FH.pick]) then notify("Selecione um preset") return end
		FH.apply(FH.Data.presets[FH.pick])
		notify("Preset '" .. FH.pick .. "' carregado")
	end, "primary")
	Button(c, "Salvar por cima (config atual)", function()
		if FH.pick and FH.overwrite(FH.pick) then notify("Preset atualizado") else notify("Selecione um preset") end
	end)
	Button(c, "Renomear", function()
		local old = FH.pick
		local n, err = FH.rename(old, nameBox.Text)
		if not n then notify(err) return end
		FH.pick = n
		nameBox.Text = ""
		FH.refreshLists()
		if FH.refreshGame then FH.refreshGame() end
		notify("Renomeado para '" .. n .. "'")
	end)
	local armed = 0
	local delBtn
	delBtn = Button(c, "Excluir", function()
		if not (FH.pick and FH.Data.presets[FH.pick]) then notify("Selecione um preset") return end
		if os.clock() - armed > 3 then
			armed = os.clock()
			delBtn.Text = "Toque de novo para excluir"
			task.delay(3.1, function()
				if delBtn.Parent and os.clock() - armed >= 3 then delBtn.Text = "Excluir" end
			end)
			return
		end
		armed = 0
		local n = FH.pick
		FH.delete(n)
		FH.refreshLists()
		if FH.refreshGame then FH.refreshGame() end
		delBtn.Text = "Excluir"
		notify("Preset '" .. n .. "' excluido")
	end, "danger")
	FH.refreshLists()
end

-- CONFIG: MENU
do
	L, R = addSub(K.Cfg, "Menu")
	c = Card(L, "Menu")
	Slider(c, "Escala do menu", "UiScale", 0.6, 1.4, 0.05, function(v)
		uiScale.Scale = v
	end)
	Dropdown(c, "Tema", "Theme", FH.ThemeNames, function(v)
		FH.applyTheme(v)
		FH.save()
	end)
	Toggle(c, "Watermark (fps/ping)", "Watermark")
	Toggle(c, "Lista de funcoes ativas", "ArrayList")
	ColorPick(c, "Cor personalizada", "AccentCustom")
	Button(c, "Aplicar cor personalizada", function() FH.applyCustom() end)
	Info(c, "O botao FH abre/fecha o menu. Arraste o canto inferior direito para redimensionar.", 44)
	c = Card(R, "Script")
	do
		local txt = "Licenca: ativa"
		if type(KeyInfo) == "table" then
			if KeyInfo.unlimited then
				txt = "Licenca: permanente"
			elseif KeyInfo.expiresAt then
				txt = "Licenca: ate " .. tostring(KeyInfo.expiresAt):sub(1, 10)
			end
		end
		Info(c, txt, 28)
	end
	Button(c, "Esquecer key salva", function()
		if delfile and isfile and isfile("FelpzHub_key.txt") then
			pcall(delfile, "FelpzHub_key.txt")
			notify("Key removida. Vai pedir de novo na proxima vez")
		else
			notify("Nenhuma key salva")
		end
	end)
	Button(c, "Unload Script", unload, "danger")
	Info(c, "Remove tudo e desfaz as otimizacoes.", 30)
end

-- AVISOS
do
	L, R = addSub(K.Cfg, "Avisos")
	c = Card(L, "Central de avisos")
	local host = make("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder(),
	}, c)
	make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, host)
	local function rebuild()
		for _, ch in ipairs(host:GetChildren()) do
			if ch:IsA("GuiObject") then ch:Destroy() end
		end
		local items = NoteLog.items
		if #items == 0 then
			label(host, "Nenhum aviso ainda.", { Size = UDim2.new(1, 0, 0, 28), TextColor3 = C.sub, TextSize = 12 })
			return
		end
		for i = 1, math.min(#items, 40) do
			local it = items[i]
			local r = make("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.chip, BorderSizePixel = 0, LayoutOrder = i }, host)
			corner(r, 7)
			local col = (it.kind == "ok" and Color3.fromRGB(110, 230, 150)) or (it.kind == "err" and Color3.fromRGB(255, 110, 110)) or C.accent
			local dot = make("Frame", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = col, BorderSizePixel = 0,
			}, r)
			corner(dot, 3)
			label(r, it.text, {
				Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -78, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
			})
			label(r, os.date("%H:%M", it.t), {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.fromOffset(44, 30),
				TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right,
			})
		end
	end
	NoteLog.hook = rebuild
	rebuild()
	Button(c, "Limpar avisos", function()
		table.clear(NoteLog.items)
		rebuild()
	end)
	c = Card(R, "Sobre")
	Info(c, "Guarda os ultimos 60 avisos desta sessao. A barrinha do aviso muda de cor: verde (ok), vermelho (erro) e cor do tema (info).", 78)
end

-- DEBUG
L, R = addSub(K.Cfg, "Debug")
c = Card(L, "Diagnostico")
local dbgLbl = label(c, "", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.sub, TextSize = 12, LayoutOrder = nextOrder(),
})
local function dbgText()
	local ex = "?"
	if identifyexecutor then pcall(function() ex = tostring((identifyexecutor())) end) end
	local n = 0
	for _ in pairs(ESP) do n = n + 1 end
	local lines = {
		"Executor: " .. ex,
		"Drawing: " .. tostring(HAS_DRAWING),
		"Outros jogadores: " .. (#Players:GetPlayers() - 1),
		"Objetos ESP: " .. n,
		"Alvo: " .. (Target and Target.Player.Name or "nenhum"),
		"Silent alvo: " .. (STarget and (STarget.Player.Name .. " / " .. STarget.Part.Name) or "nenhum"),
		"hookmetamethod: " .. tostring(hookmetamethod ~= nil) .. " | hooks: " .. tostring(hooked.Namecall) .. "/" .. tostring(hooked.Index),
		"mousemoverel: " .. tostring(mousemoverel ~= nil) .. " | mouse1click: " .. tostring(mouse1click ~= nil),
		"Aim: " .. tostring(S.Aimbot) .. " | key: " .. S.AimKey .. " | ativo: " .. tostring(aimActive()),
	}
	local any = false
	for k, v in pairs(Errs) do
		any = true
		lines[#lines + 1] = "ERRO " .. k .. ": " .. v
	end
	if not any then lines[#lines + 1] = "Sem erros." end
	return table.concat(lines, "\n")
end
task.spawn(function()
	while not Unloaded do
		pcall(function() dbgLbl.Text = dbgText() end)
		task.wait(0.5)
	end
end)
c = Card(R, "Acoes")
Button(c, "Copiar diagnostico", function()
	if setclipboard then
		setclipboard(dbgText())
		notify("Copiado")
	else
		notify("setclipboard indisponivel")
	end
end)
Info(c, "Se algo nao funcionar, copie o diagnostico e envie para mim.", 40)

-- KEYBINDS
FH.chipRefresh = function()
	for _, e in ipairs(FH.chips) do
		e.chip.Text = (listeningBind == e.key) and "..." or (Binds[e.key] or "Nenhuma")
	end
end
function FH.bindRow(card, key, text)
	local m = LU.CT[card]
	if m and m.gb then
		local lb = LU.label(m, text)
		if lb then
			LU.mk(lb, "AddBind", {
				CurrentValue = Binds[key], HoldToInteract = false,
				Callback = function() end,
				OnChangedCallback = function(b)
					b = tostring(b or "")
					if b == "" or b == "None" or b == "nil" then
						Binds[key] = (key == "__menu") and "RightShift" or nil
					else
						Binds[key] = b
					end
					FH.save()
				end,
			}, "Bind")
		end
		return
	end
	local r = rowBase(card, 34, text)
	label(r, text, {
		Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -96, 1, 0), Font = FONT_B, TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local chip = make("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.fromOffset(90, 24),
		BackgroundColor3 = C.chip, TextColor3 = C.text, Font = FONT_B, TextSize = 11, Text = "", BorderSizePixel = 0,
		AutoButtonColor = false,
	}, r)
	corner(chip, 7)
	stroke(chip)
	FH.chips[#FH.chips + 1] = { key = key, chip = chip }
	chip.MouseButton1Click:Connect(function()
		listeningBind = (listeningBind == key) and nil or key
		FH.chipRefresh()
	end)
end
do
	L, R = addSub(K.Bind, "Atalhos")
	local cl = Card(L, "Atalhos (PC)")
	local cr = Card(R, "Atalhos")
	Info(cl, "Toque na caixa e aperte uma tecla. Esc limpa.", 34)
	FH.bindRow(cl, "__menu", "Abrir/fechar menu")
	local list = {}
	for _, k in ipairs(ToggleOrder) do
		if not FH.SKIP[k] then list[#list + 1] = k end
	end
	local half = math.ceil(#list / 2)
	for i, k in ipairs(list) do
		FH.bindRow(i <= half and cl or cr, k, Toggles[k].text)
	end
	FH.chipRefresh()
end
track(UIS.InputBegan:Connect(function(i, gp)
	if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
	local kn = i.KeyCode.Name
	if listeningBind then
		local key = listeningBind
		listeningBind = nil
		if i.KeyCode == Enum.KeyCode.Escape then
			Binds[key] = (key == "__menu") and "RightShift" or nil
		else
			for k, v in pairs(Binds) do
				if v == kn and k ~= key then
					Binds[k] = (k == "__menu") and "None" or nil
				end
			end
			Binds[key] = kn
		end
		FH.chipRefresh()
		FH.save()
		return
	end
	if gp or UIS:GetFocusedTextBox() then return end
	for key, kname in pairs(Binds) do
		if kname == kn and key ~= "__menu" and Toggles[key] then
			Toggles[key].set(not S[key])
			if FH.cardFlash then FH.cardFlash(key) end
			notify(Toggles[key].text .. ": " .. (S[key] and "ON" or "OFF"))
			break
		end
	end
end))

-- CARD DE ATALHOS (aba)
do
	L, R = addSub(K.Bind, "Card")
	c = Card(L, "Card de atalhos")
	Toggle(c, "Mostrar card (centro esquerdo)", "KeyCard")
	Info(c, "Lista as funcoes com tecla e as que voce adicionar, mostrando ON/OFF. Toque numa linha para ligar/desligar (celular). Arraste pelo titulo.", 84)
	c = Card(R, "Adicionar funcao ao card")
	FH.Selector(c, "Funcao", function() return FH.toggleNames() end, function() return FH.cardPick end, function(v) FH.cardPick = v end)
	Button(c, "Adicionar ao card", function()
		local k = FH.cardPick and FH.nameKey and FH.nameKey[FH.cardPick]
		if not k then notify("Selecione uma funcao") return end
		FH.pins[k] = true
		FH.save()
		notify("Adicionado ao card")
	end, "primary")
	Button(c, "Remover do card", function()
		local k = FH.cardPick and FH.nameKey and FH.nameKey[FH.cardPick]
		if not k then notify("Selecione uma funcao") return end
		FH.pins[k] = nil
		FH.save()
		notify(Binds[k] and "Removido (ainda tem tecla)" or "Removido do card")
	end)
	Button(c, "Limpar card", function()
		FH.pins = {}
		FH.save()
		notify("Card limpo")
	end, "danger")
end

-- GAME PRESET
do
	L, R = addSub(K.Game, "Jogo Atual")
	local cl = Card(L, "Jogo")
	local nameInfo = Info(cl, "", 30)
	local idInfo = Info(cl, "", 28)
	local stInfo = Info(cl, "", 30)
	FH.refreshGame = function()
		nameInfo.Text = "Jogo: " .. FH.GameName
		idInfo.Text = "PlaceId: " .. FH.PID
		stInfo.Text = "Status: " .. FH.statusText()
	end
	Button(cl, "Salvar jogo", function() FH.openDialog() end, "primary")
	Button(cl, "Carregar preset do jogo agora", function() FH.loadGame(false) end)
	Button(cl, "Cancelar edicao", function() FH.setEdit(false) end)
	Toggle(cl, "Carregar automaticamente ao entrar", "GameAuto", function(v)
		local g = FH.entry()
		if g then
			g.auto = v
			FH.save()
			FH.refreshGame()
		end
	end)
	Button(cl, "Remover este jogo", function()
		FH.Data.games[FH.PID] = nil
		FH.save()
		FH.refreshGame()
		notify("Jogo removido")
	end, "danger")
	local cr = Card(R, "Auto-Execute")
	Info(cr, "Para carregar sozinho ao entrar no jogo, o loader precisa estar na pasta autoexec do executor (Delta: Autoexecute; outros executores costumam usar autoexec). Copie o loader e salve la, ou tente instalar automatico.", 110)
	Toggle(cr, "Reexecutar apos teleport/rejoin", "AutoQueue", function() FH.save() end)
	Button(cr, "Copiar loader", function()
		if setclipboard then
			setclipboard(FH.LOADER_FILE)
			notify("Loader copiado")
		else
			notify("setclipboard indisponivel")
		end
	end)
	Button(cr, "Tentar instalar no autoexec", function() FH.autoexec() end)
	Info(cr, "Loader deste jogo: faz uma checagem rapida e so executa quando o GameId bate com o jogo atual.", 48)
	Button(cr, "Copiar loader deste jogo", function()
		if setclipboard then
			setclipboard(FH.gameLoader())
			notify("Loader do jogo copiado")
		else
			notify("setclipboard indisponivel")
		end
	end)
	Button(cr, "Instalar loader deste jogo", function()
		FH.autoexec("FelpzHub_" .. tostring(game.GameId) .. ".lua", FH.gameLoader())
	end)
	FH.refreshGame()
end

-- MODULO: Murderers VS Sheriffs DUELS
do
	local nm = tostring(game.Name):lower()
	local ids = { ["12355337193"] = true, ["135856908115931"] = true }
	if ids[FH.PID] or (nm:find("sheriff", 1, true) and nm:find("murder", 1, true)) then
		FH.mvActive = true
		local KNIFE = { "knife", "blade", "sword", "dagger" }
		local GUN = { "gun", "revolver", "pistol", "sheriff", "rifle" }
		local function scan(container)
			if not container then return nil end
			for _, t in ipairs(container:GetChildren()) do
				if t:IsA("Tool") then
					local n = t.Name:lower()
					for _, k in ipairs(KNIFE) do
						if n:find(k, 1, true) then return "Murderer" end
					end
					for _, k in ipairs(GUN) do
						if n:find(k, 1, true) then return "Sheriff" end
					end
				end
			end
			return nil
		end
		function FH.mvRole(plr)
			local tn = plr.Team and plr.Team.Name:lower() or ""
			if tn:find("murder", 1, true) then return "Murderer" end
			if tn:find("sheriff", 1, true) then return "Sheriff" end
			return scan(plr.Character) or scan(plr:FindFirstChildOfClass("Backpack"))
		end
		ExtraSkip = function(plr)
			if not S.MvOpposite then return false end
			local mine = FH.mvRole(LocalPlayer)
			return mine ~= nil and FH.mvRole(plr) == mine
		end
		ExtraColor = function(plr)
			if not S.MvRoleEsp then return nil end
			local r = FH.mvRole(plr)
			if r == "Murderer" then return S.MvMurdColor end
			if r == "Sheriff" then return S.MvSherColor end
			return nil
		end
		K.Mv = addCategory("MVSD")
		K.Mv.btn.LayoutOrder = K.Game.btn.LayoutOrder
		K.Game.btn.LayoutOrder = K.Game.btn.LayoutOrder + 1
		L, R = addSub(K.Mv, "Funcoes")
		c = Card(L, "Papeis")
		local roleInfo = Info(c, "Seu papel: ?", 30)
		Toggle(c, "ESP por papel (Murderer/Sheriff)", "MvRoleEsp")
		ColorPick(c, "Cor Murderer", "MvMurdColor")
		ColorPick(c, "Cor Sheriff", "MvSherColor")
		c = Card(R, "Combate")
		Toggle(c, "Mirar so no papel oposto", "MvOpposite")
		Info(c, "O papel vem do time ou da arma equipada (faca = Murderer, arma de fogo = Sheriff). Se o jogo nao usar isso, o papel aparece como '?' e o filtro fica desligado.", 90)
		task.spawn(function()
			while not Unloaded do
				pcall(function() roleInfo.Text = "Seu papel: " .. tostring(FH.mvRole(LocalPlayer) or "?") end)
				task.wait(0.5)
			end
		end)
	end
end

-- MODULO: Gunfight Arena
do
	local RS = game:GetService("ReplicatedStorage")
	local nm = tostring(game.Name):lower()
	if nm:find("gunfight", 1, true) or (RS:FindFirstChild("Weapons") and RS:FindFirstChild("Camos")) then
		pcall(function() RS:WaitForChild("Weapons", 5) RS:WaitForChild("Camos", 5) end)
		local selP, selS, selCP, selCS = LocalPlayer:GetAttribute("Primary"), LocalPlayer:GetAttribute("Secondary"), LocalPlayer:GetAttribute("PrimaryCamo"), LocalPlayer:GetAttribute("SecondaryCamo")
		local function names(folderName)
			local out = {}
			local f = RS:FindFirstChild(folderName)
			if f then
				for _, v in ipairs(f:GetChildren()) do out[#out + 1] = v.Name end
			end
			table.sort(out)
			return out
		end
		local function apply(attr, value, what)
			if not value then
				notify("Erro: selecione " .. what .. " primeiro")
				return
			end
			local ok = pcall(function() LocalPlayer:SetAttribute(attr, value) end)
			if ok then
				notify(attr .. " aplicado: " .. value)
			else
				notify("Erro ao aplicar " .. attr)
			end
		end
		K.Gf = addCategory("Gunfight")
		K.Gf.btn.LayoutOrder = K.Game.btn.LayoutOrder
		K.Game.btn.LayoutOrder = K.Game.btn.LayoutOrder + 1
		L, R = addSub(K.Gf, "Armas")
		c = Card(L, "Equipar arma")
		FH.Drop(c, "Primaria", function() return names("Weapons") end, function() return selP end, function(v) selP = v apply("Primary", v, "uma arma") end)
		FH.Drop(c, "Secundaria", function() return names("Weapons") end, function() return selS end, function(v) selS = v apply("Secondary", v, "uma arma") end)
		c = Card(R, "Atual")
		local curInfo = Info(c, "Primaria: ?\nSecundaria: ?", 44)
		Info(c, "Escolher na lista ja equipa na hora (atributos Primary/Secondary). O efeito depende do jogo ler isso na proxima rodada/respawn.", 62)

		L, R = addSub(K.Gf, "Camos")
		c = Card(L, "Aplicar camo")
		FH.Drop(c, "Camo primaria", function() return names("Camos") end, function() return selCP end, function(v) selCP = v apply("PrimaryCamo", v, "um camo") end)
		FH.Drop(c, "Camo secundaria", function() return names("Camos") end, function() return selCS end, function(v) selCS = v apply("SecondaryCamo", v, "um camo") end)
		c = Card(R, "Atual")
		local camoInfo = Info(c, "Camo primaria: ?\nCamo secundaria: ?", 44)

		task.spawn(function()
			while not Unloaded do
				pcall(function()
					curInfo.Text = "Primaria: " .. tostring(LocalPlayer:GetAttribute("Primary") or "?") .. "\nSecundaria: " .. tostring(LocalPlayer:GetAttribute("Secondary") or "?")
					camoInfo.Text = "Camo primaria: " .. tostring(LocalPlayer:GetAttribute("PrimaryCamo") or "?") .. "\nCamo secundaria: " .. tostring(LocalPlayer:GetAttribute("SecondaryCamo") or "?")
				end)
				task.wait(0.7)
			end
		end)
	end
end

do
	local function build(cat)
		local ic = cat.ic
		local hold = make("Frame", { Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1 }, cat.btn)
		local function fill(x, y, w, h, r, rot)
			local f = make("Frame", {
				Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = C.sub, BorderSizePixel = 0,
				Rotation = rot or 0,
			}, hold)
			if r then corner(f, r) end
			ic.fills[#ic.fills + 1] = f
			return f
		end
		local function ring(x, y, w, h, th, r)
			local f = make("Frame", {
				Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, BorderSizePixel = 0,
			}, hold)
			corner(f, r or 99)
			ic.strokes[#ic.strokes + 1] = make("UIStroke", { Color = C.sub, Thickness = th }, f)
			return f
		end
		local function ln(x1, y1, x2, y2, th)
			local dx, dy = x2 - x1, y2 - y1
			local len = math.sqrt(dx * dx + dy * dy)
			fill((x1 + x2) / 2 - len / 2, (y1 + y2) / 2 - th / 2, len, th, 1, math.deg(math.atan2(dy, dx)))
		end
		local n = cat.name
		if n == "Combate" then
			ring(2, 2, 12, 12, 1.5)
			fill(7, 0, 2, 4) fill(7, 12, 2, 4) fill(0, 7, 4, 2) fill(12, 7, 4, 2)
			fill(7, 7, 2, 2, 1)
		elseif n == "Visual" then
			ring(0, 3, 16, 10, 1.5, 5)
			fill(5.5, 5.5, 5, 5, 3)
		elseif n == "Jogador" then
			fill(5, 0, 6, 6, 3)
			fill(2, 8, 12, 8, 4)
		elseif n == "Mundo" then
			ring(1, 1, 14, 14, 1.5)
			ring(5, 1, 6, 14, 1.2)
			fill(1, 7.25, 14, 1.5)
		elseif n == "Teleport" then
			fill(5.5, 8.5, 5, 5, 0, 45)
			ring(3, 0.5, 10, 10, 2)
			fill(7, 4.5, 2, 2, 1)
		elseif n == "Misc" then
			fill(1, 1, 6, 6, 2) fill(9, 1, 6, 6, 2) fill(1, 9, 6, 6, 2) fill(9, 9, 6, 6, 2)
		elseif n == "Otimizacao" then
			ring(1, 1, 14, 14, 1.5)
			ln(8, 8, 12, 4, 1.5)
			fill(6.5, 6.5, 3, 3, 2)
		elseif n == "Keybinds" then
			ring(0, 3, 16, 10, 1.5, 3)
			fill(3, 5.5, 2, 2) fill(7, 5.5, 2, 2) fill(11, 5.5, 2, 2)
			fill(4, 9, 8, 1.5)
		elseif n == "Config" then
			ring(3, 3, 10, 10, 2.5)
			fill(7, 0, 2, 3) fill(7, 13, 2, 3) fill(0, 7, 3, 2) fill(13, 7, 3, 2)
		elseif n == "Game Preset" then
			ring(0, 4, 16, 9, 1.5, 4)
			fill(3, 7.25, 4, 1.5) fill(4.25, 6, 1.5, 4)
			fill(10, 6, 2, 2, 1) fill(12, 8.5, 2, 2, 1)
		elseif n == "Gunfight" then
			fill(1, 3, 13, 4, 1)
			fill(3, 6, 4, 8, 1)
			fill(10, 6, 2, 3, 1)
		elseif n == "MVSD" then
			ring(2, 1, 12, 14, 1.5, 5)
			fill(7, 4.5, 2, 6, 1)
		else
			fill(5, 5, 6, 6, 3)
		end
	end
	for _, cat in ipairs(Cats) do pcall(build, cat) end
end

if LU.lib then
	pcall(function()
		local t = LU.mk(LU.sec, "CreateTab", { Name = "Tema", Icon = LU.ico("palette"), Columns = 2 })
		if t then t:BuildThemeGroupbox(1) end
	end)
end
FH.applyTheme(S.Theme)
selectCat(K.Combat)
if LU.lib then win.Visible = false end
uiScale.Scale = S.UiScale * 0.9
tw(uiScale, 0.4, { Scale = S.UiScale }, Enum.EasingStyle.Back)
if not HAS_DRAWING then notify("Executor sem Drawing: ESP/FOV desativados") end

------------------------------------------------------------------
-- LOOPS
------------------------------------------------------------------
local function targetStep(center)
	if S.Aimbot or (S.FovLine and not S.Silent) then
		if not (Target and S.Sticky and aimActive() and stillValid(Target, center)) then
			Target = findTarget(center)
		end
	else
		Target = nil
	end
	if S.Silent then
		STarget = findSilentTarget(center)
	else
		STarget = nil
	end
end

local function aimStep(dt)
	if not (Target and aimActive()) then return end
	local pos = Target.Part.Position
	if S.AimPredict > 0 then pos = pos + Target.Part.AssemblyLinearVelocity * S.AimPredict end
	if S.AimMethod == "Mouse" and mousemoverel then
		local sp = Camera:WorldToViewportPoint(pos)
		local d = Vector2.new(sp.X, sp.Y) - UIS:GetMouseLocation()
		mousemoverel(d.X / S.AimSmooth, d.Y / S.AimSmooth)
	else
		local goal = CFrame.lookAt(Camera.CFrame.Position, pos)
		local base = math.clamp(1 / S.AimSmooth, 0.02, 1)
		local a = 1 - (1 - base) ^ (math.min(dt, 0.1) * 60)
		Camera.CFrame = Camera.CFrame:Lerp(goal, a)
	end
end

local function fovStep(center)
	if not HAS_DRAWING then return end
	FovCircle.Visible = S.FovShow
	if S.FovShow then
		FovCircle.Position = View.draw(center)
		FovCircle.Radius = S.FovRadius * View.scale()
		FovCircle.NumSides = S.FovSides
		FovCircle.Thickness = S.FovThick
		FovCircle.Filled = S.FovFilled
		FovCircle.Transparency = S.FovAlpha
		FovCircle.Color = (Target or STarget) and S.FovLockColor or S.FovColor
	end
	local lineT = (S.Silent and STarget) or Target
	if CalH then
		local cc = View.draw(viewCenter())
		CalH.From = cc - Vector2.new(30, 0)
		CalH.To = cc + Vector2.new(30, 0)
		CalV.From = cc - Vector2.new(0, 30)
		CalV.To = cc + Vector2.new(0, 30)
		CalH.Visible = S.CalCross
		CalV.Visible = S.CalCross
	end
	if S.FovLine and lineT then
		FovLineObj.From = View.draw(viewCenter())
		FovLineObj.To = View.draw(lineT.Screen)
		FovLineObj.Color = S.FovLineColor
		FovLineObj.Thickness = S.FovLineThick
		FovLineObj.Visible = true
	else
		FovLineObj.Visible = false
	end
end

local function worldStep()
	if S.CamFov then Camera.FieldOfView = S.CamFovValue end
	if S.Fullbright then applyFullbright() end
	if S.TimeLock then Lighting.ClockTime = S.TimeValue end
	if S.GravityOn then workspace.Gravity = S.GravityValue end
	if S.Spectate then
		local plr = selPlayer()
		local hum = plr and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hum then Camera.CameraSubject = hum end
	end
end

RunService:BindToRenderStep("FH_Main", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if Unloaded then return end
	local center = fovOrigin()
	guard("target", targetStep, center)
	guard("aim", aimStep, dt)
	guard("fov", fovStep, center)
	guard("esp", updateESP)
	guard("trigger", triggerStep)
	guard("world", worldStep)
	aimBtn.Visible = S.Aimbot and (S.AimKey == "Button" or S.AimKey == "Button Toggle")
end)

track(RunService.Heartbeat:Connect(function(dt)
	if Unloaded then return end
	guard("player", playerStep, dt)
	guard("hitbox", hitboxStep)
end))

track(RunService.Stepped:Connect(function()
	if Unloaded then return end
	guard("noclip", noclipStep)
end))

task.spawn(function()
	task.wait(1.5)
	if Unloaded then return end
	local g = FH.entry()
	if g and g.auto ~= false and g.preset then pcall(FH.loadGame, true) end
end)
FH.queue()
task.spawn(function()
	while not Unloaded do
		task.wait(600)
		if Unloaded or not KeyCheck then break end
		local ok, _, code = KeyCheck()
		if not ok and (code == "revoked" or code == "expired" or code == "invalid_key") then
			notify("Key invalida: " .. tostring(code))
			if delfile and isfile and isfile("FelpzHub_key.txt") then pcall(delfile, "FelpzHub_key.txt") end
			task.wait(2)
			unload()
			break
		end
	end
end)
notify("Felpz Hub carregado")
