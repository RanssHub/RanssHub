--[[
    RanssHub - Ranss Importer v2
    Import .rbxlx / .rbxmx (XML)  -> dibaca sendiri, tanpa GetObjects, service tidak di-parent (anti error Lighting)
    Import .rbxl  / .rbxm (binary) -> lewat GetObjects (tergantung executor)
    Script  : jadi Script/LocalScript/ModuleScript (dimatikan) + StringValue "ScriptSource" + file .lua di Ranss/Scripts
    Taruh file di folder:  Ranss  atau  Ranss/BuatanMuRbxmRbxl

    Tambahan v2:
    - Peringatan jelas kalau hasil import 0 objek (tidak lagi diam-diam "Selesai")
    - Struktur folder nested di Workspace dipertahankan apa adanya (tidak diratakan)
    - Tab: Import / Toolbox / Plugin / Animasi
    - Toolbox: cari model di Creator Store, muat lebih banyak (load more), Insert, Salin ID
    - Plugin: tempel ID plugin, jalankan scriptnya di game (sebatas yang bisa jalan di luar Studio)
    - Animasi: perekam pose sederhana (bukan Animation Editor resmi Roblox)

    CATATAN JUJUR:
    - Tidak ada fitur untuk membuat model berbayar jadi gratis. Itu melewati sistem pembayaran
      Roblox dan mengambil karya berbayar tanpa membayar penciptanya, jadi sengaja tidak dibuat.
    - Plugin Studio banyak yang memakai API khusus Studio (misalnya ChangeHistoryService edit-time),
      sehingga tidak semua plugin bisa berjalan penuh lewat executor di dalam game.
]]

local CFG = {
    Folders = {"Ranss", "Ranss/BuatanMuRbxmRbxl"},
    Out = "Ranss",
    MaxScripts = 2000,
    MaxSourceLen = 190000,
    SourceTimeBudget = 45,
}

-- ======================= SERVICES =======================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

pcall(function()
    local old = (gethui and gethui() or CoreGui):FindFirstChild("RanssImporter")
    if old then old:Destroy() end
end)

local Gui = Instance.new("ScreenGui")
Gui.Name = "RanssImporter"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999
Gui.Parent = (gethui and gethui()) or CoreGui

