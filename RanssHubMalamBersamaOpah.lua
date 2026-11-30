--[[ 
    RanssHub - Malam Bersama Opah
    Untuk Delta Executor
    Fitur: ESP Opah, ESP Key, ESP Door, Lihat Kode Pintu (salin),
           Auto Ambil Kunci (speed 20) + taruh di pintu, Auto Jalan ke Pintu,
           God Mode, Noclip, Speed, Fullbright, Anti-AFK
]]

-- ================= CONFIG (ubah kalau nama objek di game beda) =================
local CFG = {
    OpahWords = {"opah"},
    KeyWords  = {"key", "kunci"},
    DoorWords = {"door", "pintu"},
    CodeWords = {"code", "kode", "pin", "pass", "lock"},
    AutoSpeed = 20,
}

-- ================= SERVICES =================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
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

-- ================= HELPERS =================
local function lower(s) return string.lower(tostring(s)) end
local function matches(name, words)
    name = lower(name)
    for _, w in ipairs(words) do
        if string.find(name, w, 1, true) then return true end
    end
    return false
end
local function getPos(o)
    if o:IsA("Model") then return o:GetPivot().Position end
    if o:IsA("BasePart") then return o.Position end
    if o:IsA("Tool") and o:FindFirstChild("Handle") then return o.Handle.Position end
end
local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end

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

-- ================= UI THEME =================
local C = {
    bg = Color3.fromRGB(18, 16, 30), panel = Color3.fromRGB(28, 24, 48),
    acc = Color3.fromRGB(150, 90, 255), acc2 = Color3.fromRGB(255, 80, 160),
    text = Color3.fromRGB(240, 238, 255), off = Color3.fromRGB(60, 56, 90),
}
local function corner(o, r) local c = Instance.new("UICorner", o) c.CornerRadius = UDim.new(0, r or 10) return c end
local function grad(o)
    local g = Instance.new("UIGradient", o)
    g.Color = ColorSequence.new(C.acc, C.acc2)
    g.Rotation = 45
    return g
end
local function notify(txt)
    local l = Instance.new("TextLabel", Gui)
    l.Size = UDim2.new(0, 260, 0, 34)
    l.Position = UDim2.new(0.5, -130, 0, -40)
    l.BackgroundColor3 = C.panel
    l.TextColor3 = C.text
    l.Font = Enum.Font.GothamMedium
    l.TextSize = 14
    l.Text = txt
    corner(l, 10)
    local s = Instance.new("UIStroke", l) s.Color = C.acc s.Thickness = 1.5
    TweenService:Create(l, TweenInfo.new(0.3), {Position = UDim2.new(0.5, -130, 0, 20)}):Play()
    task.delay(2.2, function()
        TweenService:Create(l, TweenInfo.new(0.3), {Position = UDim2.new(0.5, -130, 0, -40), TextTransparency = 1, BackgroundTransparency = 1}):Play()
        task.wait(0.4) l:Destroy()
    end)
end

-- ================= ESP =================
local ESP = {Opah = {}, Key = {}, Door = {}}
local state = {Opah = false, Key = false, Door = false}
local colors = {Opah = Color3.fromRGB(255, 50, 50), Key = Color3.fromRGB(255, 220, 60), Door = Color3.fromRGB(70, 200, 255)}

local function addESP(cat, obj, label)
    if ESP[cat][obj] then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = colors[cat] hl.OutlineColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.5
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = obj hl.Parent = ESPFolder

    local adornee = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)) or obj
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 120, 0, 30) bb.AlwaysOnTop = true
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.Adornee = adornee bb.Parent = ESPFolder
    local t = Instance.new("TextLabel", bb)
    t.Size = UDim2.new(1, 0, 1, 0) t.BackgroundTransparency = 1
    t.TextColor3 = colors[cat] t.TextStrokeTransparency = 0
    t.Font = Enum.Font.GothamBold t.TextSize = 14 t.Text = label
    ESP[cat][obj] = {hl = hl, bb = bb, t = t, label = label}
end
local function clearESP(cat)
    for _, e in pairs(ESP[cat]) do e.hl:Destroy() e.bb:Destroy() end
    ESP[cat] = {}
end

local function scan(cat)
    local list
    if cat == "Opah" then list = findAll(CFG.OpahWords, {"Model"})
    elseif cat == "Key" then list = findAll(CFG.KeyWords, {"Model", "BasePart", "Tool"})
    else list = findAll(CFG.DoorWords, {"Model", "BasePart"}) end
    for _, o in ipairs(list) do
        if cat == "Opah" and o == char() then continue end
        addESP(cat, o, cat == "Opah" and "OPAH" or (cat == "Key" and "KUNCI: " .. o.Name or "PINTU: " .. o.Name))
    end
end

