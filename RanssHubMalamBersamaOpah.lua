--[[
    RanssHub - Malam Bersama Opah  (v2)
    Delta Executor
]]

-- ======================= CONFIG (ubah kalau nama objek di game beda) =======================
local CFG = {
    OpahWords      = {"opah"},
    KeyWords       = {"key", "kunci"},
    DoorWords      = {"door", "pintu"},
    CodeWords      = {"code", "kode", "pass", "lock", "digit"},
    ItemWords      = {"item", "baterai", "battery", "senter", "flashlight", "coin", "koin", "pickup"},
    LifeWords      = {"nyawa", "life", "lives", "heart"},
    StaminaWords   = {"stamina", "energy", "sprint"},
    JumpscareWords = {"jumpscare", "scream", "caught", "death"},
    AutoSpeed      = 20,   -- kecepatan auto ambil kunci / jalan ke pintu
    FlySpeed       = 50,
    FleeDistance   = 25,   -- Auto Kabur aktif kalau Opah lebih dekat dari ini
    NearDistance   = 45,   -- Peringatan Opah dekat
    HealthPerLife  = 100,  -- darah per 1 nyawa
    StaminaValue   = 100,
}

-- ======================= SERVICES =======================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")
local LP = Players.LocalPlayer

pcall(function()
    local old = (gethui and gethui() or CoreGui):FindFirstChild("RanssHub")
    if old then old:Destroy() end
end)

local Gui = Instance.new("ScreenGui")
Gui.Name = "RanssHub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999
Gui.Parent = (gethui and gethui()) or CoreGui

local ESPFolder = Instance.new("Folder", Gui)
ESPFolder.Name = "ESP"

local conns = {}
local function bind(signal, fn)
    local c = signal:Connect(fn)
    table.insert(conns, c)
    return c
end
Gui.Destroying:Connect(function()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
end)
local function every(interval, fn)
    local t = 0
    bind(RunService.Heartbeat, function(dt)
        t += dt
        if t >= interval then t = 0 pcall(fn) end
    end)
end

-- ======================= THEME =======================
local T = {text = Color3.fromRGB(242, 240, 255), sub = Color3.fromRGB(165, 160, 200)}
local themeFns = {}
local function onTheme(fn) table.insert(themeFns, fn) pcall(fn) end
local function applyTheme() for _, f in ipairs(themeFns) do pcall(f) end end
local function setAccent(a, b) T.acc, T.acc2 = a, b applyTheme() end
local function setBg(c)
    T.bg = c
    T.panel = c:Lerp(Color3.new(1, 1, 1), 0.07)
    T.off = c:Lerp(Color3.new(1, 1, 1), 0.22)
    applyTheme()
end
setAccent(Color3.fromRGB(140, 90, 255), Color3.fromRGB(255, 80, 170))
setBg(Color3.fromRGB(18, 16, 30))

local ACCENTS = {
    {name = "Ungu",   c1 = Color3.fromRGB(140, 90, 255), c2 = Color3.fromRGB(255, 80, 170)},
    {name = "Biru",   c1 = Color3.fromRGB(50, 130, 255), c2 = Color3.fromRGB(0, 210, 230)},
    {name = "Merah",  c1 = Color3.fromRGB(255, 60, 80),  c2 = Color3.fromRGB(255, 140, 60)},
    {name = "Hijau",  c1 = Color3.fromRGB(30, 190, 110), c2 = Color3.fromRGB(140, 225, 70)},
    {name = "Oranye", c1 = Color3.fromRGB(255, 120, 30), c2 = Color3.fromRGB(255, 200, 50)},
    {name = "Pink",   c1 = Color3.fromRGB(255, 90, 170), c2 = Color3.fromRGB(255, 150, 210)},
    {name = "Cyan",   c1 = Color3.fromRGB(0, 190, 200),  c2 = Color3.fromRGB(80, 120, 255)},
    {name = "Emas",   c1 = Color3.fromRGB(230, 170, 40), c2 = Color3.fromRGB(255, 225, 120)},
    {name = "Karamel",c1 = Color3.fromRGB(200, 110, 60), c2 = Color3.fromRGB(240, 170, 100)},
}
local BGS = {
    {name = "Gelap",  c1 = Color3.fromRGB(18, 16, 30)},
    {name = "Hitam",  c1 = Color3.fromRGB(10, 10, 12)},
    {name = "Navy",   c1 = Color3.fromRGB(14, 22, 42)},
    {name = "Maroon", c1 = Color3.fromRGB(34, 14, 20)},
    {name = "Hutan",  c1 = Color3.fromRGB(12, 28, 22)},
    {name = "Abu",    c1 = Color3.fromRGB(32, 33, 40)},
}

-- ======================= UI HELPERS =======================
local function corner(o, r) local c = Instance.new("UICorner", o) c.CornerRadius = UDim.new(0, r or 10) return c end
local function paint(o, prop, key) onTheme(function() o[prop] = T[key] end) end
local function gradient(o, rot)
    local g = Instance.new("UIGradient", o)
    g.Rotation = rot or 30
    onTheme(function() g.Color = ColorSequence.new(T.acc, T.acc2) end)
    return g
end
local function stroke(o, th)
    local s = Instance.new("UIStroke", o)
    s.Thickness = th or 1.5
    paint(s, "Color", "acc")
    return s
end
local function order(page)
    local n = (page:GetAttribute("o") or 0) + 1
    page:SetAttribute("o", n)
    return n
end
local function screen()
    local s = Gui.AbsoluteSize
    if s.X <= 0 or s.Y <= 0 then s = workspace.CurrentCamera.ViewportSize end
    return s
end

local function notify(txt)
    local l = Instance.new("TextLabel", Gui)
    l.Size = UDim2.new(0, 270, 0, 34)
    l.AnchorPoint = Vector2.new(0.5, 0)
    l.Position = UDim2.new(0.5, 0, 0, -40)
    l.BackgroundColor3 = T.panel l.TextColor3 = T.text
    l.Font = Enum.Font.GothamMedium l.TextSize = 13 l.Text = txt
    corner(l, 10)
    local s = Instance.new("UIStroke", l) s.Color = T.acc s.Thickness = 1.5
    TweenService:Create(l, TweenInfo.new(0.3), {Position = UDim2.new(0.5, 0, 0, 18)}):Play()
    task.delay(2.2, function()
        TweenService:Create(l, TweenInfo.new(0.3), {Position = UDim2.new(0.5, 0, 0, -40), TextTransparency = 1, BackgroundTransparency = 1}):Play()
        task.wait(0.4) l:Destroy()
    end)
end

-- ======================= UTIL =======================
local function matches(name, words)
    name = string.lower(tostring(name))
    for _, w in ipairs(words) do
        if string.find(name, w, 1, true) then return true end
    end
    return false
