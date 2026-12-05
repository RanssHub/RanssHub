--[[ Ranss Hub - ForceSave + Server Manager (1 file) | By Ranss
- Dijalankan di EXECUTOR (client): panel ForceSave muncul.
- Ditaruh sebagai Script di ServerScriptService (Studio): bagian Server Manager aktif (khusus game milikmu). ]]
if game:GetService("RunService"):IsServer() then
--[[ Ranss Server Manager | By Ranss
TARUH sebagai Script di ServerScriptService pada game MILIKMU (lewat Roblox Studio).
Fungsi: menyalin isi ServerStorage + ServerScriptService ke ReplicatedStorage/_RanssServerCopy
supaya RanssForceSave (sisi client) bisa membacanya. Hanya pemilik game yang diizinkan. ]]
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local SSS=game:GetService("ServerScriptService")
local SS=game:GetService("ServerStorage")

-- Tambahkan UserId lain yang boleh memakai (opsional), contoh: {12345678}
local ALLOWED={}

local MIRROR="_RanssServerCopy"
local lastCall=0

local function allowed(p)
	if table.find(ALLOWED,p.UserId) then return true end
	if game.CreatorType==Enum.CreatorType.User then
		return p.UserId==game.CreatorId
	end
	local ok,rank=pcall(function() return p:GetRankInGroup(game.CreatorId) end)
	return ok and rank==255
end

local rf=RS:FindFirstChild("RanssBridge")
if not rf then
	rf=Instance.new("RemoteFunction")
	rf.Name="RanssBridge"
	rf.Parent=RS
end

local function mirror()
	local old=RS:FindFirstChild(MIRROR)
	if old then old:Destroy() end
	local root=Instance.new("Folder")
	root.Name=MIRROR
	local count=0
	for name,svc in pairs({ServerStorage=SS,ServerScriptService=SSS}) do
		local f=Instance.new("Folder")
		f.Name=name
		for _,c in ipairs(svc:GetChildren()) do
			if c~=script and c.Name~=MIRROR then
				local ok,cl=pcall(function() return c:Clone() end)
				if ok and cl then
					for _,d in ipairs(cl:GetDescendants()) do
						if d:IsA("BaseScript") then d.Disabled=true end
					end
					if cl:IsA("BaseScript") then cl.Disabled=true end
					cl.Parent=f
					count+=1+#cl:GetDescendants()
				end
			end
		end
		f.Parent=root
	end
	root.Parent=RS
	return count
end

rf.OnServerInvoke=function(player,cmd)
	if not allowed(player) then return {ok=false,err="tidak diizinkan"} end
	if cmd=="ping" then return {ok=true} end
	if cmd=="mirror" then
		if os.clock()-lastCall<5 then return {ok=false,err="tunggu beberapa detik"} end
		lastCall=os.clock()
		local ok,n=pcall(mirror)
		if ok then return {ok=true,n=n} end
		return {ok=false,err=tostring(n)}
	end
	return {ok=false,err="perintah tidak dikenal"}
end

