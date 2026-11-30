--[[
    RanssHub - Ranss Saver
    Simpan game ke .rbxl / .rbxm / Studio Lite -> otomatis ke folder "Ranss"
    Pakai hanya untuk game milikmu sendiri atau yang kamu punya izin.
]]

local CFG = {
    Folder  = "Ranss",
    Timeout = 30,   -- detik batas decompile per script
}

-- ======================= SERVICES =======================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local MarketplaceService = game:GetService("MarketplaceService")

pcall(function()
    local old = (gethui and gethui() or CoreGui):FindFirstChild("RanssSaver")
    if old then old:Destroy() end
end)

local Gui = Instance.new("ScreenGui")
Gui.Name = "RanssSaver"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999
Gui.Parent = (gethui and gethui()) or CoreGui

-- ======================= UI HELPERS =======================
local C = {
    bg = Color3.fromRGB(14, 22, 42), panel = Color3.fromRGB(26, 38, 66), off = Color3.fromRGB(52, 68, 104),
    acc = Color3.fromRGB(50, 130, 255), acc2 = Color3.fromRGB(0, 210, 230),
    text = Color3.fromRGB(240, 246, 255), sub = Color3.fromRGB(160, 176, 210),
    ok = Color3.fromRGB(90, 230, 150), warn = Color3.fromRGB(255, 200, 80), bad = Color3.fromRGB(255, 100, 110),
}
local function new(class, parent, props)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function corner(o, r) return new("UICorner", o, {CornerRadius = UDim.new(0, r or 10)}) end
local function grad(o, rot) return new("UIGradient", o, {Color = ColorSequence.new(C.acc, C.acc2), Rotation = rot or 30}) end
local function screen()
    local s = Gui.AbsoluteSize
    if s.X <= 0 or s.Y <= 0 then s = workspace.CurrentCamera.ViewportSize end
    return s
end

local function mkText(parent, title, desc, inset, tc, dc)
    local f = new("Frame", parent, {LayoutOrder = 1, BackgroundTransparency = 1,
        Size = UDim2.new(1, -(inset or 0), 0, 0), AutomaticSize = Enum.AutomaticSize.Y})
    new("UIPadding", f, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 4)})
    new("UIListLayout", f, {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder})
    new("TextLabel", f, {LayoutOrder = 1, BackgroundTransparency = 1, Active = false, Size = UDim2.new(1, 0, 0, 16),
        Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, Text = title, TextColor3 = tc or C.text})
    new("TextLabel", f, {LayoutOrder = 2, BackgroundTransparency = 1, Active = false, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        Text = desc, TextColor3 = dc or C.sub})
    return f
end

-- ======================= SAVER LOGIC =======================
local opt = {decompile = true, rmChars = true, nils = false, target = "Workspace"}
local saving = false
local setStatus -- diisi saat build UI
local refreshList

local function ensureFolder()
    pcall(function()
        if makefolder and isfolder and not isfolder(CFG.Folder) then makefolder(CFG.Folder) end
    end)
end

local function safeName()
    local n = "Game"
    pcall(function() n = MarketplaceService:GetProductInfo(game.PlaceId).Name end)
    n = tostring(n):gsub("[^%w]+", "_"):sub(1, 30)
    if n == "" or n == "_" then n = "Game" end
    return n
end
local function fileBase(kind)
    return CFG.Folder .. "/" .. safeName() .. "_" .. kind .. "_" .. os.date("%Y%m%d_%H%M%S")
end

local ussi
local function loadUSSI()
    if ussi then return ussi end
    local ok, fn = pcall(function()
        local src = game:HttpGet("https://raw.githubusercontent.com/luau/SynSaveInstance/main/saveinstance.luau", true)
        return loadstring(src, "saveinstance")()
    end)
    if ok and type(fn) == "function" then ussi = fn end
    return ussi
end
local function getSaver()
    if type(saveinstance) == "function" then return saveinstance end
    if syn and type(syn.saveinstance) == "function" then return syn.saveinstance end
    return loadUSSI()
end