task.spawn(function()
    while Gui.Parent do
        for cat, on in pairs(state) do
            if on then
                scan(cat)
                for obj, e in pairs(ESP[cat]) do
                    if not obj.Parent then
                        e.hl:Destroy() e.bb:Destroy() ESP[cat][obj] = nil
                    end
                end
            end
        end
        task.wait(1)
    end
end)
RunService.RenderStepped:Connect(function()
    local r = hrp(); if not r then return end
    for cat, tbl in pairs(ESP) do
        for obj, e in pairs(tbl) do
            local p = getPos(obj)
            if p then e.t.Text = e.label .. "\n[" .. math.floor((p - r.Position).Magnitude) .. "m]" end
        end
    end
end)

-- ================= INTERAKSI =================
local function interact(obj)
    local done = false
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ProximityPrompt") and fireproximityprompt then
            d.HoldDuration = 0
            fireproximityprompt(d) done = true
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

-- ================= AUTO JALAN (speed 20) =================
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
local function stopWalk() walkToken += 1 end

local busy = false
local function autoKey()
    if busy then return end busy = true
    task.spawn(function()
        local key = nearest(findAll(CFG.KeyWords, {"Model", "BasePart", "Tool"}))
        if not key then notify("Kunci tidak ditemukan") busy = false return end
        notify("Menuju kunci...")
        local kp = getPos(key)
        walkTo(kp)
        interact(key)
        task.wait(0.6)
        local door = nearest(findAll(CFG.DoorWords, {"Model", "BasePart"}))
        if not door then notify("Pintu tidak ditemukan") busy = false return end
        notify("Menuju pintu...")
        local dp = getPos(door)
        local r = hrp()
        local dir = (r.Position - dp) * Vector3.new(1, 0, 1)
        local front = dp + (dir.Magnitude > 0 and dir.Unit or Vector3.new(0, 0, 1)) * 4
        walkTo(front)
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
        local dp = getPos(door)
        local r = hrp()
        local dir = (r.Position - dp) * Vector3.new(1, 0, 1)
        walkTo(dp + (dir.Magnitude > 0 and dir.Unit or Vector3.new(0, 0, 1)) * 4)
    end)
end

-- ================= GOD MODE =================
local god = false
local function ghostify(m)
    for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("BasePart") then
            d.CanCollide = false d.CanTouch = false d.CanQuery = false
            d.LocalTransparencyModifier = 1
        elseif d:IsA("TouchTransmitter") then d:Destroy()
        elseif d:IsA("BillboardGui") or d:IsA("Highlight") then
            if not d:IsDescendantOf(ESPFolder) then d.Enabled = false end
        end
    end
end
RunService.Stepped:Connect(function()
    if god then
        for _, m in ipairs(findAll(CFG.OpahWords, {"Model"})) do ghostify(m) end
        local h = hum()
        if h then h.Health = h.MaxHealth end
    end
end)