return
end
local SERVER_SRC=[==[
--[[ Ranss Server Manager | By Ranss
TARUH sebagai Script di ServerScriptService pada game MILIKMU (lewat Roblox Studio).
Fungsi: menyalin isi ServerStorage + ServerScriptService ke ReplicatedStorage/_RanssServerCopy
supaya RanssForceSave (sisi client) bisa membacanya. Hanya pemilik game yang diizinkan. ]]
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local SSS=game:GetService("ServerScriptService")
local SS=game:GetService("ServerStorage")

-- Tambahkan UserId lain yang boleh memakai (opsional), contoh: {12345678}
local ALLOWED={}

local MIRROR="_RanssServerCopy"
local lastCall=0

local function allowed(p)
	if table.find(ALLOWED,p.UserId) then return true end
	if game.CreatorType==Enum.CreatorType.User then
		return p.UserId==game.CreatorId
	end
	local ok,rank=pcall(function() return p:GetRankInGroup(game.CreatorId) end)
	return ok and rank==255
end

local rf=RS:FindFirstChild("RanssBridge")
if not rf then
	rf=Instance.new("RemoteFunction")
	rf.Name="RanssBridge"
	rf.Parent=RS
end

local function mirror()
	local old=RS:FindFirstChild(MIRROR)
	if old then old:Destroy() end
	local root=Instance.new("Folder")
	root.Name=MIRROR
	local count=0
	for name,svc in pairs({ServerStorage=SS,ServerScriptService=SSS}) do
		local f=Instance.new("Folder")
		f.Name=name
		for _,c in ipairs(svc:GetChildren()) do
			if c~=script and c.Name~=MIRROR then
				local ok,cl=pcall(function() return c:Clone() end)
				if ok and cl then
					for _,d in ipairs(cl:GetDescendants()) do
						if d:IsA("BaseScript") then d.Disabled=true end
					end
					if cl:IsA("BaseScript") then cl.Disabled=true end
					cl.Parent=f
					count+=1+#cl:GetDescendants()
				end
			end
		end
		f.Parent=root
	end
	root.Parent=RS
	return count
end

rf.OnServerInvoke=function(player,cmd)
	if not allowed(player) then return {ok=false,err="tidak diizinkan"} end
	if cmd=="ping" then return {ok=true} end
	if cmd=="mirror" then
		if os.clock()-lastCall<5 then return {ok=false,err="tunggu beberapa detik"} end
		lastCall=os.clock()
		local ok,n=pcall(mirror)
		if ok then return {ok=true,n=n} end
		return {ok=false,err=tostring(n)}
	end
	return {ok=false,err="perintah tidak dikenal"}
end
]==]
--[[ Ranss Hub - ForceSave v2 | By Ranss
Menyimpan game TANPA saveinstance (menulis sendiri .rbxlx / .rbxmx).
Hasil: Delta/Workspace/Ranss/BuatanMuRbxmRbxl/ ]]
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local lp=Players.LocalPlayer
local DIR="Ranss/BuatanMuRbxmRbxl"

-- ===================== SERIALIZER =====================
local function num(v) if v~=v or v==math.huge or v==-math.huge then return "0" end return string.format("%.9g",v) end
local function clean(s)
	return (tostring(s):gsub("%c",function(c) if c=="\n" or c=="\r" or c=="\t" then return c end return "" end))
end
local function esc(s)
	s=clean(s)
	s=s:gsub("&","&amp;") s=s:gsub("<","&lt;") s=s:gsub(">","&gt;") s=s:gsub('"',"&quot;")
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
	local r,g,b=math.floor(v.R*255+.5),math.floor(v.G*255+.5),math.floor(v.B*255+.5)
	return '<Color3uint8 name="'..n..'">'..string.format("%d",4278190080+r*65536+g*256+b)..'</Color3uint8>'
