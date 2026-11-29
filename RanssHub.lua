--[[ Ranss Hub v1.0 | By Rangga - Ranss404 ]]
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local Lighting=game:GetService("Lighting")
local LogService=game:GetService("LogService")
local TeleportService=game:GetService("TeleportService")
local lp=Players.LocalPlayer
local terrain=workspace.Terrain

-- ===== KONFIG =====
local OWNER_NAME="RanggaCFS"
local OB={85,100,113,118,118,74,100,113,119,104,113,106}
local function ownerKey() local t={} for i,v in ipairs(OB) do t[i]=string.char(v-3) end return table.concat(t) end
local SALT="R4ns5-K3y-S4lt-404"
local CHANNEL="https://whatsapp.com/channel/0029VbDxbhgLikg7zHghXs2j"
local ROOT="Ranss"
local IMPORT=ROOT.."/BuatanMuRbxmRbxl"
local SESSION=ROOT.."/session.json"
local USEDF=ROOT.."/keys_used.json"
local GENF=ROOT.."/keys_dibuat.json"
local TFILE=ROOT.."/terrain_"..tostring(game.PlaceId)..".json"

-- ===== FILE =====
local hasFS=type(writefile)=="function" and type(readfile)=="function" and type(isfile)=="function" and type(isfolder)=="function" and type(makefolder)=="function"
local function ensureFolders()
	if not hasFS then return end
	pcall(function() if not isfolder(ROOT) then makefolder(ROOT) end end)
	pcall(function() if not isfolder(IMPORT) then makefolder(IMPORT) end end)
end
local function readJSON(path,default)
	if not hasFS then return default end
	local ok,res=pcall(function() if isfile(path) then return HttpService:JSONDecode(readfile(path)) end end)
	if ok and res~=nil then return res end
	return default
end
local function writeJSON(path,data)
	if not hasFS then return false end
	return (pcall(function() writefile(path,HttpService:JSONEncode(data)) end))
end
local function copy(t)
	local f=setclipboard or toclipboard
	if f then return (pcall(f,t)) end
	return false
end

-- ===== UI DASAR =====
local BG=Color3.fromRGB(14,14,24)
local PANEL=Color3.fromRGB(24,24,38)
local ITEM=Color3.fromRGB(38,38,58)
local ACC=Color3.fromRGB(98,76,230)
local TXT=Color3.fromRGB(240,240,250)
local SUB=Color3.fromRGB(165,165,190)
local RB=ColorSequence.new({
	ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,80)),
	ColorSequenceKeypoint.new(0.2,Color3.fromRGB(255,200,0)),
	ColorSequenceKeypoint.new(0.4,Color3.fromRGB(0,255,120)),
	ColorSequenceKeypoint.new(0.6,Color3.fromRGB(0,200,255)),
	ColorSequenceKeypoint.new(0.8,Color3.fromRGB(150,80,255)),
	ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,80))})

local function N(class,props,parent)
	local i=Instance.new(class)
	for k,v in pairs(props or {}) do i[k]=v end
	if parent then i.Parent=parent end
	return i
end