end
local function Cam() return workspace.CurrentCamera end
local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function getPos(o)
    if o:IsA("Model") then return o:GetPivot().Position end
    if o:IsA("BasePart") then return o.Position end
    if o:IsA("Tool") and o:FindFirstChild("Handle") then return o.Handle.Position end
end
local function findAll(words, kinds)
    local res = {}
    for _, d in ipairs(workspace:GetDescendants()) do
        if matches(d.Name, words) and not (char() and d:IsDescendantOf(char())) then
            local ok = false
            for _, k in ipairs(kinds) do if d:IsA(k) then ok = true break end end
            if ok and not (d.Parent and d.Parent:IsA("Model") and matches(d.Parent.Name, words)) then
                table.insert(res, d)
            end
        end
    end
    return res
end
local function nearest(list)
    local r = hrp(); if not r then return end
    local best, bd
    for _, o in ipairs(list) do
        local p = getPos(o)
        if p then
            local d = (p - r.Position).Magnitude
            if not bd or d < bd then best, bd = o, d end
        end
    end
    return best
end
local function frontOf(door)
    local dp = getPos(door)
    local r = hrp()
    local dir = (r.Position - dp) * Vector3.new(1, 0, 1)
    return dp + (dir.Magnitude > 0.1 and dir.Unit or Vector3.new(0, 0, 1)) * 4
end
local function promptPos(p)
    local par = p.Parent
    if par and par:IsA("Attachment") then return par.WorldPosition end
    if par and par:IsA("BasePart") then return par.Position end
    if par and par:IsA("Model") then return par:GetPivot().Position end
end

-- saver: ubah properti & bisa dikembalikan lagi
local function newSaver()
    local saved = setmetatable({}, {__mode = "k"})
    local function set(inst, prop, val)
        pcall(function()
            local s = saved[inst]
            if not s then s = {} saved[inst] = s end
            if s[prop] == nil then s[prop] = inst[prop] end
            inst[prop] = val
        end)
    end
    local function restore()
        for inst, s in pairs(saved) do
            for prop, v in pairs(s) do pcall(function() inst[prop] = v end) end
            saved[inst] = nil
        end
    end
    return set, restore
end
local godSet, godRestore = newSaver()
local ghostSet, ghostRestore = newSaver()
local freezeSet, freezeRestore = newSaver()
local muteSet, muteRestore = newSaver()
local instSet, instRestore = newSaver()
local rangeSet, rangeRestore = newSaver()
local jsSet, jsRestore = newSaver()
local fbSet, fbRestore = newSaver()
local fogSet, fogRestore = newSaver()

-- ======================= STATE & CACHE =======================
local F = {}
local cache = {Opah = {}, OpahDesc = {}, Prompts = {}, LifeVals = {}, LifeAttrs = {}, StamVals = {}, StamAttrs = {}}

