--[[
	DDLC Phone (universal)
	A phone in your hand that plays a Doki Doki Literature Club video with sound.
	P = take it out / put it away, V = inspect it, Up / Down or mouse wheel = change video.
	Add your own videos: see the README next to this file. Client-side: only you see and hear it.
	The first run downloads about 21 MB, then 21 more videos (about 210 MB) load while you play.
	To skip those, run this first: getgenv().DDLC_PHONE_NO_FEED = true
	Video edit by REI. Doki Doki Literature Club by Team Salvato. Fan-made, not affiliated.
]]
if not game:IsLoaded() then game.Loaded:Wait() end

local BASE = "https://raw.githubusercontent.com/usernameontopofthesign/script/main/ddlc-wrap/"
local DIR = "DDLCWrap_v1"
local PACKS = {{"phone1.bin", 5991676}, {"phone2.bin", 5997027}, {"phone3.bin", 5982390}, {"phone4.bin", 2854679}}
-- the other videos: name, frames (30 fps), size of each pack. Made from ddlc-phone/feed in the repo
local FEED_BASE = "https://raw.githubusercontent.com/usernameontopofthesign/script/main/ddlc-phone/feed/"
local FEED_DIR = "DDLCPhoneFeed_v1"
local FEED = {
	{"clip01", 690, {5903007, 1685011}},
	{"clip02", 1869, {5892056, 5890015, 5890937, 5898394, 5901302, 1489107}},
	{"clip03", 365, {3696097}},
	{"clip04", 624, {5892891, 2929242}},
	{"clip05", 450, {5887707, 2633749}},
	{"clip06", 715, {5900990, 5889340, 2016569}},
	{"clip07", 300, {5892160, 2080980}},
	{"clip08", 447, {5903050, 124874}},
	{"clip09", 267, {4644126}},
	{"clip10", 669, {5894844, 4595141}},
	{"clip11", 232, {3369160}},
	{"clip12", 252, {5104068}},
	{"clip13", 734, {5885909, 5900688, 5030594}},
	{"clip14", 230, {3315022}},
	{"clip15", 246, {3861109}},
	{"clip16", 208, {5902130, 765081}},
	{"clip17", 450, {5903573, 4227039}},
	{"clip18", 428, {5899234, 2519277}},
	{"clip19", 309, {3531765}},
	{"clip20", 502, {5896072, 1600777}},
	{"clip21", 1610, {5894561, 5881391, 5892511, 5903856, 5896634, 5903880, 1723606}},
}

---------------------------------------------------------------- status text
local player = game:GetService("Players").LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("DDLCPhoneStatus")
if old then old:Destroy() end
local statusGui = Instance.new("ScreenGui")
statusGui.Name = "DDLCPhoneStatus"
statusGui.ResetOnSpawn = false
statusGui.DisplayOrder = 1000
local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 12)
label.Size = UDim2.fromOffset(440, 36)
label.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
label.BackgroundTransparency = 0.15
label.BorderSizePixel = 0
label.Font = Enum.Font.GothamMedium
label.TextSize = 16
label.TextColor3 = Color3.new(1, 1, 1)
label.Parent = statusGui
statusGui.Parent = playerGui
local function status(text, seconds)
	label.Text = text
	if seconds then task.delay(seconds, function() statusGui:Destroy() end) end
end
local function stop(text)
	status(text, 12)
	warn("[DDLC Phone] " .. text)
end

---------------------------------------------------------------- checks
for _, name in ipairs({"getgenv", "getcustomasset", "writefile", "readfile", "isfile", "isfolder", "makefolder"}) do
	if type(getfenv()[name]) ~= "function" then return stop("Your executor is missing " .. name) end
end
-- some executors have getcustomasset but it fails or never returns, so try it before downloading anything
if not isfolder(DIR) then makefolder(DIR) end
local works
task.spawn(function()
	local ok, id = pcall(function()
		writefile(DIR .. "/check.png", "\137PNG\r\n\26\n\0\0\0\rIHDR\0\0\0\1\0\0\0\1\8\6\0\0\0\31\21\196\137\0\0\0\rIDATx\156c\248\207\192\240\31\0\5\0\1\255\137\153=\29\0\0\0\0IEND\174B`\130")
		return getcustomasset(DIR .. "/check.png")
	end)
	works = ok and type(id) == "string" and #id > 0
end)
local waited = os.clock()
while works == nil and os.clock() - waited < 10 do task.wait() end
if not works then return stop("Your executor can't load files (getcustomasset), so the phone won't work") end

---------------------------------------------------------------- download
local function download(url)
	local http = request or http_request or (syn and syn.request)
	if http then
		local ok, res = pcall(http, {Url = url, Method = "GET"})
		if ok and res and res.StatusCode == 200 then return res.Body end
	end
	local ok, body = pcall(function() return game:HttpGet(url) end)
	return ok and body or nil
end
-- a pack is finished when its list exists and every file on it is there
local function installed(name, dir)
	dir = dir or DIR
	local list = ("%s/%s.txt"):format(dir, name)
	if not isfile(list) then return false end
	for file in readfile(list):gmatch("[^\n]+") do
		if not isfile(dir .. "/" .. file) then return false end
	end
	return true