pcall(function()
	for _,p in ipairs({game:GetService("CoreGui"),lp:FindFirstChild("PlayerGui")}) do
		if p then local o=p:FindFirstChild("RanssHub") if o then o:Destroy() end end
	end
	if gethui then local o=gethui():FindFirstChild("RanssHub") if o then o:Destroy() end end
end)
local gui=N("ScreenGui",{Name="RanssHub",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
do
	local ok=pcall(function() gui.Parent=(gethui and gethui()) or game:GetService("CoreGui") end)
	if not ok or not gui.Parent then gui.Parent=lp:WaitForChild("PlayerGui") end
end

local rainbowObjs,gradients,hue={}, {},0
local function reg(inst,prop) rainbowObjs[#rainbowObjs+1]={inst,prop} end
local function Rainbow(stroke) local g=N("UIGradient",{Color=RB},stroke) gradients[#gradients+1]=g return g end
RunService.RenderStepped:Connect(function(dt)
	hue=(hue+dt*0.15)%1
	local c=Color3.fromHSV(hue,0.75,1)
	for i=#rainbowObjs,1,-1 do
		local r=rainbowObjs[i]
		if r[1].Parent then r[1][r[2]]=c else table.remove(rainbowObjs,i) end
	end
	for i=#gradients,1,-1 do
		local g=gradients[i]
		if g.Parent then g.Rotation=(g.Rotation+dt*70)%360 else table.remove(gradients,i) end
	end
end)

local function nextOrder(p) local n=(p:GetAttribute("n") or 0)+1 p:SetAttribute("n",n) return n end
local function Corner(i,r) N("UICorner",{CornerRadius=UDim.new(0,r or 8)},i) end

-- Log
local logs,logHolder,logCount={},nil,0
local LOGCOL={info=Color3.fromRGB(190,190,215),ok=Color3.fromRGB(90,230,130),warn=Color3.fromRGB(255,210,90),error=Color3.fromRGB(255,100,100)}
local function addLogLabel(e)
	logCount=logCount+1
	local l=N("TextLabel",{Name="L"..logCount,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,
		Text="["..e.t.."] "..e.m,TextColor3=LOGCOL[e.k] or TXT,Font=Enum.Font.Code,TextSize=12,TextWrapped=true,
		TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=logCount},logHolder)
	local old=logHolder:FindFirstChild("L"..(logCount-200))
	if old then old:Destroy() end
	task.defer(function() logHolder.CanvasPosition=Vector2.new(0,1e6) end)
end
local function Log(kind,msg)
	local e={k=kind,t=os.date("%H:%M:%S"),m=tostring(msg)}
	logs[#logs+1]=e
	if #logs>200 then table.remove(logs,1) end
	if logHolder and logHolder.Parent then addLogLabel(e) end
end

local function notify(text,kind)
	local l=N("TextLabel",{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-24),Size=UDim2.fromOffset(0,32),AutomaticSize=Enum.AutomaticSize.X,
		BackgroundColor3=PANEL,Text="  "..text.."  ",TextColor3=(kind=="error") and LOGCOL.error or TXT,Font=Enum.Font.GothamBold,TextSize=13,ZIndex=200},gui)
	Corner(l,8)
	local s=N("UIStroke",{Thickness=1.5,Color=Color3.new(1,1,1)},l) Rainbow(s)
	task.delay(2.5,function() l:Destroy() end)
end

local function Btn(p,text,cb,h)
	local b=N("TextButton",{Size=UDim2.new(1,0,0,h or 30),BackgroundColor3=ITEM,Text=text,TextColor3=TXT,Font=Enum.Font.GothamBold,
		TextSize=13,BorderSizePixel=0,LayoutOrder=nextOrder(p)},p)
	Corner(b)
	if cb then b.MouseButton1Click:Connect(function()
		local ok,e=pcall(cb,b)
		if not ok then Log("error",tostring(e)) notify("Error: lihat tab Log","error") end
	end) end
	return b
end
local function Label(p,text,size,color)
	return N("TextLabel",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text=text,TextColor3=color or SUB,
		Font=Enum.Font.Gotham,TextSize=size or 12,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=nextOrder(p)},p)
end
local function Box(p,placeholder,default,h)
	local b=N("TextBox",{Size=UDim2.new(1,0,0,h or 30),BackgroundColor3=ITEM,Text=default or "",PlaceholderText=placeholder or "",
		PlaceholderColor3=SUB,TextColor3=TXT,Font=Enum.Font.Gotham,TextSize=13,ClearTextOnFocus=false,BorderSizePixel=0,LayoutOrder=nextOrder(p)},p)
	Corner(b)
	return b
end
local function Row(p,defs,h)
	local r=N("Frame",{Size=UDim2.new(1,0,0,h or 30),BackgroundTransparency=1,LayoutOrder=nextOrder(p)},p)
	N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4)},r)
	local bs={}
	for i,d in ipairs(defs) do
		local b=Btn(r,d[1],d[2])
		b.Size=UDim2.new(1/#defs,-4*(#defs-1)/#defs,1,0)
		bs[i]=b
	end
	return r,bs
end
local function Choices(p,list,onSel,default)
	local f=N("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=nextOrder(p)},p)
	N("UIGridLayout",{CellSize=UDim2.fromOffset(82,26),CellPadding=UDim2.fromOffset(4,4)},f)
	local bs={}
	local function set(name)
		for n,b in pairs(bs) do b.BackgroundColor3=(n==name) and ACC or ITEM end
	end
	for _,item in ipairs(list) do
		local name,label=item,item
		if type(item)=="table" then name,label=item[1],item[2] end
		local b=Btn(f,label,function() set(name) onSel(name) end)
		b.TextSize=12
		bs[name]=b
	end
	set(default)
	return set
end
local function Drag(handle,target)
	local info={moved=false}
	local dragging,startIn,startPos=false,nil,nil
	handle.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			dragging=true info.moved=false startIn=i.Position startPos=target.Position
			i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then dragging=false end end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
			local d=i.Position-startIn
			if d.Magnitude>6 then info.moved=true end
			target.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
		end
	end)
	return info
end

local function fmt(s)
	if s<=0 then return "habis" end
	local d=math.floor(s/86400) local h=math.floor(s%86400/3600) local m=math.floor(s%3600/60) local sc=math.floor(s%60)
	if d>0 then return string.format("%d hari %dj %dm",d,h,m) end
	return string.format("%02d:%02d:%02d",h,m,sc)
end

-- ===== SISTEM KEY =====
local function hash(s)
	local h=5381
	for i=1,#s do h=(h*33+s:byte(i))%4294967296 end
	return string.format("%08x",h)
end
local rng=Random.new()
local function makeKey(dur)
	local id=string.format("%06x",rng:NextInteger(0,16777215))
	local d=string.format("%d",dur)
	return "RNS-"..id.."-"..d.."-"..hash(id..d..SALT):sub(1,6)
end
local function parseKey(k)
	local id,d,chk=k:match("^RNS%-(%x+)%-(%d+)%-(%x+)$")
	if not id then return nil end
	if hash(id..d..SALT):sub(1,6)~=chk then return nil end
	return id,tonumber(d)
end
local used=readJSON(USEDF,{})
local function validate(k)
	k=tostring(k or ""):gsub("%s+","")
	if k=="" then return false,nil,"Masukkan key dulu" end
	if k==ownerKey() then
		if lp.Name==OWNER_NAME then return true,{owner=true,expiry=0,key=k} end
		return false,nil,"Key tidak valid"
	end
	local id,dur=parseKey(k)
	if not id then return false,nil,"Key tidak valid" end
	local rec=used[k]
	if rec then
		if rec.exp==0 or rec.exp>os.time() then return true,{expiry=rec.exp,key=k} end
		return false,nil,"Key sudah kadaluarsa, minta key baru"
	end
	local exp=(dur==0) and 0 or (os.time()+dur)
	used[k]={exp=exp}
	writeJSON(USEDF,used)
	return true,{expiry=exp,key=k}
end

-- ===== LOADING =====
local function showLoading(done)
	local fr=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=BG,ZIndex=100},gui)
	local av=N("ImageLabel",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.5,-30),Size=UDim2.fromOffset(110,110),BackgroundColor3=PANEL,BorderSizePixel=0},fr)
	Corner(av,60)
	local st=N("UIStroke",{Thickness=3,Color=Color3.new(1,1,1)},av) Rainbow(st)
	task.spawn(function()
		local ok,img=pcall(function() return Players:GetUserThumbnailAsync(lp.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
		if ok then av.Image=img end
	end)
	local nm=N("TextLabel",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,.5,35),Size=UDim2.fromOffset(300,22),BackgroundTransparency=1,
		Text=lp.DisplayName.." (@"..lp.Name..")",TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=16},fr)
	local pct=N("TextLabel",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,.5,62),Size=UDim2.fromOffset(300,24),BackgroundTransparency=1,
		Text="0%",TextColor3=TXT,Font=Enum.Font.GothamBlack,TextSize=20},fr)
	reg(pct,"TextColor3")
	local msg=N("TextLabel",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,.5,88),Size=UDim2.fromOffset(300,16),BackgroundTransparency=1,
		Text="Memulai...",TextColor3=SUB,Font=Enum.Font.Gotham,TextSize=12},fr)
	local track=N("Frame",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,.5,108),Size=UDim2.fromOffset(260,8),BackgroundColor3=ITEM,BorderSizePixel=0},fr)
	Corner(track,4)
	local bar=N("Frame",{Size=UDim2.fromScale(0,1),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},track)
	Corner(bar,4)
	local g=N("UIGradient",{Color=RB},bar) gradients[#gradients+1]=g
	local steps={{0,"Memulai..."},{20,"Menyiapkan folder..."},{45,"Membaca data..."},{70,"Memuat fitur..."},{90,"Hampir selesai..."}}
	task.spawn(function()
		ensureFolders()
		for p=0,100 do
			pct.Text=p.."%"
			bar.Size=UDim2.fromScale(p/100,1)
			for _,s in ipairs(steps) do if p>=s[1] then msg.Text=s[2] end end
			task.wait(0.025)
		end
		task.wait(0.2)
		fr:Destroy()
		done()
	end)
end

-- ===== LAYAR KEY =====
local buildMain
local function showKey(onOk,preMsg)
	local fr=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=BG,ZIndex=90},gui)
	local card=N("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(320,250),BackgroundColor3=PANEL},fr)
	Corner(card,14)
	local st=N("UIStroke",{Thickness=2.5,Color=Color3.new(1,1,1)},card) Rainbow(st)
	N("UIPadding",{PaddingLeft=UDim.new(0,16),PaddingRight=UDim.new(0,16),PaddingTop=UDim.new(0,14),PaddingBottom=UDim.new(0,14)},card)
	N("UIListLayout",{Padding=UDim.new(0,8),HorizontalAlignment=Enum.HorizontalAlignment.Center},card)
	local t=N("TextLabel",{Size=UDim2.new(1,0,0,28),BackgroundTransparency=1,Text="RANSS HUB",Font=Enum.Font.GothamBlack,TextSize=24,TextColor3=TXT,LayoutOrder=1},card)
	reg(t,"TextColor3")
	N("TextLabel",{Size=UDim2.new(1,0,0,16),BackgroundTransparency=1,Text="Masukkan key untuk melanjutkan",Font=Enum.Font.Gotham,TextSize=12,TextColor3=SUB,LayoutOrder=2},card)
	local box=Box(card,"Key...","",34) box.LayoutOrder=3
	local err=N("TextLabel",{Size=UDim2.new(1,0,0,16),BackgroundTransparency=1,Text=preMsg or "",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=LOGCOL.error,LayoutOrder=4},card)
	local go=Btn(card,"Masuk",nil,34) go.LayoutOrder=5 go.BackgroundColor3=ACC
	local ch=Btn(card,"Channel (dapatkan key)",nil,30) ch.LayoutOrder=6
	local function submit()
		local ok,info,e=validate(box.Text)
		if ok then
			writeJSON(SESSION,{key=info.key})
			fr:Destroy()
			onOk(info)
		else
			err.Text=e or "Key tidak valid"
		end
	end
	go.MouseButton1Click:Connect(submit)
	box.FocusLost:Connect(function(enter) if enter then submit() end end)
	ch.MouseButton1Click:Connect(function() err.Text=copy(CHANNEL) and "Link channel disalin" or "Clipboard tidak didukung" end)
end

-- ===== MAIN =====
function buildMain(info)
	local alive=true
	local conns={}
	local function C(sig,fn) local c=sig:Connect(fn) conns[#conns+1]=c return c end
	local cleanups={}

	local W,H=460,320
	local scale=0.9
	local minimized=false
	local holder=N("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(W*scale,H*scale),
		BackgroundColor3=BG,ClipsDescendants=true,ZIndex=10},gui)
	Corner(holder,12)
	local stroke=N("UIStroke",{Thickness=2.5,Color=Color3.new(1,1,1)},holder) Rainbow(stroke)
	local main=N("Frame",{Size=UDim2.fromOffset(W,H),BackgroundTransparency=1},holder)
	local us=N("UIScale",{Scale=scale},main)
	local function applySize()
		holder.Size=UDim2.fromOffset(W*scale,(minimized and 34 or H)*scale)
		us.Scale=scale
	end

	local bar=N("Frame",{Size=UDim2.new(1,0,0,34),BackgroundColor3=PANEL,BorderSizePixel=0},main)
	local title=N("TextLabel",{Position=UDim2.fromOffset(10,0),Size=UDim2.fromOffset(110,34),BackgroundTransparency=1,Text="Ranss Hub",
		Font=Enum.Font.GothamBlack,TextSize=16,TextColor3=TXT,TextXAlignment=Enum.TextXAlignment.Left},bar)
	reg(title,"TextColor3")
	local timeLbl=N("TextLabel",{Position=UDim2.fromOffset(120,0),Size=UDim2.new(1,-290,0,34),BackgroundTransparency=1,Text="",
		Font=Enum.Font.GothamBold,TextSize=11,TextColor3=SUB,TextXAlignment=Enum.TextXAlignment.Left},bar)
	local ctl=N("Frame",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-6,.5,0),Size=UDim2.fromOffset(164,26),BackgroundTransparency=1},bar)
	N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),HorizontalAlignment=Enum.HorizontalAlignment.Right},ctl)
	local function cb(text,fn)
		local b=N("TextButton",{Size=UDim2.fromOffset(36,26),BackgroundColor3=ITEM,Text=text,TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=14,BorderSizePixel=0},ctl)
		Corner(b,6) b.MouseButton1Click:Connect(fn) return b
	end
	cb("-",function() scale=math.max(0.55,scale-0.1) applySize() end)
	cb("+",function() scale=math.min(1.5,scale+0.1) applySize() end)
	cb("_",function() minimized=not minimized applySize() end)
	local bubble=N("TextButton",{Size=UDim2.fromOffset(46,46),Position=UDim2.new(0,14,.5,0),BackgroundColor3=PANEL,Text="R",TextColor3=TXT,
		Font=Enum.Font.GothamBlack,TextSize=22,Visible=false,ZIndex=20},gui)
	Corner(bubble,23) reg(bubble,"TextColor3")
	local bs=N("UIStroke",{Thickness=2.5,Color=Color3.new(1,1,1)},bubble) Rainbow(bs)
	local bdrag=Drag(bubble,bubble)
	bubble.MouseButton1Click:Connect(function() if bdrag.moved then return end holder.Visible=true bubble.Visible=false end)
	cb("X",function() holder.Visible=false bubble.Visible=true end)
	Drag(bar,holder)

	local tabbar=N("ScrollingFrame",{Position=UDim2.fromOffset(0,34),Size=UDim2.new(1,0,0,32),BackgroundColor3=BG,BorderSizePixel=0,
		ScrollBarThickness=0,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.X},main)
	N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),VerticalAlignment=Enum.VerticalAlignment.Center},tabbar)
	N("UIPadding",{PaddingLeft=UDim.new(0,6)},tabbar)
	local content=N("Frame",{Position=UDim2.fromOffset(0,68),Size=UDim2.new(1,0,1,-68),BackgroundTransparency=1},main)

	local pages,tabBtns={}, {}
	local function showTab(name)
		for n,p in pairs(pages) do p.Visible=(n==name) end
		for n,b in pairs(tabBtns) do b.BackgroundColor3=(n==name) and ACC or ITEM end
	end
	local function AddTab(name,scroll)
		local pg
		if scroll then
			pg=N("ScrollingFrame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,
				AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false},content)
			N("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},pg)
			N("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,10),PaddingTop=UDim.new(0,6),PaddingBottom=UDim.new(0,10)},pg)
		else
			pg=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},content)
		end
		pages[name]=pg
		local tb=N("TextButton",{Size=UDim2.new(0,0,0,24),AutomaticSize=Enum.AutomaticSize.X,BackgroundColor3=ITEM,Text=name,TextColor3=TXT,
			Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0},tabbar)
		Corner(tb,6) N("UIPadding",{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)},tb)
		tb.MouseButton1Click:Connect(function() showTab(name) end)
		tabBtns[name]=tb
		return pg
	end

	-- ========== TERRAIN ==========
	local TP=AddTab("Terrain",true)
	local T={on=false,shape="block",mat="Grass",size=16,items=readJSON(TFILE,{}),sel=0,restore=true}
	if type(T.items)~="table" then T.items={} end
	local MATS={"Grass","Ground","LeafyGrass","Sand","Rock","Mud","Snow","Water","Slate","Basalt","Ice","Asphalt","Cobblestone","Concrete","Limestone","Pavement","Sandstone","WoodPlanks","Salt","Glacier","CrackedLava","Brick"}
	local MLABEL={Grass="Rumput",Ground="Tanah",LeafyGrass="Daun",Sand="Pasir",Rock="Batu",Mud="Lumpur",Snow="Salju",Water="Air",WoodPlanks="Kayu",Brick="Bata",Cobblestone="Kerikil",Concrete="Beton",Pavement="Aspal2",Limestone="Kapur",CrackedLava="Lava",Glacier="Gletser",Basalt="Basalt",Ice="Es",Slate="Slate",Asphalt="Aspal",Sandstone="Batupasir",Salt="Garam"}
	local function fill(it,matName)
		local m=Enum.Material.Grass
		pcall(function() m=Enum.Material[matName or it.m] end)
		local c=Vector3.new(it.x,it.y,it.z)
		local s=it.size
		if it.s=="ball" then terrain:FillBall(c,s/2,m)
		elseif it.s=="cyl" then terrain:FillCylinder(CFrame.new(c),s,s/2,m)
		else terrain:FillBlock(CFrame.new(c),Vector3.new(s,s,s),m) end
	end
	local function refillAll() for _,it in ipairs(T.items) do pcall(fill,it) end end
	local function saveT() writeJSON(TFILE,T.items) end
	local marker=N("Part",{Name="RanssMarker",Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Transparency=1,Size=Vector3.new(4,4,4)},workspace)
	local sb=N("SelectionBox",{LineThickness=0.08},marker) reg(sb,"Color3")
	cleanups[#cleanups+1]=function() marker:Destroy() end
	local tInfo=Label(TP,"",12,TXT)
	local function updateMarker()
		local it=T.items[T.sel]
		if it then
			marker.Size=Vector3.new(it.size,it.size,it.size)
			marker.Position=Vector3.new(it.x,it.y,it.z)
			sb.Adornee=marker
			tInfo.Text=string.format("Terrain: %d | Terpilih #%d (%s, %s, %d)\nPos: %.0f, %.0f, %.0f",#T.items,T.sel,it.s,MLABEL[it.m] or it.m,it.size,it.x,it.y,it.z)
		else
			sb.Adornee=nil
			tInfo.Text="Terrain: "..#T.items.." | Belum ada yang dipilih"
		end
	end
	local function removeItem(idx)
		local it=table.remove(T.items,idx)
		if not it then return end
		pcall(fill,it,"Air")
		refillAll()
		T.sel=math.min(T.sel,#T.items)
		saveT() updateMarker()
	end
	local tbtn
	tbtn=Btn(TP,"Terrain: OFF  (aktifkan lalu tap di map)",function(b)
		T.on=not T.on
		b.Text=T.on and "Terrain: ON  (tap di map untuk menaruh)" or "Terrain: OFF  (aktifkan lalu tap di map)"
		b.BackgroundColor3=T.on and Color3.fromRGB(0,150,70) or ITEM
	end,34)
	Label(TP,"Bentuk:")
	Choices(TP,{{"block","Kotak"},{"ball","Bulat"},{"cyl","Tabung"}},function(v) T.shape=v end,"block")
	Label(TP,"Material:")
	local mlist={}
	for _,m in ipairs(MATS) do mlist[#mlist+1]={m,MLABEL[m] or m} end
	Choices(TP,mlist,function(v) T.mat=v end,"Grass")
	local sizeBox=Box(TP,"Ukuran (4-200)",tostring(T.size))
	sizeBox.FocusLost:Connect(function() local n=tonumber(sizeBox.Text) if n then T.size=math.clamp(math.floor(n),4,200) end sizeBox.Text=tostring(T.size) end)
	Row(TP,{{"Taruh di kakiku",function()
		local hrp=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local p=hrp.Position-Vector3.new(0,T.size/2+3,0)
		local it={s=T.shape,x=p.X,y=p.Y,z=p.Z,size=T.size,m=T.mat}
		fill(it) T.items[#T.items+1]=it T.sel=#T.items saveT() updateMarker()
	end},{"Undo",function() if #T.items>0 then removeItem(#T.items) end end}})
	Row(TP,{{"< Sebelumnya",function() if #T.items>0 then T.sel=(T.sel-2)%#T.items+1 updateMarker() end end},
		{"Berikutnya >",function() if #T.items>0 then T.sel=T.sel%#T.items+1 updateMarker() end end}})
	Label(TP,"Geser terrain terpilih (langkah):")
	local stepBox=Box(TP,"Langkah","4")
	local function step() return tonumber(stepBox.Text) or 4 end
	local function mv(dx,dy,dz)
		local it=T.items[T.sel]
		if not it then notify("Pilih terrain dulu") return end
		pcall(fill,it,"Air")
		it.x=it.x+dx it.y=it.y+dy it.z=it.z+dz
		refillAll() saveT() updateMarker()
	end
	Row(TP,{{"X -",function() mv(-step(),0,0) end},{"X +",function() mv(step(),0,0) end},{"Y -",function() mv(0,-step(),0) end},{"Y +",function() mv(0,step(),0) end},{"Z -",function() mv(0,0,-step()) end},{"Z +",function() mv(0,0,step()) end}})
	Row(TP,{{"Tarik ke posisiku",function()
		local it=T.items[T.sel] local hrp=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if it and hrp then local p=hrp.Position pcall(fill,it,"Air") it.x,it.y,it.z=p.X,p.Y-it.size/2-3,p.Z refillAll() saveT() updateMarker() end
	end},{"Hapus terpilih",function() if T.items[T.sel] then removeItem(T.sel) end end}})
	Row(TP,{{"Hapus SEMUA buatanku",function()
		for _,it in ipairs(T.items) do pcall(fill,it,"Air") end
		T.items={} T.sel=0 saveT() updateMarker()
	end},{"Auto-pulih: ON",function(b) T.restore=not T.restore b.Text="Auto-pulih: "..(T.restore and "ON" or "OFF") end}})
	Label(TP,"Terrain hanya terlihat di layarmu (client). Tersimpan di folder Ranss dan otomatis dipasang lagi saat script dijalankan di game yang sama.")
	updateMarker()

	task.spawn(function() -- muat terrain tersimpan
		for i,it in ipairs(T.items) do pcall(fill,it) if i%4==0 then task.wait() end end
		if #T.items>0 then Log("ok","Terrain tersimpan dipasang: "..#T.items) end
	end)
	task.spawn(function() -- pulihkan jika hilang
		while alive do
			task.wait(15)
			if T.restore and alive then for i,it in ipairs(T.items) do pcall(fill,it) if i%4==0 then task.wait() end end end
		end
	end)
	local downPos,downT
	C(UIS.InputBegan,function(i,gp)
		if gp then downPos=nil return end
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			downPos=Vector2.new(i.Position.X,i.Position.Y) downT=os.clock()
		end
	end)
	C(UIS.InputEnded,function(i)
		if not downPos then return end
		if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
		local up=Vector2.new(i.Position.X,i.Position.Y)
		local ok=(up-downPos).Magnitude<12 and os.clock()-downT<0.4
		downPos=nil
		if not ok or not T.on then return end
		local cam=workspace.CurrentCamera
		local ray=cam:ScreenPointToRay(up.X,up.Y)
		local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude
		local ex={marker} if lp.Character then ex[#ex+1]=lp.Character end
		rp.FilterDescendantsInstances=ex
		local r=workspace:Raycast(ray.Origin,ray.Direction*2000,rp)
		local pos
		if r then pos=r.Position+r.Normal*(T.size/2) else pos=ray.Origin+ray.Direction*60 end
		local it={s=T.shape,x=pos.X,y=pos.Y,z=pos.Z,size=T.size,m=T.mat}
		local okf,e=pcall(fill,it)
		if not okf then Log("error","Terrain: "..tostring(e)) return end
		T.items[#T.items+1]=it T.sel=#T.items saveT() updateMarker()
	end)

	-- ========== IMPORT ==========
	local IP=AddTab("Import",true)
	local moveFront=true
	local imported={}
	local function placeObjs(objs,folderName,move)
		local folder=N("Folder",{Name=folderName},workspace)
		local hrp=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		local base=hrp and (hrp.CFrame*CFrame.new(0,0,-12)) or CFrame.new(0,10,0)
		for _,o in ipairs(objs) do
			o.Parent=folder
			if move then pcall(function() if o:IsA("Model") then o:PivotTo(base) elseif o:IsA("BasePart") then o.CFrame=base end end) end
		end
		return folder
	end
	Label(IP,"Taruh file .rbxm / .rbxl / .rbxmx di folder Ranss atau Ranss/BuatanMuRbxmRbxl (folder executor, dibuat otomatis).",12)
	local listF=N("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=100},IP)
	N("UIListLayout",{Padding=UDim.new(0,4)},listF)
	local function importFile(path,name)
		Log("info","Import: "..path)
		notify("Mengimpor "..name.."...")
		task.spawn(function()
			local ok,res=pcall(function()
				local ca=getcustomasset or getsynasset
				if not ca then error("Executor tidak punya getcustomasset") end
				return game:GetObjects(ca(path))
			end)
			if not ok then Log("error","Import gagal ("..name.."): "..tostring(res)) notify("Import gagal, lihat Log","error") return end
			local f=placeObjs(res,name,moveFront)
			imported[#imported+1]=f
			Log("ok","Import berhasil: "..name.." ("..#res.." objek)")
			notify("Berhasil: "..name)
		end)
	end
	local function refreshList()
		for _,c in ipairs(listF:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		ensureFolders()
		local found=0
		for _,dir in ipairs({ROOT,IMPORT}) do
			local ok,files=pcall(function() return listfiles(dir) end)
			if ok then
				for _,path in ipairs(files) do
					local low=path:lower()
					if low:match("%.rbxm$") or low:match("%.rbxl$") or low:match("%.rbxmx$") or low:match("%.rbxlx$") then
						found=found+1
						local name=path:match("([^/\\]+)$") or path
						local r=N("Frame",{Size=UDim2.new(1,0,0,30),BackgroundColor3=PANEL,LayoutOrder=found},listF) Corner(r,6)
						N("TextLabel",{Size=UDim2.new(1,-90,1,0),Position=UDim2.fromOffset(8,0),BackgroundTransparency=1,Text=name,TextColor3=TXT,Font=Enum.Font.Gotham,
							TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},r)
						local b=N("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-4,.5,0),Size=UDim2.fromOffset(76,24),BackgroundColor3=ACC,Text="Import",
							TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0},r) Corner(b,6)
						b.MouseButton1Click:Connect(function() importFile(path,name) end)
					end
				end
			end
		end
		if found==0 then N("TextLabel",{Size=UDim2.new(1,0,0,24),BackgroundTransparency=1,Text="Belum ada file.",TextColor3=SUB,Font=Enum.Font.Gotham,TextSize=12},listF) end
	end
	Row(IP,{{"Segarkan daftar",refreshList},{"Pindah ke depanku: ON",function(b) moveFront=not moveFront b.Text="Pindah ke depanku: "..(moveFront and "ON" or "OFF") end}})
	Row(IP,{{"Hapus import terakhir",function() local f=table.remove(imported) if f then f:Destroy() end end}})
	IP:FindFirstChildOfClass("UIListLayout") -- noop
	refreshList()
	Label(IP,"Catatan: .rbxm umumnya berhasil. .rbxl (map penuh) tergantung executor dan sering gagal lewat GetObjects, cek tab Log.")

	-- ========== SCRIPT ==========
	local SP=AddTab("Script",true)
	Label(SP,"Tulis / tempel script lalu jalankan. Error muncul di tab Log.")
	local ed=N("TextBox",{Size=UDim2.new(1,0,0,140),BackgroundColor3=Color3.fromRGB(10,10,18),Text="",PlaceholderText="-- script di sini",PlaceholderColor3=SUB,
		TextColor3=TXT,Font=Enum.Font.Code,TextSize=12,MultiLine=true,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,
		TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,BorderSizePixel=0,LayoutOrder=nextOrder(SP)},SP)
	Corner(ed)
	Row(SP,{{"Jalankan",function()
		local f,err=loadstring(ed.Text)
		if not f then Log("error","Syntax: "..tostring(err)) notify("Syntax error, lihat Log","error") return end
		local ok,e=xpcall(f,function(m) return debug.traceback(tostring(m),2) end)
		if ok then Log("ok","Script dijalankan") notify("Script dijalankan") else Log("error","Runtime: "..tostring(e)) notify("Runtime error, lihat Log","error") end
	end},{"Hapus",function() ed.Text="" end},{"Salin",function() copy(ed.Text) notify("Disalin") end}})

	-- ========== LOG ==========
	local LP=AddTab("Log",false)
	logHolder=N("ScrollingFrame",{Position=UDim2.fromOffset(8,6),Size=UDim2.new(1,-16,1,-44),BackgroundColor3=Color3.fromRGB(10,10,18),BorderSizePixel=0,
		ScrollBarThickness=4,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},LP)
	Corner(logHolder)
	N("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder},logHolder)
	N("UIPadding",{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6),PaddingTop=UDim.new(0,4)},logHolder)
	local lrow=N("Frame",{Position=UDim2.new(0,8,1,-32),Size=UDim2.new(1,-16,0,28),BackgroundTransparency=1},LP)
	N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4)},lrow)
	local b1=Btn(lrow,"Bersihkan",function() logs={} for _,c in ipairs(logHolder:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end end) b1.Size=UDim2.new(.5,-2,1,0)
	local b2=Btn(lrow,"Salin log",function() local t={} for _,e in ipairs(logs) do t[#t+1]="["..e.t.."] "..e.m end copy(table.concat(t,"\n")) notify("Log disalin") end) b2.Size=UDim2.new(.5,-2,1,0)
	for _,e in ipairs(logs) do addLogLabel(e) end
	C(LogService.MessageOut,function(msg,typ)
		if typ==Enum.MessageType.MessageError then Log("error","[Game] "..msg) end
	end)

	-- ========== EXPLORER ==========
	local EP=AddTab("Explorer",false)
	local selInst
	local expanded={}
	local ebar=N("Frame",{Position=UDim2.fromOffset(6,4),Size=UDim2.new(1,-12,0,28),BackgroundTransparency=1},EP)
	N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4)},ebar)
	local einfo=N("TextLabel",{Position=UDim2.fromOffset(8,34),Size=UDim2.new(1,-16,0,18),BackgroundTransparency=1,Text="Pilih objek",TextColor3=SUB,Font=Enum.Font.Code,
		TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},EP)
	local tree=N("ScrollingFrame",{Position=UDim2.fromOffset(6,54),Size=UDim2.new(1,-12,1,-60),BackgroundColor3=Color3.fromRGB(10,10,18),BorderSizePixel=0,
		ScrollBarThickness=4,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},EP)
	Corner(tree) N("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder},tree)
	local viewer=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=BG,Visible=false,ZIndex=5},EP)
	local vtext=N("ScrollingFrame",{Position=UDim2.fromOffset(6,34),Size=UDim2.new(1,-12,1,-40),BackgroundColor3=Color3.fromRGB(10,10,18),BorderSizePixel=0,
		ScrollBarThickness=4,AutomaticCanvasSize=Enum.AutomaticSize.XY,CanvasSize=UDim2.new(),ZIndex=5},viewer)
	Corner(vtext)
	local vbox=N("TextBox",{Size=UDim2.new(0,0,0,0),AutomaticSize=Enum.AutomaticSize.XY,BackgroundTransparency=1,Text="",TextColor3=TXT,Font=Enum.Font.Code,TextSize=12,
		MultiLine=true,TextEditable=false,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=5},vtext)
	local vbar=N("Frame",{Position=UDim2.fromOffset(6,4),Size=UDim2.new(1,-12,0,28),BackgroundTransparency=1,ZIndex=5},viewer)
	N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4)},vbar)
	local function ebtn(parent,text,fn,w)
		local b=N("TextButton",{Size=UDim2.new(0,w or 80,1,0),BackgroundColor3=ITEM,Text=text,TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0,ZIndex=5},parent)
		Corner(b,6) b.MouseButton1Click:Connect(function() local ok,e=pcall(fn) if not ok then Log("error",tostring(e)) notify("Error, lihat Log","error") end end) return b
	end
	ebtn(vbar,"Tutup",function() viewer.Visible=false end,70)
	ebtn(vbar,"Salin",function() copy(vbox.Text) notify("Source disalin") end,70)
	local roots={}
	for _,n in ipairs({"Workspace","Players","Lighting","ReplicatedFirst","ReplicatedStorage","StarterGui","StarterPack","StarterPlayer","SoundService","Teams","ServerScriptService","ServerStorage"}) do
		local ok,s=pcall(game.GetService,game,n)
		if ok and s then roots[#roots+1]=s end
	end
	local rebuild
	local function addRow(inst,depth,order)
		local kids=0
		pcall(function() kids=#inst:GetChildren() end)
		local arrow=(kids>0) and (expanded[inst] and "v " or "> ") or "  "
		local isScript=false pcall(function() isScript=inst:IsA("LuaSourceContainer") end)
		local nm,cn="?","?" pcall(function() nm=inst.Name cn=inst.ClassName end)
		local b=N("TextButton",{Size=UDim2.new(1,0,0,22),BackgroundColor3=(selInst==inst) and ACC or Color3.fromRGB(10,10,18),BackgroundTransparency=(selInst==inst) and 0 or 1,
			Text=string.rep("    ",depth)..arrow..nm.."  ["..cn.."]",TextColor3=isScript and Color3.fromRGB(120,230,255) or TXT,Font=Enum.Font.Code,TextSize=12,
			TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0,LayoutOrder=order},tree)
		b.MouseButton1Click:Connect(function()
			selInst=inst
			if kids>0 then expanded[inst]=not expanded[inst] end
			local fn="" pcall(function() fn=inst:GetFullName() end)
			einfo.Text=cn..": "..fn
			rebuild()
		end)
	end
	rebuild=function()
		local pos=tree.CanvasPosition
		for _,c in ipairs(tree:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local order=0
		local function walk(inst,depth)
			order=order+1 addRow(inst,depth,order)
			if expanded[inst] then
				local ok,kids=pcall(function() return inst:GetChildren() end)
				if ok then
					for i,k in ipairs(kids) do
						if i>250 then order=order+1 N("TextLabel",{Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Text=string.rep("    ",depth+1).."... ("..(#kids-250).." lagi tidak ditampilkan)",TextColor3=SUB,Font=Enum.Font.Code,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=order},tree) break end
						walk(k,depth+1)
					end
				end
			end
		end
		for _,r in ipairs(roots) do walk(r,0) end
		tree.CanvasPosition=pos
	end
	ebtn(ebar,"Segarkan",rebuild,70)
	ebtn(ebar,"Salin path",function() if selInst then copy("game."..selInst:GetFullName()) notify("Path disalin") end end,76)
	ebtn(ebar,"Hapus",function() if selInst then local s=selInst selInst=nil s:Destroy() rebuild() notify("Dihapus (client)") end end,60)
	ebtn(ebar,"Lihat script",function()
		if not selInst then notify("Pilih script dulu") return end
		if not selInst:IsA("LuaSourceContainer") then notify("Bukan script") return end
		local src
		local ok=pcall(function() src=selInst.Source end)
		if not ok or not src or src=="" then
			if decompile then
				local ok2,res=pcall(decompile,selInst)
				src=ok2 and res or ("-- decompile gagal: "..tostring(res))
			else src="-- Executor tidak mendukung decompile / Source tidak bisa dibaca" end
		end
		local full=src
		if #src>15000 then src=src:sub(1,15000).."\n-- ... dipotong (terlalu panjang). Tombol Salin menyalin versi penuh." end
		vbox.Text=src
		viewer.Visible=true
		local old=copy
		vbox:SetAttribute("full",full)
	end,92)
	ebtn(ebar,"Properti",function()
		if selInst then
			local t={} pcall(function() t[#t+1]="Nama: "..selInst.Name t[#t+1]="Class: "..selInst.ClassName t[#t+1]="Parent: "..tostring(selInst.Parent) t[#t+1]="Anak: "..#selInst:GetChildren() end)
			Log("info",table.concat(t," | ")) notify(table.concat(t," | "))
		end
	end,70)
	-- Salin script memakai versi penuh
	for _,c in ipairs(vbar:GetChildren()) do
		if c:IsA("TextButton") and c.Text=="Salin" then
			c.MouseButton1Click:Connect(function() local f=vbox:GetAttribute("full") if f then copy(f) end end)
		end
	end
	rebuild()

	-- ========== TOOLBOX ==========
	local XP=AddTab("Toolbox",true)
	local WEB="https://create.roblox.com/store/models"
	Label(XP,"Toolbox: cari model dari Creator Store. Insert memasukkan ke map (client).")
	local qBox=Box(XP,"Cari model (mis. car, tree)...","")
	local tbStatus=Label(XP,"Siap.",12,TXT)
	local grid=N("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=50},XP)
	N("UIGridLayout",{CellSize=UDim2.fromOffset(104,150),CellPadding=UDim2.fromOffset(6,6)},grid)
	local function httpGet(url)
		local req=(syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
		if not req then error("Executor tidak punya fungsi request") end
		local r=req({Url=url,Method="GET"})
		if not r or not (r.Success or r.StatusCode==200) then error("HTTP gagal: "..tostring(r and r.StatusCode)) end
		return r.Body
	end
	local function insertAsset(id)
		tbStatus.Text="Memasukkan "..id.."..."
		task.spawn(function()
			local ok,res=pcall(function() return game:GetObjects("rbxassetid://"..id) end)
			if not ok then tbStatus.Text="Gagal insert" Log("error","Insert "..id..": "..tostring(res)) notify("Insert gagal, lihat Log","error") return end
			local f=placeObjs(res,"Toolbox_"..id,true) imported[#imported+1]=f
			tbStatus.Text="Berhasil insert "..id Log("ok","Insert model "..id)
		end)
	end
	local function addCell(id,name)
		local c=N("Frame",{BackgroundColor3=PANEL,BorderSizePixel=0},grid) Corner(c,8)
		N("ImageLabel",{Position=UDim2.fromOffset(4,4),Size=UDim2.new(1,-8,0,84),BackgroundColor3=ITEM,BorderSizePixel=0,Image="rbxthumb://type=Asset&id="..id.."&w=150&h=150"},c)
		N("TextLabel",{Position=UDim2.fromOffset(4,90),Size=UDim2.new(1,-8,0,20),BackgroundTransparency=1,Text=name,TextColor3=TXT,Font=Enum.Font.Gotham,TextSize=11,TextTruncate=Enum.TextTruncate.AtEnd},c)
		local a=N("TextButton",{Position=UDim2.fromOffset(4,114),Size=UDim2.new(.5,-6,0,30),BackgroundColor3=ACC,Text="Insert",TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=11,BorderSizePixel=0},c) Corner(a,6)
		local b=N("TextButton",{Position=UDim2.new(.5,2,0,114),Size=UDim2.new(.5,-6,0,30),BackgroundColor3=ITEM,Text="Salin ID",TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=11,BorderSizePixel=0},c) Corner(b,6)
		a.MouseButton1Click:Connect(function() insertAsset(id) end)
		b.MouseButton1Click:Connect(function() copy(id) notify("ID disalin: "..id) end)
	end
	local function search(q)
		tbStatus.Text="Memuat..."
		for _,c in ipairs(grid:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		task.spawn(function()
			local ok,err=pcall(function()
				local url="https://apis.roblox.com/toolbox-service/v1/marketplace/10?limit=30&pageNumber=0&keyword="..HttpService:UrlEncode(q)
				local data=HttpService:JSONDecode(httpGet(url))
				local ids={}
				for _,v in ipairs(data.data or {}) do ids[#ids+1]=tostring(v.id or (v.asset and v.asset.id)) end
				if #ids==0 then tbStatus.Text="Tidak ada hasil" return end
				local names={}
				pcall(function()
					local d=HttpService:JSONDecode(httpGet("https://apis.roblox.com/toolbox-service/v1/items/details?assetIds="..table.concat(ids,",")))
					for _,v in ipairs(d.data or {}) do local a=v.asset or v names[tostring(a.id)]=a.name end
				end)
				for _,id in ipairs(ids) do addCell(id,names[id] or ("ID "..id)) end
				tbStatus.Text=#ids.." hasil"
			end)
			if not ok then tbStatus.Text="Gagal memuat. Pakai Insert by ID atau salin link web." Log("error","Toolbox: "..tostring(err)) end
		end)
	end
	local sb2=Row(XP,{{"Cari",function() search(qBox.Text) end},{"Salin link web",function() copy(WEB.."?keyword="..HttpService:UrlEncode(qBox.Text)) notify("Link web disalin") end}})
	sb2.LayoutOrder=3 qBox.LayoutOrder=2
	local idBox=Box(XP,"Insert by ID model","") idBox.LayoutOrder=4
	local irow=Row(XP,{{"Insert ID",function() local id=idBox.Text:gsub("%D","") if id~="" then insertAsset(id) end end},{"Salin ID",function() copy(idBox.Text) notify("Disalin") end}})
	irow.LayoutOrder=5 tbStatus.LayoutOrder=6

	-- ========== PLAYER ==========
	local PP=AddTab("Player",true)
	local function hum() return lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") end
	local function hrp() return lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") end
	local wsBox=Box(PP,"WalkSpeed","16") local jpBox=Box(PP,"JumpPower","50")
	Row(PP,{{"Set speed & jump",function() local h=hum() if h then h.WalkSpeed=tonumber(wsBox.Text) or 16 h.UseJumpPower=true h.JumpPower=tonumber(jpBox.Text) or 50 end end},
		{"Reset",function() local h=hum() if h then h.WalkSpeed=16 h.JumpPower=50 wsBox.Text="16" jpBox.Text="50" end end}})
	local fly,flySpeed,bv,bg=false,60,nil,nil
	local function stopFly()
		if bv then bv:Destroy() bv=nil end if bg then bg:Destroy() bg=nil end
		local h=hum() if h then h.PlatformStand=false end
	end
	Btn(PP,"Fly: OFF",function(b)
		fly=not fly b.Text="Fly: "..(fly and "ON" or "OFF") b.BackgroundColor3=fly and Color3.fromRGB(0,150,70) or ITEM
		if not fly then stopFly() end
	end)
	local fsBox=Box(PP,"Kecepatan fly","60") fsBox.FocusLost:Connect(function() flySpeed=tonumber(fsBox.Text) or 60 end)
	C(RunService.RenderStepped,function()
		if not fly then return end
		local r,h,cam=hrp(),hum(),workspace.CurrentCamera
		if not r or not h then return end
		if not bv or bv.Parent~=r then
			stopFly()
			bv=N("BodyVelocity",{MaxForce=Vector3.new(1e6,1e6,1e6),Velocity=Vector3.zero},r)
			bg=N("BodyGyro",{MaxTorque=Vector3.new(1e6,1e6,1e6),P=1e4},r)
		end
		h.PlatformStand=true
		local md=h.MoveDirection
		local look=cam.CFrame.LookVector
		local flat=Vector3.new(look.X,0,look.Z)
		if flat.Magnitude>0 then flat=flat.Unit end
		local fwd=md:Dot(flat)
		bv.Velocity=md*flySpeed+Vector3.new(0,look.Y*fwd*flySpeed,0)
		bg.CFrame=cam.CFrame
	end)
	local noclip=false
	Btn(PP,"Noclip: OFF",function(b) noclip=not noclip b.Text="Noclip: "..(noclip and "ON" or "OFF") b.BackgroundColor3=noclip and Color3.fromRGB(0,150,70) or ITEM end)
	C(RunService.Stepped,function()
		if noclip and lp.Character then for _,p in ipairs(lp.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end end
	end)
	local ij=false
	Btn(PP,"Infinite Jump: OFF",function(b) ij=not ij b.Text="Infinite Jump: "..(ij and "ON" or "OFF") b.BackgroundColor3=ij and Color3.fromRGB(0,150,70) or ITEM end)
	C(UIS.JumpRequest,function() if ij then local h=hum() if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end)
	local fb,orig=false,nil
	Btn(PP,"Fullbright: OFF",function(b)
		fb=not fb b.Text="Fullbright: "..(fb and "ON" or "OFF") b.BackgroundColor3=fb and Color3.fromRGB(0,150,70) or ITEM
		if fb then
			orig={Lighting.Brightness,Lighting.ClockTime,Lighting.FogEnd,Lighting.GlobalShadows,Lighting.Ambient}
			Lighting.Brightness=2 Lighting.ClockTime=14 Lighting.FogEnd=1e6 Lighting.GlobalShadows=false Lighting.Ambient=Color3.fromRGB(170,170,170)
		elseif orig then
			Lighting.Brightness,Lighting.ClockTime,Lighting.FogEnd,Lighting.GlobalShadows,Lighting.Ambient=orig[1],orig[2],orig[3],orig[4],orig[5]
		end
	end)
	Row(PP,{{"Rejoin",function() TeleportService:Teleport(game.PlaceId,lp) end},{"Salin Place ID",function() copy(tostring(game.PlaceId)) notify("Place ID disalin") end}})
	cleanups[#cleanups+1]=function() fly=false stopFly() noclip=false ij=false end

	-- ========== ADMIN (owner) ==========
	if info.owner then
		local AP=AddTab("Admin",true)
		Label(AP,"Admin Panel: buat key untuk player. Durasi dihitung sejak key pertama kali dipakai.",12,TXT)
		local UN={{"Menit",60},{"Jam",3600},{"Hari",86400},{"Minggu",604800},{"Bulan",2592000},{"Tahun",31536000}}
		local sel="Jam"
		local ul={} for _,u in ipairs(UN) do ul[#ul+1]=u[1] end ul[#ul+1]="Unlimited"
		Choices(AP,ul,function(v) sel=v end,"Jam")
		local amt=Box(AP,"Jumlah","1")
		local out=Label(AP,"Key terakhir: -",12,TXT)
		local gen=readJSON(GENF,{})
		local listK=N("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=99},AP)
		N("UIListLayout",{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder},listK)
		local function renderKeys()
			for _,c in ipairs(listK:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
			for i=#gen,math.max(1,#gen-14),-1 do
				local g=gen[i]
				local b=N("TextButton",{Size=UDim2.new(1,0,0,26),BackgroundColor3=PANEL,Text=g.label.."  "..g.key,TextColor3=TXT,Font=Enum.Font.Code,TextSize=11,
					TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0,LayoutOrder=#gen-i},listK)
				Corner(b,6) N("UIPadding",{PaddingLeft=UDim.new(0,6)},b)
				b.MouseButton1Click:Connect(function() copy(g.key) notify("Key disalin") end)
			end
		end
		Btn(AP,"Buat Key",function()
			local dur,label
			if sel=="Unlimited" then dur=0 label="Unlimited"
			else
				local n=tonumber(amt.Text)
				if not n or n<=0 then notify("Jumlah tidak valid","error") return end
				local mult for _,u in ipairs(UN) do if u[1]==sel then mult=u[2] end end
				dur=math.floor(n*mult) label=amt.Text.." "..sel
			end
			local k=makeKey(dur)
			gen[#gen+1]={key=k,label=label} writeJSON(GENF,gen)
			out.Text="Key terakhir ("..label.."): "..k
			copy(k) notify("Key dibuat & disalin") renderKeys()
		end,34).BackgroundColor3=ACC
		Row(AP,{{"Salin key terakhir",function() if #gen>0 then copy(gen[#gen].key) notify("Disalin") end end},{"Hapus daftar",function() gen={} writeJSON(GENF,gen) renderKeys() end}})
		Label(AP,"Ketuk key di daftar untuk menyalin. Daftar tersimpan di folder Ranss.")
		renderKeys()
	end

	-- ========== ABOUT ==========
	local AB=AddTab("About",true)
	local al=N("TextLabel",{Size=UDim2.new(1,0,0,40),BackgroundTransparency=1,Text="By Rangga - Ranss404",Font=Enum.Font.GothamBlack,TextSize=22,TextColor3=TXT,LayoutOrder=nextOrder(AB)},AB)
	reg(al,"TextColor3")
	Btn(AB,"Channel",function() notify(copy(CHANNEL) and "Link channel disalin" or "Clipboard tidak didukung") end,34).BackgroundColor3=ACC
	Label(AB,"Ranss Hub v1.0\nUser: "..lp.Name..(info.owner and " (Owner)" or ""))

	showTab("Terrain")
	applySize()

	-- ===== waktu key =====
	local function shutdown(msg)
		alive=false
		for _,c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		for _,f in ipairs(cleanups) do pcall(f) end
		logHolder=nil
		holder:Destroy() bubble:Destroy()
		if msg then
			writeJSON(SESSION,{})
			showKey(buildMain,msg)
		end
	end
	task.spawn(function()
		while alive do
			if info.owner then timeLbl.Text="Owner | Unlimited"
			elseif info.expiry==0 then timeLbl.Text="Unlimited"
			else
				local left=info.expiry-os.time()
				if left<=0 then shutdown("Waktu key habis, masukkan key baru") return end
				timeLbl.Text="Sisa: "..fmt(left)
			end
			task.wait(1)
		end
	end)
	Log("ok","Ranss Hub siap. Folder: "..ROOT.." dan "..IMPORT)
	if not hasFS then Log("warn","Executor tidak mendukung file system: simpan/import tidak tersedia") end
end

-- ===== MULAI =====
showLoading(function()
	local sess=readJSON(SESSION,nil)
	if type(sess)=="table" and sess.key then
		local ok,info=validate(sess.key)
		if ok then buildMain(info) return end
	end
	showKey(buildMain)
end)
