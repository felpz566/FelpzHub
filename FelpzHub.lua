--// Felpz Hub - Roblox (Delta / Xeno / Solara)
--// Menu proprio (sem libs externas). RightShift ou botao "FH" abre/fecha.

local genv = (getgenv and getgenv()) or _G
if genv.FH_Unload then pcall(genv.FH_Unload) end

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
	AimMaxDist = 1500, Sticky = true, WallCheck = false, TeamCheck = false,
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
	-- player
	Speed = false, SpeedMode = "WalkSpeed", SpeedValue = 50,
	Jump = false, JumpValue = 100,
	Noclip = false, InfJump = false, Fly = false, FlySpeed = 60,
	God = false, Spin = false, SpinSpeed = 20,
	-- misc
	AntiAFK = true, Fullbright = false, CamFov = false, CamFovValue = 90,
	MaxZoom = false, ClickTP = false,
	TimeLock = false, TimeValue = 14, GravityOn = false, GravityValue = 196,
	Xray = false, XrayAlpha = 0.6, SelPlayer = "", Spectate = false, FpsCap = 60, UiScale = 1,
}

local PALETTE = {
	{ "White", Color3.fromRGB(255, 255, 255) }, { "Red", Color3.fromRGB(255, 60, 60) },
	{ "Green", Color3.fromRGB(70, 255, 110) }, { "Blue", Color3.fromRGB(70, 120, 255) },
	{ "Yellow", Color3.fromRGB(255, 230, 70) }, { "Cyan", Color3.fromRGB(70, 240, 255) },
	{ "Magenta", Color3.fromRGB(255, 70, 220) }, { "Orange", Color3.fromRGB(255, 150, 50) },
	{ "Purple", Color3.fromRGB(160, 90, 255) }, { "Pink", Color3.fromRGB(255, 130, 190) },
}

local notify = function() end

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
local espGui = make("ScreenGui", { Name = "FH_ESP", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10 }, ROOT)
local mainGui = make("ScreenGui", { Name = "FH_Main", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 100 }, ROOT)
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

local function isTeammate(plr)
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
-- TARGETING (aimbot / silent / fov line compartilham o MESMO alvo)
------------------------------------------------------------------
local Target = nil -- { Player, Part, Screen }
local STarget = nil -- alvo do Silent / snap line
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