local function makeOpts(kind, name)
    local o = {
        FileName = name, FilePath = name,
        Decompile = opt.decompile, noscripts = not opt.decompile,
        DecompileTimeout = CFG.Timeout,
        Binary = true, ShowStatus = true, ShutdownWhenDone = false,
        SavePlayers = false, RemovePlayerCharacters = opt.rmChars,
        NilInstances = opt.nils, ReadMe = false,
    }
    if kind == "rbxl" then
        o.mode = "full"
    elseif kind == "lite" then
        o.mode = "optimized"
    else -- rbxm
        o.mode = "invalid"
        o.IsModel = true
        o.ExtraInstances = {game:GetService(opt.target)}
    end
    return o
end

local function snapshot()
    local t = {}
    for _, folder in ipairs({"", CFG.Folder}) do
        local ok, list = pcall(function() return listfiles(folder) end)
        if ok and type(list) == "table" then
            for _, p in ipairs(list) do t[p] = true end
        end
    end
    return t
end
local function isRbx(p) return string.lower(p):match("%.rbx[lm]x?$") ~= nil end
local function inRanss(p) return p:match("^" .. CFG.Folder .. "[/\\]") ~= nil or p:match("[/\\]" .. CFG.Folder .. "[/\\]") ~= nil end
local function baseName(p) return (p:gsub("^.*[/\\]", "")) end

-- cek hasil & pindahkan ke folder Ranss kalau nyasar
local function finalize(before)
    local found, moved = {}, {}
    for p in pairs(snapshot()) do
        if not before[p] and isRbx(p) then table.insert(found, p) end
    end
    for _, p in ipairs(found) do
        if not inRanss(p) then
            local ok = pcall(function()
                local data = readfile(p)
                writefile(CFG.Folder .. "/" .. baseName(p), data)
                delfile(p)
            end)
            if ok then table.insert(moved, baseName(p)) end
        end
    end
    if #found == 0 then
        return "Proses selesai, tapi file belum terdeteksi di folder " .. CFG.Folder ..
            ".\nCek folder Workspace executor kamu (file bisa tersimpan di sana).", C.warn
    end
    local names = {}
    for _, p in ipairs(found) do table.insert(names, baseName(p)) end
    local msg = "Berhasil disimpan ke folder " .. CFG.Folder .. ":\n" .. table.concat(names, "\n")
    if #moved > 0 then msg = msg .. "\n(Dipindahkan otomatis ke " .. CFG.Folder .. ")" end
    return msg, C.ok
end

local function doSave(kind)
    if saving then setStatus("Masih menyimpan, tunggu sampai selesai...", C.warn) return end
    saving = true
    task.spawn(function()
        local t0, running = tick(), true
        local resultMsg, resultCol
        task.spawn(function()
            while running do
                setStatus(("Menyimpan (%s)... %d dtk\nJangan tutup game, bisa lag sebentar."):format(kind, tick() - t0), C.acc2)
                task.wait(1)
            end
        end)
        local ok, err = pcall(function()
            ensureFolder()
            local before = snapshot()
            local opts = makeOpts(kind, fileBase(kind))
            local saver = getSaver()
            if not saver then error("Executor tidak mendukung saveinstance dan unduhan saver gagal") end
            local ok1, e1 = pcall(saver, opts)
            if not ok1 then
                local u = loadUSSI()
                if u and u ~= saver then
                    local ok2, e2 = pcall(u, opts)
                    if not ok2 then error(e2) end
                else
                    error(e1)
                end
            end
            task.wait(1)
            resultMsg, resultCol = finalize(before)
        end)
        running = false
        saving = false
        if ok then
            setStatus(resultMsg, resultCol)
        else
            setStatus("Gagal: " .. tostring(err):sub(1, 150) .. "\nCoba matikan 'Decompile Script' atau pilih mode lain.", C.bad)
        end
        pcall(refreshList)
    end)
end

-- ======================= BUILD UI =======================
local s = screen()
local W = math.min(330, s.X - 24)
local H = math.min(400, s.Y - 90)

-- tombol R: kanan atas, tidak bisa digeser
local btn = new("TextButton", Gui, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14),
    Size = UDim2.fromOffset(48, 48), Text = "R", Font = Enum.Font.GothamBlack, TextSize = 24,
    TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(1, 1, 1), AutoButtonColor = false})
corner(btn, 24) grad(btn, 45)
new("UIStroke", btn, {Color = Color3.new(1, 1, 1), Thickness = 2})

local main = new("Frame", Gui, {Size = UDim2.fromOffset(W, H),
    Position = UDim2.fromOffset((s.X - W) / 2, (s.Y - H) / 2), BackgroundColor3 = C.bg})
