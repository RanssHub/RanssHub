--[[
    RanssHub - Ranss Importer
    Import .rbxlx / .rbxmx (XML)  -> dibaca sendiri, tanpa GetObjects, service tidak di-parent (anti error Lighting)
    Import .rbxl  / .rbxm (binary) -> lewat GetObjects (tergantung executor)
    Script  : jadi Script/LocalScript/ModuleScript (dimatikan) + StringValue "ScriptSource" + file .lua di Ranss/Scripts
    Taruh file di folder:  Ranss  atau  Ranss/BuatanMuRbxmRbxl
]]

local CFG = {
    Folders = {"Ranss", "Ranss/BuatanMuRbxmRbxl"},
    Out = "Ranss",
    MaxScripts = 2000,
    MaxSourceLen = 190000,
    SourceTimeBudget = 45, -- detik, untuk baca source script dari file binary
}

-- ======================= SERVICES =======================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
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
    if desc and desc ~= "" then
        new("TextLabel", f, {LayoutOrder = 2, BackgroundTransparency = 1, Active = false, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
            Text = desc, TextColor3 = dc or C.sub})
    end
    return f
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

local function addSourceBackup(inst, src, ctx, path)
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

-- bangun instance dari node XML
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
            local en = node.props.Enabled or node.props.Disabled
            if node.props.Disabled and node.props.Disabled.v == "true" then disableScript(inst) end
        end
        local sp = node.props.Source
        local src = sp and (sp.c and sp.v or decode(sp.v)) or ""
        if ctx.opt.export and ctx.scriptCount < CFG.MaxScripts then
            table.insert(ctx.scripts, {path = full .. ext, source = src})
            addSourceBackup(inst, src, ctx, full)
        end
    end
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

-- baca source dari instance binary (hasil GetObjects)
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
    -- script: matikan + baca source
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
                        addSourceBackup(d, src, ctx, "")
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
    return {built = ctx.built, scripts = #ctx.scripts, written = written, name = name, skipped = sk, container = container.Name}
end

-- ======================= BUILD UI =======================
local opt = {real = true, disable = true, export = true, front = true, light = false}
local busy = false

local s = screen()
local W = math.min(340, s.X - 24)
local H = math.min(430, s.Y - 70)

local btn = new("TextButton", Gui, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14),
    Size = UDim2.fromOffset(48, 48), Text = "R", Font = Enum.Font.GothamBlack, TextSize = 24,
    TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(1, 1, 1), AutoButtonColor = false})
corner(btn, 24) grad(btn, 45)
new("UIStroke", btn, {Color = Color3.new(1, 1, 1), Thickness = 2})

local main = new("Frame", Gui, {Size = UDim2.fromOffset(W, H), Position = UDim2.fromOffset((s.X - W) / 2, (s.Y - H) / 2),
    BackgroundColor3 = C.bg, Visible = false})
corner(main, 16)
new("UIStroke", main, {Color = C.acc, Thickness = 2})
local sc = new("UIScale", main)