local function findTarget(center)
	local best, bestD = nil, S.FovRadius
	local camPos = Camera.CFrame.Position
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and not (S.TeamCheck and isTeammate(plr)) then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 and (hrp.Position - camPos).Magnitude <= S.AimMaxDist then
				for _, n in ipairs(partNames()) do
					local part = char:FindFirstChild(n)
					if part then
						local s2 = screenOf(part)
						if s2 then
							local d = (s2 - center).Magnitude
							if d < bestD and (not S.WallCheck or canSee(part, char)) then
								bestD = d
								best = { Player = plr, Part = part, Screen = s2 }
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
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and not (S.TeamCheck and isTeammate(plr)) then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 then
				local dist = (hrp.Position - camPos).Magnitude
				if dist <= S.SilentMaxDist then
					local ref = char:FindFirstChild("Head") or hrp
					local s2 = screenOf(ref)
					if s2 then
						local sd = (s2 - center).Magnitude
						if sd <= S.FovRadius then
							cands[#cands + 1] = { plr = plr, char = char, dist = dist, sd = sd, ref2 = s2 }
						end
					end
				end
			end
		end
	end
	if #cands == 0 then return nil end
	if S.SilentClosest then
		table.sort(cands, function(a, b) return a.dist < b.dist end)
	else
		table.sort(cands, function(a, b) return a.sd < b.sd end)
	end
	local list = silentPartList()
	for _, c in ipairs(cands) do
		local pick = nil
		for _, n in ipairs(list) do
			local part = c.char:FindFirstChild(n)
			if part and part:IsA("BasePart") then
				if not S.SilentSmart or canSee(part, c.char) then
					pick = part
					break
				end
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

local FovCircle, FovLineObj
if HAS_DRAWING then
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
local R6 = {
	{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
	{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}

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
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local active = S.EspEnabled and hum and hrp and hum.Health > 0
		and not (S.EspTeamCheck and isTeammate(plr))

	local dist = 0
	if active then
		dist = (hrp.Position - Camera.CFrame.Position).Magnitude
		if dist > S.EspMaxDist then active = false end
	end

	-- chams (funciona mesmo fora da tela)
	if active and S.EspChams then
		local h = o.Highlight
		if not h or h.Parent ~= char then
			if h then pcall(function() h:Destroy() end) end
			h = Instance.new("Highlight")
			h.Parent = char
			o.Highlight = h
		end
		h.Adornee = char
		h.FillColor = S.ChamsFill
		h.OutlineColor = S.ChamsOutline
		h.FillTransparency = S.ChamsFillT
		h.OutlineTransparency = S.ChamsOutT
		h.DepthMode = S.ChamsVisOnly and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
		h.Enabled = true
	elseif o.Highlight then
		pcall(function() o.Highlight.Enabled = false end)
	end

	if not active then hide2D(o) return end

	local top = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2.8, 0))
	local bot = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.2, 0))
	if top.Z <= 0 or bot.Z <= 0 then hide2D(o) return end

	local color = espColor()
	local cBox, cSkel, cTrc = ec("EspBoxColor"), ec("EspSkelColor"), ec("EspTracerColor")
	local cName, cDist, cItem = ec("EspNameColor"), ec("EspDistColor"), ec("EspItemColor")
	local h = math.max(math.floor(bot.Y - top.Y), 4)
	local w = math.floor(h * 0.6)
	local cx = math.floor(top.X)
	local x = cx - math.floor(w / 2)
	local y = math.floor(top.Y)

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
		local to = (og == "Bottom") and Vector2.new(cx, y + h) or Vector2.new(cx, y + h / 2)
		setLine(o.Tracer, from, to, cTrc)
	else
		o.Tracer.Visible = false
	end

	-- vida
	if S.EspHealth then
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
	if S.EspSkeleton then
		local list = char:FindFirstChild("UpperTorso") and R15 or R6
		for i = 1, #o.Skel do
			local line = o.Skel[i]
			local pr = list[i]
			if pr then
				local a, b = char:FindFirstChild(pr[1]), char:FindFirstChild(pr[2])
				if a and b then
					local pa = Camera:WorldToViewportPoint(a.Position)
					local pb = Camera:WorldToViewportPoint(b.Position)
					if pa.Z > 0 and pb.Z > 0 then
						setLine(line, Vector2.new(pa.X, pa.Y), Vector2.new(pb.X, pb.Y), cSkel)
					else
						line.Visible = false
					end
				else
					line.Visible = false
				end
			else
				line.Visible = false
			end
		end
	else
		for i = 1, #o.Skel do o.Skel[i].Visible = false end
	end

	-- textos (pilha em cima / embaixo)
	local ts = S.EspTextSize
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
		local ix = (S.EspHealthSide == "Left") and (x + w + 5) or (x - sz - 8)
		if tool.TextureId ~= "" then
			o.VP.Visible = false
			o.Icon.Size = UDim2.fromOffset(sz, sz)
			o.Icon.Image = tool.TextureId
			o.Icon.Position = UDim2.fromOffset(ix, y)
			o.Icon.Visible = true
		else
			o.Icon.Visible = false
			if o.VPTool ~= tool then
				o.VPTool = tool
				o.VPOk = buildToolView(o, tool)
			end
			if o.VPOk then
				o.VP.Size = UDim2.fromOffset(sz, sz)
				o.VP.Position = UDim2.fromOffset(ix, y)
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

local function updateESP()
	if not HAS_DRAWING then return end
	for _, plr in ipairs(Players:GetPlayers()) do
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
			local ok2, err2 = pcall(renderESP, plr, o)
			if ok2 then Errs.renderESP = nil else Errs.renderESP = tostring(err2) end
		end
	end
end

track(Players.PlayerRemoving:Connect(destroyESP))

------------------------------------------------------------------
-- HITBOX / TRIGGER
------------------------------------------------------------------
local HB = setmetatable({}, { __mode = "k" })

local function restoreHitboxes()
	for part, d in pairs(HB) do
		if part and part.Parent then
			part.Size = d.Size
			part.Transparency = d.T
			part.CanCollide = d.C
			part.Color = d.Col
		end
	end
	for part in pairs(HB) do HB[part] = nil end
end

local function hitboxStep()
	if not S.Hitbox then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and not (S.TeamCheck and isTeammate(plr)) then
			local char = plr.Character
			local part = char and char:FindFirstChild(S.HitboxPart)
			if part and part:IsA("BasePart") then
				if not HB[part] then
					HB[part] = { Size = part.Size, T = part.Transparency, C = part.CanCollide, Col = part.Color }
				end
				local s = S.HitboxSize
				part.Size = Vector3.new(s, s, s)
				part.Transparency = S.HitboxTrans
				part.Color = S.HitboxColor
				part.CanCollide = false
				part.Massless = true
			end
		end
	end