corner(main, 16)
new("UIStroke", main, {Color = C.acc, Thickness = 2})
local sc = new("UIScale", main)

local top = new("Frame", main, {Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(1, -12, 0, 40), BackgroundColor3 = Color3.new(1, 1, 1)})
corner(top, 12) grad(top, 20)
new("TextLabel", top, {Size = UDim2.new(1, -50, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBlack, TextSize = 14,
    TextColor3 = Color3.new(1, 1, 1), Text = "RanssHub - Ranss Saver"})
local close = new("TextButton", top, {Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -34, 0, 6), Text = "X",
    Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55})
corner(close, 14)

local page = new("ScrollingFrame", main, {Position = UDim2.new(0, 8, 0, 54), Size = UDim2.new(1, -16, 1, -62),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.acc,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y})
new("UIListLayout", page, {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
new("UIPadding", page, {PaddingRight = UDim.new(0, 5), PaddingBottom = UDim.new(0, 8)})

local ord = 0
local function nextOrder() ord += 1 return ord end
local function section(txt)
    new("TextLabel", page, {LayoutOrder = nextOrder(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20),
        Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        Text = "  " .. string.upper(txt), TextColor3 = C.acc2})
end
local function action(title, desc, cb)
    local row = new("TextButton", page, {Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(),
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.new(1, 1, 1)})
    corner(row, 10) grad(row, 20)
    mkText(row, title, desc, 0, Color3.new(1, 1, 1), Color3.fromRGB(225, 240, 255))
    row.MouseButton1Click:Connect(cb)
end
local function toggle(title, desc, default, cb)
    local row = new("TextButton", page, {Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(),
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.panel})
    corner(row, 10)
    mkText(row, title, desc, 58)
    local pill = new("Frame", row, {Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -50, 0, 10)})
    corner(pill, 10)
    local knob = new("Frame", pill, {Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1)})
    corner(knob, 8)
    local on = default
    local function refresh()
        pill.BackgroundColor3 = on and C.acc or C.off
        knob.Position = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
    end
    refresh()
    row.MouseButton1Click:Connect(function() on = not on refresh() cb(on) end)
end

-- info
local info = new("TextLabel", page, {LayoutOrder = nextOrder(), BackgroundColor3 = C.panel, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
    TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Hasil masuk otomatis ke folder '" .. CFG.Folder .. "'.\nHanya bagian yang terlihat client yang bisa disimpan (Script server & ServerStorage tidak ikut)."})
corner(info, 10)
new("UIPadding", info, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)})

section("Persiapan")
action("Cek & Pasang Saver", "Cek fitur Delta kamu, lalu pasang saver universal otomatis kalau Delta tidak punya saveinstance.", function()
    task.spawn(function()
        local checks = {
            {"saveinstance", type(saveinstance) == "function"},
            {"decompile", type(decompile) == "function"},
            {"writefile", type(writefile) == "function"},
            {"readfile", type(readfile) == "function"},
            {"listfiles", type(listfiles) == "function"},
            {"makefolder", type(makefolder) == "function"},
            {"getnilinstances", type(getnilinstances) == "function"},
            {"gethiddenproperty", type(gethiddenproperty) == "function"},
        }
        local lines = {}
        for _, c in ipairs(checks) do table.insert(lines, (c[2] and "[OK] " or "[TIDAK ADA] ") .. c[1]) end
        setStatus("Memasang saver universal...\n" .. table.concat(lines, "\n"), C.acc2)
        local native = type(saveinstance) == "function" or (syn and type(syn.saveinstance) == "function")
        local u = loadUSSI()
        local msg = table.concat(lines, "\n") .. "\n\n"
        if native then
            msg = msg .. "saveinstance bawaan Delta tersedia."
            if u then msg = msg .. "\nSaver universal juga terpasang sebagai cadangan." end
            setStatus(msg, C.ok)
        elseif u then
            msg = msg .. "Delta tidak punya saveinstance, tapi saver universal BERHASIL dipasang. Silakan tekan Simpan."
            setStatus(msg, C.ok)
        else
            msg = msg .. "Saver universal gagal diunduh. Cek internet / Delta belum mengizinkan HttpGet, lalu coba lagi."
            setStatus(msg, C.bad)
        end
    end)
end)