end
ENC.colorseq=function(n,v)
	local t={}
	for _,k in ipairs(v.Keypoints) do t[#t+1]=num(k.Time).." "..num(k.Value.R).." "..num(k.Value.G).." "..num(k.Value.B).." 0 " end
	return '<ColorSequence name="'..n..'">'..table.concat(t)..'</ColorSequence>'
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
local IMG={{"Image","content"},{"ImageColor3","color3"},{"ImageTransparency","float"},{"ScaleType","token"},{"ImageRectOffset","vec2"},{"ImageRectSize","vec2"}}
local G={
	{"Workspace",{{"Gravity","float"}}},
	{"BasePart",{{"Anchored","bool"},{"CanCollide","bool"},{"CanTouch","bool"},{"CanQuery","bool"},{"CastShadow","bool"},{"Locked","bool"},{"Massless","bool"},
		{"Transparency","float"},{"Reflectance","float"},{"Material","token"},{"Size","vec3","size"},{"CFrame","cframe"},{"Color","color3u8","Color3uint8"},
		{"TopSurface","token"},{"BottomSurface","token"},{"LeftSurface","token"},{"RightSurface","token"},{"FrontSurface","token"},{"BackSurface","token"}}},
	{"Part",{{"Shape","token"}}},
	{"MeshPart",{{"MeshId","content"},{"TextureID","content"},{"RenderFidelity","token"},{"CollisionFidelity","token"},{"MeshSize","vec3","InitialSize"}}},
	{"SpawnLocation",{{"Duration","int"},{"Neutral","bool"},{"Enabled","bool"},{"AllowTeamChangeOnTouch","bool"}}},
	{"Seat",{{"Disabled","bool"}}},
	{"VehicleSeat",{{"MaxSpeed","float"},{"Torque","float"},{"TurnSpeed","float"},{"Disabled","bool"}}},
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
	{"Tool",{{"CanBeDropped","bool"},{"RequiresHandle","bool"},{"ToolTip","string"},{"Grip","cframe"},{"Enabled","bool"}}},
	{"Animation",{{"AnimationId","content"}}},
	{"ClickDetector",{{"MaxActivationDistance","float"}}},
	{"ProximityPrompt",{{"ActionText","string"},{"ObjectText","string"},{"HoldDuration","float"},{"MaxActivationDistance","float"},{"RequiresLineOfSight","bool"},{"Enabled","bool"}}},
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
	{"BillboardGui",{{"Size","udim2"},{"StudsOffset","vec3"},{"AlwaysOnTop","bool"},{"Enabled","bool"},{"MaxDistance","float"},{"Adornee","ref"}}},
	{"SurfaceGui",{{"Face","token"},{"AlwaysOnTop","bool"},{"Enabled","bool"},{"Adornee","ref"}}},
	{"GuiObject",{{"Position","udim2"},{"Size","udim2"},{"AnchorPoint","vec2"},{"BackgroundColor3","color3"},{"BackgroundTransparency","float"},
		{"BorderColor3","color3"},{"BorderSizePixel","int"},{"Visible","bool"},{"ZIndex","int"},{"LayoutOrder","int"},{"Rotation","float"},{"ClipsDescendants","bool"}}},
	{"ScrollingFrame",{{"CanvasSize","udim2"},{"ScrollBarThickness","int"},{"ScrollingDirection","token"},{"AutomaticCanvasSize","token"},{"ScrollBarImageColor3","color3"}}},
	{"TextLabel",TXT},{"TextButton",TXT},{"TextBox",TXT},
	{"TextBox",{{"PlaceholderText","string"},{"ClearTextOnFocus","bool"}}},
	{"ImageLabel",IMG},{"ImageButton",IMG},
	{"UICorner",{{"CornerRadius","udim"}}},
	{"UIStroke",{{"Color","color3"},{"Thickness","float"}}},
	{"UIPadding",{{"PaddingTop","udim"},{"PaddingBottom","udim"},{"PaddingLeft","udim"},{"PaddingRight","udim"}}},
	{"UIListLayout",{{"Padding","udim"},{"FillDirection","token"},{"SortOrder","token"},{"HorizontalAlignment","token"},{"VerticalAlignment","token"}}},
	{"UIGridLayout",{{"CellPadding","udim2"},{"CellSize","udim2"},{"FillDirection","token"},{"SortOrder","token"},{"HorizontalAlignment","token"},{"VerticalAlignment","token"}}},
	{"UIAspectRatioConstraint",{{"AspectRatio","float"},{"DominantAxis","token"},{"AspectType","token"}}},
	{"UIGradient",{{"Color","colorseq"},{"Rotation","float"},{"Offset","vec2"},{"Enabled","bool"}}},
	{"UIScale",{{"Scale","float"}}},
	{"UISizeConstraint",{{"MaxSize","vec2"},{"MinSize","vec2"}}},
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

local SKIPCLASS={Terrain=true,Camera=true,Player=true,PlayerGui=true,Backpack=true,PlayerScripts=true}
local PG_SKIP={Chat=true,BubbleChat=true,PlayerList=true,Backpack=true,TouchGui=true,EmotesMenu=true,HeadsetDisconnectedDialog=true,PurchasePromptApp=true,ControlGui=true}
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

-- ===================== STATE =====================
local SERV={"Workspace","Lighting","ReplicatedFirst","ReplicatedStorage","ServerScriptService","ServerStorage","StarterGui","StarterPack","StarterPlayer","SoundService","Teams"}
local SERVER_ONLY={ServerScriptService=true,ServerStorage=true}
local RSsvc=game:GetService("ReplicatedStorage")
local function mirrorFolder(name)
	local r=RSsvc:FindFirstChild("_RanssServerCopy")
	return r and r:FindFirstChild(name)
end
local use={}
for _,n in ipairs(SERV) do use[n]=(n~="Teams") end
local excluded={}
local opts={scripts=true,playergui=true,mark=true}
local cancel,running=false,false
local setStatus,setProgress=function() end,function() end

local function skip(inst,isRoot)
	if isRoot then return false end
	if excluded[inst] then return true end
	local cn=inst.ClassName
	if SKIPCLASS[cn] then return true end
	if inst.Name:sub(1,5)=="Ranss" or inst.Name=="_RanssServerCopy" then return true end
	if cn=="Model" and Players:GetPlayerFromCharacter(inst) then return true end
	return not creatable(cn)
end
local function childrenOf(inst)
	if SERVER_ONLY[inst.ClassName] then
		local f=mirrorFolder(inst.ClassName)
		return f and f:GetChildren() or {}
	end
	local list=inst:GetChildren()
	if opts.playergui and inst.ClassName=="StarterGui" then
		local pg=lp:FindFirstChildOfClass("PlayerGui")
		if pg then
			local have={}
			for _,c in ipairs(list) do have[c.Name]=true end
			for _,c in ipairs(pg:GetChildren()) do
				if not have[c.Name] and not PG_SKIP[c.Name] and c.Name:sub(1,5)~="Ranss" then list[#list+1]=c end
			end
		end
	end
	return list
end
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

local function run(roots,ext,label)
	if running then return end
	if type(writefile)~="function" then setStatus("Executor tidak punya writefile.") return end
	running=true cancel=false
	task.spawn(function()
		local ok,err=pcall(function()
			pcall(function() if not isfolder("Ranss") then makefolder("Ranss") end if not isfolder(DIR) then makefolder(DIR) end end)
			local gname="Game"
			pcall(function() gname=game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
			gname=gname:gsub("[^%w_%-]","_"):sub(1,40)
			local path=DIR.."/"..gname.."_"..label.."_"..os.date("%d%H%M%S")..ext
			setStatus("Mengumpulkan objek...") setProgress(0)
			local ref,n,cnt={}, 0, 0
			local function collect(inst,isRoot)
				if cancel then error("dibatalkan") end
				if skip(inst,isRoot) then return end
				n=n+1 ref[inst]="RBX"..n
				cnt=cnt+1
				if cnt%400==0 then setStatus("Mengumpulkan... "..n.." objek") task.wait() end
				for _,c in ipairs(childrenOf(inst)) do collect(c,false) end
			end
			for _,r in ipairs(roots) do if typeof(r)=="Instance" then collect(r,true) end end
			local header='<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n'
			local hasAppend=type(appendfile)=="function"
			writefile(path,header)
			local buf,all,done={}, {}, 0
			local synN=0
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
					src=clean(src):gsub("]]>","]]]]><![CDATA[>")
					add('<ProtectedString name="Source"><![CDATA['..src..']]></ProtectedString>')
				end
				add('</Properties>')
				for _,c in ipairs(childrenOf(inst)) do emit(c,false) end
				if isRoot and inst.ClassName=="Workspace" and opts.mark then
					add('<Item class="Script" referent="RBXRANSS"><Properties><string name="Name">By Ranss</string><bool name="Disabled">false</bool><ProtectedString name="Source"><![CDATA[-- By Ranss]]></ProtectedString></Properties></Item>')
				end
				add('</Item>')
				done=done+1
				if done%300==0 then
					setStatus("Menulis "..done.." / "..n) setProgress(done/math.max(n,1))
					if #buf>1500 then flush() end
					task.wait()
				end
			end
			for _,r in ipairs(roots) do
				if typeof(r)=="Instance" then
					emit(r,true)
				else -- layanan server yang tidak terbaca: dibuat kosong
					synN=synN+1
					add('<Item class="'..r..'" referent="RBXS'..synN..'"><Properties>'..ENC.string("Name",r)..'</Properties></Item>')
				end
			end
			add('</roblox>')
			flush()
			if not hasAppend then writefile(path,header..table.concat(all,"\n")) end
			setProgress(1)
			setStatus("Selesai! "..done.." objek. Delta/Workspace/"..path)
		end)
		if not ok then setStatus("Gagal: "..tostring(err):sub(1,140)) end
		running=false
	end)
end

-- ===================== UI =====================
pcall(function() if gethui then local o=gethui():FindFirstChild("RanssForceSave") if o then o:Destroy() end end end)
local gui=Instance.new("ScreenGui")
gui.Name="RanssForceSave" gui.ResetOnSpawn=false
if not pcall(function() gui.Parent=(gethui and gethui()) or game:GetService("CoreGui") end) then gui.Parent=lp:WaitForChild("PlayerGui") end
local function N(c,p,par) local i=Instance.new(c) for k,v in pairs(p) do i[k]=v end i.Parent=par return i end
local function corner(i,r) N("UICorner",{CornerRadius=UDim.new(0,r)},i) end
local BG,PANEL,ITEM,ACC=Color3.fromRGB(14,14,24),Color3.fromRGB(24,24,38),Color3.fromRGB(38,38,58),Color3.fromRGB(98,76,230)
local TXTC,SUB=Color3.fromRGB(240,240,250),Color3.fromRGB(165,165,190)
local RB=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,80)),ColorSequenceKeypoint.new(.2,Color3.fromRGB(255,200,0)),
	ColorSequenceKeypoint.new(.4,Color3.fromRGB(0,255,120)),ColorSequenceKeypoint.new(.6,Color3.fromRGB(0,200,255)),ColorSequenceKeypoint.new(.8,Color3.fromRGB(150,80,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,80))})