end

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
		if plr and plr ~= LocalPlayer and not (S.TeamCheck and isTeammate(plr)) then
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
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
		if S.SpeedMode == "WalkSpeed" then
			hum.WalkSpeed = S.SpeedValue
		else
			local md = hum.MoveDirection
			if md.Magnitude > 0 then hrp.CFrame = hrp.CFrame + md * (S.SpeedValue * dt) end
		end
	end
	if S.Jump then
		hum.UseJumpPower = true
		hum.JumpPower = S.JumpValue
	end
	if S.God then
		if hum.MaxHealth ~= 1e9 then hum.MaxHealth = 1e9 end
		hum.Health = 1e9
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
	local ok, body = pcall(httpGet, "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
	if not ok or not body then notify("Nao consegui listar servidores") return end
	local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok2 or not data or not data.data then notify("Resposta invalida") return end
	for _, sv in ipairs(data.data) do
		if sv.id ~= game.JobId and sv.playing and sv.maxPlayers and sv.playing < sv.maxPlayers then
			notify("Trocando de servidor...")
			TeleportService:TeleportToPlaceInstance(game.PlaceId, sv.id, LocalPlayer)
			return
		end
	end
	notify("Nenhum servidor livre encontrado")
end

------------------------------------------------------------------
-- UNLOAD
------------------------------------------------------------------
local function unload()
	if Unloaded then return end
	Unloaded = true
	pcall(function() RunService:UnbindFromRenderStep("FH_Main") end)
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	for plr in pairs(ESP) do destroyESP(plr) end
	if FovCircle then pcall(function() FovCircle:Remove() end) end
	if FovLineObj then pcall(function() FovLineObj:Remove() end) end
	restoreHitboxes()
	restoreNoclip()
	stopFly()
	restoreLighting()
	pcall(xrayApply, false)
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
	pcall(function() mainGui:Destroy() end)
	pcall(function() espGui:Destroy() end)
	pcall(function() chamFolder:Destroy() end)
	genv.FH_Unload = nil
end
genv.FH_Unload = unload

------------------------------------------------------------------
-- UI (Felpz Hub)
------------------------------------------------------------------
local C = {
	bg = Color3.fromRGB(13, 13, 16), top = Color3.fromRGB(17, 17, 21), card = Color3.fromRGB(21, 21, 26),
	stroke = Color3.fromRGB(42, 42, 52), line = Color3.fromRGB(33, 33, 41), chip = Color3.fromRGB(32, 32, 40),
	off = Color3.fromRGB(52, 52, 64), accent = Color3.fromRGB(150, 110, 255), accentDim = Color3.fromRGB(58, 44, 104),
	text = Color3.fromRGB(236, 236, 242), sub = Color3.fromRGB(140, 140, 156),
}
local FONT, FONT_B = Enum.Font.GothamMedium, Enum.Font.GothamBold

local function corner(o, r)
	make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
end
local function stroke(o, col, th)
	make("UIStroke", { Color = col or C.stroke, Thickness = th or 1 }, o)
end
local function label(parent, text, props)
	local l = make("TextLabel", {
		BackgroundTransparency = 1, Text = text, TextColor3 = C.text, Font = FONT, TextSize = 13,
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
make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 8) }, searchBox)

local content = make("Frame", {
	Position = UDim2.fromOffset(10, 72), Size = UDim2.new(1, -20, 1, -120), BackgroundTransparency = 1,
}, win)

local bottom = make("Frame", {
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 46),
	BackgroundColor3 = C.top, BorderSizePixel = 0,
}, win)
make("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.stroke, BorderSizePixel = 0 }, bottom)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
}, bottom)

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
	Text = "FH", TextColor3 = Color3.new(1, 1, 1), Font = FONT_B, TextSize = 14, ZIndex = 50,
}, mainGui)
corner(floatBtn, 20)