-- ======================= UI HELPERS =======================
local C = {
    bg = Color3.fromRGB(12, 18, 36), panel = Color3.fromRGB(24, 34, 60), item = Color3.fromRGB(34, 46, 78), off = Color3.fromRGB(52, 68, 104),
    acc = Color3.fromRGB(80, 110, 255), acc2 = Color3.fromRGB(0, 210, 230),
    text = Color3.fromRGB(240, 246, 255), sub = Color3.fromRGB(160, 176, 210),
    ok = Color3.fromRGB(90, 230, 150), warn = Color3.fromRGB(255, 200, 80), bad = Color3.fromRGB(255, 100, 110),
}
local RB = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 110)), ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 190, 0)),
    ColorSequenceKeypoint.new(0.4, Color3.fromRGB(60, 230, 120)), ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 200, 255)),
    ColorSequenceKeypoint.new(0.8, Color3.fromRGB(150, 90, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 110)),
})
local rainbows = {}
local function new(class, parent, props)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function corner(o, r) return new("UICorner", o, {CornerRadius = UDim.new(0, r or 10)}) end
local function grad(o, rot) return new("UIGradient", o, {Color = ColorSequence.new(C.acc, C.acc2), Rotation = rot or 30}) end
local function rainbow(o)
    local g = new("UIGradient", o, {Color = RB})
    rainbows[#rainbows + 1] = g
    return g
end
local hue = 0
game:GetService("RunService").RenderStepped:Connect(function(dt)
    hue = (hue + dt * 0.12) % 1
    for i = #rainbows, 1, -1 do
        local g = rainbows[i]
        if g.Parent then g.Rotation = (g.Rotation + dt * 60) % 360 else table.remove(rainbows, i) end
    end
end)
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
    if desc and desc ~= "" then
        new("TextLabel", f, {LayoutOrder = 2, BackgroundTransparency = 1, Active = false, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
            Text = desc, TextColor3 = dc or C.sub})
    end
    return f
end
local function copyText(t)
    local f = setclipboard or toclipboard
    if f then return (pcall(f, t)) end
    return false
end

-- ======================= FILE UTIL =======================
local function norm(p) return (tostring(p):gsub("\\", "/")) end
local function baseName(p) return (norm(p):gsub("^.*/", "")) end
local function isRbx(p) return string.lower(p):match("%.rbx[lm]x?$") ~= nil end
local function safeSeg(s)
    s = tostring(s):gsub("[^%w%-_%. ]", "_"):gsub("^%s+", ""):gsub("%s+$", "")
    if s == "" or s == "." or s == ".." then s = "_" end
    return s:sub(1, 60)
end
local function ensureDir(path)
    if not (makefolder and isfolder) then return end
    local acc = ""
    for seg in norm(path):gmatch("[^/]+") do
        acc = (acc == "") and seg or (acc .. "/" .. seg)
        pcall(function() if not isfolder(acc) then makefolder(acc) end end)
    end
end

local function listImportFiles()
    local res, seen = {}, {}
    for _, folder in ipairs(CFG.Folders) do
        local ok, files = pcall(function() return listfiles(folder) end)
        if ok and type(files) == "table" then
            for _, p in ipairs(files) do
                p = norm(p)
                if isRbx(p) and not seen[p] then seen[p] = true table.insert(res, p) end
            end
        end
    end
    table.sort(res, function(a, b) return baseName(a):lower() < baseName(b):lower() end)
    return res
end

-- ======================= XML PARSER =======================
local function decode(s)
    return (s:gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&quot;", '"'):gsub("&apos;", "'"):gsub("&amp;", "&"))
end
local function readCdata(text, from)
    local parts, p = {}, from
    while text:sub(p, p + 8) == "<![CDATA[" do
        local e = text:find("]]>", p + 9, true)
        if not e then break end
        parts[#parts + 1] = text:sub(p + 9, e - 1)
        p = e + 3
    end
    return table.concat(parts), p
end
local function parseXml(text, onProgress)
    local len = #text
    local pos = text:find("<Item ", 1, true)
    local roots, stack, cur = {}, {}, nil
    local inProps, count = false, 0
    while pos do
        local lt = text:find("<", pos, true)
        if not lt then break end
        local gt = text:find(">", lt, true)
        if not gt then break end
        local head = text:sub(lt + 1, gt - 1)
        if head:sub(1, 1) == "/" then
            local tag = head:sub(2)
            if tag == "Item" then
                table.remove(stack)
                cur = stack[#stack]
            elseif tag == "Properties" then
                inProps = false
            end
            pos = gt + 1
        elseif head:sub(1, 5) == "Item " then
            local node = {class = head:match('class="([^"]*)"') or "Folder", props = {}, children = {}}
            if cur then table.insert(cur.children, node) else table.insert(roots, node) end
            table.insert(stack, node)
            cur = node
            count += 1
            pos = gt + 1
            if count % 800 == 0 then
                if onProgress then onProgress(lt / len, count) end
                task.wait()
            end
        elseif head == "Properties" then
            inProps = true
            pos = gt + 1
        elseif inProps and cur then
            local tag = head:match("^([%w_]+)")
            local name = head:match('name="([^"]*)"')
            if head:sub(-1) == "/" or not tag then
                if tag and name then cur.props[name] = {t = tag, v = ""} end
                pos = gt + 1
            else
                local content, closeStart, isC
                if text:sub(gt + 1, gt + 9) == "<![CDATA[" then
                    local c, p2 = readCdata(text, gt + 1)
                    content, isC = c, true
                    closeStart = text:find("</" .. tag .. ">", p2, true)
                else
                    closeStart = text:find("</" .. tag .. ">", gt + 1, true)
                    if closeStart then content = text:sub(gt + 1, closeStart - 1) end
                end
                if closeStart then
                    if name then cur.props[name] = {t = tag, v = content or "", c = isC} end
                    pos = closeStart + #tag + 3
                else
                    pos = gt + 1
                end
            end
        else
            pos = gt + 1
        end
    end
    return roots, count
end

-- ======================= PROPERTY CONVERT =======================
local function child(v, tag)
    return tonumber(v:match("<" .. tag .. ">([^<]*)</" .. tag .. ">")) or 0
end
local function packed(n)
    return Color3.fromRGB(bit32.band(bit32.rshift(n, 16), 255), bit32.band(bit32.rshift(n, 8), 255), bit32.band(n, 255))
end
local function convert(p)
    local t, v = p.t, p.v
    if t == "string" or t == "ProtectedString" then
        return p.c and v or decode(v)
    elseif t == "bool" then return v == "true"
    elseif t == "int" or t == "int64" or t == "float" or t == "double" then return tonumber(v)
    elseif t == "token" then return tonumber(v), true
    elseif t == "Vector3" then return Vector3.new(child(v, "X"), child(v, "Y"), child(v, "Z"))
    elseif t == "Vector2" then return Vector2.new(child(v, "X"), child(v, "Y"))
    elseif t == "Color3uint8" then
        local n = tonumber(v) if n then return packed(n) end
    elseif t == "Color3" then
        local n = tonumber(v)
        if n then return packed(n) end
        return Color3.new(child(v, "R"), child(v, "G"), child(v, "B"))
    elseif t == "CoordinateFrame" or t == "CFrame" then
        return CFrame.new(child(v, "X"), child(v, "Y"), child(v, "Z"),
            child(v, "R00"), child(v, "R01"), child(v, "R02"),
            child(v, "R10"), child(v, "R11"), child(v, "R12"),
            child(v, "R20"), child(v, "R21"), child(v, "R22"))
    elseif t == "UDim2" then return UDim2.new(child(v, "XS"), child(v, "XO"), child(v, "YS"), child(v, "YO"))
    elseif t == "UDim" then return UDim.new(child(v, "S"), child(v, "O"))
    elseif t == "Content" then
        local u = v:match("<ur[li]>([^<]*)</ur[li]>") or v
        if u == "" or u == "null" or u:find("<", 1, true) then return nil end
        return decode(u)
    elseif t == "NumberRange" then
        local a, b = v:match("([%-%d%.eE]+)%s+([%-%d%.eE]+)")
        return NumberRange.new(tonumber(a) or 0, tonumber(b) or 0)
    end
    return nil
end
local function setProp(inst, name, value, isToken)
    local function try(n)
        return pcall(function()
            if isToken then
                local cur = inst[n]
                if typeof(cur) == "EnumItem" then
                    for _, it in ipairs(cur.EnumType:GetEnumItems()) do
                        if it.Value == value then inst[n] = it return end
                    end
                    return
                end
            end
            inst[n] = value
        end)
    end
    if not try(name) then
        local alt = name:sub(1, 1):upper() .. name:sub(2)
        if alt ~= name then try(alt) end
    end
end

local SKIP_PROP = {Name = true, Source = true, AttributesSerialize = true, Tags = true, SourceAssetId = true,
    UniqueId = true, ScriptGuid = true, HistoryId = true, Parent = true, Disabled = true, Enabled = true}
local SCRIPT_EXT = {Script = ".server.lua", LocalScript = ".client.lua", ModuleScript = ".lua"}

-- ======================= IMPORT CORE =======================
local SERVICE_CACHE = {}
local function isServiceClass(cls)
    if SERVICE_CACHE[cls] ~= nil then return SERVICE_CACHE[cls] end
    local ok = pcall(function() return game:GetService(cls) end)
    SERVICE_CACHE[cls] = ok
    return ok
end
local SKIP_SERVICES = {Players = true, CoreGui = true, CorePackages = true, Camera = true, Terrain = true}
local MERGE_CLASS = {StarterPlayerScripts = true, StarterCharacterScripts = true}
local LIGHT = {"Ambient", "Brightness", "ColorShift_Bottom", "ColorShift_Top", "EnvironmentDiffuseScale",
    "EnvironmentSpecularScale", "GlobalShadows", "OutdoorAmbient", "ShadowSoftness", "ClockTime",
    "GeographicLatitude", "ExposureCompensation", "FogColor", "FogEnd", "FogStart"}

local function yieldEvery(ctx, n)
    ctx.n = (ctx.n or 0) + 1
    if ctx.n % (n or 500) == 0 then task.wait() end
end
local function addSourceBackup(inst, src, ctx)
    ctx.scriptCount += 1
    if #src > CFG.MaxSourceLen then src = src:sub(1, CFG.MaxSourceLen) .. "\n-- (dipotong, lihat file .lua)" end
    pcall(function()
        local sv = Instance.new("StringValue")
        sv.Name = "ScriptSource"
        sv.Value = src
        sv.Parent = inst
    end)
end
local function disableScript(inst)
    pcall(function() inst.Enabled = false end)
    pcall(function() inst.Disabled = true end)
end

-- Catatan perbaikan v2: beberapa class (mis. Terrain, beberapa service) memang tidak bisa dibuat
-- lewat Instance.new. Sebelumnya kegagalan ini tidak selalu terlihat jelas oleh pemakai; sekarang
-- setiap class yang gagal dibuat dicatat di ctx.skipped dan ditampilkan di log + ringkasan akhir,
-- supaya "kenapa hasilnya kosong/kurang" jelas penyebabnya, bukan diam-diam.
local function build(node, path, ctx)
    local cls = node.class
    local ok, inst = pcall(Instance.new, cls)
    if not ok or not inst then
        ctx.skipped[cls] = (ctx.skipped[cls] or 0) + 1
        return nil
    end
    local nameP = node.props.Name
    local name = nameP and convert(nameP) or cls
    pcall(function() inst.Name = name end)
    for pname, p in pairs(node.props) do
        if not SKIP_PROP[pname] then
            if pname == "Color3uint8" then pname = "Color"
            else pname = pname:gsub("3uint8$", "3") end
            if pname == "BrickColor" and p.t == "int" then
                pcall(function() inst.BrickColor = BrickColor.new(tonumber(p.v) or 194) end)
            else
                local val, isTok = convert(p)
                if val ~= nil then setProp(inst, pname, val, isTok) end
            end
        end
    end
    local full = (path == "") and safeSeg(name) or (path .. "/" .. safeSeg(name))
    local ext = SCRIPT_EXT[cls]
    if ext then
        if ctx.opt.disable then
            disableScript(inst)
        else
            if node.props.Disabled and node.props.Disabled.v == "true" then disableScript(inst) end
        end
        local sp = node.props.Source
        local src = sp and (sp.c and sp.v or decode(sp.v)) or ""
        if ctx.opt.export and ctx.scriptCount < CFG.MaxScripts then
            table.insert(ctx.scripts, {path = full .. ext, source = src})
            addSourceBackup(inst, src, ctx)
        end
    end
    -- Struktur anak (termasuk Folder/Model bersarang di dalam Workspace) selalu dipertahankan
    -- apa adanya lewat parenting rekursif ini, tidak diratakan.
    for _, c in ipairs(node.children) do
        local ci = build(c, full, ctx)
        if ci then pcall(function() ci.Parent = inst end) end
    end
    ctx.built += 1
    if ctx.built % 200 == 0 then ctx.progress(0.35 + 0.45 * math.min(1, ctx.built / math.max(1, ctx.total)), "Membangun objek... " .. ctx.built .. "/" .. ctx.total) end
    yieldEvery(ctx, 400)
    return inst
end
local function placeholder(cls)
    local ph = Instance.new("Folder")
    ph.Name = cls
    ph:SetAttribute("RanssService", cls)
    return ph
end
local function buildRoot(node, ctx)
    if isServiceClass(node.class) then
        local ph = placeholder(node.class)
        if node.class == "Lighting" then ctx.lightProps = node.props end
        for _, c in ipairs(node.children) do
            local ci = build(c, node.class, ctx)
            if ci then pcall(function() ci.Parent = ph end) end
        end
        return ph
    end
    return build(node, "", ctx)
end
local function readSource(s)
    local src
    if gethiddenproperty then
        local ok, v = pcall(gethiddenproperty, s, "Source")
        if ok and type(v) == "string" and v ~= "" then src = v end
    end
    if not src and decompile then
        local ok, v = pcall(decompile, s)
        if ok and type(v) == "string" and v ~= "" then src = v end
    end
    return src
end
local function pathOf(inst)
    local parts, p = {}, inst
    while p do table.insert(parts, 1, safeSeg(p.Name)) p = p.Parent end
    return table.concat(parts, "/")
end
local function loadBinary(path, ctx)
    local asset
    if getcustomasset then asset = getcustomasset(path)
    elseif getsynasset then asset = getsynasset(path) end
    if not asset then error("Executor tidak punya getcustomasset") end
    ctx.progress(0.2, "GetObjects (bisa lama untuk file besar)...")
    local objs = game:GetObjects(asset)
    if type(objs) ~= "table" or #objs == 0 then
        error("GetObjects kosong. File binary besar sering gagal di executor; simpan ulang sebagai .rbxlx (XML).")
    end
    local roots = {}
    local function add(o)
        if o.ClassName == "DataModel" then
            for _, c in ipairs(o:GetChildren()) do add(c) end
        elseif isServiceClass(o.ClassName) then
            local ph = placeholder(o.ClassName)
            if o.ClassName == "Lighting" then ctx.lightInst = o end
            for _, c in ipairs(o:GetChildren()) do pcall(function() c.Parent = ph end) end
            table.insert(roots, ph)
        else
            table.insert(roots, o)
        end
    end
    for _, o in ipairs(objs) do add(o) end
    ctx.progress(0.5, "Memproses script...")
    local t0 = tick()
    for _, r in ipairs(roots) do
        for _, d in ipairs(r:GetDescendants()) do
            ctx.built += 1
            if SCRIPT_EXT[d.ClassName] then
                if ctx.opt.disable then disableScript(d) end
                if ctx.opt.export and ctx.scriptCount < CFG.MaxScripts and tick() - t0 < CFG.SourceTimeBudget then
                    local src = readSource(d)
                    if src then
                        table.insert(ctx.scripts, {path = pathOf(d) .. SCRIPT_EXT[d.ClassName], source = src})
                        addSourceBackup(d, src, ctx)
                    end
                end
            end
            yieldEvery(ctx, 300)
        end
    end
    ctx.total = ctx.built
    return roots
end
local function applyLighting(ctx)
    local L = game:GetService("Lighting")
    if ctx.lightProps then
        for _, n in ipairs(LIGHT) do
            local p = ctx.lightProps[n]
            if p then
                local v = convert(p)
                if v ~= nil then setProp(L, n, v) end
            end
        end
    elseif ctx.lightInst then
        for _, n in ipairs(LIGHT) do pcall(function() L[n] = ctx.lightInst[n] end) end
    end
end
local function placeAll(roots, ctx, name)
    local container = Instance.new(ctx.isPlace and "Folder" or "Model")
    container.Name = "Import_" .. name
    container.Parent = workspace
    local subs = {}
    local function sub(svc)
        if not subs[svc] then subs[svc] = new("Folder", container, {Name = "_" .. svc}) end
        return subs[svc]
    end
    local function mergeInto(target, c, svc)
        if MERGE_CLASS[c.ClassName] then
            local ex = target:FindFirstChildOfClass(c.ClassName)
            if ex then
                for _, g in ipairs(c:GetChildren()) do pcall(function() g.Parent = ex end) end
                c:Destroy()
                return
            end
        end
        pcall(function() c.Parent = target end)
        if c.Parent ~= target then pcall(function() c.Parent = sub(svc) end) end
    end
    for i, r in ipairs(roots) do
        local svc = r:GetAttribute("RanssService")
        if svc then
            if svc == "Workspace" then
                -- Semua anak langsung Workspace (termasuk Folder/Model bersarang) dipindah
                -- apa adanya ke dalam container import, strukturnya tidak diubah.
                for _, c in ipairs(r:GetChildren()) do pcall(function() c.Parent = container end) end
            elseif SKIP_SERVICES[svc] then
                ctx.log("Dilewati service: " .. svc, C.sub)
            else
                if svc == "Lighting" and ctx.opt.light then applyLighting(ctx) end
                local target = ctx.opt.real and game:GetService(svc) or nil
                for _, c in ipairs(r:GetChildren()) do
                    if target then mergeInto(target, c, svc) else pcall(function() c.Parent = sub(svc) end) end
                end
            end
            ctx.log("Service " .. svc .. ": " .. #r:GetChildren() .. " item awal", C.sub)
            r:Destroy()
        else
            pcall(function() r.Parent = container end)
        end
        ctx.progress(0.8 + 0.1 * i / #roots, "Menaruh objek ke game...")
        task.wait()
    end
    if (not ctx.isPlace) and ctx.opt.front then
        pcall(function()
            local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if r then container:PivotTo(r.CFrame * CFrame.new(0, 3, -15)) end
        end)
    end
    return container
end
local function exportScripts(list, name, ctx)
    if #list == 0 then return 0 end
    local base = CFG.Out .. "/Scripts/" .. name
    ensureDir(base)
    local used, written = {}, 0
    for i, item in ipairs(list) do
        local path = base .. "/" .. item.path
        if used[path] then
            used[path] += 1
            path = path:gsub("%.([%w]+)$", "_" .. used[path] .. ".%1")
        else
            used[path] = 1
        end
        ensureDir((path:gsub("/[^/]*$", "")))
        local ok = pcall(function() writefile(path, item.source) end)
        if ok then written += 1 end
        if i % 20 == 0 then
            ctx.progress(0.92 + 0.08 * i / #list, "Menulis file script " .. i .. "/" .. #list)
            task.wait()
        end
    end
    return written
end
local function runImport(path, opt, progress, log)
    local name = safeSeg((baseName(path):gsub("%.[^%.]+$", "")))
    local ext = baseName(path):lower():match("%.(rbx%a+)$") or ""
    local ctx = {opt = opt, built = 0, total = 1, skipped = {}, scripts = {}, scriptCount = 0,
        progress = progress, log = log, isPlace = ext:sub(4, 4) == "l"}
    progress(0.02, "Membaca file...")
    if not readfile then error("Executor tidak punya readfile") end
    local data = readfile(path)
    if type(data) ~= "string" or #data < 20 then error("File kosong / tidak terbaca") end
    log("Ukuran file: " .. math.floor(#data / 1024) .. " KB", C.sub)
    local roots
    if data:sub(1, 8) == "<roblox!" then
        data = nil
        log("Format: binary (pakai GetObjects)", C.sub)
        roots = loadBinary(path, ctx)
    else
        log("Format: XML (dibaca langsung)", C.sub)
        local nodes, count = parseXml(data, function(p, n)
            progress(0.05 + 0.3 * p, "Membaca struktur... " .. n .. " objek")
        end)
        data = nil
        ctx.total = count
        if #nodes == 1 and nodes[1].class == "DataModel" then nodes = nodes[1].children end
        if #nodes == 0 then error("Tidak ada objek di file. Pastikan file XML (.rbxlx / .rbxmx).") end
        roots = {}
        for _, nd in ipairs(nodes) do
            local r = buildRoot(nd, ctx)
            if r then table.insert(roots, r) end
        end
        if #roots == 0 then error("Tidak ada objek yang bisa dibuat") end
    end
    progress(0.8, "Menaruh objek ke game...")
    local container = placeAll(roots, ctx, name)
    progress(0.92, "Menulis script...")
    local written = 0
    if opt.export then written = exportScripts(ctx.scripts, name, ctx) end
    progress(1, "Selesai")
    local sk = {}
    for k, v in pairs(ctx.skipped) do table.insert(sk, k .. " x" .. v) end
    table.sort(sk)
    return {built = ctx.built, scripts = #ctx.scripts, written = written, name = name, skipped = sk, container = container.Name, childCount = #container:GetChildren()}
end

-- ======================= TOOLBOX (Creator Store) =======================
local function httpGet(url)
    local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
    if not req then error("Executor tidak punya fungsi request (http request)") end
    local r = req({Url = url, Method = "GET"})
    if not r or not (r.Success or r.StatusCode == 200) then error("HTTP gagal: " .. tostring(r and r.StatusCode)) end
    return r.Body
end
local toolbox = {q = "", page = 0, cursor = nil, results = {}, loading = false}
local function toolboxSearch(q, append)
    if toolbox.loading then return end
    toolbox.loading = true
    local ok, err = pcall(function()
        local url = "https://apis.roblox.com/toolbox-service/v1/marketplace/10?limit=24&keyword=" .. HttpService:UrlEncode(q)
        if append and toolbox.cursor then url = url .. "&cursor=" .. HttpService:UrlEncode(toolbox.cursor) end
        local data = HttpService:JSONDecode(httpGet(url))
        local ids, items = {}, {}
        for _, v in ipairs(data.data or {}) do
            local a = v.asset or v
            local id = tostring(a.id)
            ids[#ids + 1] = id
            items[id] = {id = id, name = a.name or ("ID " .. id)}
        end
        toolbox.cursor = data.nextPageCursor or data.nextCursor
        pcall(function()
            local d2 = HttpService:JSONDecode(httpGet("https://apis.roblox.com/toolbox-service/v1/items/details?assetIds=" .. table.concat(ids, ",")))
            for _, v in ipairs(d2.data or {}) do
                local a = v.asset or v
                local id = tostring(a.id)
                if items[id] then items[id].name = a.name or items[id].name end
            end
        end)
        local list = {}
        for _, id in ipairs(ids) do list[#list + 1] = items[id] end
        if append then
            for _, it in ipairs(list) do table.insert(toolbox.results, it) end
        else
            toolbox.results = list
        end
    end)
    toolbox.loading = false
    return ok, err
end
local function insertAsset(id, front)
    local ok, res = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
    if not ok then error(res) end
    local folder = Instance.new("Folder")
    folder.Name = "Toolbox_" .. id
    for _, o in ipairs(res) do o.Parent = folder end
    folder.Parent = workspace
    if front then
        pcall(function()
            local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if r then folder:PivotTo(r.CFrame * CFrame.new(0, 3, -12)) end
        end)
    end
    return folder, #res
end

-- ======================= PLUGIN LOADER =======================
-- Menjalankan script dari sebuah asset plugin di dalam game (bukan di dalam Studio).
-- Banyak plugin Studio memakai API khusus edit-time (plugin:, ChangeHistoryService, dll) yang
-- memang tidak ada saat game berjalan, jadi fitur ini hanya menjalankan apa yang bisa jalan.
local plugins = {}
local function pluginStub()
    return setmetatable({}, {__index = function() return pluginStub() end, __call = function() return pluginStub() end})
end
local function loadPlugin(id, log)
    local ok, res = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
    if not ok then error(res) end
    local f = Instance.new("Folder")
    f.Name = "Plugin_" .. id
    for _, o in ipairs(res) do o.Parent = f end
    local n = 0
    for _, d in ipairs(f:GetDescendants()) do if d:IsA("LuaSourceContainer") then n += 1 end end
    local entry = {id = id, folder = f, scriptCount = n}
    plugins[#plugins + 1] = entry
    return entry
end
local function runPlugin(entry, log)
    local stub = pluginStub()
    local ran = 0
    for _, sc in ipairs(entry.folder:GetDescendants()) do
        if sc:IsA("Script") or sc:IsA("LocalScript") then
            local src
            pcall(function() src = sc.Source end)
            if (not src or src == "") and decompile then pcall(function() src = decompile(sc) end) end
            if src and src ~= "" then
                local fn, err = loadstring(src)
                if fn then
                    pcall(function() setfenv(fn, setmetatable({plugin = stub, script = sc}, {__index = (getgenv and getgenv()) or _G})) end)
                    task.spawn(function()
                        local ok2, e = pcall(fn)
                        if not ok2 and log then log("Plugin " .. sc.Name .. " error: " .. tostring(e), C.bad) end
                    end)
                    ran += 1
                end
            end
        end
    end
    return ran
end

-- ======================= BUILD UI (shell + tabs) =======================
local opt = {real = true, disable = true, export = true, front = true, light = false}
local busy = false
local s = screen()
local W = math.min(360, s.X - 20)
local H = math.min(480, s.Y - 60)

local btn = new("TextButton", Gui, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14),
    Size = UDim2.fromOffset(50, 50), Text = "R", Font = Enum.Font.GothamBlack, TextSize = 24,
    TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = C.panel, AutoButtonColor = false})
corner(btn, 25) rainbow(new("UIStroke", btn, {Thickness = 2.5, Color = Color3.new(1, 1, 1)}))

local main = new("Frame", Gui, {Size = UDim2.fromOffset(W, H), Position = UDim2.fromOffset((s.X - W) / 2, (s.Y - H) / 2),
    BackgroundColor3 = C.bg, Visible = false})
corner(main, 16)
rainbow(new("UIStroke", main, {Thickness = 2.5, Color = Color3.new(1, 1, 1)}))
local sc = new("UIScale", main)

local top = new("Frame", main, {Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(1, -12, 0, 40), BackgroundColor3 = C.panel})
corner(top, 12)
local topTitle = new("TextLabel", top, {Size = UDim2.new(1, -50, 0, 20), Position = UDim2.new(0, 12, 0, 1), BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBlack, TextSize = 15,
    TextColor3 = C.text, Text = "RanssHub Importer"})
new("TextLabel", top, {Size = UDim2.new(1, -50, 0, 14), Position = UDim2.new(0, 12, 0, 21), BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextSize = 10,
    TextColor3 = C.sub, Text = "By Ranss Hub"})
local close = new("TextButton", top, {Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -34, 0.5, -14), Text = "X",
    Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = C.item, BorderSizePixel = 0})
corner(close, 14)

local tabbar = new("Frame", main, {Position = UDim2.new(0, 6, 0, 50), Size = UDim2.new(1, -12, 0, 28), BackgroundTransparency = 1})
new("UIListLayout", tabbar, {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5)})
local pages, tabBtns = {}, {}
local function showTab(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for n, b in pairs(tabBtns) do b.BackgroundColor3 = (n == name) and C.acc or C.item end
end
local function addTab(name)
    local p = new("ScrollingFrame", main, {Position = UDim2.new(0, 8, 0, 84), Size = UDim2.new(1, -16, 1, -92),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.acc,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false})
    new("UIListLayout", p, {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
    new("UIPadding", p, {PaddingRight = UDim.new(0, 5), PaddingBottom = UDim.new(0, 8)})
    pages[name] = p
    local b = new("TextButton", tabbar, {Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = C.item, Text = name, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0})
    corner(b, 10)
    new("UIPadding", b, {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)})
    b.MouseButton1Click:Connect(function() showTab(name) end)
    tabBtns[name] = b
    return p
end

local importPage = addTab("Import")
local toolboxPage = addTab("Toolbox")
local pluginPage = addTab("Plugin")
local animPage = addTab("Animasi")

-- ---------- overlay loading (shared) ----------
local overlay = new("Frame", main, {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.bg, Visible = false, ZIndex = 20, Active = true})
corner(overlay, 16)
local ovTitle = new("TextLabel", overlay, {ZIndex = 21, Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -28, 0, 22),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Memproses..."})
local ovStage = new("TextLabel", overlay, {ZIndex = 21, Position = UDim2.fromOffset(14, 38), Size = UDim2.new(1, -28, 0, 18),
    BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.sub,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = ""})
local barBg = new("Frame", overlay, {ZIndex = 21, Position = UDim2.fromOffset(14, 66), Size = UDim2.new(1, -28, 0, 12), BackgroundColor3 = C.panel})
corner(barBg, 6)
local bar = new("Frame", barBg, {ZIndex = 22, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1)})
corner(bar, 6) rainbow(bar)
local pct = new("TextLabel", overlay, {ZIndex = 21, Position = UDim2.fromOffset(14, 82), Size = UDim2.new(1, -28, 0, 18),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.acc2,
    TextXAlignment = Enum.TextXAlignment.Left, Text = "0%"})
local logBox = new("ScrollingFrame", overlay, {ZIndex = 21, Position = UDim2.fromOffset(14, 108), Size = UDim2.new(1, -28, 1, -168),
    BackgroundColor3 = C.panel, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y})
corner(logBox, 8)
new("UIListLayout", logBox, {SortOrder = Enum.SortOrder.LayoutOrder})
new("UIPadding", logBox, {PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 4), PaddingRight = UDim.new(0, 6)})
local doneBtn = new("TextButton", overlay, {ZIndex = 21, Position = UDim2.new(0, 14, 1, -48), Size = UDim2.new(1, -28, 0, 36),
    Text = "Tutup", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.new(1, 1, 1),
    BackgroundColor3 = C.acc, Visible = false, BorderSizePixel = 0})
corner(doneBtn, 10)

local logN = 0
local function addLog(text, col)
    logN += 1
    new("TextLabel", logBox, {LayoutOrder = logN, ZIndex = 22, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = col or C.text, Text = text})
    if logN > 160 then
        local first = logBox:FindFirstChildWhichIsA("TextLabel")
        if first then first:Destroy() end
    end
    task.defer(function() logBox.CanvasPosition = Vector2.new(0, 1e6) end)
end
local function setProgress(p, text)
    p = math.clamp(p, 0, 1)
    bar.Size = UDim2.new(p, 0, 1, 0)
    pct.Text = math.floor(p * 100) .. "%"
    if text then ovStage.Text = text end
end
local function openOverlay(title)
    for _, c in ipairs(logBox:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
    logN = 0
    doneBtn.Visible = false
    ovTitle.Text = title
    setProgress(0, "Mulai...")
    overlay.Visible = true
end
doneBtn.MouseButton1Click:Connect(function() overlay.Visible = false end)

-- ======================= TAB: IMPORT =======================
local ord = 0
local function nextOrder() ord += 1 return ord end
local function section(parent, txt)
    new("TextLabel", parent, {LayoutOrder = nextOrder(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20),
        Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        Text = "  " .. string.upper(txt), TextColor3 = C.acc2})
end
local function toggle(parent, title, desc, key)
    local row = new("TextButton", parent, {Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(),
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.panel})
    corner(row, 10)
    mkText(row, title, desc, 58)
    local pill = new("Frame", row, {Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -50, 0, 10)})
    corner(pill, 10)
    local knob = new("Frame", pill, {Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1)})
    corner(knob, 8)
    local function refresh()
        pill.BackgroundColor3 = opt[key] and C.acc or C.off
        knob.Position = opt[key] and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
    end
    refresh()
    row.MouseButton1Click:Connect(function() opt[key] = not opt[key] refresh() end)
end

local info = new("TextLabel", importPage, {LayoutOrder = nextOrder(), BackgroundColor3 = C.panel, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
    TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Taruh file .rbxlx / .rbxmx / .rbxl / .rbxm di folder Ranss atau Ranss/BuatanMuRbxmRbxl.\nXML (.rbxlx/.rbxmx) paling stabil. Struktur folder bersarang di Workspace dipertahankan apa adanya."})
corner(info, 10)
new("UIPadding", info, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)})

section(importPage, "Opsi")
toggle(importPage, "Pasang ke service asli", "ReplicatedStorage, StarterGui, StarterPack, dll masuk ke tempatnya. OFF = semua di folder.", "real")
toggle(importPage, "Matikan script saat import", "Script tidak jalan & tidak error. Tetap bisa dibaca.", "disable")
toggle(importPage, "Simpan source script", "Buat StringValue 'ScriptSource' + file .lua di Ranss/Scripts.", "export")
toggle(importPage, "Model ditaruh di depanku", "Hanya untuk .rbxm/.rbxmx. Map penuh (.rbxl) tetap di posisi asli.", "front")
toggle(importPage, "Salin pengaturan Lighting", "Ambient, Brightness, ClockTime, Fog, dll dari file.", "light")

section(importPage, "File import")
local listBox = new("Frame", importPage, {LayoutOrder = nextOrder(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y})
new("UIListLayout", listBox, {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.Name})

local function startImport(path)
    if busy then return end
    busy = true
    openOverlay("Import: " .. baseName(path))
    task.spawn(function()
        local result
        local ok, err = pcall(function() result = runImport(path, opt, setProgress, addLog) end)
        busy = false
        if ok and result then
            setProgress(1, "Selesai")
            if result.childCount == 0 and result.built == 0 then
                addLog("HASIL KOSONG: tidak ada satu pun objek yang berhasil dibuat dari file ini.", C.bad)
                addLog("Kemungkinan: file rusak, atau semua class di dalamnya tidak bisa dibuat (lihat daftar di bawah).", C.warn)
            elseif result.childCount == 0 then
                addLog("Objek sempat dibuat (" .. result.built .. ") tapi tidak ada yang tersisa di hasil akhir. Cek opsi 'Pasang ke service asli'.", C.warn)
            else
                addLog("Selesai! " .. result.built .. " objek dibuat, " .. result.childCount .. " item langsung di dalam " .. result.container .. ".", C.ok)
                addLog("Lokasi: Workspace > " .. result.container, C.ok)
            end
            if opt.export then
                addLog("Script terbaca: " .. result.scripts .. " (file ditulis: " .. result.written .. ") -> " .. CFG.Out .. "/Scripts/" .. result.name, C.ok)
            end
            if #result.skipped > 0 then
                addLog("Dilewati (class tidak bisa dibuat Instance.new): " .. table.concat(result.skipped, ", "), C.warn)
            end
            addLog("Catatan: MeshId referensi mesh khusus, Weld/PrimaryPart antar-objek kompleks, dan Terrain tidak selalu ikut dari XML.", C.sub)
        else
            ovStage.Text = "Gagal"
            addLog("Gagal: " .. tostring(err):sub(1, 220), C.bad)
        end
        doneBtn.Visible = true
    end)
end

local function refreshList()
    for _, c in ipairs(listBox:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    local function msg(t)
        new("TextLabel", listBox, {Name = "z", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), Font = Enum.Font.Gotham,
            TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "  " .. t})
    end
    if not listfiles then msg("Executor tidak mendukung listfiles") return end
    local files = listImportFiles()
    if #files == 0 then msg("Belum ada file .rbxl/.rbxm/.rbxlx/.rbxmx di folder Ranss") return end
    for i, p in ipairs(files) do
        if i > 60 then break end
        local r = new("Frame", listBox, {Name = string.format("f%03d", i), Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.panel})
        corner(r, 8)
        new("TextLabel", r, {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -84, 1, 0),
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, Text = baseName(p)})
        local b = new("TextButton", r, {Position = UDim2.new(1, -70, 0.5, -13), Size = UDim2.fromOffset(62, 26), Text = "Import",
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = C.acc, BorderSizePixel = 0})
        corner(b, 8)
        b.MouseButton1Click:Connect(function() startImport(p) end)
    end
end
local refreshRow = new("TextButton", importPage, {Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(),
    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.acc})
corner(refreshRow, 10)
mkText(refreshRow, "Segarkan Daftar", "Muat ulang isi folder Ranss.", 0, Color3.new(1, 1, 1), Color3.fromRGB(225, 240, 255))
refreshRow.MouseButton1Click:Connect(refreshList)
pcall(function() if makefolder and isfolder and not isfolder(CFG.Out) then makefolder(CFG.Out) end end)

-- ======================= TAB: TOOLBOX =======================
local tbOrder = 0
local function tbNext() tbOrder += 1 return tbOrder end
new("TextLabel", toolboxPage, {LayoutOrder = tbNext(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextColor3 = C.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Cari model dari Creator Store (create.roblox.com/store/models). Insert menaruh model ke game (client), Salin ID menyalin angka ID-nya."})
local searchRow = new("Frame", toolboxPage, {LayoutOrder = tbNext(), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1})
local searchBox = new("TextBox", searchRow, {Size = UDim2.new(1, -74, 1, 0), BackgroundColor3 = C.item, Text = "",
    PlaceholderText = "Cari model...", PlaceholderColor3 = C.sub, TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 13,
    ClearTextOnFocus = false, BorderSizePixel = 0})
corner(searchBox, 10)
new("UIPadding", searchBox, {PaddingLeft = UDim.new(0, 10)})
local searchBtn = new("TextButton", searchRow, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(66, 34),
    BackgroundColor3 = C.acc, Text = "Cari", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0})
corner(searchBtn, 10)
local tbStatus = new("TextLabel", toolboxPage, {LayoutOrder = tbNext(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16),
    Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "Siap."})
local grid = new("Frame", toolboxPage, {LayoutOrder = tbNext(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
new("UIGridLayout", grid, {CellSize = UDim2.fromOffset(100, 150), CellPadding = UDim2.fromOffset(6, 6)})
local loadMoreBtn = new("TextButton", toolboxPage, {LayoutOrder = tbNext(), Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.item,
    Text = "Muat lebih banyak", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0, Visible = false})
corner(loadMoreBtn, 10)
section(toolboxPage, "Insert manual by ID")
local idRow = new("Frame", toolboxPage, {LayoutOrder = tbNext(), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1})
local idBox = new("TextBox", idRow, {Size = UDim2.new(1, -74, 1, 0), BackgroundColor3 = C.item, Text = "", PlaceholderText = "ID model...",
    PlaceholderColor3 = C.sub, TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false, BorderSizePixel = 0})
corner(idBox, 10)
new("UIPadding", idBox, {PaddingLeft = UDim.new(0, 10)})
local idInsertBtn = new("TextButton", idRow, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(66, 34),
    BackgroundColor3 = C.acc, Text = "Insert", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0})
corner(idInsertBtn, 10)

local function renderGrid()
    for _, c in ipairs(grid:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    for _, it in ipairs(toolbox.results) do
        local cell = new("Frame", grid, {BackgroundColor3 = C.panel})
        corner(cell, 10)
        new("ImageLabel", cell, {Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 84), BackgroundColor3 = C.item,
            BorderSizePixel = 0, Image = "rbxthumb://type=Asset&id=" .. it.id .. "&w=150&h=150"})
        new("TextLabel", cell, {Position = UDim2.fromOffset(4, 90), Size = UDim2.new(1, -8, 0, 20), BackgroundTransparency = 1,
            Text = it.name, TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd})
        local a = new("TextButton", cell, {Position = UDim2.fromOffset(4, 112), Size = UDim2.new(1, -8, 0, 28), BackgroundColor3 = C.acc,
            Text = "Insert", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0})
        corner(a, 8)
        local cp = new("TextButton", cell, {Position = UDim2.fromOffset(4, 112), Size = UDim2.new(1, -8, 0, 28), BackgroundColor3 = C.item,
            Text = "Salin ID", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0, Visible = false})
        corner(cp, 8)
        a.MouseButton1Click:Connect(function()
            tbStatus.Text = "Memasukkan " .. it.id .. "..."
            task.spawn(function()
                local ok, err = pcall(insertAsset, it.id, true)
                tbStatus.Text = ok and ("Berhasil insert " .. it.id) or ("Gagal insert: " .. tostring(err):sub(1, 90))
            end)
        end)
        a.MouseButton2Click:Connect(function() a.Visible = false cp.Visible = true end)
        cp.MouseButton1Click:Connect(function()
            copyText(it.id)
            tbStatus.Text = "ID disalin: " .. it.id
            cp.Visible = false a.Visible = true
        end)
    end
    loadMoreBtn.Visible = (#toolbox.results > 0) and (toolbox.cursor ~= nil)
end
local function doSearch(append)
    tbStatus.Text = append and "Memuat lebih banyak..." or "Mencari..."
    task.spawn(function()
        local ok, err = toolboxSearch(toolbox.q, append)
        if ok then
            renderGrid()
            tbStatus.Text = #toolbox.results .. " hasil untuk \"" .. toolbox.q .. "\""
        else
            tbStatus.Text = "Gagal memuat (lihat catatan di bawah)."
            addLog("Toolbox error: " .. tostring(err), C.bad)
        end
    end)
end
searchBtn.MouseButton1Click:Connect(function()
    toolbox.q = searchBox.Text
    toolbox.cursor = nil
    doSearch(false)
end)
searchBox.FocusLost:Connect(function(enter)
    if enter then
        toolbox.q = searchBox.Text
        toolbox.cursor = nil
        doSearch(false)
    end
end)
loadMoreBtn.MouseButton1Click:Connect(function() doSearch(true) end)
idInsertBtn.MouseButton1Click:Connect(function()
    local id = idBox.Text:gsub("%D", "")
    if id == "" then tbStatus.Text = "Isi ID dulu." return end
    tbStatus.Text = "Memasukkan " .. id .. "..."
    task.spawn(function()
        local ok, err = pcall(insertAsset, id, true)
        tbStatus.Text = ok and ("Berhasil insert " .. id) or ("Gagal insert: " .. tostring(err):sub(1, 90))
    end)
end)
section(toolboxPage, "Catatan")
new("TextLabel", toolboxPage, {LayoutOrder = tbNext(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Model berbayar tidak bisa di-insert gratis lewat fitur ini; itu tetap mengikuti sistem pembelian Roblox. Insert hanya untuk model gratis atau yang kamu miliki."})

-- ======================= TAB: PLUGIN =======================
local plOrder = 0
local function plNext() plOrder += 1 return plOrder end
new("TextLabel", pluginPage, {LayoutOrder = plNext(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextColor3 = C.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Tempel ID plugin dari create.roblox.com/store/plugins. Plugin yang memakai API khusus Studio (edit-time) tidak akan berjalan penuh di luar Studio; fitur ini hanya menjalankan script yang masih bisa jalan."})
local plRow = new("Frame", pluginPage, {LayoutOrder = plNext(), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1})
local plBox = new("TextBox", plRow, {Size = UDim2.new(1, -74, 1, 0), BackgroundColor3 = C.item, Text = "", PlaceholderText = "ID / link plugin...",
    PlaceholderColor3 = C.sub, TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false, BorderSizePixel = 0})
corner(plBox, 10)
new("UIPadding", plBox, {PaddingLeft = UDim.new(0, 10)})
local plLoadBtn = new("TextButton", plRow, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(66, 34),
    BackgroundColor3 = C.acc, Text = "Muat", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0})
corner(plLoadBtn, 10)
local plStatus = new("TextLabel", pluginPage, {LayoutOrder = plNext(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text, TextWrapped = true, Text = "Belum ada plugin dimuat."})
local plList = new("Frame", pluginPage, {LayoutOrder = plNext(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
new("UIListLayout", plList, {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder})

local function renderPlugins()
    for _, c in ipairs(plList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    for i, entry in ipairs(plugins) do
        local r = new("Frame", plList, {Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.panel, LayoutOrder = i})
        corner(r, 8)
        new("TextLabel", r, {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -150, 1, 0), BackgroundTransparency = 1,
            Text = "ID " .. entry.id .. " (" .. entry.scriptCount .. " script)", TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
        local rb = new("TextButton", r, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(70, 28),
            BackgroundColor3 = C.acc, Text = "Jalankan", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0})
        corner(rb, 8)
        rb.MouseButton1Click:Connect(function()
            local n = runPlugin(entry, plStatus and function(t, col) plStatus.Text = t end)
            plStatus.Text = "Dijalankan: " .. n .. " script dari ID " .. entry.id
        end)
    end
end
plLoadBtn.MouseButton1Click:Connect(function()
    local id = plBox.Text:match("(%d%d%d+)")
    if not id then plStatus.Text = "ID tidak valid." return end
    plStatus.Text = "Memuat " .. id .. "..."
    task.spawn(function()
        local ok, res = pcall(loadPlugin, id)
        if ok then
            plStatus.Text = "Dimuat: ID " .. id .. " (" .. res.scriptCount .. " script ditemukan)"
            renderPlugins()
        else
            plStatus.Text = "Gagal memuat (lihat Toolbox > catatan error)."
        end
    end)
end)

-- ======================= TAB: ANIMASI (perekam pose sederhana) =======================
local anOrder = 0
local function anNext() anOrder += 1 return anOrder end
new("TextLabel", animPage, {LayoutOrder = anNext(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextColor3 = C.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Perekam pose sederhana: rekam posisi/rotasi karaktermu per detik lalu putar ulang (client). Ini BUKAN Animation Editor resmi Roblox dan tidak menghasilkan Animation asset untuk dipublikasikan."})
local anStatus = new("TextLabel", animPage, {LayoutOrder = anNext(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16),
    Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text, Text = "Siap."})
local anFpsRow = new("Frame", animPage, {LayoutOrder = anNext(), Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1})
local anFpsBox = new("TextBox", anFpsRow, {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.item, Text = "6", PlaceholderText = "Sampel per detik",
    TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, BorderSizePixel = 0})
corner(anFpsBox, 8)
local anRows = {}
local function anAddBtn(text, fn, color)
    local b = new("TextButton", animPage, {LayoutOrder = anNext(), Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = color or C.item,
        Text = text, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0})
    corner(b, 10)
    b.MouseButton1Click:Connect(fn)
    return b
end
local recording, recData, recConn = false, {}, nil
anAddBtn("Rekam: OFF", function(b)
    recording = not recording
    b.Text = "Rekam: " .. (recording and "ON" or "OFF")
    b.BackgroundColor3 = recording and Color3.fromRGB(0, 150, 70) or C.item
    if recording then
        recData = {}
        local fps = math.clamp(tonumber(anFpsBox.Text) or 6, 1, 20)
        local interval = 1 / fps
        local t0 = os.clock()
        recConn = game:GetService("RunService").Heartbeat:Connect(function()
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            local last = recData[#recData]
            local now = os.clock() - t0
            if not last or now - last.t >= interval then
                recData[#recData + 1] = {t = now, c = {hrp.CFrame:GetComponents()}}
            end
        end)
        anStatus.Text = "Merekam... gerakkan karaktermu."
    else
        if recConn then recConn:Disconnect() recConn = nil end
        anStatus.Text = "Rekaman selesai: " .. #recData .. " pose."
    end
end, C.acc)
anAddBtn("Putar ulang (karaktermu)", function()
    if #recData < 2 then anStatus.Text = "Belum ada rekaman." return end
    task.spawn(function()
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp then anStatus.Text = "Karakter tidak ditemukan." return end
        local oldAnchor = hrp.Anchored
        hrp.Anchored = true
        if hum then hum.PlatformStand = true end
        local t0 = os.clock()
        for i = 1, #recData do
            local p = recData[i]
            hrp.CFrame = CFrame.new(table.unpack(p.c))
            local nextT = recData[i + 1] and (recData[i + 1].t - p.t) or 0
            if nextT > 0 then task.wait(nextT) end
        end
        hrp.Anchored = oldAnchor
        if hum then hum.PlatformStand = false end
        anStatus.Text = "Selesai diputar."
    end)
end)
anAddBtn("Simpan rekaman ke file (.json)", function()
    if #recData == 0 then anStatus.Text = "Belum ada rekaman." return end
    if type(writefile) ~= "function" then anStatus.Text = "Executor tidak punya writefile." return end
    pcall(function() if not isfolder("Ranss") then makefolder("Ranss") end if not isfolder(CFG.Out .. "/Animasi") then makefolder(CFG.Out .. "/Animasi") end end)
    local path = CFG.Out .. "/Animasi/pose_" .. os.date("%d%H%M%S") .. ".json"
    writefile(path, HttpService:JSONEncode(recData))
    anStatus.Text = "Tersimpan: " .. path
end)
anAddBtn("Buat Part pose statis (patung dari pose saat ini)", function()
    local char = LP.Character
    if not char then anStatus.Text = "Karakter tidak ditemukan." return end
    local clone = char:Clone()
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then d.Anchored = true d.CanCollide = false end
        if d:IsA("Humanoid") then d.PlatformStand = true end
        if d:IsA("LuaSourceContainer") then d:Destroy() end
    end
    clone.Name = "PoseSnapshot"
    clone.Parent = workspace
    anStatus.Text = "Dibuat: Workspace > PoseSnapshot"
end)

showTab("Import")

-- ======================= OPEN/CLOSE/DRAG =======================
local function setOpen(v)
    if v then
        main.Visible = true sc.Scale = 0.85
        TweenService:Create(sc, TweenInfo.new(0.22, Enum.EasingStyle.Back), {Scale = 1}):Play()
        refreshList()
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

-- ======================= LOADING AWAL =======================
local ls = new("Frame", Gui, {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.bg, ZIndex = 50})
local lt = new("TextLabel", ls, {Size = UDim2.new(1, 0, 0, 50), Position = UDim2.new(0, 0, 0.4, 0), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack, TextSize = 34, TextColor3 = Color3.new(1, 1, 1), Text = "RanssHub", ZIndex = 51})
rainbow(lt)
new("TextLabel", ls, {Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 0.4, 52), BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = C.text, Text = "Ranss Importer", ZIndex = 51})
local lbg = new("Frame", ls, {Size = UDim2.new(0.5, 0, 0, 10), Position = UDim2.new(0.25, 0, 0.4, 94), BackgroundColor3 = C.panel, ZIndex = 51})
corner(lbg, 5)
local lbar = new("Frame", lbg, {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 52})
corner(lbar, 5) rainbow(lbar)
local lst = new("TextLabel", ls, {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0.4, 110), BackgroundTransparency = 1,
    Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.sub, Text = "", ZIndex = 51})

task.spawn(function()
    local steps = {"Memeriksa fitur executor...", "Menyiapkan parser XML...", "Menyiapkan folder Ranss...", "Menyiapkan UI...", "Selesai!"}
    for i, st in ipairs(steps) do
        lst.Text = st
        TweenService:Create(lbar, TweenInfo.new(0.35), {Size = UDim2.new(i / #steps, 0, 1, 0)}):Play()
        task.wait(0.35)
    end
    for _, o in ipairs(ls:GetDescendants()) do
        if o:IsA("TextLabel") then TweenService:Create(o, TweenInfo.new(0.3), {TextTransparency = 1}):Play() end
    end
    TweenService:Create(ls, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
    task.wait(0.35)
    ls:Destroy()
    setOpen(true)
end)