local grads={}
local function rainbow(parent) local g=N("UIGradient",{Color=RB},parent) grads[#grads+1]=g return g end

local W,H=340,340
local frame=N("Frame",{Size=UDim2.fromOffset(W,H),Position=UDim2.new(.5,-W/2,.5,-H/2),BackgroundColor3=BG,Active=true,ClipsDescendants=true},gui)
corner(frame,14)
rainbow(N("UIStroke",{Thickness=2.5,Color=Color3.new(1,1,1)},frame))
local head=N("Frame",{Size=UDim2.new(1,0,0,40),BackgroundColor3=PANEL,BorderSizePixel=0},frame)
local title=N("TextLabel",{Position=UDim2.fromOffset(12,2),Size=UDim2.new(1,-90,0,22),BackgroundTransparency=1,Text="Ranss Hub",TextColor3=TXTC,Font=Enum.Font.GothamBlack,TextSize=18,TextXAlignment=Enum.TextXAlignment.Left},head)
N("TextLabel",{Position=UDim2.fromOffset(12,22),Size=UDim2.new(1,-90,0,14),BackgroundTransparency=1,Text="ForceSave  |  By Ranss Hub",TextColor3=SUB,Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left},head)
local hue=0
local rbConn=RunService.RenderStepped:Connect(function(dt)
	hue=(hue+dt*0.15)%1
	title.TextColor3=Color3.fromHSV(hue,0.7,1)
	for _,g in ipairs(grads) do if g.Parent then g.Rotation=(g.Rotation+dt*70)%360 end end
end)
local dragging,startIn,startPos
head.InputBegan:Connect(function(i)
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
local body=N("Frame",{Position=UDim2.fromOffset(0,40),Size=UDim2.new(1,0,1,-40),BackgroundTransparency=1},frame)
local function round(text,x,fn)
	local b=N("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,x,.5,0),Size=UDim2.fromOffset(26,26),BackgroundColor3=ITEM,Text=text,TextColor3=TXTC,Font=Enum.Font.GothamBold,TextSize=14,BorderSizePixel=0},head)
	corner(b,13) b.MouseButton1Click:Connect(fn)
end
local mini=false
round("X",-8,function() cancel=true rbConn:Disconnect() gui:Destroy() end)
round("_",-40,function() mini=not mini body.Visible=not mini frame.Size=UDim2.fromOffset(W,mini and 40 or H) end)

-- tab
local pages={}
local tabBtns={}
local tabbar=N("Frame",{Size=UDim2.new(1,-16,0,26),Position=UDim2.fromOffset(8,6),BackgroundTransparency=1},body)
N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6)},tabbar)
local function showTab(name)
	for n,p in pairs(pages) do p.Visible=(n==name) end
	for n,b in pairs(tabBtns) do b.BackgroundColor3=(n==name) and ACC or ITEM end