end
local function install(pack, base, dir, batch)
	local name, size = pack[1], pack[2]
	base, dir, batch = base or BASE, dir or DIR, batch or 25
	for try = 1, 4 do
		local data = download(base .. name)
		if data and #data == size and data:sub(1, 4) == "DWP1" then
			local count, at = string.unpack("<I4", data, 5)
			local files = {}
			for n = 1, count do
				local file, bytes
				file, bytes, at = string.unpack("<s1I4", data, at)
				files[n] = {file, bytes}
			end
			local names = {}
			for n, f in ipairs(files) do
				writefile(dir .. "/" .. f[1], data:sub(at, at + f[2] - 1))
				at = at + f[2]
				names[n] = f[1]
				if n % batch == 0 then task.wait() end
			end
			writefile(("%s/%s.txt"):format(dir, name), table.concat(names, "\n"))
			return true
		end
		task.wait(try)
	end
	return false
end
local function installAll(prefix)
	for n, pack in ipairs(PACKS) do
		if pack[1]:sub(1, #prefix) == prefix and not installed(pack[1]) then
			status(("DDLC Phone: downloading %d/%d (first time only)"):format(n, #PACKS))
			local ok, done = pcall(install, pack)
			if not ok or not done then
				if not ok then warn("[DDLC Phone] " .. tostring(done)) end
				return false
			end
		end
	end
	return true
end

-- gets one feed video, unless it is already there. done.txt is written last, so a half finished one is picked up again
local function installVideo(v, alive)
	local name, count, sizes = v[1], v[2], v[3]
	local dir = FEED_DIR .. "/" .. name
	if isfile(dir .. "/done.txt") and isfile(dir .. "/sound.mp3") and isfile(("%s/f_%04d.jpg"):format(dir, count)) then return true end
	for _, folder in ipairs({FEED_DIR, dir}) do
		if not isfolder(folder) then makefolder(folder) end
	end
	for n, size in ipairs(sizes) do
		if not alive() then return false end
		local pack = ("%s_%d.bin"):format(name, n)
		if not installed(pack, dir) and not install({pack, size}, FEED_BASE, dir, 4) then return false end
	end
	writefile(dir .. "/done.txt", tostring(count))
	return true
end

---------------------------------------------------------------- phone
local function startPhone()
	local KEY = Enum.KeyCode.P
	local INSPECT_KEY = Enum.KeyCode.V
	local VOLUME = 0.6
	local RIVALS = game.GameId == 6035872082  -- RIVALS has its own hands and hotbar, so the phone uses those there
	local PHONE_POS = Vector3.new(0.62, -0.22, -1.45)  -- right, up, forward from your eyes

	local env = getgenv()
	if env.REI_PHONE then pcall(env.REI_PHONE) end
	local token = {}
	env.REI_PHONE_TOKEN = token  -- older copies stop as soon as this changes

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local CAS = game:GetService("ContextActionService")
	local gui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local dead, open, shown = false, false, 0
	pcall(function() RunService:UnbindFromRenderStep("ReiPhone") end)
	for _, root in ipairs({gui, workspace, game:GetService("SoundService")}) do
		for _, x in ipairs(root:GetChildren()) do
			if x.Name:sub(1, 8) == "ReiPhone" then x:Destroy() end
		end
	end
	local conns, trash = {}, {}
	local function keep(x) trash[#trash + 1] = x return x end
	local function new(class, props, parent)
		local x = Instance.new(class)
		for k, v in pairs(props) do x[k] = v end
		x.Parent = parent
		return x
	end

	---------------------------------------------------------------- video + sound
	-- video 1 comes with the script. More can sit in the PhoneFeed folder, listed in feed.txt as: folder frames fps
	local SS = game:GetService("SoundService")
	local videos = {{path = DIR .. "/v_%03d.jpg", sound = DIR .. "/sound.mp3", count = 702, fps = 60, fit = Enum.ScaleType.Crop}}
	local own = {}
	if isfile("PhoneFeed/feed.txt") then
		for folder, count, fps in readfile("PhoneFeed/feed.txt"):gmatch("(%S+) (%d+) (%d+)") do
			if isfile("PhoneFeed/" .. folder .. "/f_0001.jpg") and isfile(("PhoneFeed/%s/f_%04d.jpg"):format(folder, count)) and isfile("PhoneFeed/" .. folder .. "/sound.mp3") then own[folder .. " " .. count] = true videos[#videos + 1] = {path = "PhoneFeed/" .. folder .. "/f_%04d.jpg", sound = "PhoneFeed/" .. folder .. "/sound.mp3", count = tonumber(count), fps = tonumber(fps), fit = Enum.ScaleType.Fit} end
		end
	end
	local function frame(v, i)  -- looked up when needed, so a long feed starts just as fast
		v.ids = v.ids or {}
		if not v.ids[i] then v.ids[i] = getcustomasset(v.path:format(i)) end
		return v.ids[i]
	end
	local function getSound(v)
		if not v.player then
			v.player = keep(new("Sound", {Name = "ReiPhoneSound", SoundId = getcustomasset(v.sound), Volume = VOLUME, Looped = true}, SS))
		end
		return v.player
	end
	local ddlc = videos[1]
	-- random order: every video once, then shuffled again
	local random = Random.new()
	local function shuffle(from)
		for n = #videos, from + 1, -1 do
			local k = random:NextInteger(from, n)
			videos[n], videos[k] = videos[k], videos[n]
		end
	end
	shuffle(1)
	local current = 1
	local video = videos[1]
	local sound = getSound(video)
	local function neighbour(step) return (current - 1 + step) % #videos + 1 end

	-- keeps the next second in memory, plus the start of the videos above and below
	local AHEAD, EDGE = 60, 20
	local preGui = keep(new("ScreenGui", {Name = "ReiPhonePreload", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = -1000}, gui))
	local function holder()
		return new("ImageLabel", {Size = UDim2.fromOffset(2, 2), BackgroundTransparency = 1, BorderSizePixel = 0, ImageTransparency = 0.98}, preGui)
	end
	local ring, edge = {}, {}
	for k = 0, AHEAD - 1 do ring[k] = holder() end
	local function preload(i)
		for n = i, i + AHEAD - 1 do
			local id, im = frame(video, (n - 1) % video.count + 1), ring[n % AHEAD]
			if im.Image ~= id then im.Image = id end
		end
	end
	local function preloadEdges()
		if #videos < 2 then return end
		for side, step in ipairs({1, -1}) do
			local v = videos[neighbour(step)]
			getSound(v)
			for i = 1, math.min(EDGE, v.count) do
				local k = side * 100 + i
				edge[k] = edge[k] or holder()
				edge[k].Image = frame(v, i)
			end
		end
	end
	preloadEdges()

	---------------------------------------------------------------- phone model
	local W, H, T, R = 0.70, 1.30, 0.07, 0.09
	local model = keep(Instance.new("Model"))
	model.Name = "ReiPhone"
	local pieces = {}
	local function piece(class, size, cf, color)
		local p = new(class, {Size = size, Color = color, Material = Enum.Material.SmoothPlastic, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false}, model)
		pieces[#pieces + 1] = {p, cf}
		return p
	end
	local dark = Color3.fromRGB(24, 24, 28)
	piece("Part", Vector3.new(W - 2 * R, H, T), CFrame.identity, dark)
	piece("Part", Vector3.new(W, H - 2 * R, T), CFrame.identity, dark)
	for _, sx in ipairs({-1, 1}) do
		for _, sy in ipairs({-1, 1}) do
			local c = piece("Part", Vector3.new(T, 2 * R, 2 * R), CFrame.new(sx * (W / 2 - R), sy * (H / 2 - R), 0) * CFrame.Angles(0, math.pi / 2, 0), dark)
			c.Shape = Enum.PartType.Cylinder
		end
	end
	piece("Part", Vector3.new(0.015, 0.16, 0.03), CFrame.new(W / 2 + 0.005, 0.2, 0), Color3.fromRGB(60, 60, 66))
	-- case: a slightly bigger shell shell behind the phone, with the artwork and a camera bump on the back
	local CW, CH, CT, CR, CZ = W + 0.04, H + 0.04, 0.072, R + 0.02, -0.018
	local shell = Color3.fromRGB(14, 14, 16)
	piece("Part", Vector3.new(CW - 2 * CR, CH, CT), CFrame.new(0, 0, CZ), shell)
	piece("Part", Vector3.new(CW, CH - 2 * CR, CT), CFrame.new(0, 0, CZ), shell)
	for _, sx in ipairs({-1, 1}) do
		for _, sy in ipairs({-1, 1}) do
			piece("Part", Vector3.new(CT, 2 * CR, 2 * CR), CFrame.new(sx * (CW / 2 - CR), sy * (CH / 2 - CR), CZ) * CFrame.Angles(0, math.pi / 2, 0), shell).Shape = Enum.PartType.Cylinder
		end
	end
	local BACK_Z = CZ - CT / 2
	local art = piece("Part", Vector3.new(CW, CH, 0.01), CFrame.new(0, 0, BACK_Z + 0.002), shell)
	art.Transparency = 1
	local function disc(x, y, z, radius, depth, color, material)
		local p = piece("Part", Vector3.new(depth, radius * 2, radius * 2), CFrame.new(x, y, z) * CFrame.Angles(0, math.pi / 2, 0), color)
		p.Shape = Enum.PartType.Cylinder
		if material then p.Material = material end
		return p
	end
	local METAL, GLASS = Enum.Material.Metal, Enum.Material.Glass
	-- side buttons
	for _, b in ipairs({{1, 0.2, 0.17}, {-1, 0.3, 0.11}, {-1, 0.15, 0.11}}) do
		piece("Part", Vector3.new(0.014, b[3], 0.03), CFrame.new(b[1] * (CW / 2 + 0.004), b[2], CZ), Color3.fromRGB(30, 30, 34))
	end
	-- camera island with metal-ringed lenses
	local BX, BY, BS, BR = 0.19, 0.49, 0.29, 0.07
	local function plate(size, radius, z, color)
		piece("Part", Vector3.new(size - 2 * radius, size, 0.03), CFrame.new(BX, BY, z), color)
		piece("Part", Vector3.new(size, size - 2 * radius, 0.03), CFrame.new(BX, BY, z), color)
		for _, sx in ipairs({-1, 1}) do
			for _, sy in ipairs({-1, 1}) do disc(BX + sx * (size / 2 - radius), BY + sy * (size / 2 - radius), z, radius, 0.03, color) end
		end
	end
	plate(BS, BR, BACK_Z - 0.008, Color3.fromRGB(255, 255, 255))
	plate(BS - 0.018, BR - 0.009, BACK_Z - 0.013, Color3.fromRGB(38, 36, 48))
	for _, l in ipairs({{0.066, 0.066}, {0.066, -0.066}, {-0.064, 0}}) do
		local x, y = BX + l[1], BY + l[2]
		disc(x, y, BACK_Z - 0.030, 0.060, 0.035, Color3.fromRGB(255, 176, 208), METAL).Reflectance = 0.1
		disc(x, y, BACK_Z - 0.033, 0.050, 0.035, Color3.fromRGB(10, 10, 14))
		disc(x, y, BACK_Z - 0.035, 0.034, 0.035, Color3.fromRGB(30, 34, 84), GLASS).Reflectance = 0.2
		disc(x, y, BACK_Z - 0.0365, 0.018, 0.035, Color3.fromRGB(8, 8, 20), GLASS).Reflectance = 0.2
		disc(x + 0.016, y + 0.017, BACK_Z - 0.038, 0.0065, 0.035, Color3.fromRGB(235, 240, 255), Enum.Material.Neon)
	end
	disc(BX - 0.07, BY + 0.092, BACK_Z - 0.017, 0.018, 0.03, Color3.fromRGB(255, 246, 222))
	disc(BX - 0.07, BY - 0.092, BACK_Z - 0.017, 0.012, 0.03, Color3.fromRGB(12, 12, 16))
	-- artwork + a glossy light streak that slides as the phone turns
	local artImage = getcustomasset(DIR .. "/case.jpg")
	local caseGui = keep(new("SurfaceGui", {Name = "ReiPhoneCase", Adornee = art, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 800, LightInfluence = 0, ResetOnSpawn = false, Enabled = false}, gui))
	local round = UDim.new(0, math.floor(CR * 800))
	new("UICorner", {CornerRadius = round}, new("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = shell, BorderSizePixel = 0, Image = artImage}, caseGui))
	local gloss = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2}, caseGui)
	new("UICorner", {CornerRadius = round}, gloss)
	local shine = new("UIGradient", {Rotation = 28, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.34, 1), NumberSequenceKeypoint.new(0.42, 0.62), NumberSequenceKeypoint.new(0.52, 0.55),
		NumberSequenceKeypoint.new(0.56, 1), NumberSequenceKeypoint.new(0.60, 1), NumberSequenceKeypoint.new(0.62, 0.72), NumberSequenceKeypoint.new(0.66, 1), NumberSequenceKeypoint.new(1, 1),
	})}, gloss)

	-- keep the artwork loaded, so the first inspect doesn't pop in
	for _, id in ipairs({artImage}) do
		new("ImageLabel", {Size = UDim2.fromOffset(2, 2), BackgroundTransparency = 1, ImageTransparency = 0.98, Image = id}, preGui)
	end
	local glass = piece("Part", Vector3.new(W, H, 0.01), CFrame.new(0, 0, T / 2 + 0.002), dark)
	glass.Transparency = 1
	local surface = keep(new("SurfaceGui", {Name = "ReiPhoneScreen", Adornee = glass, Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 800, LightInfluence = 0, ResetOnSpawn = false, Enabled = false}, gui))
	local screen = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -36, 1, -36), BackgroundColor3 = Color3.new(), BorderSizePixel = 0, ClipsDescendants = true}, surface)
	local function card()
		local c = new("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BorderSizePixel = 0, ScaleType = video.fit}, screen)
		new("UICorner", {CornerRadius = UDim.new(0, 54)}, c)
		return c
	end
	local picture, leaving = card(), card()
	picture.Image = frame(video, 1)
	leaving.Visible = false
	new("UICorner", {CornerRadius = UDim.new(0, 54)}, screen)
	local cam = new("Frame", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 16), Size = UDim2.fromOffset(110, 30), BackgroundColor3 = Color3.new(), BorderSizePixel = 0, ZIndex = 5}, screen)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, cam)

	---------------------------------------------------------------- viewmodel
	local function viewmodel()
		if not RIVALS then return nil end
		local root = workspace:FindFirstChild("ViewModels")
		root = root and root:FindFirstChild("FirstPerson")
		return root and root:FindFirstChildOfClass("Model")
	end
	local function equippedName()
		local vm = viewmodel()
		return vm and vm.Name:match("^.- %- (.-) %- ")
	end

	local hidden, glassParts, outlines = {}, {}, {}
	local function hideWeapon()
		local vm = viewmodel()
		if not vm then return end
		for _, d in ipairs(vm:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then
				hidden[d] = true
				d.LocalTransparencyModifier = 1
				-- hidden glass still cuts a hole in the phone screen
				if d:IsA("BasePart") and d.Material == Enum.Material.Glass then
					glassParts[d] = true
					d.Material = Enum.Material.SmoothPlastic
				end
			elseif d:IsA("Highlight") and d.Enabled then
				outlines[d] = true
				d.Enabled = false
			end
		end
	end
	local function showWeapon()
		for d in pairs(hidden) do pcall(function() d.LocalTransparencyModifier = 0 end) end
		for d in pairs(glassParts) do pcall(function() d.Material = Enum.Material.Glass end) end
		for d in pairs(outlines) do pcall(function() d.Enabled = true end) end
		hidden, glassParts, outlines = {}, {}, {}
	end

	local arm, armFlip
	local function makeArm()
		if arm then arm:Destroy() arm = nil end
		local vm = viewmodel()
		local src = vm and vm:FindFirstChild("RightArm")
		if not src then
			-- other games: a simple arm in your avatar's skin color
			local char = Players.LocalPlayer.Character
			local limb = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
			armFlip = false
			arm = new("Part", {Size = Vector3.new(1.8, 0.42, 0.42), Color = limb and limb.Color or Color3.fromRGB(234, 184, 146), Material = Enum.Material.SmoothPlastic,
				Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false}, model)
			return
		end
		-- which end of the arm is the hand: the one further from the camera
		local rel = workspace.CurrentCamera.CFrame:VectorToObjectSpace(src.CFrame.RightVector)
		armFlip = rel.Z > 0
		arm = src:Clone()
		for _, d in ipairs(arm:GetDescendants()) do
			if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("WeldConstraint") then
				d:Destroy()
			elseif d:IsA("Decal") then
				d.LocalTransparencyModifier = 0
			end
		end
		arm.LocalTransparencyModifier = 0
		arm.Transparency = 0
		arm.Anchored, arm.CanCollide, arm.CanQuery, arm.CanTouch = true, false, false, false
		arm.Parent = model
	end

	---------------------------------------------------------------- hotbar slot
	local slot, slotStroke
	local OFF_IMAGE = "rbxassetid://13188242287"
	local toggle
	local hud
	if not RIVALS then
		local screenGui = keep(new("ScreenGui", {Name = "ReiPhoneHud", ResetOnSpawn = false, DisplayOrder = 50}, gui))
		hud = new("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18), Size = UDim2.fromOffset(92, 92), BackgroundTransparency = 1}, screenGui)
	end
	local function hotbar()
		if hud then return hud end
		local x = gui
		for _, n in ipairs({"MainGui", "MainFrame", "FighterInterfaces", Players.LocalPlayer.Name, "BottomRight", "Container", "Hotbar", "Container"}) do
			x = x and x:FindFirstChild(n)
		end
		return x
	end
	local function weaponSlots(bar)
		local t = {}
		for _, c in ipairs(bar:GetChildren()) do
			if c ~= slot and c:IsA("Frame") and c:FindFirstChild("Icon") and c:FindFirstChild("Ammo") then t[#t + 1] = c end
		end
		return t
	end
	local function ensureSlot()
		local bar = hotbar()
		if not bar or (slot and slot.Parent == bar) then return end
		for _, x in ipairs(bar:GetChildren()) do
			if x.Name == "ReiPhoneSlot" then x:Destroy() end
		end
		if slot then slot:Destroy() end
		slot = new("Frame", {Name = "ReiPhoneSlot", LayoutOrder = 0, Size = UDim2.fromScale(0.75, 0.75), BackgroundTransparency = 1, ZIndex = 1000}, nil)
		new("ImageLabel", {Name = "Back", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = OFF_IMAGE, ZIndex = 1}, slot)
		local body = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromScale(0.42, 0.76), Rotation = 12, BackgroundColor3 = dark, BorderSizePixel = 0, ZIndex = 2}, slot)
		new("UICorner", {CornerRadius = UDim.new(0.16, 0)}, body)
		new("UIStroke", {Color = Color3.fromRGB(95, 95, 105), Thickness = 1.5}, body)
		local pic = new("ImageLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.92), BackgroundTransparency = 1, Image = frame(ddlc, 200), ScaleType = Enum.ScaleType.Crop, ZIndex = 3}, body)
		new("UICorner", {CornerRadius = UDim.new(0.12, 0)}, pic)
		local key = new("TextLabel", {Position = UDim2.fromScale(0.72, 0.68), Size = UDim2.fromScale(0.24, 0.26), BackgroundTransparency = 1, Text = KEY.Name, TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), ZIndex = 4}, slot)
		new("UIStroke", {Thickness = 1.5}, key)
		local button = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5}, slot)
		button.Activated:Connect(function() toggle() end)
		if hud and UIS.TouchEnabled then
			local look = new("TextButton", {Name = "Look", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 0, -8), Size = UDim2.fromOffset(72, 30), BackgroundColor3 = Color3.fromRGB(20, 20, 24), TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamMedium, TextSize = 14, Text = "Inspect"}, slot)
			look.Activated:Connect(function() startInspect() end)
			local nextButton = look:Clone()
			nextButton.Name, nextButton.Text, nextButton.Position = "Next", "Next", UDim2.new(1, 0, 0, -44)
			nextButton.Parent = slot
			nextButton.Activated:Connect(function() scroll(1) end)
		end
		slot.Parent = bar
	end
	local function drawSlots()
		local bar = hotbar()
		if not bar or not slot then return end
		if hud then slot.AnchorPoint, slot.Position = Vector2.new(1, 1), UDim2.fromScale(1, 1) end
		slot.Size = open and UDim2.fromScale(1, 1) or UDim2.fromScale(0.75, 0.75)
		-- same background as the game's own slots
		local name = equippedName()
		for _, s in ipairs(weaponSlots(bar)) do
			local back = s:FindFirstChild("Background")
			if back and s.Name ~= name then
				slot.Back.Image, slot.Back.ImageColor3, slot.Back.ImageTransparency = back.Image, back.ImageColor3, back.ImageTransparency
				break
			end
		end
		if open then
			for _, s in ipairs(weaponSlots(bar)) do s.Size = UDim2.fromScale(0.75, 0.75) end
		end
	end
	-- the big weapon name above the hotbar: every weapon has its own label, so always give each its own text back
	local renamed = {}
	local function drawTitle()
		if not open then
			for label, text in pairs(renamed) do
				pcall(function() if label.Text == "Phone" then label.Text = text end end)
			end
			renamed = {}
			return
		end
		if next(renamed) then
			for label in pairs(renamed) do
				if label.Text ~= "Phone" then renamed[label] = label.Text label.Text = "Phone" end
			end
			return
		end
		local bar, name = hotbar(), equippedName()
		local corner = bar and bar.Parent.Parent.Parent
		for _, d in ipairs(corner and name and corner:GetDescendants() or {}) do
			if d:IsA("TextLabel") and d.Parent.Name == "NameContainer" and d.Text == name then
				renamed[d] = d.Text
				d.Text = "Phone"
				break
			end
		end
	end
	local function restoreSlots()
		task.delay(0.1, function()
			local bar, name = hotbar(), equippedName()
			if open or dead or not bar then return end
			for _, s in ipairs(weaponSlots(bar)) do
				if s.Name == name then s.Size = UDim2.fromScale(1, 1) end
			end
		end)
	end

	---------------------------------------------------------------- open / close
	-- other games: put the held tool away, and take it out again when the phone closes
	local lastTool
	local function humanoid()
		local char = Players.LocalPlayer.Character
		return char and char:FindFirstChildOfClass("Humanoid"), char
	end
	local function putToolAway()
		local hum, char = humanoid()
		lastTool = char and char:FindFirstChildOfClass("Tool")
		if lastTool then pcall(function() hum:UnequipTools() end) end
	end
	local function takeToolBack()
		local tool = lastTool
		lastTool = nil
		local hum = humanoid()
		if tool and hum and hum.Health > 0 and tool.Parent == Players.LocalPlayer:FindFirstChildOfClass("Backpack") then
			pcall(function() hum:EquipTool(tool) end)
		end
	end
	local startInspect
	local clock, slide, slideDir = 0, 1, 1
	local function scroll(step)
		if not open or #videos < 2 or slide < 0.6 then return end
		leaving.Image, leaving.ScaleType, leaving.Visible = picture.Image, picture.ScaleType, true
		sound:Stop()
		current = neighbour(step)
		video = videos[current]
		if step == 1 and current == 1 then shuffle(2) end  -- seen them all: new order for the next round
		sound = getSound(video)
		sound.TimePosition = 0
		sound:Play()
		clock, slide, slideDir = 0, 0, step
		picture.ScaleType = video.fit
		picture.Image = frame(video, 1)
		preloadEdges()
	end
	local function setOpen(state)
		if dead or env.REI_PHONE_TOKEN ~= token or open == state then return end
		if state and RIVALS and not viewmodel() then return end
		if state and not RIVALS then
			local hum = humanoid()
			if not hum or hum.Health <= 0 then return end
			putToolAway()
		end
		open = state
		if open then
			makeArm()
			sound.TimePosition = 0
			sound:Play()
			surface.Enabled = true
			caseGui.Enabled = true
			model.Parent = workspace
			-- the weapon can't shoot or aim while the phone is out
			-- V inspects the phone. In RIVALS the hidden weapon also can't shoot, aim or reload
			CAS:BindActionAtPriority("ReiPhoneBlock", function(_, inputState, input)
				if input.UserInputType == Enum.UserInputType.MouseWheel then
					scroll(input.Position.Z > 0 and -1 or 1)
				elseif inputState == Enum.UserInputState.Begin then
					if input.KeyCode == INSPECT_KEY then
						startInspect()
					elseif input.KeyCode == Enum.KeyCode.Down then
						scroll(1)
					elseif input.KeyCode == Enum.KeyCode.Up then
						scroll(-1)
					end
				end
				return Enum.ContextActionResult.Sink
			end, false, 100000, INSPECT_KEY, Enum.KeyCode.Up, Enum.KeyCode.Down, table.unpack(RIVALS and {Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.KeyCode.R} or {Enum.UserInputType.MouseWheel}))
		else
			sound:Stop()
			CAS:UnbindAction("ReiPhoneBlock")
			showWeapon()
			restoreSlots()
			if not RIVALS then takeToolBack() end
		end
		drawSlots()
	end
	toggle = function() setOpen(not open) end

	-- inspect: time, turn, tilt, spin, x, y, z, hand height, hand under the phone (0-1), hand behind the phone (0-1)
	local INSPECT = {
		{0.00,   0,  0,  0,  0.00,  0.00, 0.00,  0.00, 0, 0},
		{0.40,  14,  2,  1, -0.05,  0.01, 0.03,  0.01, 1, 0},  -- hand moves to the bottom edge
		{1.25, 186,  5, -4, -0.36,  0.09, 0.16,  0.09, 1, 0},  -- turn to the back
		{2.05, 204,  7, -2, -0.38,  0.10, 0.20,  0.10, 1, 0},  -- slow look, left and right
		{2.95, 182,  4, -5, -0.37,  0.09, 0.17,  0.09, 1, 0},
		{3.80,  14,  2,  1, -0.05,  0.01, 0.03,  0.01, 1, 0},  -- turn back the same way
		{4.20,   0,  0,  0,  0.00,  0.00, 0.00,  0.00, 0, 0},
	}
	local INSPECT_TIME = INSPECT[#INSPECT][1]
	local inspect  -- seconds since V was pressed, nil when not inspecting
	local function inspectPose(t)
		local k = 1
		while k < #INSPECT - 1 and t >= INSPECT[k + 1][1] do k = k + 1 end
		local p0, p1, p2, p3 = INSPECT[math.max(k - 1, 1)], INSPECT[k], INSPECT[k + 1], INSPECT[math.min(k + 2, #INSPECT)]
		local span = p2[1] - p1[1]
		local u = math.clamp((t - p1[1]) / span, 0, 1)
		local out = {}
		for c = 2, 10 do  -- smooth curve through the poses, stopping gently at both ends
			local m1 = k == 1 and 0 or (p2[c] - p0[c]) / (p2[1] - p0[1]) * span
			local m2 = k == #INSPECT - 1 and 0 or (p3[c] - p1[c]) / (p3[1] - p1[1]) * span
			-- no overshoot where the motion changes direction
			if (p2[c] - p1[c]) * (p1[c] - p0[c]) <= 0 then m1 = 0 end
			if (p3[c] - p2[c]) * (p2[c] - p1[c]) <= 0 then m2 = 0 end
			local u2, u3 = u * u, u * u * u
			out[c - 1] = (2 * u3 - 3 * u2 + 1) * p1[c] + (u3 - 2 * u2 + u) * m1 + (3 * u2 - 2 * u3) * p2[c] + (u3 - u2) * m2
		end
		return out
	end

	local WEAPON_KEYS = {}
	for _, n in ipairs({"One", "Two", "Three", "Four", "Five", "F", "G"}) do WEAPON_KEYS[Enum.KeyCode[n]] = true end
	startInspect = function()
		if open and not inspect and shown == 1 then inspect = 0 end
	end
	conns[#conns + 1] = UIS.InputBegan:Connect(function(input, typing)
		if UIS:GetFocusedTextBox() then return end
		if input.KeyCode == KEY and not typing then
			toggle()
		elseif RIVALS and open and WEAPON_KEYS[input.KeyCode] then
			setOpen(false)
		end
	end)
	conns[#conns + 1] = UIS.InputChanged:Connect(function(input)
		if RIVALS and open and input.UserInputType == Enum.UserInputType.MouseWheel then setOpen(false) end
	end)

	---------------------------------------------------------------- loop
	local lastScan, bob = 0, 0
	RunService:BindToRenderStep("ReiPhone", Enum.RenderPriority.Last.Value + 10, function(dt)
		if dead or env.REI_PHONE_TOKEN ~= token then return end
		local now = os.clock()
		if now - lastScan > 0.25 then
			lastScan = now
			ensureSlot()
		end
		drawSlots()
		drawTitle()
		if open and RIVALS and not viewmodel() then setOpen(false) end  -- died / round ended
		if open and not RIVALS then
			local hum, char = humanoid()
			if not hum or hum.Health <= 0 then
				lastTool = nil
				setOpen(false)
			elseif char:FindFirstChildOfClass("Tool") then  -- picked another tool: switch to it
				lastTool = nil
				setOpen(false)
			end
		end
		shown = math.clamp(shown + (open and dt or -dt) / 0.22, 0, 1)
		if shown == 0 then
			if model.Parent then model.Parent = nil surface.Enabled = false caseGui.Enabled = false end
			preload(1)
			return
		end
		if open and RIVALS then hideWeapon() end
		-- the sound position only updates in steps, so run a smooth clock and correct it when it drifts
		clock = clock + dt
		if math.abs(clock - sound.TimePosition) > 0.07 then clock = sound.TimePosition end
		if open then
			local i = math.clamp(math.floor(clock * video.fps) + 1, 1, video.count)
			picture.Image = frame(video, i)
			preload(i)
		end
		if slide < 1 then
			slide = math.min(slide + dt / 0.28, 1)
			local e = 1 - (1 - slide) ^ 3
			picture.Position = UDim2.fromScale(0, (1 - e) * slideDir)
			leaving.Position = UDim2.fromScale(0, -e * slideDir)
			if slide == 1 then leaving.Visible = false end
		end
		bob = bob + dt
		local ease = 1 - (1 - shown) ^ 3
		local pose = {0, 0, 0, 0, 0, 0, 0, 0, 0}
		if inspect then
			inspect = inspect + dt
			if inspect >= INSPECT_TIME or not open then inspect = nil else pose = inspectPose(inspect) end
		end
		local camCF = workspace.CurrentCamera.CFrame
		-- same size on screen whatever field of view the game uses
		local zoom = math.tan(math.rad(40)) / math.tan(math.rad(math.clamp(workspace.CurrentCamera.FieldOfView, 20, 110) / 2))
		local PHONE_POS = Vector3.new(PHONE_POS.X, PHONE_POS.Y, PHONE_POS.Z * zoom)
		local drop = (ease - 1) * 1.9 + math.sin(bob * 1.6) * 0.008
		local holder = camCF
			* CFrame.new(PHONE_POS + Vector3.new(pose[4], pose[5] + drop, pose[6]))
		local cf = holder * CFrame.Angles(math.rad(-6 - (1 - ease) * 40 + pose[2]), math.rad(-14 + pose[1]), math.rad(-3 + pose[3]))
		for _, p in ipairs(pieces) do p[1].CFrame = cf * p[2] end
		shine.Offset = Vector2.new(math.clamp(cf.LookVector:Dot(camCF.RightVector) * 1.5 + cf.LookVector:Dot(camCF.UpVector) * 0.8, -1, 1), 0)
		if arm then
			-- three grips: behind the lower half (normal), under the bottom edge (so the case isn't covered), behind the middle (finger spin)
			local hold = camCF * CFrame.new(PHONE_POS + Vector3.new(pose[4], pose[7] + drop, pose[6]))
			local rest = hold * CFrame.Angles(math.rad(-6 - (1 - ease) * 40), math.rad(-14), math.rad(-3))
			local hand = (rest * Vector3.new(0.12, -0.38, -0.30)):Lerp(hold * Vector3.new(0.02, -0.91, -0.05), pose[8]):Lerp(hold * Vector3.new(0.04, -0.16, -0.36), pose[9])
			local elbow = (rest * Vector3.new(0.62, -1.75, -0.22)):Lerp(hold * Vector3.new(0.45, -2.3, 0.15), pose[8]):Lerp(hold * Vector3.new(0.55, -1.7, -0.42), pose[9])
			-- while changing grip, swing the hand out behind the phone so it never cuts through the screen
			local g1, g2 = math.clamp(pose[8], 0, 1), math.clamp(pose[9], 0, 1)
			local away = camCF.LookVector * (0.34 * 4 * math.max(g1 * (1 - g1), g2 * (1 - g2)))
			hand, elbow = hand + away, elbow + away
			local dir = (hand - elbow).Unit
			local x = armFlip and -dir or dir
			arm.CFrame = CFrame.fromMatrix(hand - dir * (arm.Size.X / 2 - 0.2), x, (hold.LookVector:Cross(x)).Unit)
		end
	end)

	env.REI_PHONE = function()
		if dead then return end
		pcall(setOpen, false)
		pcall(drawTitle)
		dead = true
		for _, f in ipairs({
			function() RunService:UnbindFromRenderStep("ReiPhone") end,
			function() CAS:UnbindAction("ReiPhoneBlock") end,
			function() slot:Destroy() end,
		}) do pcall(f) end
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		for _, x in ipairs(trash) do pcall(function() x:Destroy() end) end
	end

	---------------------------------------------------------------- more videos
	-- loads the rest of the feed while the phone already works. Each video joins the feed as soon as it is complete
	if not env.DDLC_PHONE_NO_FEED then
		local function alive() return not dead and env.REI_PHONE_TOKEN == token end
		local todo = {}
		for _, v in ipairs(FEED) do
			if not own[v[1] .. " " .. v[2]] then table.insert(todo, random:NextInteger(1, #todo + 1), v) end
		end
		task.spawn(function()
			local failed = 0
			for _, v in ipairs(todo) do
				local ok, done = pcall(installVideo, v, alive)
				if not alive() then return end
				if ok and done then
					failed = 0
					-- somewhere after the video that is playing, so nothing jumps
					table.insert(videos, random:NextInteger(current + 1, #videos + 1), {path = FEED_DIR .. "/" .. v[1] .. "/f_%04d.jpg", sound = FEED_DIR .. "/" .. v[1] .. "/sound.mp3", count = v[2], fps = 30, fit = Enum.ScaleType.Fit})
					preloadEdges()
				else
					failed = failed + 1
					warn("[DDLC Phone] Could not load " .. v[1] .. (ok and "" or ": " .. tostring(done)))
					if failed == 3 then return warn("[DDLC Phone] Stopped loading videos. Run the script again to continue") end
				end
				task.wait()
			end
		end)
	end
	return true
end

---------------------------------------------------------------- start
if not installAll("phone") then return stop("Download failed, check your internet and run it again") end
status("DDLC Phone: starting...")
local ok, result = pcall(startPhone)
if not ok then return stop("The phone could not start: " .. tostring(result)) end
status("DDLC Phone ready!  P = phone,  V = inspect,  Up / Down = change video", 6)