section("Simpan")
action("Simpan .rbxl (Game Penuh)", "Semua isi game: script, model, folder, terrain, dll.", function() doSave("rbxl") end)
action("Simpan .rbxm (Model)", "Simpan target di bawah sebagai model.", function() doSave("rbxm") end)
action("Save ke Studio Lite (Ringan)", "File .rbxl lebih ringan, cocok dibuka di Studio Lite.", function() doSave("lite") end)

section("Target .rbxm")
do
    local targets = {"Workspace", "ReplicatedStorage", "StarterGui", "StarterPack", "StarterPlayer", "Lighting", "ReplicatedFirst"}
    local f = new("Frame", page, {LayoutOrder = nextOrder(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y})
    new("UIGridLayout", f, {CellSize = UDim2.new(0.5, -3, 0, 32), CellPadding = UDim2.new(0, 6, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
    local btns = {}
    local function refresh()
        for n, b in pairs(btns) do b.BackgroundColor3 = (opt.target == n) and C.acc or C.off end
    end
    for i, n in ipairs(targets) do
        local b = new("TextButton", f, {LayoutOrder = i, Text = n, Font = Enum.Font.GothamBold, TextSize = 12,
            TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false})
        corner(b, 8)
        btns[n] = b
        b.MouseButton1Click:Connect(function() opt.target = n refresh() end)
    end
    refresh()
end

section("Opsi")
toggle("Decompile Script", "ON = isi script ikut tersimpan. OFF = lebih cepat & aman dari error.", true, function(v) opt.decompile = v end)
toggle("Hapus Karakter Pemain", "Karakter pemain tidak ikut tersimpan.", true, function(v) opt.rmChars = v end)
toggle("Simpan Nil Instances", "Objek di luar game tree ikut disimpan (file lebih besar).", false, function(v) opt.nils = v end)

section("Status")
local statusBox = new("TextLabel", page, {LayoutOrder = nextOrder(), BackgroundColor3 = C.panel, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true,
    TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "Siap. Pilih tombol Simpan di atas."})
corner(statusBox, 10)
new("UIPadding", statusBox, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)})
setStatus = function(text, col)
    statusBox.Text = text
    statusBox.TextColor3 = col or C.text
end

section("File di folder " .. CFG.Folder)
local listBox = new("Frame", page, {LayoutOrder = nextOrder(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y})
new("UIListLayout", listBox, {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.Name})

refreshList = function()
    for _, c in ipairs(listBox:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    local function msg(t)
        new("TextLabel", listBox, {Name = "z", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), Font = Enum.Font.Gotham,
            TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "  " .. t})
    end
    local ok, files = pcall(function() return listfiles(CFG.Folder) end)
    if not ok or type(files) ~= "table" then msg("Executor tidak mendukung listfiles / folder belum ada") return end
    local rows = {}
    for _, p in ipairs(files) do if isRbx(p) then table.insert(rows, p) end end
    table.sort(rows, function(a, b) return a > b end)
    if #rows == 0 then msg("Belum ada file .rbxl / .rbxm") return end
    for i, p in ipairs(rows) do
        if i > 25 then break end
        local r = new("Frame", listBox, {Name = string.format("f%03d", i), Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.panel})
        corner(r, 8)
        new("TextLabel", r, {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -76, 1, 0),
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, Text = baseName(p)})
        local cp = new("TextButton", r, {Position = UDim2.new(1, -62, 0.5, -12), Size = UDim2.fromOffset(54, 24), Text = "Salin",
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = C.acc})
        corner(cp, 6)
        cp.MouseButton1Click:Connect(function()
            if setclipboard then setclipboard(p) setStatus("Path disalin: " .. p, C.ok) else setStatus("Executor tidak support salin", C.warn) end
        end)
    end
end
action("Refresh Daftar File", "Muat ulang isi folder " .. CFG.Folder .. ".", function() refreshList() end)
refreshList()

-- ======================= BUKA/TUTUP & DRAG =======================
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
UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dStart
        local x, y = clampPos(dPos.X.Offset + d.X, dPos.Y.Offset + d.Y)
        main.Position = UDim2.fromOffset(x, y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)
Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    local x, y = clampPos(main.Position.X.Offset, main.Position.Y.Offset)
    main.Position = UDim2.fromOffset(x, y)
end)

ensureFolder()
if not getSaver then end
setStatus("Siap. Folder: " .. CFG.Folder .. "\nPilih tombol Simpan di atas.", C.text)
