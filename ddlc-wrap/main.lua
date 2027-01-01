--[[
	RIVALS | 60 FPS DDLC Animated Wrap + Phone
	Plays a Doki Doki Literature Club video on your weapons, skins, utility and scope.
	P = phone (new hotbar slot), V = inspect the phone. Client-side: only you see it.
	Fists and fist skins are not supported. The first run downloads about 52 MB.
	Video edit by REI. Doki Doki Literature Club by Team Salvato. Fan-made, not affiliated.
]]
if not game:IsLoaded() then game.Loaded:Wait() end

local BASE = "https://raw.githubusercontent.com/usernameontopofthesign/script/main/ddlc-wrap/"
local DIR = "DDLCWrap_v1"
local PACKS = {{"wrap1.bin", 5942133}, {"wrap2.bin", 5965858}, {"wrap3.bin", 6000538}, {"wrap4.bin", 5961903}, {"wrap5.bin", 5956691}, {"wrap6.bin", 3262233}, {"phone1.bin", 5991676}, {"phone2.bin", 5997027}, {"phone3.bin", 5982390}, {"phone4.bin", 2854679}}

---------------------------------------------------------------- status text
local player = game:GetService("Players").LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("DDLCWrapStatus")
if old then old:Destroy() end
local statusGui = Instance.new("ScreenGui")
statusGui.Name = "DDLCWrapStatus"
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
	warn("[DDLC Wrap] " .. text)
end

---------------------------------------------------------------- checks
if game.GameId ~= 6035872082 then return stop("This script only works in RIVALS") end
for _, name in ipairs({"getgenv", "getcustomasset", "writefile", "readfile", "isfile", "isfolder", "makefolder"}) do
	if type(getfenv()[name]) ~= "function" then return stop("Your executor is missing " .. name) end
end
if not pcall(function() game:GetService("AssetService"):CreateEditableImage({Size = Vector2.new(8, 8)}):Destroy() end) then
	return stop("Your executor does not support EditableImage")
end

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
local function installed(name)
	local list = ("%s/%s.txt"):format(DIR, name)
	if not isfile(list) then return false end
	for file in readfile(list):gmatch("[^\n]+") do
		if not isfile(DIR .. "/" .. file) then return false end
	end
	return true
end
local function install(pack)
	local name, size = pack[1], pack[2]
	for try = 1, 4 do
		local data = download(BASE .. name)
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
				writefile(DIR .. "/" .. f[1], data:sub(at, at + f[2] - 1))
				at = at + f[2]
				names[n] = f[1]
				if n % 25 == 0 then task.wait() end
			end
			writefile(("%s/%s.txt"):format(DIR, name), table.concat(names, "\n"))
			return true
		end
		task.wait(try)
	end
	return false