local top = new("Frame", main, {Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(1, -12, 0, 40), BackgroundColor3 = Color3.new(1, 1, 1)})
corner(top, 12) grad(top, 20)
new("TextLabel", top, {Size = UDim2.new(1, -50, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBlack, TextSize = 14,
    TextColor3 = Color3.new(1, 1, 1), Text = "RanssHub - Ranss Importer"})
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
local function toggle(title, desc, key)
    local row = new("TextButton", page, {Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(),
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

local info = new("TextLabel", page, {LayoutOrder = nextOrder(), BackgroundColor3 = C.panel, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
    TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Taruh file .rbxlx / .rbxmx / .rbxl / .rbxm di folder Ranss atau Ranss/BuatanMuRbxmRbxl.\nXML (.rbxlx/.rbxmx) paling stabil. Script, folder & model dibaca langsung tanpa error service."})
corner(info, 10)
new("UIPadding", info, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)})

section("Opsi")
toggle("Pasang ke service asli", "ReplicatedStorage, StarterGui, StarterPack, dll masuk ke tempatnya. OFF = semua di folder.", "real")
toggle("Matikan script saat import", "Script tidak jalan & tidak error. Tetap bisa dibaca.", "disable")
toggle("Simpan source script", "Buat StringValue 'ScriptSource' + file .lua di Ranss/Scripts.", "export")
toggle("Model ditaruh di depanku", "Hanya untuk .rbxm/.rbxmx. Map penuh (.rbxl) tetap di posisi asli.", "front")
toggle("Salin pengaturan Lighting", "Ambient, Brightness, ClockTime, Fog, dll dari file.", "light")

section("File import")
local listBox = new("Frame", page, {LayoutOrder = nextOrder(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y})
new("UIListLayout", listBox, {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.Name})

-- ---------- overlay loading ----------
local overlay = new("Frame", main, {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.bg, Visible = false, ZIndex = 20, Active = true})
corner(overlay, 16)
local ovTitle = new("TextLabel", overlay, {ZIndex = 21, Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -28, 0, 22),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Mengimpor..."})
local ovStage = new("TextLabel", overlay, {ZIndex = 21, Position = UDim2.fromOffset(14, 38), Size = UDim2.new(1, -28, 0, 18),
    BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.sub,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = ""})
local barBg = new("Frame", overlay, {ZIndex = 21, Position = UDim2.fromOffset(14, 66), Size = UDim2.new(1, -28, 0, 12), BackgroundColor3 = C.panel})
corner(barBg, 6)
local bar = new("Frame", barBg, {ZIndex = 22, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1)})
corner(bar, 6) grad(bar, 0)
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
    BackgroundColor3 = Color3.new(1, 1, 1), Visible = false})
corner(doneBtn, 10) grad(doneBtn, 20)

local logN = 0
local function addLog(text, col)
    logN += 1
    new("TextLabel", logBox, {LayoutOrder = logN, ZIndex = 22, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = col or C.text, Text = text})
    if logN > 120 then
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

local function startImport(path)
    if busy then return end
    busy = true
    for _, c in ipairs(logBox:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
    logN = 0
    doneBtn.Visible = false
    ovTitle.Text = "Import: " .. baseName(path)
    setProgress(0, "Mulai...")
    overlay.Visible = true
    task.spawn(function()
        local result
        local ok, err = pcall(function()
            result = runImport(path, opt, setProgress, addLog)
        end)
        busy = false
        if ok and result then
            setProgress(1, "Selesai")
            addLog("Selesai! " .. result.built .. " objek dibuat.", C.ok)
            addLog("Lokasi: Workspace > " .. result.container, C.ok)
            if opt.export then
                addLog("Script terbaca: " .. result.scripts .. " (file ditulis: " .. result.written .. ") -> " .. CFG.Out .. "/Scripts/" .. result.name, C.ok)
            end
            if #result.skipped > 0 then
                addLog("Dilewati (class tidak bisa dibuat): " .. table.concat(result.skipped, ", "), C.warn)
            end
            addLog("Catatan: MeshId, weld/PrimaryPart (referensi) & Terrain tidak ikut dari XML.", C.sub)
        else
            ovStage.Text = "Gagal"
            addLog("Gagal: " .. tostring(err):sub(1, 220), C.bad)
        end
        doneBtn.Visible = true
    end)
end
doneBtn.MouseButton1Click:Connect(function() overlay.Visible = false end)

-- ---------- daftar file ----------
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
        if i > 40 then break end
        local r = new("Frame", listBox, {Name = string.format("f%03d", i), Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.panel})
        corner(r, 8)
        new("TextLabel", r, {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -84, 1, 0),
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, Text = baseName(p)})
        local b = new("TextButton", r, {Position = UDim2.new(1, -70, 0.5, -13), Size = UDim2.fromOffset(62, 26), Text = "Import",
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = C.acc})
        corner(b, 8)
        b.MouseButton1Click:Connect(function() startImport(p) end)
    end
end
local refreshRow = new("TextButton", page, {Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(),
    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.new(1, 1, 1)})
corner(refreshRow, 10) grad(refreshRow, 20)
mkText(refreshRow, "Segarkan Daftar", "Muat ulang isi folder Ranss.", 0, Color3.new(1, 1, 1), Color3.fromRGB(225, 240, 255))
refreshRow.MouseButton1Click:Connect(refreshList)
pcall(function() if makefolder and isfolder and not isfolder(CFG.Out) then makefolder(CFG.Out) end end)
refreshList()

-- ---------- buka/tutup & drag (dibatasi layar) ----------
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
grad(lt, 0)
new("TextLabel", ls, {Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 0.4, 52), BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = C.text, Text = "Ranss Importer", ZIndex = 51})
local lbg = new("Frame", ls, {Size = UDim2.new(0.5, 0, 0, 10), Position = UDim2.new(0.25, 0, 0.4, 94), BackgroundColor3 = C.panel, ZIndex = 51})
corner(lbg, 5)
local lbar = new("Frame", lbg, {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 52})
corner(lbar, 5) grad(lbar, 0)
local lst = new("TextLabel", ls, {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0.4, 110), BackgroundTransparency = 1,
    Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.sub, Text = "", ZIndex = 51})

task.spawn(function()
    local steps = {"Memeriksa fitur executor...", "Menyiapkan parser XML...", "Menyiapkan folder Ranss...", "Menyiapkan UI...", "Selesai!"}
    for i, st in ipairs(steps) do
        lst.Text = st
        TweenService:Create(lbar, TweenInfo.new(0.35), {Size = UDim2.new(i / #steps, 0, 1, 0)}):Play()
        task.wait(0.4)
    end
    for _, o in ipairs(ls:GetDescendants()) do
        if o:IsA("TextLabel") then TweenService:Create(o, TweenInfo.new(0.3), {TextTransparency = 1}):Play() end
    end
    TweenService:Create(ls, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
    task.wait(0.35)
    ls:Destroy()
    setOpen(true)
end)