end
local function addTab(name,scroll)
	local p
	if scroll then
		p=N("ScrollingFrame",{Position=UDim2.fromOffset(8,38),Size=UDim2.new(1,-16,1,-92),BackgroundColor3=Color3.fromRGB(12,12,20),BorderSizePixel=0,ScrollBarThickness=4,
			AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false},body)
		corner(p,10)
	end
	pages[name]=p
	local b=N("TextButton",{Size=UDim2.new(.5,-3,1,0),BackgroundColor3=ITEM,Text=name,TextColor3=TXTC,Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0},tabbar)
	corner(b,13) tabBtns[name]=b
	b.MouseButton1Click:Connect(function() showTab(name) end)
	return p
end
local treeP=addTab("Explorer",true)
local actP=addTab("Simpan",true)
N("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder},treeP)
N("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},actP)
N("UIPadding",{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,8),PaddingTop=UDim.new(0,6),PaddingBottom=UDim.new(0,6)},actP)

-- bar bawah (status + progress)
local bottom=N("Frame",{AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,8,1,-6),Size=UDim2.new(1,-16,0,42),BackgroundColor3=PANEL,BorderSizePixel=0},body)
corner(bottom,10)
local stat=N("TextLabel",{Position=UDim2.fromOffset(8,3),Size=UDim2.new(1,-16,0,24),BackgroundTransparency=1,Text="Siap. Centang bagian yang mau disimpan.",TextColor3=SUB,Font=Enum.Font.Gotham,
	TextSize=10,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},bottom)
