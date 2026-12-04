--[[ Ranss ForceSave | By Rangga - Ranss404
Menyimpan game TANPA saveinstance: script ini menulis sendiri file .rbxlx / .rbxmx.
Hasil: Delta/Workspace/Ranss/BuatanMuRbxmRbxl/ ]]
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local lp=Players.LocalPlayer
local DIR="Ranss/BuatanMuRbxmRbxl"

-- ===== GUI =====
pcall(function() if gethui then local o=gethui():FindFirstChild("RanssForceSave") if o then o:Destroy() end end end)
local gui=Instance.new("ScreenGui")
gui.Name="RanssForceSave" gui.ResetOnSpawn=false
if not pcall(function() gui.Parent=(gethui and gethui()) or game:GetService("CoreGui") end) then gui.Parent=lp:WaitForChild("PlayerGui") end
local function N(c,p,par) local i=Instance.new(c) for k,v in pairs(p) do i[k]=v end i.Parent=par return i end
local function corner(i,r) N("UICorner",{CornerRadius=UDim.new(0,r)},i) end
local frame=N("Frame",{Size=UDim2.fromOffset(270,360),Position=UDim2.new(.5,-135,.5,-180),BackgroundColor3=Color3.fromRGB(22,22,36),Active=true},gui)
corner(frame,14)
local stroke=N("UIStroke",{Thickness=2.5,Color=Color3.new(1,1,1)},frame)
N("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,80)),ColorSequenceKeypoint.new(.25,Color3.fromRGB(255,200,0)),
ColorSequenceKeypoint.new(.5,Color3.fromRGB(0,255,120)),ColorSequenceKeypoint.new(.75,Color3.fromRGB(0,200,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(150,80,255))})},stroke)
local dragging,startIn,startPos
frame.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
dragging=true startIn=i.Position startPos=frame.Position
i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then dragging=false end end)
end
end)
UIS.InputChanged:Connect(function(i)
if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
local d=i.Position-startIn
frame.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
end
end)
N("TextLabel",{Size=UDim2.new(1,0,0,28),BackgroundTransparency=1,Text="Ranss ForceSave",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBlack,TextSize=16},frame)
local status=N("TextLabel",{Position=UDim2.fromOffset(10,28),Size=UDim2.new(1,-20,0,40),BackgroundTransparency=1,Text="Siap. Pilih bagian yang mau disimpan.",
TextColor3=Color3.fromRGB(170,170,195),Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true},frame)
local body=N("ScrollingFrame",{Position=UDim2.fromOffset(8,70),Size=UDim2.new(1,-16,1,-78),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,
AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},frame)
N("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},body)
local order=0
local function btn(text,fn,color)
order=order+1
local b=N("TextButton",{Size=UDim2.new(1,-4,0,30),BackgroundColor3=color or Color3.fromRGB(45,45,70),Text=text,TextColor3=Color3.new(1,1,1),
Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0,LayoutOrder=order},body)
corner(b,9) b.MouseButton1Click:Connect(function() fn(b) end) return b
end
local function setStatus(t) status.Text=t end

-- ===== Serializer =====
local function num(v) if v~=v or v==math.huge or v==-math.huge then return "0" end return string.format("%.9g",v) end
local function esc(s)
s=tostring(s)
s=s:gsub("%c",function(c) if c=="\n" or c=="\r" or c=="\t" then return c end return "" end)
s=s:gsub("&","&") s=s:gsub("<","<") s=s:gsub(">",">") s=s:gsub('"',""")
return s
end
local ENC={}
ENC.string=function(n,v) return '<string name="'..n..'">'..esc(v)..'</string>' end
ENC.bool=function(n,v) return '<bool name="'..n..'">'..(v and "true" or "false")..'</bool>' end
ENC.float=function(n,v) return '<float name="'..n..'">'..num(v)..'</float>' end
ENC.double=function(n,v) return '<double name="'..n..'">'..num(v)..'</double>' end
ENC.int=function(n,v) return '<int name="'..n..'">'..string.format("%d",math.floor(v))..'</int>' end
ENC.int64=function(n,v) return '<int64 name="'..n..'">'..string.format("%d",math.floor(v))..'</int64>' end
ENC.token=function(n,v) if typeof(v)~="EnumItem" then error("bukan enum") end return '<token name="'..n..'">'..v.Value..'</token>' end
ENC.vec3=function(n,v) return '<Vector3 name="'..n..'"><X>'..num(v.X)..'</X><Y>'..num(v.Y)..'</Y><Z>'..num(v.Z)..'</Z></Vector3>' end
ENC.vec2=function(n,v) return '<Vector2 name="'..n..'"><X>'..num(v.X)..'</X><Y>'..num(v.Y)..'</Y></Vector2>' end
ENC.cframe=function(n,v)
local c={v:GetComponents()}
local t={'<CoordinateFrame name="'..n..'">'}
local tags={"X","Y","Z","R00","R01","R02","R10","R11","R12","R20","R21","R22"}
for i,tg in ipairs(tags) do t[#t+1]="<"..tg..">"..num(c[i]).."</"..tg..">" end
t[#t+1]="</CoordinateFrame>"
return table.concat(t)
end
ENC.color3=function(n,v) return '<Color3 name="'..n..'"><R>'..num(v.R)..'</R><G>'..num(v.G)..'</G><B>'..num(v.B)..'</B></Color3>' end
ENC.color3u8=function(n,v)
local r,g,b=math.floor(v.R255+.5),math.floor(v.G255+.5),math.floor(v.B255+.5)
return '<Color3uint8 name="'..n..'">'..string.format("%d",4278190080+r65536+g*256+b)..'</Color3uint8>'
end
ENC.udim=function(n,v) return '<UDim name="'..n..'"><S>'..num(v.Scale)..'</S><O>'..v.Offset..'</O></UDim>' end
ENC.udim2=function(n,v) return '<UDim2 name="'..n..'"><XS>'..num(v.X.Scale)..'</XS><XO>'..v.X.Offset..'</XO><YS>'..num(v.Y.Scale)..'</YS><YO>'..v.Y.Offset..'</YO></UDim2>' end
ENC.content=function(n,v)
v=tostring(v)
if v=="" then return '<Content name="'..n..'"><null></null></Content>' end
return '<Content name="'..n..'"><url>'..esc(v)..'</url></Content>'
end
ENC.ref=function(n,v,ref) return '<Ref name="'..n..'">'..((v and ref[v]) or "null")..'</Ref>' end

local TXT={{"Text","string"},{"TextColor3","color3"},{"TextSize","int"},{"Font","token"},{"TextScaled","bool"},{"TextWrapped","bool"},
{"TextTransparency","float"},{"TextXAlignment","token"},{"TextYAlignment","token"}}
local IMG={{"Image","content"},{"ImageColor3","color3"},{"ImageTransparency","float"},{"ScaleType","token"}}
local EFFECT={{"Enabled","bool"}}
local G={
{"Workspace",{{"Gravity","float"}}},
{"BasePart",{{"Anchored","bool"},{"CanCollide","bool"},{"CanTouch","bool"},{"CanQuery","bool"},{"CastShadow","bool"},{"Locked","bool"},{"Massless","bool"},
{"Transparency","float"},{"Reflectance","float"},{"Material","token"},{"Size","vec3","size"},{"CFrame","cframe"},{"Color","color3u8","Color3uint8"},
{"TopSurface","token"},{"BottomSurface","token"},{"LeftSurface","token"},{"RightSurface","token"},{"FrontSurface","token"},{"BackSurface","token"}}},
{"Part",{{"Shape","token"}}},
{"MeshPart",{{"MeshId","content"},{"TextureID","content"},{"RenderFidelity","token"},{"CollisionFidelity","token"},{"MeshSize","vec3","InitialSize"}}},
{"SpawnLocation",{{"Duration","int"},{"Neutral","bool"},{"Enabled","bool"},{"AllowTeamChangeOnTouch","bool"}}},
{"Model",{{"WorldPivot","cframe"},{"PrimaryPart","ref"}}},
{"BaseScript",{{"Disabled","bool"}}},
{"Decal",{{"Texture","content"},{"Face","token"},{"Transparency","float"},{"Color3","color3"},{"ZIndex","int"}}},
{"Texture",{{"StudsPerTileU","float"},{"StudsPerTileV","float"}}},
{"SpecialMesh",{{"MeshId","content"},{"TextureId","content"},{"MeshType","token"},{"Scale","vec3"},{"Offset","vec3"}}},
{"Light",{{"Brightness","float"},{"Color","color3"},{"Enabled","bool"},{"Shadows","bool"}}},
{"PointLight",{{"Range","float"}}},
{"SpotLight",{{"Range","float"},{"Angle","float"},{"Face","token"}}},
{"SurfaceLight",{{"Range","float"},{"Angle","float"},{"Face","token"}}},
{"Sound",{{"SoundId","content"},{"Volume","float"},{"Looped","bool"},{"PlaybackSpeed","float"},{"RollOffMaxDistance","float"},{"RollOffMinDistance","float"},{"Playing","bool"}}},
{"Attachment",{{"CFrame","cframe"},{"Visible","bool"}}},
{"StringValue",{{"Value","string"}}},{"NumberValue",{{"Value","double"}}},{"IntValue",{{"Value","int64"}}},{"BoolValue",{{"Value","bool"}}},
{"Color3Value",{{"Value","color3"}}},{"Vector3Value",{{"Value","vec3"}}},{"CFrameValue",{{"Value","cframe"}}},
{"WeldConstraint",{{"Part0","ref"},{"Part1","ref"}}},
{"Weld",{{"Part0","ref"},{"Part1","ref"},{"C0","cframe"},{"C1","cframe"}}},
{"Lighting",{{"Ambient","color3"},{"Brightness","float"},{"ClockTime","double"},{"ColorShift_Bottom","color3"},{"ColorShift_Top","color3"},
{"EnvironmentDiffuseScale","float"},{"EnvironmentSpecularScale","float"},{"ExposureCompensation","float"},{"FogColor","color3"},{"FogEnd","float"},
{"FogStart","float"},{"GeographicLatitude","float"},{"GlobalShadows","bool"},{"OutdoorAmbient","color3"},{"ShadowSoftness","float"},{"Technology","token"}}},
{"Sky",{{"SkyboxBk","content"},{"SkyboxDn","content"},{"SkyboxFt","content"},{"SkyboxLf","content"},{"SkyboxRt","content"},{"SkyboxUp","content"},
{"StarCount","int"},{"CelestialBodiesShown","bool"},{"SunTextureId","content"},{"MoonTextureId","content"},{"SunAngularSize","int"},{"MoonAngularSize","int"}}},
{"Atmosphere",{{"Color","color3"},{"Decay","color3"},{"Density","float"},{"Glare","float"},{"Haze","float"},{"Offset","float"}}},
{"BloomEffect",{{"Intensity","float"},{"Size","int"},{"Threshold","float"},{"Enabled","bool"}}},
{"ColorCorrectionEffect",{{"Brightness","float"},{"Contrast","float"},{"Saturation","float"},{"TintColor","color3"},{"Enabled","bool"}}},
{"SunRaysEffect",{{"Intensity","float"},{"Spread","float"},{"Enabled","bool"}}},
{"BlurEffect",{{"Size","int"},{"Enabled","bool"}}},
{"DepthOfFieldEffect",{{"FarIntensity","float"},{"FocusDistance","float"},{"InFocusRadius","float"},{"NearIntensity","float"},{"Enabled","bool"}}},
{"ScreenGui",{{"ResetOnSpawn","bool"},{"Enabled","bool"},{"DisplayOrder","int"},{"ZIndexBehavior","token"}}},
{"GuiObject",{{"Position","udim2"},{"Size","udim2"},{"AnchorPoint","vec2"},{"BackgroundColor3","color3"},{"BackgroundTransparency","float"},
{"BorderSizePixel","int"},{"Visible","bool"},{"ZIndex","int"},{"LayoutOrder","int"},{"Rotation","float"},{"ClipsDescendants","bool"}}},
{"TextLabel",TXT},{"TextButton",TXT},{"TextBox",TXT},{"ImageLabel",IMG},{"ImageButton",IMG},
{"UICorner",{{"CornerRadius","udim"}}},
{"UIStroke",{{"Color","color3"},{"Thickness","float"}}},
{"UIListLayout",{{"Padding","udim"},{"FillDirection","token"},{"SortOrder","token"}}},
}
local plistCache={}
local function propsFor(inst)
local cn=inst.ClassName
local l=plistCache[cn]
if l then return l end
l={}
for _,g in ipairs(G) do
if inst:IsA(g[1]) then for _,p in ipairs(g[2]) do l[#l+1]=p end end
end
plistCache[cn]=l
return l
end

local SKIPCLASS={Terrain=true,Camera=true,Player=true,PlayerGui=true,Backpack=true,PlayerScripts=true,Humanoid=false}
local canCreate={}
local function creatable(cn)
local c=canCreate[cn]
if c==nil then
local ok,i=pcall(Instance.new,cn)
c=ok
if ok then pcall(function() i:Destroy() end) end
canCreate[cn]=c
end
return c
end
local function skip(inst,isRoot)
if isRoot then return false end
local cn=inst.ClassName
if SKIPCLASS[cn] then return true end
if inst.Name:sub(1,5)=="Ranss" then return true end
if cn=="Model" and Players:GetPlayerFromCharacter(inst) then return true end
return not creatable(cn)
end

local cancel=false
local function getSource(s)
local src
pcall(function() src=s.Source end)
if src and src~="" then return src end
if decompile then
local done,res=false,nil
task.spawn(function() local ok,r=pcall(decompile,s) done=true res=ok and r or nil end)
local t=os.clock()
while not done and os.clock()-t<8 do task.wait() end
if res and res~="" then return res end
end
return "-- source tidak terbaca"
end

local opts={scripts=true}
local running=false

local function run(roots,ext,label)
if running then return end
if type(writefile)~="function" then setStatus("Executor tidak punya writefile.") return end
running=true cancel=false
task.spawn(function()
local ok,err=pcall(function()
pcall(function() if not isfolder("Ranss") then makefolder("Ranss") end if not isfolder(DIR) then makefolder(DIR) end end)
local gname="Game"
pcall(function() gname=game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
gname=gname:gsub("[^%w_%-]",""):sub(1,40)
local path=DIR.."/"..gname..""..label.."_"..os.date("%d%H%M%S")..ext
-- pass 1: referent
setStatus("Mengumpulkan objek...")
local ref,n,cnt={}, 0, 0
local function collect(inst,isRoot)
if cancel then error("dibatalkan") end
if skip(inst,isRoot) then return end
n=n+1 ref[inst]="RBX"..n
cnt=cnt+1
if cnt%400==0 then setStatus("Mengumpulkan... "..n) task.wait() end
for _,c in ipairs(inst:GetChildren()) do collect(c,false) end
end
for _,r in ipairs(roots) do collect(r,true) end
-- pass 2: tulis
local header='<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n'
local hasAppend=type(appendfile)=="function"
writefile(path,header)
local buf,all,done={}, {}, 0
local function add(s) buf[#buf+1]=s end
local function flush()
local s=table.concat(buf,"\n") buf={}
if hasAppend then appendfile(path,s.."\n") else all[#all+1]=s end
end
local function emit(inst,isRoot)
if cancel then error("dibatalkan") end
if not ref[inst] then return end
add('<Item class="'..inst.ClassName..'" referent="'..ref[inst]..'"><Properties>'..ENC.string("Name",inst.Name))
for _,p in ipairs(propsFor(inst)) do
local okp,v=pcall(function() return inst[p[1]] end)
if okp and v~=nil then
local okE,x=pcall(ENC[p[2]],p[3] or p[1],v,ref)
if okE and x then add(x) end
end
end
if inst:IsA("LuaSourceContainer") then
local src="-- source tidak diambil"
if opts.scripts then src=getSource(inst) end
src=src:gsub("%c",function(c) if c=="\n" or c=="\r" or c=="\t" then return c end return "" end)
src=src:gsub("]]>","]]]]><![CDATA[>")  
add('<ProtectedString name="Source"><![CDATA['..src..']]></ProtectedString>')
end
add('</Properties>')
for _,c in ipairs(inst:GetChildren()) do emit(c,false) end
add('</Item>')
done=done+1
if done%300==0 then
setStatus("Menulis "..done.." / "..n)
if #buf>1500 then flush() end
task.wait()
end
end
for _,r in ipairs(roots) do emit(r,true) end
add('</roblox>')
flush()
if not hasAppend then writefile(path,header..table.concat(all,"\n")) end
setStatus("Selesai! "..done.." objek.\nDelta/Workspace/"..path)
end)
if not ok then setStatus("Gagal: "..tostring(err):sub(1,140)) end
running=false
end)
end


-- ===== Tombol =====
local SERV = {
    "Workspace",
    "Lighting",
    "ReplicatedStorage",
    "ReplicatedFirst",
    "StarterGui",
    "StarterPack",
    "StarterPlayer",
    "SoundService",
    "Teams",
    "ServerScriptService",
    "ServerStorage"
}

local use = {}

for _, sn in ipairs(SERV) do
    use[sn] = true
end

local ON = Color3.fromRGB(0,140,70)
local OFF = Color3.fromRGB(45,45,70)

-- Tombol layanan
for _, sn in ipairs(SERV) do
    local serviceName = sn

    local b = btn(serviceName, function(button)
        use[serviceName] = not use[serviceName]

        button.Text = serviceName ..
            (use[serviceName] and " : ON" or " : OFF")

        button.BackgroundColor3 =
            use[serviceName] and ON or OFF
    end, ON)

    b.Size = UDim2.new(1,-4,0,26)
end

-- Source option
btn("Ambil source script: ON",function(b)
    opts.scripts = not opts.scripts

    b.Text = "Ambil source script: " ..
        (opts.scripts and "ON" or "OFF")

    b.BackgroundColor3 =
        opts.scripts and ON or OFF
end,ON)

-- Simpan game
btn("Simpan Game (.rbxlx)",function()
    local roots = {}

    for _, sn in ipairs(SERV) do
        if use[sn] then
            local ok, service = pcall(function()
                return game:GetService(sn)
            end)

            if ok and service then
                roots[#roots+1] = service
            end
        end
    end

    if #roots == 0 then
        setStatus("Pilih minimal satu bagian.")
        return
    end

    run(roots, ".rbxlx", "game")
end,Color3.fromRGB(98,76,230))

-- Path objek
order = order + 1

local pathBox = N("TextBox",{
    Size = UDim2.new(1,-4,0,28),
    BackgroundColor3 = Color3.fromRGB(38,38,58),
    Text = "",
    PlaceholderText = "Path objek, mis. Workspace.Map",
    PlaceholderColor3 = Color3.fromRGB(150,150,170),
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.Gotham,
    TextSize = 12,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
    LayoutOrder = order
},body)

corner(pathBox,8)

-- Simpan objek berdasarkan path
btn("Simpan objek di path (.rbxmx)",function()
    local cur = game

    for part in pathBox.Text:gsub("^game%.",""):gmatch("[^%.]+") do
        cur = cur:FindFirstChild(part)
            or (cur == game and game:GetService(part))
            or nil

        if not cur then
            setStatus("Path tidak ditemukan: "..part)
            return
        end
    end

    if cur == game then
        setStatus("Isi path dulu.")
        return
    end

    run({cur},".rbxmx","model")
end)

-- Batalkan
btn("Batalkan",function()
    cancel = true
    setStatus("Membatalkan...")
end,Color3.fromRGB(180,60,70))

-- Tutup
btn("Tutup",function()
    cancel = true
    gui:Destroy()
end)