end
if not isfolder(DIR) then makefolder(DIR) end
local function installAll(prefix)
	for n, pack in ipairs(PACKS) do
		if pack[1]:sub(1, #prefix) == prefix and not installed(pack[1]) then
			status(("DDLC Wrap: downloading %d/%d (first time only)"):format(n, #PACKS))
			local ok, done = pcall(install, pack)
			if not ok or not done then
				if not ok then warn("[DDLC Wrap] " .. tostring(done)) end
				return false
			end
		end
	end
	return true
end

---------------------------------------------------------------- weapon wraps + scope
local function startWrap()
	local FRAMES, FPS = 507, 60
	local BG = "d7dbda d7dbda d6dad9 d7dbda dbdbdb dbdbdb dbdbdb cdd9d6 c9d8d5 bbd6d1 b5d5ce b3d5ce b0d3cd acd3cd a6d1cc 9ecfcd 9ccecc 99cecc 98cdc9 94cec9 92cec9 8dcdc7 87ccc6 85cac4 83cac4 81cac4 7fcac4 7fcac4 7fcac4 7fcac4 7fcbc4 7fcbc4 7fcac4 7fcac3 7fcac3 7ecac3 7ecac3 7dcac3 7dcac3 7ecac3 7dcac3 7dcac3 7dcac3 7ccac3 7ccac3 7ac7c2 79c7c2 7ac6c1 7ac7c1 79c6c1 78c7c1 78c7c1 7ac7c1 79c6c0 79c6c0 79c6c1 79c6c1 7cc5c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c2 7cc6c1 7bc6c0 7bc6c0 7bc6c0 7bc6c0 7cc6c2 7dc7c3 7cc7c3 7ec7c3 7ec7c3 7ec7c3 7ec7c3 7ec7c3 7ec7c3 7ec7c3 7ec7c3 7ec7c3 7dc7c3 7dc7c3 7dc7c3 7dc7c3 7dc7c3 7dc7c3 7dc6c2 7ac4bf 72b3af 72b3af 67a2a0 d9d9d9 d9d8d9 d9d9d9 d8d8d8 d9d8d8 d9d8d8 d9d8d8 d8d8d8 d8d8d9 ced5df cbd4df c4d2e0 becee0 becfe0 b5cae2 b1c9e0 aac5e1 a8c5e0 a2c3df a0c1e0 9cc0e0 96bde1 96bee1 92bae1 8fb9e1 8db8e2 8cb7e2 8ab7e3 87b5de 86b5df 84b5df 84b4e0 82b4de 82b4de 82b3df 81b3de 81b3de 81b4de 81b5e1 82b5e3 81b5e3 82b4e3 81b4e3 82b4e3 82b5e4 82b4e4 82b3e3 7fa8d0 7fa8cf 7ba2c6 7398bc 87b5dd 88b4de 88b4de d8dcdf d8dcdf d8dcdf d8dcdf dbdadd dadbdd d7d9df ced6e0 ced6df c6d2dd c1cee1 bfcee1 b4cae0 b1cae0 aec9e1 a9c6df a5c5df a1c2e1 9cc2e1 97bee2 95bee1 91bde2 8dbbe1 8cbadf 8abadf 89b8de 86b8de 86b8e0 80b5df 7fb5de 7fb5de 7fb5de 7fb5df 7eb5de 7eb4df 7eb4df 7db4df 7db5e0 7eb5e0 7eb5e0 7eb5e0 80b6e2 81b6e2 82b6e2 84b5e2 83b6e2 7dadd8 7ca9d2 77a5cd 719bbf b1cbdf b1cbdf b0cade dbdbdb dbdbdb dbdbdb dbdbdb dbdbdb dbdbdc dbdbdc d5d3df d4d1e0 d4d1e0 c9c6dc c7c3e0 c4bfe1 c3bee2 bfbae3 bcb6e2 bbb5e2 b7b2e2 b5afe2 b3aee1 b0ade2 adabdf aba9e2 a8a8e6 a6a6e4 a5a4e3 a3a3e4 a2a2e4 a2a2e4 a2a1e4 a2a1e5 a2a1e6 a1a1e6 a1a1e5 a0a0e6 a0a0e6 a0a0e6 a0a0e6 a0a0e6 a0a0e6 a0a0e6 a0a0e6 a0a0e5 9f9fe5 9998e0 9093d0 9092cf 9091cf 7f7eb7 bebde6 bebce4 bdbce3 dadbdb dadbda dbdbdb dbdbdb dbdbdb dbdbdb dbd9df d6d4df d2cee4 d2cee4 cfcbe1 c6c2e2 c6c2e1 c5bfe3 beb7e4 bcb6e3 bbb6e2 b5b4e5 adaee3 aeade1 adabe2 adabe1 aaa9e2 a9a7e4 a7a4e5 a7a4e4 a7a4e4 a7a4e5 a1a1e4 a0a1e4 a0a1e4 a0a1e4 a0a1e4 a0a1e3 a0a1e3 a0a1e3 a0a1e4 a0a1e3 a0a1e3 a0a1e3 a0a1e3 9fa1e3 a0a2e2 a0a2e2 a0a2e2 a0a2e2 9fa2e2 9fa2e2 9fa2e2 9fa2e2 9fa2e2 9fa2e2 9fa2e2 a0a2e2 a0a2e2 a0a2e2 a0a2e2 a0a2e2 a0a2e2 9fa2e2 a0a2e2 a0a2e2 a1a2e2 a1a2e3 a1a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a1a2e3 a0a2e3 a1a2e3 a0a2e3 a1a2e3 a1a2e3 a1a2e3 a1a2e3 a1a2e3 a1a2e3 a1a2e3 a1a2e3 a1a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 a0a2e3 989ad6 9899d5 9495ce 8d8ec3 8d8ec3 dadada dadada dadada dbdbdb dbdadb dbdbdb dbdbdb dfd3e2 dfd2e3 dfd2e3 ded2e2 ded1e1 dacbdf d4c4db d5c4db d6c2db d6bfda d5bed9 d5beda d3bade d2b6de d1b5dd d1b5dd d1b5dd d0b5dc d1b3dd d1b3dd cfaad7 cfaad7 cfaad7 cfaad7 cfabd7 cfaad7 d0aad7 d0aad7 cfaad7 d0aad7 cfaad7 d0aad7 d0aad7 cfaad7 cfaad7 cfaad7 cfaad7 cfaad7 cfaad7 cfaad7 cfaad7 cfaad7 cfaad7 cfaad7 cfaad7 cda7d9 cda7d9 cda7d9 cda7d9 cda7d9 cda7d9 cda7d9 cda7d9 cda7d9 cda7d9 cea8d6 cea8d6 cea8d6 cea8d6 cea8d6 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cea9d7 cfaad7 cfaad7 cfaad7 cfaad7 cfaad7 cfaad7 ceaad8 cfaad7 cfa9d8 cfaad7 cfa9d7 cfa9d8 cea9d7 cfa9d7 cfa9d7 cfa9d7 ceaad7 cfaad7 cfaad7 cfaad8 cfaad8 ceaad9 cfaad9 cfa9d9 ceaad9 ceaad9 cfa9d9 cfa9d8 cea9d8 cea9d8 cea9d8 cea9d8 cea9d8 cfa9d9 cfa9d9 cfa9d9 cea9d9 cea9d9 cea9d9 cea9d9"  -- background color of each frame

	local env = getgenv()
	if env.REI_WRAP then pcall(function() env.REI_WRAP:Disconnect() end) end
	local token = {}
	env.REI_WRAP_TOKEN = token

	local N = Enum.NormalId
	local WHITE = Color3.new(1, 1, 1)
	local colors = {}
	for hex in BG:gmatch("%x+") do colors[#colors + 1] = Color3.fromHex(hex) end

	-- Every frame is one image holding the video in all the sizes and rotations that the weapons need.
	-- a = upright, b = head to the right, c = head to the left, e/f = small upright, g/h = small head to the right
	local AS = game:GetService("AssetService")
	local V2 = Vector2.new
	local SIZE = {a = V2(360, 640), b = V2(480, 270), c = V2(480, 270), e = V2(110, 196), f = V2(150, 267), g = V2(228, 128), h = V2(334, 188)}
	local AT = {a = V2(0, 0), b = V2(368, 0), c = V2(368, 272), e = V2(512, 656), f = V2(352, 656), g = V2(640, 656), h = V2(0, 656)}
	local pixels = {}
	for name in pairs(SIZE) do pixels[name] = {} end
	local ready = 0  -- frames 1..ready are in memory
	local nextFrame, failed = 0, false
	for _ = 1, 10 do
		task.spawn(function()
			while nextFrame < FRAMES and not failed and env.REI_WRAP_TOKEN == token do
				nextFrame = nextFrame + 1
				local i = nextFrame
				local image
				for try = 1, 4 do
					local ok, result = pcall(function()
						return AS:CreateEditableImageAsync(Content.fromUri(getcustomasset(("%s/w_%03d.jpg"):format(DIR, i))))
					end)
					if ok and result then image = result break end
					if try == 4 then
						failed = true
						warn("[DDLC Wrap] could not load frame " .. i .. ": " .. tostring(result))
						return
					end
					task.wait(0.3 * try)
				end
				for name, size in pairs(SIZE) do pixels[name][i] = image:ReadPixelsBuffer(AT[name], size) end
				image:Destroy()
				while pixels.a[ready + 1] and pixels.h[ready + 1] and pixels.g[ready + 1] and pixels.f[ready + 1] and pixels.e[ready + 1] and pixels.c[ready + 1] and pixels.b[ready + 1] do
					ready = ready + 1
				end
			end
		end)
	end
	while ready == 0 do
		if failed or env.REI_WRAP_TOKEN ~= token then return false end
		task.wait()
	end

	local function canvas(z) return AS:CreateEditableImage({Size = z}) end
	local TOP_TILE = 2.4  -- studs covered by the Assault Rifle's top strip
	-- d = upside down, p/t = Assault Rifle sides/top
	local images = {a = canvas(SIZE.a), b = canvas(SIZE.b), c = canvas(SIZE.c), d = canvas(Vector2.new(270, 480)), p = canvas(Vector2.new(1020, 425)), t = canvas(Vector2.new(1024, 205))}
	local contents = {}
	for name, im in pairs(images) do contents[name] = Content.fromObject(im) end

	-- The game can permanently drop a canvas while no object is showing it (fast weapon / phone switching).
	-- This speck, kept just outside your view, always shows all of them.
	for _, x in ipairs(workspace:GetChildren()) do
		if x.Name == "ReiKeepAlive" then x:Destroy() end
	end
	local speck = Instance.new("Part")
	speck.Name = "ReiKeepAlive"
	speck.Size = Vector3.new(0.05, 0.05, 0.05)
	speck.Anchored, speck.CanCollide, speck.CanQuery, speck.CanTouch, speck.CastShadow = true, false, false, false, false
	local faces = Enum.NormalId:GetEnumItems()
	for name in pairs(images) do
		local t = Instance.new("Texture")
		t.Name = name
		t.Face = table.remove(faces)
		t.ColorMapContent = contents[name]
		t.StudsPerTileU, t.StudsPerTileV = 0.05, 0.05
		t.Parent = speck
	end
	speck.Parent = workspace

	-- where the small videos sit on the Assault Rifle canvases
	local SPOTS = {
		p = {{"e", 244, 131}, {"e", 343, 131}, {"f", 483, 123}, {"f", 628, 123}, {"e", 787, 137}, {"e", 891, 143}},
		t = {{"h", 0, 8}, {"g", 338, 38}, {"g", 567, 38}, {"g", 796, 38}},
	}
	local REPLACE = Enum.ImageCombineType.Overwrite
	local drawn = {}
	local function draw(name, i)
		if drawn[name] == i then return end
		drawn[name] = i
		local im = images[name]
		if SPOTS[name] then
			im:DrawRectangle(Vector2.zero, im.Size, colors[i], 0, REPLACE)
			for _, q in ipairs(SPOTS[name]) do
				im:WritePixelsBuffer(Vector2.new(q[2], q[3]), SIZE[q[1]], pixels[q[1]][i])
			end
		elseif name == "d" then
			draw("a", i)
			im:DrawImageTransformed(im.Size / 2, Vector2.new(0.75, 0.75), 180, images.a, {CombineType = REPLACE})
		else
			im:WritePixelsBuffer(Vector2.zero, SIZE[name], pixels[name][i])
		end
	end

	local RATIO = 850 / 478
	local info = setmetatable({}, {__mode = "k"})  -- part -> list of {texture, set}

	-- plan: face -> {set, tileU, tileV, offsetU, offsetV}; faces not in the plan get plain color
	local function apply(part, plan)
		part.Material = Enum.Material.SmoothPlastic
		part.Reflectance = 0
		if part.TextureID ~= "" then part.TextureID = "" end  -- some skins are painted; the video replaces it
		local list = {}
		for _, t in ipairs(part:GetChildren()) do
			if t:IsA("Texture") then
				if t.Name == "VideoWrap" then t:Destroy() else t.Transparency = 1 end
			elseif t:IsA("SurfaceAppearance") then
				t:Destroy()
			end
		end
		for face, s in pairs(plan) do
			local t = Instance.new("Texture")
			t.Name = "VideoWrap"
			t.Face = face
			t.ColorMapContent = contents[s[1]]
			t.Color3 = WHITE
			t.Transparency = part.Transparency
			t.StudsPerTileU, t.StudsPerTileV = s[2], s[3]
			t.OffsetStudsU, t.OffsetStudsV = s[4], s[5]
			t.Parent = part
			list[#list + 1] = {t, s[1]}
		end
		local mine = {}
		for _, x in ipairs(list) do mine[x[1]] = true end
		info[part] = {list = list, mine = mine, tr = part.Transparency}
	end

	-- hand-made layout for the default Assault Rifle
	local function planAR(size, d)
		local w = size.X
		local h, v, l = w / 2.4, w / 8, TOP_TILE
		return {
			[N.Back] = {"p", w, h, w / 2 + d.X, h / 2 - d.Y},
			[N.Front] = {"p", w, h, w / 2 + w * 0.222 - d.X, h / 2 - d.Y},
			[N.Top] = {"t", l, v, l * 244 / 1024 + 0.93 - d.X, v / 2 - d.Z},
		}
	end

	-- automatic layout: size = main piece, d = offset of this part from it, look = weapon forward (part space)
	local function planAuto(size, d, look)
		local X, Y, Z = size.X, size.Y, size.Z
		local plan = {}
		local long = X >= 1.25 * Y
		local flat = Y < 0.25 * math.min(X, Z)
		if not flat then
			if long then  -- row of videos along the weapon
				local w = X / math.max(1, math.round(X / math.max(0.6 * Y, 0.25)))
				local h = w * RATIO
				local v = 0.27 * h + 0.13 * Y - d.Y
				plan[N.Back] = {"a", w, h, X / 2 + d.X, v}
				plan[N.Front] = {"a", w, h, X / 2 - d.X, v}
			elseif X >= 0.12 then  -- upright, stacked from the top
				local w = math.max(X, 0.3)
				local h = w * RATIO
				plan[N.Back] = {"a", w, h, w / 2 + d.X, Y / 2 - d.Y}
				plan[N.Front] = {"a", w, h, w / 2 - d.X, Y / 2 - d.Y}
			end
			if Z >= (long and 0.5 or 0.12) then
				local w = math.max(Z, 0.3)
				local h = w * RATIO
				plan[N.Left] = {"a", w, h, w / 2 + d.Z, Y / 2 - d.Y}
				plan[N.Right] = {"a", w, h, w / 2 - d.Z, Y / 2 - d.Y}
			elseif not long and Z >= 0.03 then  -- thin blades: the slanted edge is what faces the player
				local h = math.max(X, 0.2) * RATIO
				plan[N.Left] = {"a", Z, h, Z / 2 + d.Z, Y / 2 - d.Y}
				plan[N.Right] = {"a", Z, h, Z / 2 - d.Z, Y / 2 - d.Y}
			end
		end
		if long or flat then  -- top, facing the player
			if math.abs(look.X) > 0.5 then
				local w = flat and Z or math.clamp(Z * 1.05, 0.25, 0.6)
				local l = X / math.max(1, math.round(X / (w * RATIO)))
				plan[N.Top] = {look.X < 0 and "b" or "c", l, w, X / 2 - d.X, w / 2 - d.Z}
			elseif math.abs(look.Z) > 0.5 then
				plan[N.Top] = {look.Z > 0 and "a" or "d", X, X * RATIO, X / 2 - d.X, Z / 2 - d.Z}
			end
		end
		if not next(plan) then  -- unusual shape (very thin, or facing another way): use its biggest side
			local w
			if Y <= X and Y <= Z then
				w = math.max(math.min(X, Z), 0.1)
				plan[N.Top] = {"a", w, w * RATIO, w / 2 - d.X, w * RATIO / 2 - d.Z}
				plan[N.Bottom] = {"a", w, w * RATIO, w / 2 - d.X, w * RATIO / 2 + d.Z}
			else
				w = math.max(X, 0.1)
				plan[N.Back] = {"a", w, w * RATIO, w / 2 + d.X, Y / 2 - d.Y}
				plan[N.Front] = {"a", w, w * RATIO, w / 2 - d.X, Y / 2 - d.Y}
				w = math.max(Z, 0.1)
				plan[N.Left] = {"a", w, w * RATIO, w / 2 + d.Z, Y / 2 - d.Y}
				plan[N.Right] = {"a", w, w * RATIO, w / 2 - d.Z, Y / 2 - d.Y}
			end
		end
		return plan
	end

	local function usable(p)
		return p:IsA("MeshPart") and not p:FindFirstAncestor("_charm_attachment_model")
	end

	local function setupGroup(group, isDefaultAR)
		local main
		for _, p in ipairs(group:GetDescendants()) do
			if usable(p) and (not main or p.Size.Magnitude > main.Size.Magnitude) then main = p end
		end
		if not main then return end
		local primary = group:FindFirstChild(group.Name .. "Primary") or group:FindFirstChild("Primary")
		local look = primary and primary.CFrame.LookVector or -main.CFrame.RightVector
		for _, p in ipairs(group:GetDescendants()) do
			if usable(p) and not info[p] then
				local s = p.Size
				if isDefaultAR then
					apply(p, group.Name == "Body" and planAR(main.Size, main.CFrame:PointToObjectSpace(p.Position)) or {})
				elseif math.max(s.X, s.Y, s.Z) < 0.2 then
					apply(p, {})
				else
					local rel = main.CFrame:ToObjectSpace(p.CFrame)
					local aligned = rel.RightVector.X > 0.98 and rel.UpVector.Y > 0.98
					apply(p, planAuto(aligned and main.Size or s, aligned and rel.Position or Vector3.zero, p.CFrame:VectorToObjectSpace(look)))
				end
			end
		end
	end

	local parts = {}
	local function rescan()
		parts = {}
		local function visual(iv, isDefaultAR)
			for _, group in ipairs(iv:GetChildren()) do
				local new = false
				for _, p in ipairs(group:GetDescendants()) do
					if usable(p) then
						parts[#parts + 1] = p
						local e = info[p]
						if not e then
							new = true
						else  -- keep overriding wraps the game re-applies later
							p.Material = Enum.Material.SmoothPlastic
							for _, t in ipairs(p:GetChildren()) do
								if t:IsA("Texture") and not e.mine[t] then t.Transparency = 1 end
							end
							for _, x in ipairs(e.list) do x[1].Color3 = WHITE end
						end
					end
				end
				if new then setupGroup(group, isDefaultAR) end
			end
		end
		local root = workspace:FindFirstChild("ViewModels")
		root = root and root:FindFirstChild("FirstPerson")
		for _, vm in ipairs(root and root:GetChildren() or {}) do
			local iv = vm:FindFirstChild("ItemVisual")
			if iv then visual(iv, vm.Name:find("- Assault Rifle - Assault Rifle", 1, true) ~= nil) end
		end
	end

	local oldGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("ReiPreload")
	if oldGui then oldGui:Destroy() end  -- left over from the previous version

	-- scope overlay: video on both sides, ring in the background color, circle and crosshair untouched
	local SCOPE_VIDEO = true
	local scopes = {}
	local known = setmetatable({}, {__mode = "k"})
	local function setupScope(scope)
		local blur = scope:FindFirstChild("Blur")
		local top = blur and blur:FindFirstChild("ImageLabel")
		if not top then return end
		local e = {gui = scope, item = scope.Parent.Parent, images = {}, frames = {}, panels = {}}
		for _, layer in ipairs({scope:FindFirstChild("Circle"), blur}) do
			for _, d in ipairs(layer:GetDescendants()) do
				if d.Name == "VideoPanel" then
					d:Destroy()
				elseif d:IsA("ImageLabel") then
					e.images[#e.images + 1] = d
				elseif d:IsA("Frame") then
					e.frames[#e.frames + 1] = d
				end
			end
		end
		for side = 0, 1 do
			local p = Instance.new("ImageLabel")
			p.Name = "VideoPanel"
			p.BackgroundTransparency = 1
			p.BorderSizePixel = 0
			p.AnchorPoint = Vector2.new(1 - side, 0.5)
			p.Position = UDim2.fromScale(side, 0.5)
			p.ScaleType = Enum.ScaleType.Crop
			p.ZIndex = 50
			p.ImageContent = contents.a
			p.Parent = top
			e.panels[#e.panels + 1] = p
		end
		return e
	end
	local function rescanScopes()
		scopes = {}
		if not SCOPE_VIDEO then return end
		local gui = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
		gui = gui and gui:FindFirstChild("MainGui")
		gui = gui and gui:FindFirstChild("MainFrame")
		gui = gui and gui:FindFirstChild("ItemInterfaces")
		for _, item in ipairs(gui and gui:GetChildren() or {}) do
			local mouse = item:FindFirstChild("Mouse")
			local scope = mouse and mouse:FindFirstChild("Scope")
			if scope then
				known[scope] = known[scope] or setupScope(scope)
				scopes[#scopes + 1] = known[scope]
			end
		end
	end
	local function drawScopes(i)
		local view = workspace.CurrentCamera.ViewportSize
		local width = math.max(0, (view.X / view.Y - 1) / 2) + 0.01
		for _, e in ipairs(scopes) do
			if e.gui.Visible then
				draw("a", i)
				for _, d in ipairs(e.images) do d.ImageColor3 = colors[i] end
				for _, d in ipairs(e.frames) do d.BackgroundColor3 = colors[i] end
				for _, d in ipairs(e.panels) do
					d.Size = UDim2.fromScale(width, 1)
				end
			end
		end
	end

	local lastTime, lastScan, lastFrame, position = os.clock(), 0, 0, 0
	local fresh = false
	local watching
	local function watch()  -- wrap a weapon the moment it appears
		local root = workspace:FindFirstChild("ViewModels")
		root = root and root:FindFirstChild("FirstPerson")
		if not root or watching == root then return end
		watching = root
		local con
		con = root.DescendantAdded:Connect(function(d)
			if env.REI_WRAP_TOKEN ~= token then con:Disconnect() return end
			if fresh or not d:IsA("BasePart") then return end
			fresh = true
			task.defer(function()
				if fresh and env.REI_WRAP_TOKEN == token then env.REI_WRAP_STEP() end
			end)
		end)
	end
	local function step()
		local now = os.clock()
		local scanned = fresh or now - lastScan > 0.2
		if scanned then lastScan = now; fresh = false; watch(); rescan(); rescanScopes() end
		position = position + (now - lastTime) * FPS
		lastTime = now
		if ready < FRAMES then position = math.min(position, ready - 1) end  -- still loading: never run past what is there
		position = position % FRAMES
		local i = math.floor(position) + 1
		if speck.Parent ~= workspace then pcall(function() speck.Parent = workspace end) end
		speck.CFrame = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, 2)
		drawScopes(i)
		if i == lastFrame and not scanned then return end
		lastFrame = i
		for _, p in ipairs(parts) do
			local e = info[p]
			if e then
				p.Color = colors[i]
				local tr = p.Transparency
				for _, x in ipairs(e.list) do
					draw(x[2], i)
					if tr ~= e.tr then x[1].Transparency = tr end
				end
				e.tr = tr
			end
		end
	end
	env.REI_WRAP_STEP = step
	env.REI_WRAP = game:GetService("RunService").RenderStepped:Connect(step)
	step()
	return true
end

---------------------------------------------------------------- phone
local function startPhone()
	local KEY = Enum.KeyCode.P
	local INSPECT_KEY = Enum.KeyCode.V
	local VOLUME = 0.6
	local FRAMES, FPS = 702, 60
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
	local frames = {}
	for i = 1, FRAMES do frames[i] = getcustomasset(("%s/v_%03d.jpg"):format(DIR, i)) end
	local sound = keep(new("Sound", {Name = "ReiPhoneSound", SoundId = getcustomasset(DIR .. "/sound.mp3"), Volume = VOLUME, Looped = true}, game:GetService("SoundService")))

	-- keeps the next frames in memory so nothing shows up late
	local AHEAD = 60
	local preGui = keep(new("ScreenGui", {Name = "ReiPhonePreload", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = -1000}, gui))
	local ring = {}
	for k = 0, AHEAD - 1 do
		ring[k] = new("ImageLabel", {Size = UDim2.fromOffset(2, 2), BackgroundTransparency = 1, BorderSizePixel = 0, ImageTransparency = 0.98}, preGui)
	end
	local function preload(i)
		for n = i, i + AHEAD - 1 do
			local id, im = frames[(n - 1) % FRAMES + 1], ring[n % AHEAD]
			if im.Image ~= id then im.Image = id end
		end
	end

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
	local screen = new("ImageLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -36, 1, -36), BackgroundColor3 = Color3.new(), BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop, Image = frames[1]}, surface)
	new("UICorner", {CornerRadius = UDim.new(0, 54)}, screen)
	local cam = new("Frame", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 16), Size = UDim2.fromOffset(110, 30), BackgroundColor3 = Color3.new(), BorderSizePixel = 0}, screen)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, cam)

	---------------------------------------------------------------- viewmodel
	local function viewmodel()
		local root = workspace:FindFirstChild("ViewModels")
		root = root and root:FindFirstChild("FirstPerson")
		return root and root:FindFirstChildOfClass("Model")
	end
	local function equippedName()
		local vm = viewmodel()
		return vm and vm.Name:match("^.- %- (.-) %- ")
	end

	local hidden = {}
	local function hideWeapon()
		local vm = viewmodel()
		if not vm then return end
		for _, d in ipairs(vm:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then
				hidden[d] = true
				d.LocalTransparencyModifier = 1
			end
		end
	end
	local function showWeapon()
		for d in pairs(hidden) do pcall(function() d.LocalTransparencyModifier = 0 end) end
		hidden = {}
	end

	local arm, armFlip
	local function makeArm()
		if arm then arm:Destroy() arm = nil end
		local vm = viewmodel()
		local src = vm and vm:FindFirstChild("RightArm")
		if not src then return end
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
	local function hotbar()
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
		local pic = new("ImageLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.92), BackgroundTransparency = 1, Image = frames[200], ScaleType = Enum.ScaleType.Crop, ZIndex = 3}, body)
		new("UICorner", {CornerRadius = UDim.new(0.12, 0)}, pic)
		local key = new("TextLabel", {Position = UDim2.fromScale(0.72, 0.68), Size = UDim2.fromScale(0.24, 0.26), BackgroundTransparency = 1, Text = KEY.Name, TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), ZIndex = 4}, slot)
		new("UIStroke", {Thickness = 1.5}, key)
		local button = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5}, slot)
		button.Activated:Connect(function() toggle() end)
		slot.Parent = bar
	end
	local function drawSlots()
		local bar = hotbar()
		if not bar or not slot then return end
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
	local function setOpen(state)
		if dead or env.REI_PHONE_TOKEN ~= token or open == state then return end
		if state and not viewmodel() then return end
		open = state
		if open then
			makeArm()
			sound.TimePosition = 0
			sound:Play()
			surface.Enabled = true
			caseGui.Enabled = true
			model.Parent = workspace
			-- the weapon can't shoot or aim while the phone is out
			CAS:BindActionAtPriority("ReiPhoneBlock", function() return Enum.ContextActionResult.Sink end, false, 100000,
				Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.KeyCode.R, INSPECT_KEY)
		else
			sound:Stop()
			CAS:UnbindAction("ReiPhoneBlock")
			showWeapon()
			restoreSlots()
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
	conns[#conns + 1] = UIS.InputBegan:Connect(function(input)
		if UIS:GetFocusedTextBox() then return end
		if input.KeyCode == KEY then
			toggle()
		elseif open and input.KeyCode == INSPECT_KEY then
			if not inspect and shown == 1 then inspect = 0 end
		elseif open and WEAPON_KEYS[input.KeyCode] then
			setOpen(false)
		end
	end)
	conns[#conns + 1] = UIS.InputChanged:Connect(function(input)
		if open and input.UserInputType == Enum.UserInputType.MouseWheel then setOpen(false) end
	end)

	---------------------------------------------------------------- loop
	local lastScan, bob, clock = 0, 0, 0
	RunService:BindToRenderStep("ReiPhone", Enum.RenderPriority.Last.Value + 10, function(dt)
		if dead or env.REI_PHONE_TOKEN ~= token then return end
		local now = os.clock()
		if now - lastScan > 0.25 then
			lastScan = now
			ensureSlot()
		end
		drawSlots()
		drawTitle()
		if open and not viewmodel() then setOpen(false) end  -- died / round ended
		shown = math.clamp(shown + (open and dt or -dt) / 0.22, 0, 1)
		if shown == 0 then
			if model.Parent then model.Parent = nil surface.Enabled = false caseGui.Enabled = false end
			preload(1)
			return
		end
		if open then hideWeapon() end
		-- the sound position only updates in steps, so run a smooth clock and correct it when it drifts
		clock = clock + dt
		if math.abs(clock - sound.TimePosition) > 0.07 then clock = sound.TimePosition end
		local i = open and math.clamp(math.floor(clock * FPS) + 1, 1, FRAMES) or nil
		if i then
			screen.Image = frames[i]
			preload(i)
		end
		bob = bob + dt
		local ease = 1 - (1 - shown) ^ 3
		local pose = {0, 0, 0, 0, 0, 0, 0, 0, 0}
		if inspect then
			inspect = inspect + dt
			if inspect >= INSPECT_TIME or not open then inspect = nil else pose = inspectPose(inspect) end
		end
		local camCF = workspace.CurrentCamera.CFrame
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
	return true
end

---------------------------------------------------------------- start
if not installAll("wrap") then return stop("Download failed, check your internet and run it again") end
status("DDLC Wrap: starting...")
local ok, result = pcall(startWrap)
if not ok or not result then return stop("The wrap could not start: " .. tostring(result)) end
if not installAll("phone") then return stop("The wrap works, but the phone download failed. Run it again") end
ok, result = pcall(startPhone)
if not ok then return stop("The wrap works, but the phone could not start: " .. tostring(result)) end
status("DDLC Wrap ready!  P = phone,  V = inspect it", 6)