local track=N("Frame",{Position=UDim2.new(0,8,1,-11),Size=UDim2.new(1,-16,0,6),BackgroundColor3=ITEM,BorderSizePixel=0},bottom)
corner(track,3)
local fill=N("Frame",{Size=UDim2.fromScale(0,1),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},track)
corner(fill,3) rainbow(fill)
setStatus=function(t) stat.Text=t end
setProgress=function(f) fill.Size=UDim2.fromScale(math.clamp(f,0,1),1) end

-- ===== Explorer tree =====
local ICON={Workspace={"W",Color3.fromRGB(70,150,255)},Lighting={"Li",Color3.fromRGB(255,220,90)},ReplicatedFirst={"RF",Color3.fromRGB(110,210,180)},
	ReplicatedStorage={"RS",Color3.fromRGB(110,210,180)},ServerScriptService={"SV",Color3.fromRGB(240,140,90)},ServerStorage={"SS",Color3.fromRGB(240,140,90)},
	StarterGui={"SG",Color3.fromRGB(240,120,190)},StarterPack={"SK",Color3.fromRGB(240,120,190)},StarterPlayer={"SP",Color3.fromRGB(240,120,190)},
	SoundService={"So",Color3.fromRGB(180,140,255)},Teams={"Te",Color3.fromRGB(240,130,90)},Folder={"F",Color3.fromRGB(235,185,55)},Model={"M",Color3.fromRGB(85,200,120)},
	Script={"S",Color3.fromRGB(70,200,225)},LocalScript={"LS",Color3.fromRGB(70,160,240)},ModuleScript={"MS",Color3.fromRGB(150,110,240)}}
local function iconFor(inst)
	local cn=inst.ClassName
	if ICON[cn] then return ICON[cn][1],ICON[cn][2] end
	if inst:IsA("BasePart") then return "P",Color3.fromRGB(120,130,255) end
	if inst:IsA("LuaSourceContainer") then return "S",Color3.fromRGB(70,200,225) end
	if inst:IsA("GuiBase") then return "UI",Color3.fromRGB(240,120,190) end
	if inst:IsA("ValueBase") then return "V",Color3.fromRGB(200,200,120) end
	return cn:sub(1,1),Color3.fromRGB(150,150,170)