-- ================= NOCLIP / SPEED / FULLBRIGHT / AFK =================
local noclip, speedOn, speedVal = false, false, 20
RunService.Stepped:Connect(function()
    if noclip and char() then
        for _, p in ipairs(char():GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    if speedOn and hum() and not busy then hum().WalkSpeed = speedVal end
end)
local oldL = {Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows, Lighting.Ambient}
local function fullbright(on)
    if on then
        Lighting.Brightness = 2 Lighting.ClockTime = 14 Lighting.FogEnd = 1e9
        Lighting.GlobalShadows = false Lighting.Ambient = Color3.new(1, 1, 1)
    else
        Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows, Lighting.Ambient = unpack(oldL)
    end
end
LP.Idled:Connect(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end)

-- ================= KODE PINTU =================
local function scanCodes()
    local found, seen = {}, {}
    local function add(src, val)
        local line = src .. " = " .. tostring(val)
        if not seen[line] then seen[line] = true table.insert(found, line) end
    end
    for _, d in ipairs(game:GetDescendants()) do
        pcall(function()
            if (d:IsA("StringValue") or d:IsA("IntValue") or d:IsA("NumberValue")) and matches(d.Name, CFG.CodeWords) then
                add(d:GetFullName():gsub("^game%.", ""), d.Value)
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

-- ================= BUILD UI =================
local function build()
    -- tombol bulat R
    local btn = Instance.new("TextButton", Gui)
    btn.Size = UDim2.new(0, 52, 0, 52)
    btn.Position = UDim2.new(0, 14, 0.4, 0)
    btn.Text = "R" btn.Font = Enum.Font.GothamBlack btn.TextSize = 26
    btn.TextColor3 = Color3.new(1, 1, 1) btn.BackgroundColor3 = C.acc
    btn.AutoButtonColor = false
    corner(btn, 26) grad(btn)
    local st = Instance.new("UIStroke", btn) st.Color = Color3.new(1, 1, 1) st.Thickness = 2

    -- frame utama
    local main = Instance.new("Frame", Gui)
    main.Size = UDim2.new(0, 300, 0, 360)
    main.Position = UDim2.new(0.5, -150, 0.5, -180)
    main.BackgroundColor3 = C.bg
    main.Visible = false
    corner(main, 16)
    local ms = Instance.new("UIStroke", main) ms.Color = C.acc ms.Thickness = 2

    local top = Instance.new("Frame", main)
    top.Size = UDim2.new(1, 0, 0, 46) top.BackgroundColor3 = Color3.new(1, 1, 1)
    corner(top, 16) grad(top)
    local title = Instance.new("TextLabel", top)
    title.Size = UDim2.new(1, -50, 1, 0) title.Position = UDim2.new(0, 14, 0, 0)
    title.BackgroundTransparency = 1 title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.GothamBlack title.TextSize = 15 title.TextColor3 = Color3.new(1, 1, 1)
    title.Text = "RanssHub - Malam Bersama Opah"
    local close = Instance.new("TextButton", top)
    close.Size = UDim2.new(0, 30, 0, 30) close.Position = UDim2.new(1, -38, 0, 8)
    close.Text = "X" close.Font = Enum.Font.GothamBold close.TextSize = 14
    close.TextColor3 = Color3.new(1, 1, 1) close.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    close.BackgroundTransparency = 0.6 corner(close, 15)

    local list = Instance.new("ScrollingFrame", main)
    list.Size = UDim2.new(1, -16, 1, -58) list.Position = UDim2.new(0, 8, 0, 52)
    list.BackgroundTransparency = 1 list.BorderSizePixel = 0
    list.ScrollBarThickness = 3 list.ScrollBarImageColor3 = C.acc
    list.CanvasSize = UDim2.new() list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    local ll = Instance.new("UIListLayout", list) ll.Padding = UDim.new(0, 6)

    local function section(txt)
        local l = Instance.new("TextLabel", list)
        l.Size = UDim2.new(1, 0, 0, 20) l.BackgroundTransparency = 1
        l.Font = Enum.Font.GothamBold l.TextSize = 12 l.TextColor3 = C.acc2
        l.TextXAlignment = Enum.TextXAlignment.Left l.Text = "  " .. string.upper(txt)
    end
    local function toggle(txt, cb)
        local b = Instance.new("TextButton", list)
        b.Size = UDim2.new(1, 0, 0, 36) b.BackgroundColor3 = C.panel
        b.Font = Enum.Font.GothamMedium b.TextSize = 14 b.TextColor3 = C.text
        b.TextXAlignment = Enum.TextXAlignment.Left b.Text = "   " .. txt
        b.AutoButtonColor = false corner(b, 10)
        local pill = Instance.new("Frame", b)
        pill.Size = UDim2.new(0, 40, 0, 20) pill.Position = UDim2.new(1, -50, 0.5, -10)
        pill.BackgroundColor3 = C.off corner(pill, 10)
        local knob = Instance.new("Frame", pill)
        knob.Size = UDim2.new(0, 16, 0, 16) knob.Position = UDim2.new(0, 2, 0.5, -8)
        knob.BackgroundColor3 = Color3.new(1, 1, 1) corner(knob, 8)
        local on = false
        b.MouseButton1Click:Connect(function()
            on = not on
            TweenService:Create(pill, TweenInfo.new(0.2), {BackgroundColor3 = on and C.acc or C.off}):Play()
            TweenService:Create(knob, TweenInfo.new(0.2), {Position = on and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)}):Play()
            cb(on)
        end)
    end
    local function action(txt, cb)
        local b = Instance.new("TextButton", list)
        b.Size = UDim2.new(1, 0, 0, 36) b.BackgroundColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.GothamBold b.TextSize = 14 b.TextColor3 = Color3.new(1, 1, 1)
        b.Text = txt corner(b, 10) grad(b)
        b.MouseButton1Click:Connect(cb)
    end

    section("ESP")
    toggle("ESP Opah", function(v) state.Opah = v if not v then clearESP("Opah") end end)
    toggle("ESP Key (semua kunci)", function(v) state.Key = v if not v then clearESP("Key") end end)
    toggle("ESP Pintu", function(v) state.Door = v if not v then clearESP("Door") end end)

    section("Kode Pintu")
    local box = Instance.new("TextBox", list)
    box.Size = UDim2.new(1, 0, 0, 80) box.BackgroundColor3 = C.panel
    box.TextColor3 = C.text box.Font = Enum.Font.Code box.TextSize = 12
    box.TextWrapped = true box.ClearTextOnFocus = false box.TextEditable = false
    box.TextXAlignment = Enum.TextXAlignment.Left box.TextYAlignment = Enum.TextYAlignment.Top
    box.Text = "Tekan 'Cari Kode' dulu" corner(box, 10)
    local lastCodes = ""
    action("Cari Kode Pintu", function()
        local c = scanCodes()
        lastCodes = #c > 0 and table.concat(c, "\n") or "Kode tidak ditemukan"
        box.Text = lastCodes
    end)
    action("Salin Kode", function()
        if setclipboard then setclipboard(lastCodes) notify("Kode disalin!") else notify("Executor tidak support salin") end
    end)

    section("Auto")
    action("Mode Ambil Kunci (Auto)", autoKey)
    action("Auto Jalan ke Pintu", autoDoor)
    action("Stop Jalan", function() stopWalk() busy = false notify("Dihentikan") end)

    section("Player")
    toggle("God Mode (Opah tak terlihat & tak tembus)", function(v) god = v notify(v and "God Mode ON" or "God Mode OFF") end)
    toggle("Noclip", function(v) noclip = v end)
    toggle("Speed 20", function(v) speedOn = v if not v and hum() then hum().WalkSpeed = 16 end end)
    toggle("Fullbright", fullbright)

    -- buka/tutup
    local function setOpen(v)
        if v then
            main.Visible = true main.Size = UDim2.new(0, 0, 0, 0)
            main.Position = UDim2.new(0.5, 0, 0.5, 0)
            TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
                Size = UDim2.new(0, 300, 0, 360), Position = UDim2.new(0.5, -150, 0.5, -180)}):Play()
        else main.Visible = false end
    end
    btn.MouseButton1Click:Connect(function() setOpen(not main.Visible) end)
    close.MouseButton1Click:Connect(function() setOpen(false) end)

    -- drag
    local function drag(obj, target)
        local dragging, start, sp
        obj.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging, start, sp = true, i.Position, target.Position
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - start
                target.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)
    end
    drag(btn, btn) drag(top, main)