local function setVisible(v) win.Visible = v end
closeBtn.MouseButton1Click:Connect(function() setVisible(false) end)
floatBtn.MouseButton1Click:Connect(function() setVisible(not win.Visible) end)
track(UIS.InputBegan:Connect(function(i, gp)
	if not gp and i.KeyCode == Enum.KeyCode.RightShift then setVisible(not win.Visible) end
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
local noteLbl = make("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(300, 30),
	BackgroundColor3 = C.top, TextColor3 = C.text, Font = FONT, TextSize = 13, Visible = false, ZIndex = 60, Text = "",
}, mainGui)
corner(noteLbl, 15)
stroke(noteLbl, C.accent)
local noteId = 0
notify = function(msg)
	noteId = noteId + 1
	local my = noteId
	noteLbl.Text = msg
	noteLbl.Visible = true
	task.delay(3, function()
		if my == noteId then noteLbl.Visible = false end
	end)
end

-- fps no subtitulo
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
local CAT_COUNT = 8
local Cats = {}
local selCat = nil

local function refreshView()
	for _, cat in ipairs(Cats) do
		local isSel = (cat == selCat)
		local show = isSel and not searching
		cat.subBar.Visible = show
		for _, sub in ipairs(cat.subs) do
			local on = (sub == cat.selSub)
			sub.page.Visible = show and on
			sub.btn.TextColor3 = on and C.text or C.sub
			sub.line.Visible = on
		end
		cat.btn.BackgroundTransparency = isSel and 0 or 1
		cat.btn.TextColor3 = isSel and C.text or C.sub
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

local function addCategory(name)
	local cat = { subs = {} }
	cat.btn = make("TextButton", {
		Size = UDim2.new(1 / CAT_COUNT, 0, 1, -10), BackgroundColor3 = C.chip, BackgroundTransparency = 1,
		Text = name, TextColor3 = C.sub, Font = FONT_B, TextSize = 12, BorderSizePixel = 0, AutoButtonColor = false,
		LayoutOrder = #Cats + 1,
	}, bottom)
	corner(cat.btn, 10)
	cat.bar = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(16, 2),
		BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false,
	}, cat.btn)
	cat.subBar = make("Frame", {
		Position = UDim2.fromOffset(12, 42), Size = UDim2.new(1, -24, 0, 30), BackgroundTransparency = 1, Visible = false,
	}, win)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 18),
		VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
	}, cat.subBar)
	cat.btn.MouseButton1Click:Connect(function() selectCat(cat) end)
	Cats[#Cats + 1] = cat
	return cat
end

local function addSub(cat, name)
	local sub = {}
	sub.btn = make("TextButton", {
		Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = name,
		TextColor3 = C.sub, Font = FONT_B, TextSize = 12, LayoutOrder = #cat.subs + 1,
	}, cat.subBar)
	sub.line = make("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 3), Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false,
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

local function Card(col, title)
	local card = make("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.card,
		BorderSizePixel = 0, LayoutOrder = nextOrder(),
	}, col)
	corner(card, 10)
	stroke(card)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card)
	make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 6) }, card)
	local head = make("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 0 }, card)
	local bar = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 12),
		BackgroundColor3 = C.accent, BorderSizePixel = 0,
	}, head)
	corner(bar, 2)
	label(head, title, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -10, 1, 0), Font = FONT_B, TextSize = 13 })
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

local function Toggle(card, text, key, cb)
	local r = rowBase(card, 32, text)
	label(r, text, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -52, 1, 0) })
	local pill = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.fromOffset(34, 18),
		BackgroundColor3 = C.off, BorderSizePixel = 0,
	}, r)
	corner(pill, 9)
	local knob = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
	}, pill)
	corner(knob, 7)
	local btn = make("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1) }, r)
	local function refresh()
		local on = S[key]
		pill.BackgroundColor3 = on and C.accent or C.off
		knob.Position = on and UDim2.new(0, 18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
	end
	btn.MouseButton1Click:Connect(function()
		S[key] = not S[key]
		refresh()
		if cb then task.spawn(cb, S[key]) end
	end)
	refresh()
	refreshers[#refreshers + 1] = refresh
	return function(v)
		S[key] = v
		refresh()
	end
end

local function Slider(card, text, key, min, max, step, cb)
	local r = rowBase(card, 46, text)
	label(r, text, { Position = UDim2.fromOffset(2, 4), Size = UDim2.new(1, -70, 0, 18) })
	local val = label(r, "", {
		Position = UDim2.new(1, -68, 0, 4), Size = UDim2.fromOffset(66, 18), TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = C.accent, Font = FONT_B, TextSize = 12,
	})
	local bar = make("Frame", {
		Position = UDim2.new(0, 2, 0, 32), Size = UDim2.new(1, -4, 0, 4), BackgroundColor3 = C.off, BorderSizePixel = 0,
	}, r)
	corner(bar, 2)
	local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.accent, BorderSizePixel = 0 }, bar)
	corner(fill, 2)
	local knob = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
	}, bar)
	corner(knob, 6)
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