end
local expanded={}
local rebuild
local order=0
local function addRow(inst,name,depth,included,isService,svcOn)
	order=order+1
	local kids=0
	if inst then pcall(function() kids=#childrenOf(inst) end) end
	local letter,col="?",Color3.fromRGB(150,150,170)
	if inst then
		local ok,l,c=pcall(iconFor,inst)
		if ok then letter,col=l,c end
	elseif ICON[name] then letter,col=ICON[name][1],ICON[name][2] end
	local base=(order%2==0) and Color3.fromRGB(20,20,32) or Color3.fromRGB(27,27,42)
	local row=N("Frame",{Size=UDim2.new(1,0,0,28),BackgroundColor3=base,BorderSizePixel=0,LayoutOrder=order},treeP)
	local x=4+depth*14
	if kids>0 then
		local ar=N("TextButton",{Position=UDim2.fromOffset(x,4),Size=UDim2.fromOffset(20,20),BackgroundTransparency=1,Text=expanded[inst] and "v" or ">",TextColor3=SUB,Font=Enum.Font.GothamBold,TextSize=12},row)
		ar.MouseButton1Click:Connect(function() expanded[inst]=not expanded[inst] rebuild() end)
	end
	local ic=N("TextLabel",{Position=UDim2.fromOffset(x+22,5),Size=UDim2.fromOffset(18,18),BackgroundColor3=col,Text=letter,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBlack,TextSize=9},row)
	corner(ic,5)
	local label=name
	if SERVER_ONLY[name] then label=name..(mirrorFolder(name) and "  (server: Manager)" or "  (server: kosong)") end
	N("TextLabel",{Position=UDim2.fromOffset(x+46,0),Size=UDim2.new(1,-(x+46)-60,1,0),BackgroundTransparency=1,Text=label,TextColor3=included and TXTC or SUB,Font=isService and Enum.Font.GothamBold or Enum.Font.Gotham,
		TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},row)
	if kids>0 then
		N("TextLabel",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-32,0,0),Size=UDim2.fromOffset(26,28),BackgroundTransparency=1,Text=tostring(kids),TextColor3=SUB,Font=Enum.Font.Code,TextSize=10,TextXAlignment=Enum.TextXAlignment.Right},row)
	end
	local cb=N("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-6,.5,0),Size=UDim2.fromOffset(20,20),BackgroundColor3=included and Color3.fromRGB(0,160,80) or ITEM,
		Text=included and "v" or "",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0},row)
	corner(cb,6)
	cb.MouseButton1Click:Connect(function()
		if isService then use[name]=not use[name] else excluded[inst]=(not excluded[inst]) or nil end
		rebuild()
	end)