end

-- ================= LOADING SCREEN =================
local ls = Instance.new("Frame", Gui)
ls.Size = UDim2.new(1, 0, 1, 0) ls.BackgroundColor3 = C.bg ls.ZIndex = 50
local lt = Instance.new("TextLabel", ls)
lt.Size = UDim2.new(1, 0, 0, 50) lt.Position = UDim2.new(0, 0, 0.4, 0)
lt.BackgroundTransparency = 1 lt.Font = Enum.Font.GothamBlack lt.TextSize = 36
lt.TextColor3 = Color3.new(1, 1, 1) lt.Text = "RanssHub" lt.ZIndex = 51
grad(lt)
local ls2 = Instance.new("TextLabel", ls)
ls2.Size = UDim2.new(1, 0, 0, 24) ls2.Position = UDim2.new(0, 0, 0.4, 52)
ls2.BackgroundTransparency = 1 ls2.Font = Enum.Font.GothamMedium ls2.TextSize = 16
ls2.TextColor3 = C.text ls2.Text = "Malam Bersama Opah" ls2.ZIndex = 51
local barBg = Instance.new("Frame", ls)
barBg.Size = UDim2.new(0.5, 0, 0, 10) barBg.Position = UDim2.new(0.25, 0, 0.4, 100)
barBg.BackgroundColor3 = C.panel barBg.ZIndex = 51 corner(barBg, 5)
local bar = Instance.new("Frame", barBg)
bar.Size = UDim2.new(0, 0, 1, 0) bar.BackgroundColor3 = Color3.new(1, 1, 1) bar.ZIndex = 52
corner(bar, 5) grad(bar)
local status = Instance.new("TextLabel", ls)
status.Size = UDim2.new(1, 0, 0, 20) status.Position = UDim2.new(0, 0, 0.4, 118)
status.BackgroundTransparency = 1 status.Font = Enum.Font.Gotham status.TextSize = 13
status.TextColor3 = Color3.fromRGB(170, 165, 210) status.ZIndex = 51

task.spawn(function()
    local steps = {"Memuat ESP...", "Memuat sistem kunci...", "Memuat God Mode...", "Menyiapkan UI...", "Selesai!"}
    for i, s in ipairs(steps) do
        status.Text = s
        TweenService:Create(bar, TweenInfo.new(0.45), {Size = UDim2.new(i / #steps, 0, 1, 0)}):Play()
        task.wait(0.5)
    end
    build()
    for _, o in ipairs(ls:GetDescendants()) do
        if o:IsA("TextLabel") then TweenService:Create(o, TweenInfo.new(0.4), {TextTransparency = 1}):Play() end
    end
    TweenService:Create(ls, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
    task.wait(0.45) ls:Destroy()
    notify("RanssHub dimuat - tekan tombol R")
end)