local function Dropdown(card, text, key, options, cb)
	local r = rowBase(card, 32, text)
	label(r, text, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0.55, -4, 1, 0) })
	local chip = make("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.new(0.45, -4, 0, 22),
		BackgroundColor3 = C.chip, Text = tostring(S[key]), TextColor3 = C.accent, Font = FONT_B, TextSize = 11,
		BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd,
	}, r)
	corner(chip, 11)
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

local function ColorPick(card, text, key)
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

local function Button(card, text, cb)
	local r = rowBase(card, 36, text)
	local b = make("TextButton", {
		Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.accentDim, Text = text,
		TextColor3 = C.text, Font = FONT_B, TextSize = 12, BorderSizePixel = 0,
	}, r)
	corner(b, 8)
	stroke(b, C.accent)
	b.MouseButton1Click:Connect(function() task.spawn(cb) end)
end

local function Info(card, text, h)
	local r = rowBase(card, h or 32, text)
	return label(r, text, {
		Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -4, 1, 0), TextColor3 = C.sub, TextSize = 12, TextWrapped = true,
	})
end

------------------------------------------------------------------
-- pesquisa
------------------------------------------------------------------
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
	BackgroundColor3 = C.accent, Text = "AIM", TextColor3 = Color3.new(1, 1, 1), Font = FONT_B,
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
-- CONTEUDO
------------------------------------------------------------------
local catCombat = addCategory("Combate")
local catVisual = addCategory("Visual")
local catPlayer = addCategory("Jogador")
local catWorld = addCategory("Mundo")
local catTp = addCategory("Teleport")
local catMisc = addCategory("Misc")
local catCfg = addCategory("Config")
local catDbg = addCategory("Debug")

local L, R, c

-- COMBATE / Aimbot
L, R = addSub(catCombat, "Aimbot")
c = Card(L, "Aimbot")
Toggle(c, "Aimbot", "Aimbot")
Dropdown(c, "Aim Key", "AimKey", { "Right Click", "Left Click", "Always", "Button", "Button Toggle" })
Dropdown(c, "Aim Method", "AimMethod", { "Camera", "Mouse" })
Dropdown(c, "Aim Part", "AimPart", { "Head", "Torso", "Root", "Closest" })
Toggle(c, "Sticky Target", "Sticky")
Toggle(c, "Wall Check", "WallCheck")
Toggle(c, "Team Check", "TeamCheck")
c = Card(R, "Ajustes")
Slider(c, "Smoothness (1 = instant)", "AimSmooth", 1, 20, 1)
Slider(c, "Prediction", "AimPredict", 0, 0.3, 0.01)
Slider(c, "Max Distance", "AimMaxDist", 100, 5000, 50)

-- COMBATE / Silent
L, R = addSub(catCombat, "Silent")
c = Card(L, "Silent Aim")
local setSilent
setSilent = Toggle(c, "Silent Aim", "Silent", function(v)
	if v and not ensureHooks() then setSilent(false) end
end)
Dropdown(c, "Silent Method", "SilentMethod", { "All", "Raycast", "Mouse", "Camera" })
Dropdown(c, "Silent Part (foco)", "SilentPart", { "Head", "Torso", "Root" })
Toggle(c, "Smart Part (escondido -> outra parte)", "SilentSmart")
Toggle(c, "Closest Enemy Only (Silent + Line)", "SilentClosest")
c = Card(R, "Ajustes")
Slider(c, "Hit Chance %", "SilentChance", 1, 100, 1)
Slider(c, "Silent Max Distance", "SilentMaxDist", 50, 5000, 50)

-- COMBATE / FOV
L, R = addSub(catCombat, "FOV")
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
L, R = addSub(catCombat, "Hitbox")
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
L, R = addSub(catVisual, "ESP")
c = Card(L, "ESP")
Toggle(c, "Ativar ESP", "EspEnabled")
Toggle(c, "Team Check", "EspTeamCheck")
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

-- VISUAL / Texto
L, R = addSub(catVisual, "Texto")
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
L, R = addSub(catVisual, "Cores")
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
ColorPick(c, "Box", "EspBoxColor")
ColorPick(c, "Skeleton", "EspSkelColor")
ColorPick(c, "Tracer", "EspTracerColor")
ColorPick(c, "Nome", "EspNameColor")
ColorPick(c, "Distancia", "EspDistColor")
ColorPick(c, "Item", "EspItemColor")
Toggle(c, "Vida em degrade", "HealthGradient")
ColorPick(c, "Barra de vida", "EspHealthColor")