end
rebuild=function()
	local pos=treeP.CanvasPosition
	for _,c in ipairs(treeP:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	order=0
	local function walk(inst,depth,parentIncluded)
		local included=parentIncluded and not excluded[inst]
		addRow(inst,inst.Name,depth,included,false)
		if expanded[inst] then
			local ok,kids=pcall(function() return inst:GetChildren() end)
			if ok then
				for i,k in ipairs(kids) do
					if i>200 then
						order=order+1
						N("TextLabel",{Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Text="... ("..(#kids-200).." lagi tidak ditampilkan, tetap ikut disimpan)",TextColor3=SUB,Font=Enum.Font.Code,TextSize=10,LayoutOrder=order},treeP)
						break
					end
					walk(k,depth+1,included)
				end
			end
		end
	end
	for _,name in ipairs(SERV) do
		local ok,s=pcall(game.GetService,game,name)
		if not (ok and s) then s=nil end
		if s then
			addRow(s,name,0,use[name],true)
			if expanded[s] and use[name] then
				local okc,kids=pcall(function() return childrenOf(s) end)
				if okc then
					for i,k in ipairs(kids) do
						if i>200 then break end
						if k.Name~="_RanssServerCopy" then walk(k,1,true) end
					end
				end
			end
		else
			addRow(nil,name,0,use[name],true)
		end
	end
	treeP.CanvasPosition=pos
end
rebuild()

-- ===== halaman Simpan =====
local aorder=0
local function abtn(text,fn,color)
	aorder=aorder+1
	local b=N("TextButton",{Size=UDim2.new(1,0,0,30),BackgroundColor3=color or ITEM,Text=text,TextColor3=TXTC,Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0,LayoutOrder=aorder},actP)
	corner(b,15) b.MouseButton1Click:Connect(function() fn(b) end) return b
end
local ON,OFF=Color3.fromRGB(0,140,70),ITEM
local function toggle(label,key)
	abtn(label..": "..(opts[key] and "ON" or "OFF"),function(b) opts[key]=not opts[key] b.Text=label..": "..(opts[key] and "ON" or "OFF") b.BackgroundColor3=opts[key] and ON or OFF end,opts[key] and ON or OFF)
end
toggle("Ambil source script","scripts")
toggle("Sertakan GUI aktif (PlayerGui)","playergui")
toggle("Tambah script 'By Ranss' di Workspace","mark")
abtn("Ekspor Server Manager (.rbxmx)",function()
	if type(writefile)~="function" then setStatus("Executor tidak punya writefile.") return end
	pcall(function() if not isfolder("Ranss") then makefolder("Ranss") end if not isfolder(DIR) then makefolder(DIR) end end)
	local x='<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n<Item class="Script" referent="RBX1"><Properties><string name="Name">RanssServerManager</string><ProtectedString name="Source"><![CDATA['..SERVER_SRC..']]></ProtectedString></Properties></Item>\n</roblox>'
	writefile(DIR.."/RanssServerManager.rbxmx",x)
	setStatus("Diekspor ke Delta/Workspace/"..DIR.."/RanssServerManager.rbxmx. Di Studio: Insert from File ke ServerScriptService.")
end,Color3.fromRGB(0,120,170))
abtn("Salin kode Server Manager",function()
	if setclipboard then setclipboard(SERVER_SRC) setStatus("Kode Manager disalin. Tempel ke Script di ServerScriptService (Studio).") else setStatus("Clipboard tidak didukung.") end
end)
abtn("Sinkronkan Server (Manager)",function()
	local rf=RSsvc:FindFirstChild("RanssBridge")
	if not rf then setStatus("RanssServerManager belum terpasang di game ini.") return end
	setStatus("Meminta server menyalin ServerStorage & ServerScriptService...")
	task.spawn(function()
		local ok,res=pcall(function() return rf:InvokeServer("mirror") end)
		if ok and type(res)=="table" and res.ok then
			RSsvc:WaitForChild("_RanssServerCopy",8)
			task.wait(1.5)
			rebuild()
			setStatus("Server tersinkron: "..tostring(res.n).." objek disalin ke Explorer.")
		else
			setStatus("Gagal: "..tostring(ok and type(res)=="table" and res.err or res))
		end
	end)
end,Color3.fromRGB(0,120,170))
abtn("Simpan Game (.rbxlx)",function()
	local roots={}
	for _,name in ipairs(SERV) do
		if use[name] then
			local ok,s=pcall(game.GetService,game,name)
			if ok and s then roots[#roots+1]=s else roots[#roots+1]=name end
		end
	end
	if #roots==0 then setStatus("Centang minimal satu bagian di tab Explorer.") return end
	run(roots,".rbxlx","game")
end,ACC)
aorder=aorder+1
local pathBox=N("TextBox",{Size=UDim2.new(1,0,0,28),BackgroundColor3=ITEM,Text="",PlaceholderText="Path objek, mis. Workspace.Map",PlaceholderColor3=SUB,TextColor3=TXTC,
	Font=Enum.Font.Gotham,TextSize=12,ClearTextOnFocus=false,BorderSizePixel=0,LayoutOrder=aorder},actP)
corner(pathBox,14)
abtn("Simpan objek di path (.rbxmx)",function()
	local cur=game
	for part in pathBox.Text:gsub("^game%.",""):gmatch("[^%.]+") do
		local nxt=cur:FindFirstChild(part)
		if not nxt and cur==game then pcall(function() nxt=game:GetService(part) end) end
		if not nxt then setStatus("Path tidak ditemukan: "..part) return end
		cur=nxt
	end
	if cur==game then setStatus("Isi path dulu.") return end
	run({cur},".rbxmx","model")
end)
abtn("Batalkan",function() cancel=true setStatus("Membatalkan...") end,Color3.fromRGB(180,60,70))
aorder=aorder+1
N("TextLabel",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text="ServerScriptService dan ServerStorage kosong kecuali RanssServerManager terpasang di game milikmu (lalu tekan Sinkronkan Server). Source script server tetap tidak terbaca. Terrain dan Union tidak ikut tersimpan.",
	TextColor3=SUB,Font=Enum.Font.Gotham,TextSize=10,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=aorder},actP)

showTab("Explorer")