local function refreshWorld()
    local opah, desc, prompts = {}, {}, {}
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            prompts[#prompts + 1] = d
        elseif d:IsA("Model") and matches(d.Name, CFG.OpahWords)
            and not (char() and d:IsDescendantOf(char()))
            and not Players:GetPlayerFromCharacter(d) then
            local p = d.Parent
            if not (p and p:IsA("Model") and matches(p.Name, CFG.OpahWords)) then
                opah[#opah + 1] = d
            end
        end
    end
    for _, m in ipairs(opah) do
        for _, d in ipairs(m:GetDescendants()) do desc[#desc + 1] = d end
    end
    cache.Opah, cache.OpahDesc, cache.Prompts = opah, desc, prompts
end
local function collectMine()
    local lv, la, sv, sa = {}, {}, {}, {}
    local function check(inst)
        if inst:IsA("IntValue") or inst:IsA("NumberValue") then
            if matches(inst.Name, CFG.LifeWords) then lv[#lv + 1] = inst
            elseif matches(inst.Name, CFG.StaminaWords) then sv[#sv + 1] = inst end
        end
        for k, v in pairs(inst:GetAttributes()) do
            if type(v) == "number" then
                if matches(k, CFG.LifeWords) then la[#la + 1] = {inst, k}
                elseif matches(k, CFG.StaminaWords) then sa[#sa + 1] = {inst, k} end
            end
        end
    end
    check(LP)
    for _, d in ipairs(LP:GetDescendants()) do check(d) end
    if char() then
        check(char())
        for _, d in ipairs(char():GetDescendants()) do check(d) end
    end
    cache.LifeVals, cache.LifeAttrs, cache.StamVals, cache.StamAttrs = lv, la, sv, sa
end
task.spawn(function()
    while Gui.Parent do
        pcall(refreshWorld)
        task.wait(1.5)
    end
end)
task.spawn(function()
    while Gui.Parent do
        pcall(collectMine)
        task.wait(2.5)
    end
end)

local function opahDist()
    local r = hrp(); if not r then return end
    local best
    for _, m in ipairs(cache.Opah) do
        if m.Parent then
            local p = getPos(m)
            if p then
                local d = (p - r.Position).Magnitude
                if not best or d < best then best = d end
            end
        end
    end
    return best
end

-- ======================= ESP =======================
local ESP = {Opah = {}, Key = {}, Door = {}, Item = {}, Player = {}}
local ESPon = {Opah = false, Key = false, Door = false, Item = false, Player = false}
local ECOL = {
    Opah = Color3.fromRGB(255, 50, 50), Key = Color3.fromRGB(255, 220, 60),
    Door = Color3.fromRGB(70, 200, 255), Item = Color3.fromRGB(90, 255, 140),
    Player = Color3.fromRGB(255, 255, 255),
}
local EPRE = {Key = "KUNCI: ", Door = "PINTU: ", Item = "ITEM: "}

local function addESP(cat, obj, label)
    if ESP[cat][obj] then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = ECOL[cat] hl.OutlineColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.5
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = obj hl.Parent = ESPFolder
    local adornee = obj
    if obj:IsA("Model") then adornee = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
    elseif obj:IsA("Tool") then adornee = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true) end
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 120, 0, 30) bb.AlwaysOnTop = true
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.Adornee = adornee bb.Parent = ESPFolder
    local t = Instance.new("TextLabel", bb)
    t.Size = UDim2.new(1, 0, 1, 0) t.BackgroundTransparency = 1
    t.TextColor3 = ECOL[cat] t.TextStrokeTransparency = 0
    t.Font = Enum.Font.GothamBold t.TextSize = 13 t.Text = label
    ESP[cat][obj] = {hl = hl, bb = bb, t = t, label = label}
end
local function clearESP(cat)
    for _, e in pairs(ESP[cat]) do e.hl:Destroy() e.bb:Destroy() end
    ESP[cat] = {}
end
local function scanESP(cat)
    if cat == "Opah" then
        for _, o in ipairs(cache.Opah) do addESP("Opah", o, "OPAH") end
    elseif cat == "Player" then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then addESP("Player", p.Character, p.DisplayName) end
        end
    else
        local list
        if cat == "Key" then list = findAll(CFG.KeyWords, {"Model", "BasePart", "Tool"})
        elseif cat == "Door" then list = findAll(CFG.DoorWords, {"Model", "BasePart"})
        else list = findAll(CFG.ItemWords, {"Model", "BasePart", "Tool"}) end
        for _, o in ipairs(list) do addESP(cat, o, EPRE[cat] .. o.Name) end
    end
end
every(1, function()
    for cat, on in pairs(ESPon) do
        if on then
            scanESP(cat)
            for obj, e in pairs(ESP[cat]) do
                if not obj.Parent then e.hl:Destroy() e.bb:Destroy() ESP[cat][obj] = nil end
            end
        end
    end
end)
bind(RunService.RenderStepped, function()
    local r = hrp(); if not r then return end
    for _, tbl in pairs(ESP) do
        for obj, e in pairs(tbl) do
            local p = getPos(obj)
            if p then e.t.Text = e.label .. "\n[" .. math.floor((p - r.Position).Magnitude) .. "m]" end
        end
    end
end)

-- ======================= INTERAKSI & AUTO JALAN =======================
local function interact(obj)
    local done = false
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ProximityPrompt") and fireproximityprompt then
            d.HoldDuration = 0 fireproximityprompt(d) done = true
        elseif d:IsA("ClickDetector") and fireclickdetector then
            fireclickdetector(d) done = true
        end
    end
    if obj:IsA("ProximityPrompt") and fireproximityprompt then fireproximityprompt(obj) done = true end
    if not done and firetouchinterest and hrp() then
        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
        if part then
            firetouchinterest(hrp(), part, 0) task.wait()
            firetouchinterest(hrp(), part, 1) done = true
        end
    end
    return done
end

local walkToken = 0
local function walkTo(pos)
    walkToken += 1
    local my = walkToken
    local h, r = hum(), hrp()
    if not h or not r then return false end
    local oldSpeed = h.WalkSpeed
    h.WalkSpeed = CFG.AutoSpeed
    local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
    local ok = pcall(function() path:ComputeAsync(r.Position, pos) end)
    local points = {}
    if ok and path.Status == Enum.PathStatus.Success then
        for _, w in ipairs(path:GetWaypoints()) do table.insert(points, w) end
    else
        table.insert(points, {Position = pos, Action = Enum.PathWaypointAction.Walk})
    end
    for _, w in ipairs(points) do
        if my ~= walkToken then return false end
        if w.Action == Enum.PathWaypointAction.Jump then h.Jump = true end
        h:MoveTo(w.Position)
        local t0 = tick()
        while my == walkToken and hrp() and (hrp().Position - w.Position).Magnitude > 4 and tick() - t0 < 4 do
            task.wait(0.1)
        end
    end
    if hum() then hum().WalkSpeed = oldSpeed end
    return my == walkToken
end

local busy = false
local function autoKey()
    if busy then return end busy = true
    task.spawn(function()
        local key = nearest(findAll(CFG.KeyWords, {"Model", "BasePart", "Tool"}))
        if not key then notify("Kunci tidak ditemukan") busy = false return end
        notify("Menuju kunci...")
        walkTo(getPos(key))
        interact(key)
        task.wait(0.6)
        local door = nearest(findAll(CFG.DoorWords, {"Model", "BasePart"}))
        if not door then notify("Pintu tidak ditemukan") busy = false return end
        notify("Menuju pintu...")
        walkTo(frontOf(door))
        interact(door)
        notify("Selesai: kunci dipasang di pintu")
        busy = false
    end)
end
local function autoDoor()
    task.spawn(function()
        local door = nearest(findAll(CFG.DoorWords, {"Model", "BasePart"}))
        if not door then notify("Pintu tidak ditemukan") return end
        notify("Jalan ke pintu...")
        walkTo(frontOf(door))
    end)
end
local function tpTo(words, kinds, name)
    local o = nearest(findAll(words, kinds))
    local r = hrp()
    if o and r then
        local p = (name == "door") and frontOf(o) or getPos(o)
        r.CFrame = CFrame.new(p + Vector3.new(0, 3, 0))
    else
        notify(name == "door" and "Pintu tidak ditemukan" or "Kunci tidak ditemukan")
    end
end

-- ======================= FITUR OPAH =======================
local function hideInst(d)
    if d:IsA("BasePart") then
        godSet(d, "Transparency", 1) godSet(d, "CanCollide", false)
        godSet(d, "CanTouch", false) godSet(d, "CanQuery", false)
    elseif d:IsA("Decal") or d:IsA("Texture") then
        godSet(d, "Transparency", 1)
    elseif d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Fire") or d:IsA("Smoke")
        or d:IsA("Sparkles") or d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") or d:IsA("Highlight") then
        godSet(d, "Enabled", false)
    elseif d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
        godSet(d, "Enabled", false)
    elseif d:IsA("TouchTransmitter") then
        d:Destroy()
    end
end
bind(RunService.RenderStepped, function()
    if not F.god then return end
    for _, d in ipairs(cache.OpahDesc) do
        if d.Parent then hideInst(d) end
    end
end)
every(0.3, function()
    if F.god then
        local h = hum()
        if h and h.Health > 0 and h.Health < h.MaxHealth then h.Health = h.MaxHealth end
    end
    if F.ghost then
        if char() then
            for _, p in ipairs(char():GetDescendants()) do
                if p:IsA("BasePart") then ghostSet(p, "CanTouch", false) ghostSet(p, "CanQuery", false) end
            end
        end
        for _, d in ipairs(cache.OpahDesc) do
            if d.Parent then
                if d:IsA("BasePart") then ghostSet(d, "CanTouch", false) ghostSet(d, "CanCollide", false)
                elseif d:IsA("TouchTransmitter") then d:Destroy() end
            end
        end
    end
    if F.freeze then
        for _, d in ipairs(cache.OpahDesc) do
            if d.Parent then
                if d:IsA("BasePart") then freezeSet(d, "Anchored", true)
                elseif d:IsA("Humanoid") then freezeSet(d, "WalkSpeed", 0) end
            end
        end
    end
    if F.mute then
        for _, d in ipairs(cache.OpahDesc) do
            if d.Parent and d:IsA("Sound") then muteSet(d, "Volume", 0) end
        end
    end
end)

local lastFlee = 0
every(0.25, function()
    if not F.flee then return end
    local r = hrp(); if not r then return end
    local near, nd = nil, CFG.FleeDistance
    for _, m in ipairs(cache.Opah) do
        if m.Parent then
            local p = getPos(m)
            if p then
                local d = (p - r.Position).Magnitude
                if d < nd then near, nd = m, d end
            end
        end
    end
    if near and tick() - lastFlee > 1.2 then
        lastFlee = tick()
        local away = (r.Position - getPos(near)) * Vector3.new(1, 0, 1)
        if away.Magnitude < 0.1 then away = Vector3.new(1, 0, 0) end
        away = away.Unit
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        local ign = {char()}
        for _, m in ipairs(cache.Opah) do table.insert(ign, m) end
        rp.FilterDescendantsInstances = ign
        for _, dist in ipairs({40, 30, 20}) do
            local t = r.Position + away * dist
            local hit = workspace:Raycast(Vector3.new(t.X, r.Position.Y + 6, t.Z), Vector3.new(0, -30, 0), rp)
            if hit then
                r.CFrame = CFrame.new(hit.Position + Vector3.new(0, 4, 0))
                break
            end
        end
    end
end)

-- ======================= FITUR PLAYER =======================
local flyBV
local lastLifeHum
local safeCF
local origGravity = workspace.Gravity
local L0 = {
    Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
}

bind(RunService.Stepped, function()
    local h = hum()
    if F.noclip and char() then
        for _, p in ipairs(char():GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    if h then
        if F.speed and not busy then h.WalkSpeed = F.speed end
        if F.hjump then h.UseJumpPower = true h.JumpPower = 100 end
    end
end)
bind(UIS.JumpRequest, function()
    if F.inf then
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
bind(RunService.Heartbeat, function()
    local r, h = hrp(), hum()
    if F.fov and Cam() then Cam().FieldOfView = 100 end
    if not F.fly then
        if flyBV then flyBV:Destroy() flyBV = nil end
        return
    end
    if not r or not h then return end
    if not flyBV or flyBV.Parent ~= r then
        if flyBV then flyBV:Destroy() end
        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = r
    end
    local cam = Cam()
    local vel = Vector3.zero
    local md = h.MoveDirection
    if md.Magnitude > 0 then
        local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
        local flat = Vector3.new(look.X, 0, look.Z)
        local fr = Vector3.new(right.X, 0, right.Z)
        if flat.Magnitude > 0.01 and fr.Magnitude > 0.01 then
            vel = (look * md:Dot(flat.Unit) + right * md:Dot(fr.Unit)) * CFG.FlySpeed
        end
    end
    if h.Jump or UIS:IsKeyDown(Enum.KeyCode.Space) then vel += Vector3.new(0, CFG.FlySpeed * 0.7, 0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then vel -= Vector3.new(0, CFG.FlySpeed * 0.7, 0) end
    flyBV.Velocity = vel
end)

every(0.5, function()
    -- nyawa (diset saat ON dan setiap respawn)
    if F.lives then
        local h = hum()
        if h and h ~= lastLifeHum then
            lastLifeHum = h
            local n = F.lives
            for _, v in ipairs(cache.LifeVals) do if v.Parent then v.Value = n end end
            for _, a in ipairs(cache.LifeAttrs) do if a[1].Parent then a[1]:SetAttribute(a[2], n) end end
            h.MaxHealth = CFG.HealthPerLife * n
            h.Health = h.MaxHealth
        end
    end
    -- stamina
    if F.stamina then
        for _, v in ipairs(cache.StamVals) do if v.Parent then v.Value = CFG.StaminaValue end end
        for _, a in ipairs(cache.StamAttrs) do if a[1].Parent then a[1]:SetAttribute(a[2], CFG.StaminaValue) end end
    end
    -- anti void
    local r, h = hrp(), hum()
    if r and h then
        if h.FloorMaterial ~= Enum.Material.Air and r.Position.Y > -50 then safeCF = r.CFrame end
        if F.void and safeCF and r.Position.Y < -150 then r.CFrame = safeCF + Vector3.new(0, 3, 0) end
    end
    -- prompt
    if F.instant or F.range then
        for _, p in ipairs(cache.Prompts) do
            if p.Parent then
                if F.instant then instSet(p, "HoldDuration", 0) end
                if F.range then rangeSet(p, "MaxActivationDistance", 35) rangeSet(p, "RequiresLineOfSight", false) end
            end
        end
    end
    -- anti jumpscare
    if F.js then
        for _, g in ipairs(LP.PlayerGui:GetChildren()) do
            if g:IsA("ScreenGui") and matches(g.Name, CFG.JumpscareWords) then jsSet(g, "Enabled", false) end
        end
    end
    -- dunia
    if F.bright then
        fbSet(Lighting, "Brightness", 2) fbSet(Lighting, "ClockTime", 14)
        fbSet(Lighting, "GlobalShadows", false) fbSet(Lighting, "Ambient", Color3.new(1, 1, 1))
        fbSet(Lighting, "OutdoorAmbient", Color3.new(1, 1, 1))
    end
    if F.nofog then
        fogSet(Lighting, "FogEnd", 1e9)
        for _, a in ipairs(Lighting:GetChildren()) do
            if a:IsA("Atmosphere") then fogSet(a, "Density", 0) end
        end
    end
end)
every(0.35, function()
    if not F.autoprompt or not fireproximityprompt then return end
    local r = hrp(); if not r then return end
    for _, p in ipairs(cache.Prompts) do
        if p.Parent and p.Enabled then
            local pos = promptPos(p)
            if pos and (pos - r.Position).Magnitude <= math.min(p.MaxActivationDistance, 12) then
                fireproximityprompt(p)
            end
        end
    end
end)
LP.Idled:Connect(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end)

-- ======================= KODE PINTU =======================
local function scanCodes()
    local found, seen = {}, {}
    local function add(src, val)
        local line = src .. " = " .. tostring(val)
        if not seen[line] then seen[line] = true table.insert(found, line) end
    end
    for _, d in ipairs(game:GetDescendants()) do
        pcall(function()
            if (d:IsA("StringValue") or d:IsA("IntValue") or d:IsA("NumberValue")) and matches(d.Name, CFG.CodeWords) then
                add((d:GetFullName():gsub("^game%.", "")), d.Value)
            elseif (d:IsA("TextLabel") or d:IsA("TextBox")) and matches(d.Name, CFG.CodeWords) and d.Text ~= "" and not d:IsDescendantOf(Gui) then
                add(d.Name, d.Text)
            end
            for k, v in pairs(d:GetAttributes()) do
                if matches(k, CFG.CodeWords) then add(d.Name .. "." .. k, v) end
            end
        end)
    end
    return found
end

-- ======================= BUILD UI =======================
local function build()
    local s = screen()
    local W = math.min(340, s.X - 24)
    local H = math.min(410, s.Y - 90)

    -- tombol buka/tutup: pojok kanan atas, tidak bisa digeser
    local btn = Instance.new("TextButton", Gui)
    btn.Name = "RBtn"
    btn.AnchorPoint = Vector2.new(1, 0)
    btn.Position = UDim2.new(1, -14, 0, 14)
    btn.Size = UDim2.fromOffset(48, 48)
    btn.Text = "R" btn.Font = Enum.Font.GothamBlack btn.TextSize = 24
    btn.TextColor3 = Color3.new(1, 1, 1) btn.BackgroundColor3 = Color3.new(1, 1, 1)
    btn.AutoButtonColor = false
    corner(btn, 24) gradient(btn, 45)
    local bs = Instance.new("UIStroke", btn) bs.Color = Color3.new(1, 1, 1) bs.Thickness = 2

    local main = Instance.new("Frame", Gui)
    main.Name = "Main"
    main.Size = UDim2.fromOffset(W, H)
    main.Position = UDim2.fromOffset((s.X - W) / 2, (s.Y - H) / 2)
    main.Visible = false
    paint(main, "BackgroundColor3", "bg")
    corner(main, 16) stroke(main, 2)
    local sc = Instance.new("UIScale", main)

    -- header
    local top = Instance.new("Frame", main)
    top.Position = UDim2.new(0, 6, 0, 6) top.Size = UDim2.new(1, -12, 0, 40)
    top.BackgroundColor3 = Color3.new(1, 1, 1)
    corner(top, 12) gradient(top, 20)
    local title = Instance.new("TextLabel", top)
    title.Size = UDim2.new(1, -50, 1, 0) title.Position = UDim2.new(0, 12, 0, 0)
    title.BackgroundTransparency = 1 title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.GothamBlack title.TextSize = 14 title.TextColor3 = Color3.new(1, 1, 1)
    title.Text = "RanssHub - Malam Bersama Opah"
    local close = Instance.new("TextButton", top)
    close.Size = UDim2.fromOffset(28, 28) close.Position = UDim2.new(1, -34, 0, 6)
    close.Text = "X" close.Font = Enum.Font.GothamBold close.TextSize = 13
    close.TextColor3 = Color3.new(1, 1, 1) close.BackgroundColor3 = Color3.new(0, 0, 0)
    close.BackgroundTransparency = 0.55 corner(close, 14)

    -- tab bar
    local tabBar = Instance.new("ScrollingFrame", main)
    tabBar.Position = UDim2.new(0, 8, 0, 54) tabBar.Size = UDim2.new(1, -16, 0, 32)
    tabBar.BackgroundTransparency = 1 tabBar.BorderSizePixel = 0
    tabBar.ScrollBarThickness = 0 tabBar.ScrollingDirection = Enum.ScrollingDirection.X
    tabBar.CanvasSize = UDim2.new() tabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
    local tl = Instance.new("UIListLayout", tabBar)
    tl.FillDirection = Enum.FillDirection.Horizontal tl.Padding = UDim.new(0, 6)
    tl.SortOrder = Enum.SortOrder.LayoutOrder

    local content = Instance.new("Frame", main)
    content.Position = UDim2.new(0, 8, 0, 92) content.Size = UDim2.new(1, -16, 1, -100)
    content.BackgroundTransparency = 1

    local pages, tabBtns, current = {}, {}, nil
    local function refreshTabs()
        for n, b in pairs(tabBtns) do
            b.BackgroundColor3 = (n == current) and T.acc or T.panel
            b.TextColor3 = T.text
        end
    end
    onTheme(refreshTabs)
    local function selectTab(n)
        current = n
        for name, pg in pairs(pages) do pg.Visible = (name == n) end
        refreshTabs()
    end
    local tabCount = 0
    local function newPage(name)
        local sf = Instance.new("ScrollingFrame", content)
        sf.Size = UDim2.new(1, 0, 1, 0) sf.BackgroundTransparency = 1 sf.BorderSizePixel = 0
        sf.ScrollBarThickness = 3 sf.CanvasSize = UDim2.new()
        sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sf.ScrollingDirection = Enum.ScrollingDirection.Y
        sf.Visible = false
        paint(sf, "ScrollBarImageColor3", "acc")
        local l = Instance.new("UIListLayout", sf) l.Padding = UDim.new(0, 6) l.SortOrder = Enum.SortOrder.LayoutOrder
        local p = Instance.new("UIPadding", sf) p.PaddingRight = UDim.new(0, 5) p.PaddingBottom = UDim.new(0, 8)
        pages[name] = sf
        tabCount += 1
        local b = Instance.new("TextButton", tabBar)
        b.LayoutOrder = tabCount
        b.Size = UDim2.new(0, 0, 1, 0) b.AutomaticSize = Enum.AutomaticSize.X
        b.Text = name b.Font = Enum.Font.GothamBold b.TextSize = 13 b.AutoButtonColor = false
        corner(b, 10)
        local bp = Instance.new("UIPadding", b) bp.PaddingLeft = UDim.new(0, 14) bp.PaddingRight = UDim.new(0, 14)
        tabBtns[name] = b
        b.MouseButton1Click:Connect(function() selectTab(name) end)
        return sf
    end

    -- ---------- komponen ----------
    local function mkText(parent, title, desc, inset, tc, dc)
        local f = Instance.new("Frame", parent)
        f.LayoutOrder = 1 f.BackgroundTransparency = 1
        f.Size = UDim2.new(1, -(inset or 0), 0, 0) f.AutomaticSize = Enum.AutomaticSize.Y
        local p = Instance.new("UIPadding", f)
        p.PaddingTop = UDim.new(0, 8) p.PaddingBottom = UDim.new(0, 8)
        p.PaddingLeft = UDim.new(0, 10) p.PaddingRight = UDim.new(0, 4)
        local l = Instance.new("UIListLayout", f) l.Padding = UDim.new(0, 2) l.SortOrder = Enum.SortOrder.LayoutOrder
        local a = Instance.new("TextLabel", f)
        a.LayoutOrder = 1 a.BackgroundTransparency = 1 a.Active = false
        a.Size = UDim2.new(1, 0, 0, 16) a.Font = Enum.Font.GothamBold a.TextSize = 13
        a.TextXAlignment = Enum.TextXAlignment.Left a.TextTruncate = Enum.TextTruncate.AtEnd a.Text = title
        if tc then a.TextColor3 = tc else paint(a, "TextColor3", "text") end
        local b = Instance.new("TextLabel", f)
        b.LayoutOrder = 2 b.BackgroundTransparency = 1 b.Active = false
        b.Size = UDim2.new(1, 0, 0, 0) b.AutomaticSize = Enum.AutomaticSize.Y
        b.Font = Enum.Font.Gotham b.TextSize = 11 b.TextWrapped = true
        b.TextXAlignment = Enum.TextXAlignment.Left b.TextYAlignment = Enum.TextYAlignment.Top b.Text = desc
        if dc then b.TextColor3 = dc else paint(b, "TextColor3", "sub") end
        return f
    end
    local function section(page, txt)
        local l = Instance.new("TextLabel", page)
        l.LayoutOrder = order(page) l.BackgroundTransparency = 1
        l.Size = UDim2.new(1, 0, 0, 20) l.Font = Enum.Font.GothamBold l.TextSize = 12
        l.TextXAlignment = Enum.TextXAlignment.Left l.Text = "  " .. string.upper(txt)
        paint(l, "TextColor3", "acc2")
    end
    local function toggle(page, title, desc, cb)
        local row = Instance.new("TextButton", page)
        row.Text = "" row.AutoButtonColor = false row.LayoutOrder = order(page)
        row.Size = UDim2.new(1, 0, 0, 0) row.AutomaticSize = Enum.AutomaticSize.Y
        paint(row, "BackgroundColor3", "panel") corner(row, 10)
        mkText(row, title, desc, 58)
        local pill = Instance.new("Frame", row)
        pill.Size = UDim2.fromOffset(40, 20) pill.Position = UDim2.new(1, -50, 0, 10) corner(pill, 10)
        local knob = Instance.new("Frame", pill)
        knob.Size = UDim2.fromOffset(16, 16) knob.Position = UDim2.fromOffset(2, 2)
        knob.BackgroundColor3 = Color3.new(1, 1, 1) corner(knob, 8)
        local on = false
        local function refresh() pill.BackgroundColor3 = on and T.acc or T.off end
        onTheme(refresh)
        row.MouseButton1Click:Connect(function()
            on = not on refresh()
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)}):Play()
            cb(on)
        end)
    end
    local function chips(page, title, desc, options, cb)
        local row = Instance.new("Frame", page)
        row.LayoutOrder = order(page)
        row.Size = UDim2.new(1, 0, 0, 0) row.AutomaticSize = Enum.AutomaticSize.Y
        paint(row, "BackgroundColor3", "panel") corner(row, 10)
        local rl = Instance.new("UIListLayout", row) rl.SortOrder = Enum.SortOrder.LayoutOrder
        mkText(row, title, desc, 0)
        local wrap = Instance.new("Frame", row)
        wrap.LayoutOrder = 2 wrap.BackgroundTransparency = 1 wrap.Size = UDim2.new(1, 0, 0, 40)
        local bar = Instance.new("Frame", wrap)
        bar.Position = UDim2.new(0, 10, 0, 0) bar.Size = UDim2.new(1, -20, 0, 30) bar.BackgroundTransparency = 1
        local bl = Instance.new("UIListLayout", bar)
        bl.FillDirection = Enum.FillDirection.Horizontal bl.Padding = UDim.new(0, 6)
        local selected, btns = nil, {}
        local function refresh()
            for v, b in pairs(btns) do
                b.BackgroundColor3 = (selected == v) and T.acc or T.off
                b.TextColor3 = Color3.new(1, 1, 1)
            end
        end
        onTheme(refresh)
        local n = #options
        for _, v in ipairs(options) do
            local b = Instance.new("TextButton", bar)
            b.Size = UDim2.new(1 / n, -6 * (n - 1) / n, 1, 0)
            b.Text = tostring(v) b.Font = Enum.Font.GothamBold b.TextSize = 14 b.AutoButtonColor = false
            corner(b, 8)
            btns[v] = b
            b.MouseButton1Click:Connect(function()
                selected = (selected == v) and nil or v
                refresh() cb(selected)
            end)
        end
    end
    local function action(page, title, desc, cb)
        local row = Instance.new("TextButton", page)
        row.Text = "" row.AutoButtonColor = false row.LayoutOrder = order(page)
        row.Size = UDim2.new(1, 0, 0, 0) row.AutomaticSize = Enum.AutomaticSize.Y
        row.BackgroundColor3 = Color3.new(1, 1, 1) corner(row, 10) gradient(row, 20)
        mkText(row, title, desc, 0, Color3.new(1, 1, 1), Color3.fromRGB(238, 232, 255))
        row.MouseButton1Click:Connect(cb)
    end
    local function grid(page, items, cb)
        local f = Instance.new("Frame", page)
        f.LayoutOrder = order(page) f.BackgroundTransparency = 1
        f.Size = UDim2.new(1, 0, 0, 0) f.AutomaticSize = Enum.AutomaticSize.Y
        local g = Instance.new("UIGridLayout", f)
        g.CellSize = UDim2.new(0.333, -6, 0, 34) g.CellPadding = UDim2.new(0, 6, 0, 6)
        g.SortOrder = Enum.SortOrder.LayoutOrder
        for i, it in ipairs(items) do
            local b = Instance.new("TextButton", f)
            b.LayoutOrder = i b.Text = it.name b.Font = Enum.Font.GothamBold b.TextSize = 13
            b.TextColor3 = Color3.new(1, 1, 1) b.TextStrokeTransparency = 0.6 b.AutoButtonColor = false
            corner(b, 8)
            if it.c2 then
                b.BackgroundColor3 = Color3.new(1, 1, 1)
                local gr = Instance.new("UIGradient", b) gr.Color = ColorSequence.new(it.c1, it.c2) gr.Rotation = 30
            else
                b.BackgroundColor3 = it.c1
                local st = Instance.new("UIStroke", b) st.Color = Color3.fromRGB(120, 120, 140) st.Thickness = 1
            end
            b.MouseButton1Click:Connect(function() cb(it) end)
        end
    end

    -- ---------- label HUD ----------
    local warn = Instance.new("TextLabel", Gui)
    warn.AnchorPoint = Vector2.new(0.5, 0) warn.Position = UDim2.new(0.5, 0, 0, 62)
    warn.Size = UDim2.fromOffset(220, 30) warn.BackgroundColor3 = Color3.fromRGB(150, 20, 30)
    warn.TextColor3 = Color3.new(1, 1, 1) warn.Font = Enum.Font.GothamBlack warn.TextSize = 14
    warn.Visible = false corner(warn, 10)
    local fpsLbl = Instance.new("TextLabel", Gui)
    fpsLbl.AnchorPoint = Vector2.new(0.5, 1) fpsLbl.Position = UDim2.new(0.5, 0, 1, -8)
    fpsLbl.Size = UDim2.fromOffset(170, 24) fpsLbl.BackgroundColor3 = Color3.new(0, 0, 0)
    fpsLbl.BackgroundTransparency = 0.45 fpsLbl.TextColor3 = Color3.new(1, 1, 1)
    fpsLbl.Font = Enum.Font.GothamMedium fpsLbl.TextSize = 12 fpsLbl.Visible = false corner(fpsLbl, 8)
    local fps = 60
    bind(RunService.RenderStepped, function(dt) fps = fps * 0.92 + (1 / math.max(dt, 0.001)) * 0.08 end)
    every(0.25, function()
        if F.near then
            local d = opahDist()
            if d and d <= CFG.NearDistance then
                warn.Visible = true
                warn.Text = "OPAH DEKAT!  " .. math.floor(d) .. "m"
            else warn.Visible = false end
        else warn.Visible = false end
        fpsLbl.Visible = F.fps == true
        if F.fps then
            local ping = 0
            pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            fpsLbl.Text = "FPS " .. math.floor(fps) .. "  |  Ping " .. ping .. " ms"
        end
    end)

    -- ================= TAB: ESP =================
    local pESP = newPage("ESP")
    section(pESP, "Penanda (ESP)")
    toggle(pESP, "ESP Opah", "Opah terlihat tembus tembok + jarak. OFF = ESP mati.", function(v) ESPon.Opah = v if not v then clearESP("Opah") end end)
    toggle(pESP, "ESP Kunci", "Tandai semua kunci di map (nama + jarak).", function(v) ESPon.Key = v if not v then clearESP("Key") end end)
    toggle(pESP, "ESP Pintu", "Tandai semua pintu di map.", function(v) ESPon.Door = v if not v then clearESP("Door") end end)
    toggle(pESP, "ESP Item", "Tandai item: baterai, senter, koin, dll.", function(v) ESPon.Item = v if not v then clearESP("Item") end end)
    toggle(pESP, "ESP Pemain", "Tandai pemain lain di server.", function(v) ESPon.Player = v if not v then clearESP("Player") end end)
    toggle(pESP, "Peringatan Opah Dekat", "Muncul teks merah di atas layar saat Opah < " .. CFG.NearDistance .. " stud.", function(v) F.near = v end)

    -- ================= TAB: OPAH =================
    local pOpah = newPage("Opah")
    section(pOpah, "Lawan Opah")
    toggle(pOpah, "God Mode", "Opah tak terlihat, tak bisa menyentuh & tak bisa kamu tembus. Darah penuh.", function(v)
        F.god = v
        if not v then godRestore() end
        notify(v and "God Mode ON" or "God Mode OFF")
    end)
    toggle(pOpah, "Siluman", "Opah tidak bisa melihat & menyentuhmu (sentuhan dimatikan). Item sentuh bisa terganggu.", function(v)
        F.ghost = v
        if not v then ghostRestore() end
    end)
    toggle(pOpah, "Auto Kabur", "Opah < " .. CFG.FleeDistance .. " stud: kamu otomatis pindah menjauh.", function(v) F.flee = v end)
    toggle(pOpah, "Bekukan Opah (coba)", "Diam-kan Opah. Efek tergantung game.", function(v)
        F.freeze = v
        if not v then freezeRestore() end
    end)
    toggle(pOpah, "Bisukan Opah", "Matikan semua suara dari Opah.", function(v)
        F.mute = v
        if not v then muteRestore() end
    end)

    -- ================= TAB: AUTO =================
    local pAuto = newPage("Auto")
    section(pAuto, "Kunci & Pintu")
    action(pAuto, "Mode Ambil Kunci", "Jalan ke kunci (speed 20), ambil, lalu taruh di depan pintu.", autoKey)
    action(pAuto, "Auto Jalan ke Pintu", "Karakter jalan sendiri menuju pintu terdekat.", autoDoor)
    action(pAuto, "Stop Jalan", "Hentikan semua jalan otomatis.", function() walkToken += 1 busy = false notify("Dihentikan") end)
    action(pAuto, "Teleport ke Pintu", "Langsung pindah ke depan pintu terdekat.", function() tpTo(CFG.DoorWords, {"Model", "BasePart"}, "door") end)
    action(pAuto, "Teleport ke Kunci", "Langsung pindah ke kunci terdekat.", function() tpTo(CFG.KeyWords, {"Model", "BasePart", "Tool"}, "key") end)
    section(pAuto, "Interaksi")
    toggle(pAuto, "Instant Prompt", "Interaksi (ambil/buka) tanpa perlu menahan tombol.", function(v)
        F.instant = v if not v then instRestore() end
    end)
    toggle(pAuto, "Jangkauan Prompt Jauh", "Bisa berinteraksi dari jarak 35 stud tanpa harus lihat objek.", function(v)
        F.range = v if not v then rangeRestore() end
    end)
    toggle(pAuto, "Auto Tekan Prompt", "Otomatis tekan interaksi yang ada di dekatmu (12 stud).", function(v) F.autoprompt = v end)

    -- ================= TAB: PLAYER =================
    local pPl = newPage("Player")
    section(pPl, "Kecepatan & Nyawa")
    chips(pPl, "Speed", "Pilih kecepatan jalan. Tekan lagi untuk OFF.", {30, 40, 50}, function(v)
        F.speed = v
        if not v and hum() then hum().WalkSpeed = 16 end
    end)
    chips(pPl, "Nyawa", "Set nyawa saat ON & setiap respawn. Darah = nyawa x " .. CFG.HealthPerLife .. ".", {4, 5, 6, 7, 8}, function(v)
        F.lives = v lastLifeHum = nil
        if v then pcall(collectMine) notify("Nyawa jadi " .. v)
        elseif hum() then hum().MaxHealth = CFG.HealthPerLife hum().Health = CFG.HealthPerLife end
    end)
    section(pPl, "Gerak")
    toggle(pPl, "Fly (Terbang)", "Terbang ke arah kamera. Tombol lompat = naik.", function(v) F.fly = v end)
    toggle(pPl, "Noclip", "Tembus dinding & benda.", function(v) F.noclip = v end)
    toggle(pPl, "Infinite Jump", "Lompat terus di udara.", function(v) F.inf = v end)
    toggle(pPl, "Lompat Tinggi", "Lompatan jadi tinggi (100).", function(v)
        F.hjump = v
        if not v and hum() then hum().JumpPower = 50 end
    end)
    toggle(pPl, "Gravitasi Rendah", "Jatuh & melayang lebih pelan.", function(v) workspace.Gravity = v and 60 or origGravity end)
    section(pPl, "Bertahan")
    toggle(pPl, "Stamina Tak Habis", "Isi ulang stamina/energi terus-menerus.", function(v) F.stamina = v end)
    toggle(pPl, "Anti Jatuh ke Void", "Balik ke tempat aman kalau jatuh keluar map.", function(v) F.void = v end)

    -- ================= TAB: DUNIA =================
    local pWorld = newPage("Dunia")
    section(pWorld, "Tampilan")
    toggle(pWorld, "Fullbright", "Map terang, tanpa bayangan gelap.", function(v) F.bright = v if not v then fbRestore() end end)
    toggle(pWorld, "Hapus Kabut", "Hilangkan kabut agar jarak pandang jauh.", function(v) F.nofog = v if not v then fogRestore() end end)
    toggle(pWorld, "FOV Lebar (100)", "Sudut pandang kamera lebih luas.", function(v)
        F.fov = v if not v and Cam() then Cam().FieldOfView = 70 end
    end)
    toggle(pWorld, "Zoom Kamera Bebas", "Kamera bisa dijauhkan sampai 500 stud.", function(v)
        LP.CameraMaxZoomDistance = v and 500 or 128
    end)
    toggle(pWorld, "Anti Jumpscare", "Matikan layar jumpscare/scream milik game.", function(v) F.js = v if not v then jsRestore() end end)
    toggle(pWorld, "FPS & Ping", "Tampilkan FPS dan ping di bawah layar.", function(v) F.fps = v end)
    action(pWorld, "Rejoin", "Masuk ulang ke server game ini.", function()
        pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
    end)

    -- ================= TAB: KODE =================
    local pCode = newPage("Kode")
    section(pCode, "Kode Pintu")
    local box = Instance.new("TextBox", pCode)
    box.LayoutOrder = order(pCode) box.Size = UDim2.new(1, 0, 0, 120)
    box.Font = Enum.Font.Code box.TextSize = 12 box.TextWrapped = true
    box.ClearTextOnFocus = false box.TextEditable = false box.ClipsDescendants = true
    box.TextXAlignment = Enum.TextXAlignment.Left box.TextYAlignment = Enum.TextYAlignment.Top
    box.Text = "Tekan 'Cari Kode' dulu" corner(box, 10)
    paint(box, "BackgroundColor3", "panel") paint(box, "TextColor3", "text")
    local lastCodes = ""
    action(pCode, "Cari Kode Pintu", "Scan Value/Attribute/teks bernama code, kode, lock, dll.", function()
        local c = scanCodes()
        lastCodes = #c > 0 and table.concat(c, "\n") or "Kode tidak ditemukan"
        local show = {}
        for i = 1, math.min(#c, 10) do show[i] = c[i] end
        box.Text = #c > 0 and table.concat(show, "\n") or lastCodes
        notify(#c .. " kode ditemukan")
    end)
    action(pCode, "Salin Kode", "Salin semua hasil ke clipboard.", function()
        if setclipboard then setclipboard(lastCodes) notify("Kode disalin!") else notify("Executor tidak support salin") end
    end)

    -- ================= TAB: TEMA =================
    local pTheme = newPage("Tema")
    section(pTheme, "Warna GUI")
    grid(pTheme, ACCENTS, function(it) setAccent(it.c1, it.c2) end)
    section(pTheme, "Warna Latar")
    grid(pTheme, BGS, function(it) setBg(it.c1) end)

    selectTab("ESP")

    -- ---------- buka / tutup ----------
    local function setOpen(v)
        if v then
            main.Visible = true sc.Scale = 0.85
            TweenService:Create(sc, TweenInfo.new(0.22, Enum.EasingStyle.Back), {Scale = 1}):Play()
        else
            main.Visible = false
        end
    end
    btn.MouseButton1Click:Connect(function() setOpen(not main.Visible) end)
    close.MouseButton1Click:Connect(function() setOpen(false) end)

    -- ---------- geser frame (dibatasi layar) ----------
    local function clampPos(x, y)
        local sz, sr = main.AbsoluteSize, screen()
        return math.clamp(x, 0, math.max(0, sr.X - sz.X)), math.clamp(y, 0, math.max(0, sr.Y - sz.Y))
    end
    local dragging, dStart, dPos = false, nil, nil
    top.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dStart, dPos = true, i.Position, main.Position
        end
    end)
    bind(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dStart
            local x, y = clampPos(dPos.X.Offset + d.X, dPos.Y.Offset + d.Y)
            main.Position = UDim2.fromOffset(x, y)
        end
    end)
    bind(UIS.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    bind(Gui:GetPropertyChangedSignal("AbsoluteSize"), function()
        local x, y = clampPos(main.Position.X.Offset, main.Position.Y.Offset)
        main.Position = UDim2.fromOffset(x, y)
    end)
end

-- ======================= LOADING SCREEN =======================
local ls = Instance.new("Frame", Gui)
ls.Size = UDim2.new(1, 0, 1, 0) ls.ZIndex = 50
paint(ls, "BackgroundColor3", "bg")
local lt = Instance.new("TextLabel", ls)
lt.Size = UDim2.new(1, 0, 0, 50) lt.Position = UDim2.new(0, 0, 0.4, 0)
lt.BackgroundTransparency = 1 lt.Font = Enum.Font.GothamBlack lt.TextSize = 36
lt.TextColor3 = Color3.new(1, 1, 1) lt.Text = "RanssHub" lt.ZIndex = 51
gradient(lt, 0)
local ls2 = Instance.new("TextLabel", ls)
ls2.Size = UDim2.new(1, 0, 0, 24) ls2.Position = UDim2.new(0, 0, 0.4, 52)
ls2.BackgroundTransparency = 1 ls2.Font = Enum.Font.GothamMedium ls2.TextSize = 16
ls2.Text = "Malam Bersama Opah" ls2.ZIndex = 51 paint(ls2, "TextColor3", "text")
local barBg = Instance.new("Frame", ls)
barBg.Size = UDim2.new(0.5, 0, 0, 10) barBg.Position = UDim2.new(0.25, 0, 0.4, 100)
barBg.ZIndex = 51 corner(barBg, 5) paint(barBg, "BackgroundColor3", "panel")
local bar = Instance.new("Frame", barBg)
bar.Size = UDim2.new(0, 0, 1, 0) bar.BackgroundColor3 = Color3.new(1, 1, 1) bar.ZIndex = 52
corner(bar, 5) gradient(bar, 0)
local status = Instance.new("TextLabel", ls)
status.Size = UDim2.new(1, 0, 0, 20) status.Position = UDim2.new(0, 0, 0.4, 118)
status.BackgroundTransparency = 1 status.Font = Enum.Font.Gotham status.TextSize = 13
status.ZIndex = 51 paint(status, "TextColor3", "sub")

task.spawn(function()
    local steps = {"Memuat ESP...", "Memuat sistem Opah...", "Memuat fitur player...", "Menyiapkan UI...", "Selesai!"}
    for i, st in ipairs(steps) do
        status.Text = st
        TweenService:Create(bar, TweenInfo.new(0.45), {Size = UDim2.new(i / #steps, 0, 1, 0)}):Play()
        task.wait(0.5)
    end
    local ok, err = pcall(build)
    if not ok then warn("RanssHub build error: " .. tostring(err)) end
    for _, o in ipairs(ls:GetDescendants()) do
        if o:IsA("TextLabel") then TweenService:Create(o, TweenInfo.new(0.4), {TextTransparency = 1}):Play() end
    end
    TweenService:Create(ls, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
    task.wait(0.45) ls:Destroy()
    notify("RanssHub dimuat - tekan tombol R (kanan atas)")
end)