-- VISUAL / Chams
L, R = addSub(catVisual, "Chams")
c = Card(L, "Chams")
Toggle(c, "ESP Chams", "EspChams")
Toggle(c, "Visible Only (sem wallhack)", "ChamsVisOnly")
c = Card(R, "Cores")
ColorPick(c, "Fill Color", "ChamsFill")
ColorPick(c, "Outline Color", "ChamsOutline")
Slider(c, "Fill Transparency", "ChamsFillT", 0, 1, 0.05)
Slider(c, "Outline Transparency", "ChamsOutT", 0, 1, 0.05)

-- JOGADOR / Movimento
L, R = addSub(catPlayer, "Movimento")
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
L, R = addSub(catPlayer, "Fly e Extras")
c = Card(L, "Fly")
Toggle(c, "Fly (Space/Ctrl sobem/descem)", "Fly", function(v)
	if not v then stopFly() end
end)
Slider(c, "Fly Speed", "FlySpeed", 10, 300, 5)
c = Card(R, "Extras")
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
L, R = addSub(catWorld, "Ambiente")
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
L, R = addSub(catWorld, "Camera")
c = Card(L, "Camera")
Toggle(c, "Camera FOV", "CamFov", function(v)
	if not v then Camera.FieldOfView = 70 end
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
L, R = addSub(catTp, "Teleport")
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
L, R = addSub(catMisc, "Utilidades")
c = Card(L, "Utilidades")
Toggle(c, "Anti AFK", "AntiAFK")
Toggle(c, "Click TP (Ctrl + Click)", "ClickTP")
Slider(c, "FPS Cap", "FpsCap", 30, 240, 10, function(v)
	if setfpscap then pcall(setfpscap, v) end
end)
c = Card(R, "Servidor")
Button(c, "Rejoin", rejoin)
Button(c, "Server Hop", serverHop)

-- CONFIG
L, R = addSub(catCfg, "Config")
local CFG_FILE = "FelpzHub_config.json"
c = Card(L, "Configuracao")
Button(c, "Salvar config", function()
	if not writefile then
		notify("writefile indisponivel")
		return
	end
	local out = {}
	for k, v in pairs(S) do
		if typeof(v) == "Color3" then
			out[k] = { __c = { v.R, v.G, v.B } }
		else
			out[k] = v
		end
	end
	local ok = pcall(function() writefile(CFG_FILE, HttpService:JSONEncode(out)) end)
	notify(ok and "Config salva" or "Falha ao salvar")
end)
Button(c, "Carregar config", function()
	if not (readfile and isfile and isfile(CFG_FILE)) then
		notify("Nenhuma config salva")
		return
	end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CFG_FILE)) end)
	if not ok or type(data) ~= "table" then
		notify("Config invalida")
		return
	end
	for k, v in pairs(data) do
		if S[k] ~= nil then
			if type(v) == "table" and v.__c then
				S[k] = Color3.new(v.__c[1], v.__c[2], v.__c[3])
			elseif type(v) == type(S[k]) then
				S[k] = v
			end
		end
	end
	uiScale.Scale = S.UiScale
	for _, f in ipairs(refreshers) do pcall(f) end
	if S.Silent then ensureHooks() end
	notify("Config carregada")
end)
c = Card(R, "Menu")
Slider(c, "Escala do menu", "UiScale", 0.6, 1.4, 0.05, function(v)
	uiScale.Scale = v
end)
Info(c, "RightShift ou botao FH abre/fecha. Use a busca no topo para achar qualquer opcao.", 48)
Button(c, "Unload Script", unload)

-- DEBUG
L, R = addSub(catDbg, "Diagnostico")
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

selectCat(catCombat)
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
		FovCircle.Position = center
		FovCircle.Radius = S.FovRadius
		FovCircle.NumSides = S.FovSides
		FovCircle.Thickness = S.FovThick
		FovCircle.Filled = S.FovFilled
		FovCircle.Transparency = S.FovAlpha
		FovCircle.Color = (Target or STarget) and S.FovLockColor or S.FovColor
	end
	local lineT = (S.Silent and STarget) or Target
	if S.FovLine and lineT then
		FovLineObj.From = viewCenter()
		FovLineObj.To = lineT.Screen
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

notify("Felpz Hub carregado")
