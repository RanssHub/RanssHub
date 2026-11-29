--[[ Ranss Hub v2.0 | By Rangga - Ranss404 ]]
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local Lighting=game:GetService("Lighting")
local LogService=game:GetService("LogService")
local TeleportService=game:GetService("TeleportService")
local TweenService=game:GetService("TweenService")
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
local CUTF=ROOT.."/cutscene_"..tostring(game.PlaceId)..".json"
local AIF=ROOT.."/ai.json"
-- Isi dengan URL Firebase Realtime Database (tanpa "/" di akhir) agar Chat/Feedback aktif.
-- Contoh: "https://namaproject-default-rtdb.firebaseio.com"
local FIREBASE_URL=""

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

local function httpReq(method,url,body,headers)
	local req=(syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
	if not req then error("Executor tidak punya fungsi request") end
	return req({Url=url,Method=method,Headers=headers,Body=body})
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
local rbConn=RunService.RenderStepped:Connect(function(dt)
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
	local card=N("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(320,290),BackgroundColor3=PANEL},fr)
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
	N("TextLabel",{Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,Text="Dengan memakai script ini, username dan status onlinemu terlihat oleh owner (fitur chat).",Font=Enum.Font.Gotham,TextSize=10,TextColor3=SUB,TextWrapped=true,LayoutOrder=7},card)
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
	local shutdown
	local X={}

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
	local ctl=N("Frame",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-6,.5,0),Size=UDim2.fromOffset(122,26),BackgroundTransparency=1},bar)
	N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),HorizontalAlignment=Enum.HorizontalAlignment.Right},ctl)
	local function cb(text,fn)
		local b=N("TextButton",{Size=UDim2.fromOffset(26,26),BackgroundColor3=ITEM,Text=text,TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=14,BorderSizePixel=0},ctl)
		Corner(b,13) b.MouseButton1Click:Connect(fn) return b
	end
	cb("-",function() scale=math.max(0.55,scale-0.1) applySize() end)
	cb("+",function() scale=math.min(1.5,scale+0.1) applySize() end)
	cb("_",function() minimized=not minimized applySize() end)
	local bubble=N("TextButton",{Size=UDim2.fromOffset(46,46),Position=UDim2.new(0,14,.5,0),BackgroundColor3=PANEL,Text="R",TextColor3=TXT,
		Font=Enum.Font.GothamBlack,TextSize=22,Visible=false,ZIndex=20},gui)
	Corner(bubble,100) reg(bubble,"TextColor3")
	local bs=N("UIStroke",{Thickness=2.5,Color=Color3.new(1,1,1)},bubble) Rainbow(bs)
	local bdrag=Drag(bubble,bubble)
	bubble.MouseButton1Click:Connect(function() if bdrag.moved then return end holder.Visible=true bubble.Visible=false end)
	local function askClose()
		local ov=N("TextButton",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.45,Text="",AutoButtonColor=false,ZIndex=150},gui)
		local card=N("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(300,150),BackgroundColor3=PANEL},ov)
		Corner(card,16)
		local st2=N("UIStroke",{Thickness=2,Color=Color3.new(1,1,1)},card) Rainbow(st2)
		N("TextLabel",{Position=UDim2.fromOffset(14,14),Size=UDim2.new(1,-28,0,60),BackgroundTransparency=1,Text="Apakah kamu ingin menghapus RanssHub?",TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=16,TextWrapped=true},card)
		local function pill(txt,pos,col,fn)
			local b=N("TextButton",{Position=pos,Size=UDim2.new(.5,-20,0,36),BackgroundColor3=col,Text=txt,TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=14,BorderSizePixel=0},card)
			Corner(b,18) b.MouseButton1Click:Connect(fn)
		end
		pill("Iya",UDim2.new(0,14,1,-52),Color3.fromRGB(200,60,70),function()
			ov:Destroy()
			shutdown(nil)
			rbConn:Disconnect()
			gui:Destroy()
		end)
		pill("Tidak",UDim2.new(.5,6,1,-52),ITEM,function()
			ov:Destroy()
			holder.Visible=false bubble.Visible=true
		end)
	end
	cb("X",askClose)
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
	do
	local Sel={}
	local SELCOL=Color3.fromRGB(40,62,130)
	local function selToggle(inst,on)
		if on==nil then on=not Sel[inst] end
		if on then
			if Sel[inst] then return end
			local ok,box=pcall(function()
				return N("SelectionBox",{Adornee=inst,LineThickness=0.05,Color3=Color3.fromRGB(0,200,255),SurfaceTransparency=0.88,SurfaceColor3=Color3.fromRGB(0,200,255)},gui)
			end)
			Sel[inst]=ok and box or true
		else
			local b=Sel[inst]
			if typeof(b)=="Instance" then b:Destroy() end
			Sel[inst]=nil
		end
	end
	local function selList()
		local l={}
		for i in pairs(Sel) do
			local okp=false
			pcall(function() okp=(i.Parent~=nil) end)
			if okp then l[#l+1]=i else selToggle(i,false) end
		end
		return l
	end
	local function selClear() for i in pairs(Sel) do selToggle(i,false) end end
	local function selCount() local n=0 for _ in pairs(Sel) do n=n+1 end return n end
	X.selToggle,X.selList,X.selClear,X.selCount=selToggle,selList,selClear,selCount
	cleanups[#cleanups+1]=selClear

	local EP=AddTab("Explorer",false)
	local multi,focus=false,nil
	local rows,dots,baseCol,expanded={}, {}, {}, {}
	local rebuild
	local einfo
	local function paint()
		for i,r in pairs(rows) do
			r.BackgroundColor3=Sel[i] and SELCOL or baseCol[i]
			if dots[i] then dots[i].Visible=(Sel[i]~=nil) end
		end
		local fn=""
		if focus then pcall(function() fn=focus.ClassName..": "..focus:GetFullName() end) end
		einfo.Text=selCount().." dipilih | "..fn
	end
	local function mkBar(y,defs)
		local r=Row(EP,defs,26)
		r.Position=UDim2.fromOffset(6,y) r.Size=UDim2.new(1,-12,0,26)
		return r
	end
	local vfull=""
	local viewer
	local vbox
	local function viewScript()
		local s=focus
		if not s then notify("Pilih script dulu") return end
		if not s:IsA("LuaSourceContainer") then notify("Bukan script") return end
		local src
		pcall(function() src=s.Source end)
		if not src or src=="" then
			if decompile then
				local ok2,res=pcall(decompile,s)
				src=ok2 and res or ("-- decompile gagal: "..tostring(res))
			else
				src="-- Executor tidak mendukung decompile / Source tidak bisa dibaca"
			end
		end
		vfull=src
		local shown=src
		if #shown>15000 then shown=shown:sub(1,15000).."\n-- ... dipotong. Tombol Salin menyalin versi penuh." end
		vbox.Text=shown
		viewer.Visible=true
	end
	mkBar(4,{{"Segarkan",function() rebuild() end},
		{"Pilih Banyak: OFF",function(b) multi=not multi b.Text="Pilih Banyak: "..(multi and "ON" or "OFF") b.BackgroundColor3=multi and ACC or ITEM end},
		{"Kosongkan",function() selClear() paint() end}})
	mkBar(32,{{"Salin path",function() if focus then copy("game."..focus:GetFullName()) notify("Path disalin") end end},
		{"Lihat script",viewScript},
		{"Properti",function()
			if focus then
				local t={}
				pcall(function() t={"Nama: "..focus.Name,"Class: "..focus.ClassName,"Parent: "..tostring(focus.Parent),"Anak: "..#focus:GetChildren()} end)
				Log("info",table.concat(t," | ")) notify(table.concat(t," | "))
			end
		end},
		{"Hapus",function()
			for _,i in ipairs(selList()) do pcall(function() i:Destroy() end) end
			selClear() focus=nil rebuild() notify("Dihapus (client)")
		end}})
	einfo=N("TextLabel",{Position=UDim2.fromOffset(8,60),Size=UDim2.new(1,-16,0,18),BackgroundTransparency=1,Text="0 dipilih",TextColor3=SUB,Font=Enum.Font.Code,
		TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},EP)
	local tree=N("ScrollingFrame",{Position=UDim2.fromOffset(6,80),Size=UDim2.new(1,-12,1,-86),BackgroundColor3=Color3.fromRGB(12,12,20),BorderSizePixel=0,
		ScrollBarThickness=4,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},EP)
	Corner(tree,10) N("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder},tree)

	viewer=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=BG,Visible=false,ZIndex=5},EP)
	local vtext=N("ScrollingFrame",{Position=UDim2.fromOffset(6,36),Size=UDim2.new(1,-12,1,-42),BackgroundColor3=Color3.fromRGB(10,10,18),BorderSizePixel=0,
		ScrollBarThickness=4,AutomaticCanvasSize=Enum.AutomaticSize.XY,CanvasSize=UDim2.new()},viewer)
	Corner(vtext)
	vbox=N("TextBox",{Size=UDim2.new(0,0,0,0),AutomaticSize=Enum.AutomaticSize.XY,BackgroundTransparency=1,Text="",TextColor3=TXT,Font=Enum.Font.Code,TextSize=12,
		MultiLine=true,TextEditable=false,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},vtext)
	local vb=Row(viewer,{{"Tutup",function() viewer.Visible=false end},{"Salin",function() copy(vfull) notify("Source disalin") end}},26)
	vb.Position=UDim2.fromOffset(6,6) vb.Size=UDim2.new(1,-12,0,26)

	local roots={}
	for _,n in ipairs({"Workspace","Players","Lighting","ReplicatedFirst","ReplicatedStorage","StarterGui","StarterPack","StarterPlayer","SoundService","Teams","ServerScriptService","ServerStorage"}) do
		local ok,sv=pcall(game.GetService,game,n)
		if ok and sv then roots[#roots+1]=sv end
	end
	local ICON={Workspace={"W",Color3.fromRGB(70,150,255)},Folder={"F",Color3.fromRGB(235,185,55)},Model={"M",Color3.fromRGB(85,200,120)},
		Script={"S",Color3.fromRGB(70,200,225)},LocalScript={"LS",Color3.fromRGB(70,160,240)},ModuleScript={"MS",Color3.fromRGB(150,110,240)},
		Players={"Pl",Color3.fromRGB(240,130,90)},Lighting={"Li",Color3.fromRGB(255,220,90)},ReplicatedStorage={"RS",Color3.fromRGB(110,210,180)},
		ReplicatedFirst={"RF",Color3.fromRGB(110,210,180)},StarterGui={"SG",Color3.fromRGB(240,120,190)},StarterPack={"SK",Color3.fromRGB(240,120,190)},
		StarterPlayer={"SP",Color3.fromRGB(240,120,190)},SoundService={"So",Color3.fromRGB(180,140,255)},Teams={"Te",Color3.fromRGB(240,130,90)},
		ServerStorage={"SS",Color3.fromRGB(140,140,160)},ServerScriptService={"SV",Color3.fromRGB(140,140,160)},Camera={"Ca",Color3.fromRGB(200,200,210)},
		Terrain={"T",Color3.fromRGB(120,200,90)},RemoteEvent={"RE",Color3.fromRGB(255,150,80)},RemoteFunction={"RF",Color3.fromRGB(255,150,80)}}
	local function iconFor(inst)
		local cn=inst.ClassName
		if ICON[cn] then return ICON[cn][1],ICON[cn][2] end
		if inst:IsA("BasePart") then return "P",Color3.fromRGB(120,130,255) end
		if inst:IsA("LuaSourceContainer") then return "S",Color3.fromRGB(70,200,225) end
		if inst:IsA("GuiBase") then return "UI",Color3.fromRGB(240,120,190) end
		if inst:IsA("ValueBase") then return "V",Color3.fromRGB(200,200,120) end
		if inst:IsA("Light") then return "Li",Color3.fromRGB(255,220,90) end
		if inst:IsA("Sound") then return "So",Color3.fromRGB(180,140,255) end
		return cn:sub(1,1),Color3.fromRGB(150,150,170)
	end
	local function addRow(inst,depth,order)
		local kids=0
		pcall(function() kids=#inst:GetChildren() end)
		local nm,cn="?","?"
		pcall(function() nm=inst.Name cn=inst.ClassName end)
		local letter,col="?",Color3.fromRGB(150,150,170)
		local okI,l2,c2=pcall(iconFor,inst)
		if okI then letter,col=l2,c2 end
		local base=(order%2==0) and Color3.fromRGB(20,20,32) or Color3.fromRGB(27,27,42)
		baseCol[inst]=base
		local row=N("TextButton",{Size=UDim2.new(1,0,0,26),BackgroundColor3=Sel[inst] and SELCOL or base,Text="",AutoButtonColor=false,BorderSizePixel=0,LayoutOrder=order},tree)
		rows[inst]=row
		local x=4+depth*14
		if kids>0 then
			local ar=N("TextButton",{Position=UDim2.fromOffset(x,3),Size=UDim2.fromOffset(20,20),BackgroundTransparency=1,Text=expanded[inst] and "v" or ">",TextColor3=SUB,Font=Enum.Font.GothamBold,TextSize=12},row)
			ar.MouseButton1Click:Connect(function() expanded[inst]=not expanded[inst] rebuild() end)
		end
		local ic=N("TextLabel",{Position=UDim2.fromOffset(x+22,4),Size=UDim2.fromOffset(18,18),BackgroundColor3=col,Text=letter,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBlack,TextSize=9},row)
		Corner(ic,5)
		N("TextLabel",{Position=UDim2.fromOffset(x+46,0),Size=UDim2.new(1,-(x+46)-96,1,0),BackgroundTransparency=1,Text=nm,TextColor3=TXT,Font=Enum.Font.Gotham,TextSize=12,
			TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},row)
		N("TextLabel",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-22,0,0),Size=UDim2.fromOffset(74,26),BackgroundTransparency=1,Text=cn,TextColor3=SUB,Font=Enum.Font.Code,TextSize=9,
			TextXAlignment=Enum.TextXAlignment.Right,TextTruncate=Enum.TextTruncate.AtEnd},row)
		local dot=N("Frame",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-6,.5,0),Size=UDim2.fromOffset(10,10),BackgroundColor3=Color3.fromRGB(0,200,255),Visible=(Sel[inst]~=nil)},row)
		Corner(dot,5)
		dots[inst]=dot
		row.MouseButton1Click:Connect(function()
			focus=inst
			if multi then selToggle(inst) else selClear() selToggle(inst,true) end
			paint()
		end)
	end
	rebuild=function()
		local pos=tree.CanvasPosition
		for _,c in ipairs(tree:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		rows,dots,baseCol={}, {}, {}
		local order=0
		local function walk(inst,depth)
			order=order+1
			addRow(inst,depth,order)
			if expanded[inst] then
				local ok,kids=pcall(function() return inst:GetChildren() end)
				if ok then
					for i,k in ipairs(kids) do
						if i>250 then
							order=order+1
							N("TextLabel",{Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Text="... ("..(#kids-250).." lagi tidak ditampilkan)",TextColor3=SUB,Font=Enum.Font.Code,TextSize=11,LayoutOrder=order},tree)
							break
						end
						walk(k,depth+1)
					end
				end
			end
		end
		for _,r in ipairs(roots) do walk(r,0) end
		paint()
		tree.CanvasPosition=pos
	end
	rebuild()
	end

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

	-- ========== EDIT ==========
	do
	local selToggle,selList,selClear,selCount=X.selToggle,X.selList,X.selClear,X.selCount
	local EDP=AddTab("Edit",true)
	local E={pick=false,model=true,shape="block",color="Putih"}
	local COLS={Merah=Color3.fromRGB(255,60,60),Hijau=Color3.fromRGB(60,220,100),Biru=Color3.fromRGB(70,120,255),Kuning=Color3.fromRGB(255,220,60),
		Putih=Color3.fromRGB(245,245,245),Hitam=Color3.fromRGB(25,25,25),Abu=Color3.fromRGB(140,140,150),Ungu=Color3.fromRGB(160,90,240)}
	local function eachSel(fn)
		for _,i in ipairs(selList()) do
			local ok,e=pcall(fn,i)
			if not ok then Log("error","Edit: "..tostring(e)) end
		end
	end
	local function pivotOf(i) if i:IsA("Model") then return i:GetPivot() elseif i:IsA("BasePart") then return i.CFrame end end
	local function setPivot(i,cf) if i:IsA("Model") then i:PivotTo(cf) elseif i:IsA("BasePart") then i.CFrame=cf end end
	local function partsOf(i)
		local t={}
		if i:IsA("BasePart") then t[1]=i end
		for _,d in ipairs(i:GetDescendants()) do if d:IsA("BasePart") then t[#t+1]=d end end
		return t
	end
	Label(EDP,"Pilih objek lewat tab Explorer (Pilih Banyak) atau aktifkan Mode Pilih lalu ketuk objek di map. Perubahan hanya terlihat di layarmu.")
	Btn(EDP,"Mode Pilih (tap map): OFF",function(b) E.pick=not E.pick b.Text="Mode Pilih (tap map): "..(E.pick and "ON" or "OFF") b.BackgroundColor3=E.pick and ACC or ITEM end)
	Btn(EDP,"Pilih Model utuh: ON",function(b) E.model=not E.model b.Text="Pilih Model utuh: "..(E.model and "ON" or "OFF") b.BackgroundColor3=E.model and ACC or ITEM end).BackgroundColor3=ACC
	local selInfo=Label(EDP,"Terpilih: 0",12,TXT)
	task.spawn(function() while alive do selInfo.Text="Terpilih: "..selCount() task.wait(0.5) end end)
	local stepB,degB,sclB
	local function mv(v) eachSel(function(i) local p=pivotOf(i) if p then setPivot(i,p+v) end end) end
	local function st() return tonumber(stepB.Text) or 2 end
	local function rot(ax,sign)
		local d=math.rad(tonumber(degB.Text) or 15)*sign
		local r=CFrame.Angles(ax.X*d,ax.Y*d,ax.Z*d)
		eachSel(function(i) local p=pivotOf(i) if p then setPivot(i,p*r) end end)
	end
	local function scl(f)
		eachSel(function(i)
			if i:IsA("Model") then i:ScaleTo(i:GetScale()*f)
			elseif i:IsA("BasePart") then i.Size=i.Size*f end
		end)
	end
	local function stretch(axis,f)
		eachSel(function(i)
			if i:IsA("BasePart") then
				local z=i.Size
				i.Size=Vector3.new(axis=="X" and z.X*f or z.X,axis=="Y" and z.Y*f or z.Y,axis=="Z" and z.Z*f or z.Z)
			end
		end)
	end
	Row(EDP,{{"Kosongkan",function() selClear() end},{"Hapus",function() eachSel(function(i) i:Destroy() end) selClear() end},
		{"Duplikat",function()
			local new={}
			eachSel(function(i)
				local c=i:Clone()
				c.Parent=i.Parent
				local p=pivotOf(c) if p then setPivot(c,p+Vector3.new(st(),0,0)) end
				new[#new+1]=c
			end)
			selClear()
			for _,c in ipairs(new) do selToggle(c,true) end
		end}})
	Label(EDP,"Geser (Move)")
	stepB=Box(EDP,"Langkah (studs)","2")
	Row(EDP,{{"X -",function() mv(Vector3.new(-st(),0,0)) end},{"X +",function() mv(Vector3.new(st(),0,0)) end},
		{"Y -",function() mv(Vector3.new(0,-st(),0)) end},{"Y +",function() mv(Vector3.new(0,st(),0)) end},
		{"Z -",function() mv(Vector3.new(0,0,-st())) end},{"Z +",function() mv(Vector3.new(0,0,st())) end}})
	Label(EDP,"Rotasi (derajat)")
	degB=Box(EDP,"Derajat","15")
	Row(EDP,{{"RX -",function() rot(Vector3.new(1,0,0),-1) end},{"RX +",function() rot(Vector3.new(1,0,0),1) end},
		{"RY -",function() rot(Vector3.new(0,1,0),-1) end},{"RY +",function() rot(Vector3.new(0,1,0),1) end},
		{"RZ -",function() rot(Vector3.new(0,0,1),-1) end},{"RZ +",function() rot(Vector3.new(0,0,1),1) end}})
	Label(EDP,"Skala (faktor)")
	sclB=Box(EDP,"Faktor","1.1")
	local function sf() local f=tonumber(sclB.Text) or 1.1 if f<=0 then f=1.1 end return f end
	Row(EDP,{{"Perbesar",function() scl(sf()) end},{"Perkecil",function() scl(1/sf()) end}})
	Row(EDP,{{"X +",function() stretch("X",sf()) end},{"X -",function() stretch("X",1/sf()) end},
		{"Y +",function() stretch("Y",sf()) end},{"Y -",function() stretch("Y",1/sf()) end},
		{"Z +",function() stretch("Z",sf()) end},{"Z -",function() stretch("Z",1/sf()) end}})
	Label(EDP,"Insert Part")
	Choices(EDP,{{"block","Kotak"},{"ball","Bulat"},{"cyl","Silinder"},{"wedge","Baji"}},function(v) E.shape=v end,"block")
	local psz=Box(EDP,"Ukuran part","4")
	local cl={}
	for n in pairs(COLS) do cl[#cl+1]=n end
	table.sort(cl)
	Choices(EDP,cl,function(v) E.color=v end,"Putih")
	Row(EDP,{{"Insert Part",function()
		local sz=math.clamp(tonumber(psz.Text) or 4,0.2,500)
		local p=Instance.new(E.shape=="wedge" and "WedgePart" or "Part")
		if E.shape=="ball" then p.Shape=Enum.PartType.Ball elseif E.shape=="cyl" then p.Shape=Enum.PartType.Cylinder end
		p.Anchored=true p.Size=Vector3.new(sz,sz,sz) p.Color=COLS[E.color] p.Material=Enum.Material.SmoothPlastic p.Name="RanssPart"
		p.CFrame=workspace.CurrentCamera.CFrame*CFrame.new(0,0,-(sz+10))
		p.Parent=workspace
		selClear() selToggle(p,true)
	end},{"Warnai terpilih",function() eachSel(function(i) for _,pt in ipairs(partsOf(i)) do pt.Color=COLS[E.color] end end) end}})
	Row(EDP,{{"Anchor",function() eachSel(function(i) for _,pt in ipairs(partsOf(i)) do pt.Anchored=true end end) end},
		{"Unanchor",function() eachSel(function(i) for _,pt in ipairs(partsOf(i)) do pt.Anchored=false end end) end},
		{"Collide ON",function() eachSel(function(i) for _,pt in ipairs(partsOf(i)) do pt.CanCollide=true end end) end},
		{"Collide OFF",function() eachSel(function(i) for _,pt in ipairs(partsOf(i)) do pt.CanCollide=false end end) end}})
	local pd,pt0
	C(UIS.InputBegan,function(i,gp)
		if gp then pd=nil return end
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			pd=Vector2.new(i.Position.X,i.Position.Y) pt0=os.clock()
		end
	end)
	C(UIS.InputEnded,function(i)
		if not pd then return end
		if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
		local up=Vector2.new(i.Position.X,i.Position.Y)
		local ok=(up-pd).Magnitude<12 and os.clock()-pt0<0.4
		pd=nil
		if not ok or not E.pick then return end
		local ray=workspace.CurrentCamera:ScreenPointToRay(up.X,up.Y)
		local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude
		local ex={marker}
		if lp.Character then ex[#ex+1]=lp.Character end
		rp.FilterDescendantsInstances=ex
		local r=workspace:Raycast(ray.Origin,ray.Direction*2000,rp)
		if not r then return end
		local t=r.Instance
		if t==terrain then notify("Itu terrain") return end
		if E.model then
			local m=t:FindFirstAncestorOfClass("Model")
			if m then t=m end
		end
		selToggle(t)
	end)
	end

	-- ========== SIMPAN ==========
	do
	local selList=X.selList
	local SV=AddTab("Simpan",true)
	Label(SV,"Hasil disimpan ke folder "..IMPORT..". Hanya bagian yang terlihat di client yang tersimpan (script server tidak ikut). Simpan hanya konten milikmu atau yang kamu berhak.")
	local nameBox=Box(SV,"Nama file","MapKu")
	local stat=Label(SV,"Siap.",12,TXT)
	local function doSave(kind)
		if type(saveinstance)~="function" then error("Executor tidak punya saveinstance") end
		local nm=nameBox.Text:gsub("[^%w_%-]","")
		if nm=="" then nm="Ranss_"..os.time() end
		ensureFolders()
		local base=IMPORT.."/"..nm
		local attempts
		if kind=="rbxm" then
			local list=selList()
			if #list==0 then notify("Pilih objek di Explorer dulu") return end
			attempts={
				function() return saveinstance({FileName=base,ExtraInstances=list,mode="invalid",Decompile=true,ReadMe=false,Binary=true}) end,
				function() return saveinstance({FileName=base,ExtraInstances=list,mode="invalid",ReadMe=false}) end}
		else
			attempts={
				function() return saveinstance({FileName=base,mode="optimized",Decompile=true,ReadMe=false,Binary=true}) end,
				function() return saveinstance({FileName=base}) end,
				function() return saveinstance() end}
		end
		stat.Text="Menyimpan... (bisa lama)"
		task.spawn(function()
			local ok,err
			for _,f in ipairs(attempts) do
				ok,err=pcall(f)
				if ok then break end
			end
			if ok then
				stat.Text="Selesai. Cek folder "..IMPORT
				Log("ok","Save "..kind..": "..nm)
				refreshList()
			else
				stat.Text="Gagal (lihat Log)"
				Log("error","Save: "..tostring(err))
			end
		end)
	end
	Btn(SV,"Simpan objek terpilih (.rbxm)",function() doSave("rbxm") end,34).BackgroundColor3=ACC
	Btn(SV,"Simpan game (.rbxl)",function() doSave("rbxl") end,34)
	Label(SV,"Pilih banyak objek di tab Explorer (Pilih Banyak: ON). Ekstensi akhir ditentukan executor (bisa .rbxm/.rbxmx/.rbxl/.rbxlx).")
	end

	-- ========== CUTSCENE ==========
	do
	local CUP=AddTab("Cutscene",true)
	local cuts=readJSON(CUTF,{})
	if type(cuts)~="table" then cuts={} end
	local cutFolder
	local previewing=false
	local cutList
	local refreshCuts
	local function saveCuts() writeJSON(CUTF,cuts) end
	local function syncParts()
		if cutFolder then cutFolder:Destroy() end
		cutFolder=N("Folder",{Name="RanssCutscene"},workspace)
		for i,c in ipairs(cuts) do
			local p=N("Part",{Name="Cut"..i,Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Size=Vector3.new(2,2,3),Transparency=0.5,
				Color=Color3.fromRGB(255,170,60),Material=Enum.Material.Neon},cutFolder)
			p.CFrame=CFrame.new(table.unpack(c.c))
			local bb=N("BillboardGui",{Size=UDim2.fromOffset(90,22),StudsOffset=Vector3.new(0,2.5,0),AlwaysOnTop=true},p)
			N("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="Cut"..i.." ("..tostring(c.d).."s)",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=12},bb)
		end
	end
	local function addCut(cf,d) cuts[#cuts+1]={c={cf:GetComponents()},d=d or 3} end
	local function commit() saveCuts() syncParts() refreshCuts() end
	X.addCut,X.commitCuts=addCut,commit
	cleanups[#cleanups+1]=function()
		if cutFolder then cutFolder:Destroy() end
		pcall(function() lp.PlayerGui.AdminCutGui:Destroy() end)
	end
	local function cutCF(c) return CFrame.new(table.unpack(c.c)) end
	local function preview()
		if previewing or #cuts==0 then return end
		previewing=true
		local cam=workspace.CurrentCamera
		cam.CameraType=Enum.CameraType.Scriptable
		for i,c in ipairs(cuts) do
			if not alive then break end
			if i==1 then
				cam.CFrame=cutCF(c)
				task.wait(c.d)
			else
				local tw=TweenService:Create(cam,TweenInfo.new(c.d,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=cutCF(c)})
				tw:Play()
				tw.Completed:Wait()
			end
		end
		cam.CameraType=Enum.CameraType.Custom
		previewing=false
	end

	local SERVER_SRC=[==[
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local OWNER_ID=__OWNER__
local ev=RS:FindFirstChild("RanssCutsceneEvent")
if not ev then
	ev=Instance.new("RemoteEvent")
	ev.Name="RanssCutsceneEvent"
	ev.Parent=RS
end
local busy=false
local function isOwner(p)
	return p.UserId==OWNER_ID or (game.CreatorType==Enum.CreatorType.User and p.UserId==game.CreatorId)
end
local function total()
	local t=0
	local pts=workspace:FindFirstChild("CutscenePoints")
	if pts then
		for _,p in ipairs(pts:GetChildren()) do
			local d=p:FindFirstChild("Duration")
			t+=d and d.Value or 3
		end
	end
	return t
end
ev.OnServerEvent:Connect(function(p)
	if busy or not isOwner(p) then return end
	busy=true
	ev:FireAllClients()
	task.delay(total()+1,function() busy=false end)
end)
]==]
	local CLIENT_SRC=[==[
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local TS=game:GetService("TweenService")
local player=Players.LocalPlayer
local btn=script.Parent
local OWNER_ID=__OWNER__
if player.UserId==OWNER_ID or (game.CreatorType==Enum.CreatorType.User and player.UserId==game.CreatorId) then
	btn.Visible=true
end
local ev=RS:WaitForChild("RanssCutsceneEvent")
btn.MouseButton1Click:Connect(function() ev:FireServer() end)
local playing=false
local function play()
	if playing then return end
	local pts=workspace:FindFirstChild("CutscenePoints")
	if not pts then return end
	local list={}
	for _,p in ipairs(pts:GetChildren()) do
		local n=tonumber(p.Name:match("^Cut(%d+)$"))
		if n then list[#list+1]={n=n,p=p} end
	end
	table.sort(list,function(a,b) return a.n<b.n end)
	if #list==0 then return end
	playing=true
	local wasVisible=btn.Visible
	btn.Visible=false
	local cam=workspace.CurrentCamera
	cam.CameraType=Enum.CameraType.Scriptable
	for i,e in ipairs(list) do
		local dv=e.p:FindFirstChild("Duration")
		local d=dv and dv.Value or 3
		if i==1 then
			cam.CFrame=e.p.CFrame
			task.wait(d)
		else
			local tw=TS:Create(cam,TweenInfo.new(d,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=e.p.CFrame})
			tw:Play()
			tw.Completed:Wait()
		end
	end
	cam.CameraType=Enum.CameraType.Custom
	btn.Visible=wasVisible
	playing=false
end
ev.OnClientEvent:Connect(play)
]==]

	Label(CUP,"Atur titik kamera Cut1, Cut2, ... (angka di label = durasi detik). Preview di sini, atau Ekspor ke Studio: kit berisi CutscenePoints, script server, dan AdminCutGui dengan RunButton yang hanya tampil untuk pemilik.")
	local nBox=Box(CUP,"Jumlah Cut","4")
	Row(CUP,{{"Buat N Cut di depan kamera",function()
		local n=math.clamp(math.floor(tonumber(nBox.Text) or 4),1,30)
		local cam=workspace.CurrentCamera
		for i=1,n do addCut(cam.CFrame*CFrame.new(0,0,-12*i),3) end
		commit()
	end},{"+1 Cut di kamera",function() addCut(workspace.CurrentCamera.CFrame,3) commit() end}})
	Row(CUP,{{"Preview",function() task.spawn(preview) end},{"Hapus semua",function() cuts={} commit() end}})
	local ownerBox=Box(CUP,"User ID pemilik",tostring(lp.UserId))
	Row(CUP,{{"Uji: pasang AdminCutGui",function()
		local owner=tonumber(ownerBox.Text) or lp.UserId
		local pg=lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui")
		local old=pg:FindFirstChild("AdminCutGui")
		if old then old:Destroy() end
		local g=N("ScreenGui",{Name="AdminCutGui",ResetOnSpawn=false},pg)
		local b=N("TextButton",{Name="RunButton",Visible=false,Size=UDim2.fromOffset(150,44),Position=UDim2.new(1,-170,0,20),Text="Run Cutscene",BackgroundColor3=ACC,TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=14},g)
		Corner(b,22)
		b.Visible=(lp.UserId==owner)
		b.MouseButton1Click:Connect(function() task.spawn(preview) end)
		notify(b.Visible and "RunButton tampil (kamu pemilik)" or "RunButton tersembunyi (bukan pemilik)")
	end},{"Ekspor ke Studio (.rbxmx)",function()
		if not hasFS then error("Executor tidak mendukung file system") end
		if #cuts==0 then notify("Buat Cut dulu") return end
		local owner=tostring(math.floor(tonumber(ownerBox.Text) or lp.UserId))
		local refN=0
		local function ref() refN=refN+1 return "RBX"..refN end
		local x={}
		local function add(t) x[#x+1]=t end
		add('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">')
		add('<Item class="Folder" referent="'..ref()..'"><Properties><string name="Name">CutscenePoints</string></Properties>')
		for i,c in ipairs(cuts) do
			local f={}
			for k=1,12 do f[k]=string.format("%.5f",c.c[k]) end
			add('<Item class="Part" referent="'..ref()..'"><Properties><string name="Name">Cut'..i..'</string>')
			add('<bool name="Anchored">true</bool><bool name="CanCollide">false</bool><bool name="CanQuery">false</bool><bool name="CanTouch">false</bool>')
			add('<float name="Transparency">1</float><Vector3 name="size"><X>2</X><Y>2</Y><Z>3</Z></Vector3>')
			add('<CoordinateFrame name="CFrame"><X>'..f[1]..'</X><Y>'..f[2]..'</Y><Z>'..f[3]..'</Z><R00>'..f[4]..'</R00><R01>'..f[5]..'</R01><R02>'..f[6]..'</R02><R10>'..f[7]..'</R10><R11>'..f[8]..'</R11><R12>'..f[9]..'</R12><R20>'..f[10]..'</R20><R21>'..f[11]..'</R21><R22>'..f[12]..'</R22></CoordinateFrame></Properties>')
			add('<Item class="NumberValue" referent="'..ref()..'"><Properties><string name="Name">Duration</string><double name="Value">'..tostring(c.d)..'</double></Properties></Item>')
			add('</Item>')
		end
		add('</Item>')
		add('<Item class="Script" referent="'..ref()..'"><Properties><string name="Name">CutsceneServer</string><ProtectedString name="Source"><![CDATA['..SERVER_SRC:gsub("__OWNER__",owner)..']]></ProtectedString></Properties></Item>')
		add('<Item class="ScreenGui" referent="'..ref()..'"><Properties><string name="Name">AdminCutGui</string><bool name="ResetOnSpawn">false</bool></Properties>')
		add('<Item class="TextButton" referent="'..ref()..'"><Properties><string name="Name">RunButton</string><bool name="Visible">false</bool><string name="Text">Run Cutscene</string>')
		add('<UDim2 name="Size"><XS>0</XS><XO>150</XO><YS>0</YS><YO>44</YO></UDim2><UDim2 name="Position"><XS>1</XS><XO>-170</XO><YS>0</YS><YO>20</YO></UDim2>')
		add('<Color3 name="BackgroundColor3"><R>0.38</R><G>0.3</G><B>0.9</B></Color3><Color3 name="TextColor3"><R>1</R><G>1</G><B>1</B></Color3></Properties>')
		add('<Item class="LocalScript" referent="'..ref()..'"><Properties><string name="Name">CutsceneClient</string><ProtectedString name="Source"><![CDATA['..CLIENT_SRC:gsub("__OWNER__",owner)..']]></ProtectedString></Properties></Item>')
		add('</Item></Item></roblox>')
		ensureFolders()
		writefile(IMPORT.."/AdminCutsceneKit.rbxmx",table.concat(x,"\n"))
		refreshList()
		Log("ok","Kit cutscene diekspor: "..IMPORT.."/AdminCutsceneKit.rbxmx")
		notify("Diekspor ke "..IMPORT)
	end}})
	Label(CUP,"Di Studio: klik kanan Workspace > Insert from File > AdminCutsceneKit.rbxmx. Pindahkan CutsceneServer ke ServerScriptService dan AdminCutGui ke StarterGui. CutscenePoints tetap di Workspace; durasi bisa diedit lewat NumberValue Duration.")
	cutList=N("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=50},CUP)
	N("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},cutList)
	refreshCuts=function()
		for _,c in ipairs(cutList:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i,c in ipairs(cuts) do
			local f=N("Frame",{Size=UDim2.new(1,0,0,58),BackgroundColor3=PANEL,LayoutOrder=i},cutList)
			Corner(f,8)
			N("TextLabel",{Position=UDim2.fromOffset(8,2),Size=UDim2.new(.5,0,0,22),BackgroundTransparency=1,Text="Cut"..i,TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left},f)
			local db=N("TextBox",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-6,0,3),Size=UDim2.fromOffset(80,22),BackgroundColor3=ITEM,Text=tostring(c.d),PlaceholderText="detik",TextColor3=TXT,Font=Enum.Font.Gotham,TextSize=12,ClearTextOnFocus=false,BorderSizePixel=0},f)
			Corner(db,6)
			db.FocusLost:Connect(function()
				local n=tonumber(db.Text)
				if n and n>0 then c.d=n commit() else db.Text=tostring(c.d) end
			end)
			local r=Row(f,{{"Lihat",function()
				local cam=workspace.CurrentCamera
				cam.CameraType=Enum.CameraType.Scriptable
				cam.CFrame=cutCF(c)
				task.delay(2,function() if not previewing then cam.CameraType=Enum.CameraType.Custom end end)
			end},{"Pakai kamera",function() c.c={workspace.CurrentCamera.CFrame:GetComponents()} commit() end},
			{"Hapus",function() table.remove(cuts,i) commit() end}},24)
			r.Position=UDim2.fromOffset(6,28) r.Size=UDim2.new(1,-12,0,24)
		end
	end
	syncParts() refreshCuts()
	end

	-- ========== PLUGIN ==========
	do
	local PLG=AddTab("Plugin",false)
	local plugins={}
	local selP
	local autoRun=false
	local pst
	local phone=N("Frame",{Position=UDim2.fromOffset(10,6),Size=UDim2.fromOffset(170,238),BackgroundColor3=Color3.fromRGB(10,10,18)},PLG)
	Corner(phone,24)
	local ps=N("UIStroke",{Thickness=3,Color=Color3.new(1,1,1)},phone) Rainbow(ps)
	local notch=N("Frame",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,6),Size=UDim2.fromOffset(50,8),BackgroundColor3=ITEM,BorderSizePixel=0},phone)
	Corner(notch,4)
	local clock=N("TextLabel",{Position=UDim2.fromOffset(16,18),Size=UDim2.fromOffset(60,14),BackgroundTransparency=1,Text="",TextColor3=SUB,Font=Enum.Font.GothamBold,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left},phone)
	N("TextLabel",{Position=UDim2.fromOffset(14,32),Size=UDim2.new(1,-28,0,18),BackgroundTransparency=1,Text="Plugin",TextColor3=TXT,Font=Enum.Font.GothamBlack,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},phone)
	task.spawn(function() while alive do clock.Text=os.date("%H:%M") task.wait(10) end end)
	local grid=N("ScrollingFrame",{Position=UDim2.fromOffset(10,56),Size=UDim2.new(1,-20,1,-66),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,
		AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},phone)
	N("UIGridLayout",{CellSize=UDim2.fromOffset(46,58),CellPadding=UDim2.fromOffset(6,6)},grid)
	local side=N("Frame",{Position=UDim2.fromOffset(190,6),Size=UDim2.new(1,-200,1,-12),BackgroundTransparency=1},PLG)
	N("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},side)
	local function mk()
		return setmetatable({},{__index=function() return mk() end,__call=function() return mk() end})
	end
	local function runPlugin(p)
		local stub=mk()
		local ran=0
		for _,sc in ipairs(p.f:GetDescendants()) do
			if sc:IsA("Script") or sc:IsA("LocalScript") then
				local src
				pcall(function() src=sc.Source end)
				if (not src or src=="") and decompile then pcall(function() src=decompile(sc) end) end
				if src and src~="" then
					local fn,err=loadstring(src)
					if fn then
						pcall(function() setfenv(fn,setmetatable({plugin=stub,script=sc},{__index=(getgenv and getgenv()) or _G})) end)
						task.spawn(function()
							local ok,e=pcall(fn)
							if not ok then Log("error","Plugin "..sc.Name..": "..tostring(e)) end
						end)
						ran=ran+1
					else
						Log("error","Plugin "..sc.Name.." syntax: "..tostring(err))
					end
				else
					Log("warn","Plugin "..sc.Name..": source tidak terbaca")
				end
			end
		end
		pst.Text="Dijalankan: "..ran.." script"
		Log("info","Plugin "..p.id..": "..ran.." script dijalankan")
	end
	local function addIcon(p)
		local b=N("TextButton",{BackgroundTransparency=1,Text=""},grid)
		local ic=N("TextLabel",{Size=UDim2.fromOffset(46,40),BackgroundColor3=Color3.fromHSV((p.id%360)/360,0.6,0.9),Text="P",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBlack,TextSize=20},b)
		Corner(ic,12)
		N("TextLabel",{Position=UDim2.fromOffset(0,42),Size=UDim2.new(1,0,0,14),BackgroundTransparency=1,Text=tostring(p.id),TextColor3=SUB,Font=Enum.Font.Gotham,TextSize=8,TextTruncate=Enum.TextTruncate.AtEnd},b)
		b.MouseButton1Click:Connect(function() selP=p pst.Text="Dipilih: "..p.id.." ("..p.n.." script)" end)
	end
	local function loadPlugin(raw)
		local id=raw:match("(%d%d%d+)")
		if not id then notify("ID tidak valid","error") return end
		pst.Text="Memuat "..id.."..."
		task.spawn(function()
			local ok,res=pcall(function() return game:GetObjects("rbxassetid://"..id) end)
			if not ok then pst.Text="Gagal memuat (lihat Log)" Log("error","Plugin "..id..": "..tostring(res)) return end
			local f=Instance.new("Folder")
			f.Name="Plugin_"..id
			for _,o in ipairs(res) do o.Parent=f end
			local n=0
			for _,d in ipairs(f:GetDescendants()) do if d:IsA("LuaSourceContainer") then n=n+1 end end
			local p={id=tonumber(id),f=f,n=n}
			plugins[#plugins+1]=p
			addIcon(p)
			selP=p
			pst.Text="Dimuat "..id..": "..n.." script"
			Log("ok","Plugin dimuat: "..id)
			if autoRun then runPlugin(p) end
		end)
	end
	Label(side,"Tempel ID atau link create.roblox.com/store/plugins/...",11)
	local idBox=Box(side,"ID / link plugin","")
	Row(side,{{"Muat",function() loadPlugin(idBox.Text) end},{"Nyalakan",function() if selP then runPlugin(selP) else notify("Pilih plugin") end end}})
	Row(side,{{"Auto-nyala: OFF",function(b) autoRun=not autoRun b.Text="Auto-nyala: "..(autoRun and "ON" or "OFF") b.BackgroundColor3=autoRun and ACC or ITEM end},
		{"Hapus",function() if selP then selP.f:Destroy() for i,p in ipairs(plugins) do if p==selP then table.remove(plugins,i) break end end selP=nil for _,c in ipairs(grid:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end for _,p in ipairs(plugins) do addIcon(p) end end end}})
	pst=Label(side,"Belum ada plugin.",12,TXT)
	Label(side,"Peringatan: plugin Studio memakai API khusus Studio, jadi kebanyakan tidak berfungsi penuh di game. Script dari ID orang lain bisa berbahaya, makanya Auto-nyala OFF secara default.",10)
	end

	-- ========== AI ==========
	do
	local AIP=AddTab("AI",true)
	local AI=readJSON(AIF,{})
	if type(AI)~="table" then AI={} end
	AI.key=AI.key or ""
	AI.model=AI.model or "gemini-2.5-flash"
	AI.search=true AI.mode="chat" AI.auto=false
	local hist={}
	local SYS={
		chat="Kamu asisten ahli Roblox (Luau) dan pengetahuan umum. Jawab dalam bahasa yang dipakai pengguna. Gunakan informasi terkini dari berbagai sumber web, bukan hanya Wikipedia, dan sebutkan sumbernya bila relevan.",
		script="Kamu pembuat script Roblox (Luau) untuk dijalankan di executor sisi client. Balas dengan SATU blok kode ```lua yang lengkap dan siap jalan (buat objek dengan Instance.new lalu parent ke workspace), diikuti penjelasan sangat singkat. Gunakan sumber web terkini bila perlu.",
		cutscene="Kamu sutradara cutscene Roblox. Balas HANYA dengan JSON valid tanpa teks lain: {\"cuts\":[{\"pos\":[x,y,z],\"look\":[x,y,z],\"duration\":detik}]}. Buat 3 sampai 10 cut, kamera bergerak sinematik di sekitar posisi pemain yang diberikan."}
	Label(AIP,"Chat AI (Google AI Studio / Gemini). Buat API key di aistudio.google.com/apikey lalu tempel di bawah. Key hanya tersimpan di perangkatmu. Jangan pernah menaruh key di script publik.")
	local keyBox=Box(AIP,"API key AI Studio",AI.key)
	local modelBox=Box(AIP,"Model",AI.model)
	Row(AIP,{{"Simpan",function()
		AI.key=keyBox.Text:gsub("%s","")
		AI.model=modelBox.Text:gsub("%s","")
		if AI.model=="" then AI.model="gemini-2.5-flash" end
		writeJSON(AIF,{key=AI.key,model=AI.model})
		notify("Tersimpan")
	end},{"Hapus riwayat",function() hist={} notify("Riwayat dihapus") end}})
	Choices(AIP,{{"chat","Chat"},{"script","Script"},{"cutscene","Cutscene"}},function(v) AI.mode=v end,"chat")
	Row(AIP,{{"Cari web: ON",function(b) AI.search=not AI.search b.Text="Cari web: "..(AI.search and "ON" or "OFF") b.BackgroundColor3=AI.search and ACC or ITEM end},
		{"Auto jalankan: OFF",function(b) AI.auto=not AI.auto b.Text="Auto jalankan: "..(AI.auto and "ON" or "OFF") b.BackgroundColor3=AI.auto and ACC or ITEM end}})
	local chat=N("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=100},AIP)
	N("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},chat)
	local bOrder=0
	local function addBubble(text,isUser)
		bOrder=bOrder+1
		local cont=N("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=bOrder},chat)
		N("UIListLayout",{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder,HorizontalAlignment=isUser and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left},cont)
		local b=N("TextLabel",{Size=UDim2.new(0.9,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=isUser and ACC or PANEL,Text=text,TextColor3=TXT,Font=Enum.Font.Gotham,
			TextSize=12,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=0},cont)
		Corner(b,10)
		N("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8),PaddingTop=UDim.new(0,6),PaddingBottom=UDim.new(0,6)},b)
		task.defer(function() AIP.CanvasPosition=Vector2.new(0,1e6) end)
		return cont
	end
	local function myPos()
		local h=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		return h and h.Position or Vector3.zero
	end
	local function callGemini(text)
		if AI.key=="" then error("Isi API key AI Studio dulu lalu tekan Simpan") end
		local c=text
		if AI.mode=="cutscene" then
			local p=myPos()
			c=text.."\n\n[Konteks] Posisi pemain: "..string.format("%.0f,%.0f,%.0f",p.X,p.Y,p.Z)
		end
		hist[#hist+1]={role="user",parts={{text=c}}}
		while #hist>12 do table.remove(hist,1) table.remove(hist,1) end
		local body=HttpService:JSONEncode({systemInstruction={parts={{text=SYS[AI.mode]}}},contents=hist})
		if AI.search and AI.mode~="cutscene" then body=body:sub(1,-2)..',"tools":[{"google_search":{}}]}' end
		local r=httpReq("POST","https://generativelanguage.googleapis.com/v1beta/models/"..AI.model..":generateContent",body,{["Content-Type"]="application/json",["x-goog-api-key"]=AI.key})
		local d=HttpService:JSONDecode(r.Body)
		if d.error then table.remove(hist) error(d.error.message or "API error") end
		local cand=d.candidates and d.candidates[1]
		if not cand or not cand.content then
			table.remove(hist)
			error("Respons kosong atau diblokir filter Google ("..tostring((d.promptFeedback and d.promptFeedback.blockReason) or (cand and cand.finishReason) or "?")..")")
		end
		local out={}
		for _,p in ipairs(cand.content.parts or {}) do if p.text then out[#out+1]=p.text end end
		local txt=table.concat(out)
		hist[#hist+1]={role="model",parts={{text=txt}}}
		local src={}
		local gm=cand.groundingMetadata
		if gm and gm.groundingChunks then
			for i,ch in ipairs(gm.groundingChunks) do
				if i>5 then break end
				if ch.web then src[#src+1]=tostring(ch.web.title or "").." - "..tostring(ch.web.uri or "") end
			end
		end
		return {text=txt,sources=src}
	end
	local function runCode(code)
		local fn,err=loadstring(code)
		if not fn then Log("error","AI syntax: "..tostring(err)) notify("Syntax error, lihat Log","error") return end
		local ok,e=xpcall(fn,function(m) return debug.traceback(tostring(m),2) end)
		if ok then Log("ok","Kode AI dijalankan") notify("Kode dijalankan") else Log("error","AI runtime: "..tostring(e)) notify("Runtime error, lihat Log","error") end
	end
	local function parseCuts(txt)
		local j=txt:match("%b{}")
		if not j then return nil end
		local ok,d=pcall(function() return HttpService:JSONDecode(j) end)
		if ok and type(d)=="table" and type(d.cuts)=="table" then return d end
		return nil
	end
	local function applyCuts(d)
		local n=0
		for _,c in ipairs(d.cuts) do
			local p,l=c.pos,c.look
			if type(p)=="table" and type(l)=="table" then
				local pv=Vector3.new(p[1] or 0,p[2] or 0,p[3] or 0)
				local lv=Vector3.new(l[1] or 0,l[2] or 0,l[3] or 0)
				if (pv-lv).Magnitude>0.01 then
					X.addCut(CFrame.lookAt(pv,lv),tonumber(c.duration) or 3)
					n=n+1
				end
			end
		end
		X.commitCuts()
		return n
	end
	local busy=false
	local function ask(text)
		if busy or text=="" then return end
		busy=true
		addBubble(text,true)
		local waitC=addBubble("...",false)
		task.spawn(function()
			local ok,res=pcall(callGemini,text)
			waitC:Destroy()
			busy=false
			if not ok then
				addBubble("Error: "..tostring(res),false)
				Log("error","AI: "..tostring(res))
				return
			end
			local cont=addBubble(res.text,false)
			if #res.sources>0 then
				local sl=N("TextLabel",{Size=UDim2.new(0.9,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text="Sumber:\n"..table.concat(res.sources,"\n"),
					TextColor3=SUB,Font=Enum.Font.Code,TextSize=10,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=1},cont)
			end
			if AI.mode=="cutscene" then
				local d=parseCuts(res.text)
				if d then
					local r=Row(cont,{{"Buat Cut dari AI",function() notify(applyCuts(d).." cut dibuat") end}},26)
					r.Size=UDim2.new(0.9,0,0,26)
					if AI.auto then applyCuts(d) end
				end
			else
				for _,code in res.text:gmatch("```%w*\n(.-)```") do
					local r=Row(cont,{{"Jalankan",function() runCode(code) end},{"Salin",function() copy(code) notify("Disalin") end},
						{"Ke Editor",function() ed.Text=code showTab("Script") end}},26)
					r.Size=UDim2.new(0.9,0,0,26)
					if AI.auto then runCode(code) end
				end
			end
		end)
	end
	local inBox=Box(AIP,"Tulis permintaan...","")
	inBox.LayoutOrder=101
	local sr=Row(AIP,{{"Kirim",function() local t=inBox.Text inBox.Text="" ask(t) end}},32)
	sr.LayoutOrder=102
	inBox.FocusLost:Connect(function(enter) if enter then local t=inBox.Text inBox.Text="" ask(t) end end)
	Label(AIP,"Catatan: AI berjalan lewat Google Gemini dan tunduk pada filter keamanan Google. Kode hanya dijalankan otomatis jika Auto jalankan ON.").LayoutOrder=103
	end

	-- ========== CHAT ==========
	do
	local CP=AddTab("Chat",false)
	local FB=FIREBASE_URL:gsub("/+$","")
	local ROLE=info.owner and "Owner" or "Member"
	local UID=tostring(lp.UserId)
	if FB=="" then
		N("TextLabel",{Position=UDim2.fromOffset(12,10),Size=UDim2.new(1,-24,0,160),BackgroundTransparency=1,
			Text="Chat & Feedback belum aktif. Owner perlu mengisi FIREBASE_URL di bagian atas script dengan URL Firebase Realtime Database.",
			TextColor3=SUB,Font=Enum.Font.Gotham,TextSize=13,TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top},CP)
	else
		local TH={path="chat/global",title="Global Chat"}
		local mode="chat"
		local shown,replyTo={}, nil
		local lastSend=0
		local msgOrder=0
		local function fbReq(method,path,body,query)
			local url=FB.."/"..path..".json"..(query and ("?"..query) or "")
			local r=httpReq(method,url,body and HttpService:JSONEncode(body) or nil,{["Content-Type"]="application/json"})
			if not r or not (r.Success or (r.StatusCode and r.StatusCode<300)) then error("Firebase "..tostring(r and r.StatusCode)) end
			if not r.Body or r.Body=="null" or r.Body=="" then return nil end
			return HttpService:JSONDecode(r.Body)
		end
		local ttl,msgs,ulist,replyBar,replyLbl,input
		local function clearMsgs()
			for _,c in ipairs(msgs:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
			shown={} msgOrder=0
		end
		local poll
		local function openThread(path,title)
			TH={path=path,title=title}
			mode="chat"
			ttl.Text=title
			ulist.Visible=false msgs.Visible=true
			clearMsgs()
			task.spawn(function() pcall(poll) end)
		end
		local loadUsers
		local defs
		if info.owner then
			defs={{"Global",function() openThread("chat/global","Global Chat") end},
				{"Users",function() mode="users" msgs.Visible=false ulist.Visible=true task.spawn(function() pcall(loadUsers) end) end}}
		else
			defs={{"Global",function() openThread("chat/global","Global Chat") end},
				{"Feedback ke Owner",function() openThread("dm/"..UID,"Feedback ke Owner (balasan muncul di sini)") end}}
		end
		local tr=Row(CP,defs,26)
		tr.Position=UDim2.fromOffset(6,4) tr.Size=UDim2.new(1,-12,0,26)
		ttl=N("TextLabel",{Position=UDim2.fromOffset(8,32),Size=UDim2.new(1,-16,0,18),BackgroundTransparency=1,Text=TH.title,TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=12,
			TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},CP)
		msgs=N("ScrollingFrame",{Position=UDim2.fromOffset(6,52),Size=UDim2.new(1,-12,1,-118),BackgroundColor3=Color3.fromRGB(10,10,18),BorderSizePixel=0,ScrollBarThickness=4,
			AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},CP)
		Corner(msgs)
		N("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},msgs)
		N("UIPadding",{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6),PaddingTop=UDim.new(0,6),PaddingBottom=UDim.new(0,6)},msgs)
		ulist=N("ScrollingFrame",{Position=UDim2.fromOffset(6,52),Size=UDim2.new(1,-12,1,-118),BackgroundColor3=Color3.fromRGB(10,10,18),BorderSizePixel=0,ScrollBarThickness=4,
			AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false},CP)
		Corner(ulist)
		N("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},ulist)
		N("UIPadding",{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6),PaddingTop=UDim.new(0,6)},ulist)
		replyBar=N("Frame",{Position=UDim2.new(0,6,1,-62),Size=UDim2.new(1,-12,0,22),BackgroundColor3=PANEL,Visible=false},CP)
		Corner(replyBar,6)
		replyLbl=N("TextLabel",{Position=UDim2.fromOffset(8,0),Size=UDim2.new(1,-40,1,0),BackgroundTransparency=1,Text="",TextColor3=SUB,Font=Enum.Font.Gotham,TextSize=11,
			TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},replyBar)
		local rx=N("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-3,.5,0),Size=UDim2.fromOffset(18,18),BackgroundColor3=ITEM,Text="x",TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=11,BorderSizePixel=0},replyBar)
		Corner(rx,9)
		rx.MouseButton1Click:Connect(function() replyTo=nil replyBar.Visible=false end)
		input=N("TextBox",{Position=UDim2.new(0,6,1,-36),Size=UDim2.new(1,-92,0,30),BackgroundColor3=ITEM,Text="",PlaceholderText="Tulis pesan...",PlaceholderColor3=SUB,TextColor3=TXT,
			Font=Enum.Font.Gotham,TextSize=13,ClearTextOnFocus=false,BorderSizePixel=0},CP)
		Corner(input,15)
		N("UIPadding",{PaddingLeft=UDim.new(0,10)},input)
		local sendBtn=N("TextButton",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-6,1,-36),Size=UDim2.fromOffset(76,30),BackgroundColor3=ACC,Text="Kirim",TextColor3=TXT,
			Font=Enum.Font.GothamBold,TextSize=13,BorderSizePixel=0},CP)
		Corner(sendBtn,15)

		local function addMsg(key,m)
			shown[key]=true
			local mine=(tostring(m.uid)==UID)
			msgOrder=msgOrder+1
			local cont=N("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=msgOrder},msgs)
			local b=N("TextButton",{AnchorPoint=Vector2.new(mine and 1 or 0,0),Position=UDim2.new(mine and 1 or 0,0,0,0),Size=UDim2.new(0.8,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
				BackgroundColor3=mine and ACC or PANEL,Text="",AutoButtonColor=false,BorderSizePixel=0},cont)
			Corner(b,10)
			N("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8),PaddingTop=UDim.new(0,5),PaddingBottom=UDim.new(0,5)},b)
			N("UIListLayout",{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder},b)
			local function lbl(text,size,color,font,order,align)
				return N("TextLabel",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text=text,TextColor3=color,Font=font or Enum.Font.Gotham,
					TextSize=size,TextWrapped=true,TextXAlignment=align or Enum.TextXAlignment.Left,LayoutOrder=order},b)
			end
			local isO=(m.r=="Owner")
			lbl("@"..tostring(m.u).." "..tostring(m.r),11,isO and Color3.fromRGB(255,210,80) or Color3.fromRGB(200,200,225),Enum.Font.GothamBold,1)
			if type(m.rp)=="table" then lbl("> @"..tostring(m.rp.u)..": "..tostring(m.rp.t),10,SUB,Enum.Font.Code,2) end
			lbl(tostring(m.t),13,TXT,Enum.Font.Gotham,3)
			local ts="--:--"
			if type(m.ts)=="number" then ts=os.date("%H:%M",math.floor(m.ts/1000)) end
			lbl(ts,10,SUB,Enum.Font.Gotham,4,Enum.TextXAlignment.Right)
			b.MouseButton1Click:Connect(function()
				replyTo={u=tostring(m.u),t=tostring(m.t)}
				replyLbl.Text="Membalas @"..replyTo.u..": "..replyTo.t:sub(1,40)
				replyBar.Visible=true
			end)
		end
		poll=function()
			if mode=="users" then return end
			local path=TH.path
			local d=fbReq("GET",path,nil,"orderBy=%22%24key%22&limitToLast=40")
			if TH.path~=path or type(d)~="table" then return end
			local keys={}
			for k in pairs(d) do keys[#keys+1]=k end
			table.sort(keys)
			local added=false
			for _,k in ipairs(keys) do
				if not shown[k] and type(d[k])=="table" then addMsg(k,d[k]) added=true end
			end
			if added then task.defer(function() msgs.CanvasPosition=Vector2.new(0,1e6) end) end
		end
		loadUsers=function()
			local u=fbReq("GET","users") or {}
			local dm=fbReq("GET","dm",nil,"shallow=true") or {}
			for _,c in ipairs(ulist:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
			local arr={}
			for id,v in pairs(u) do
				if type(v)=="table" then v.id=id arr[#arr+1]=v end
			end
			table.sort(arr,function(a,b) return (tonumber(a.seen) or 0)>(tonumber(b.seen) or 0) end)
			ttl.Text="Users: "..#arr.." (ketuk untuk chat)"
			local nowMs=os.time()*1000
			for i,v in ipairs(arr) do
				local seen=tonumber(v.seen) or 0
				local online=(nowMs-seen)<75000
				local b=N("TextButton",{Size=UDim2.new(1,0,0,34),BackgroundColor3=PANEL,Text="",AutoButtonColor=true,BorderSizePixel=0,LayoutOrder=i},ulist)
				Corner(b,8)
				local dot=N("Frame",{Position=UDim2.fromOffset(8,12),Size=UDim2.fromOffset(10,10),BackgroundColor3=online and Color3.fromRGB(70,220,120) or Color3.fromRGB(110,110,125),BorderSizePixel=0},b)
				Corner(dot,5)
				local ago=online and "online" or (seen>0 and fmt((nowMs-seen)/1000).." lalu" or "-")
				N("TextLabel",{Position=UDim2.fromOffset(26,0),Size=UDim2.new(1,-90,1,0),BackgroundTransparency=1,
					Text="@"..tostring(v.name).." ("..tostring(v.display or "")..") "..tostring(v.role).." | "..ago,TextColor3=TXT,Font=Enum.Font.Gotham,TextSize=11,
					TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},b)
				if dm[v.id] then
					N("TextLabel",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-6,.5,0),Size=UDim2.fromOffset(52,18),BackgroundColor3=ACC,Text="pesan",TextColor3=TXT,Font=Enum.Font.GothamBold,TextSize=10},b)
				end
				b.MouseButton1Click:Connect(function() openThread("dm/"..v.id,"Chat dengan @"..tostring(v.name)) end)
			end
		end
		local function send()
			local t=(input.Text:gsub("^%s+",""):gsub("%s+$",""))
			if t=="" then return end
			if mode=="users" then notify("Pilih user dulu") return end
			if #t>300 then t=t:sub(1,300) end
			if os.clock()-lastSend<1.5 then notify("Pelan-pelan") return end
			lastSend=os.clock()
			local m={u=lp.Name,uid=lp.UserId,r=ROLE,t=t,ts={[".sv"]="timestamp"}}
			if replyTo then
				m.rp={u=replyTo.u,t=replyTo.t:sub(1,60)}
				replyTo=nil replyBar.Visible=false
			end
			input.Text=""
			task.spawn(function()
				local ok,e=pcall(fbReq,"POST",TH.path,m)
				if not ok then Log("error","Kirim gagal: "..tostring(e)) notify("Gagal kirim","error") else pcall(poll) end
			end)
		end
		sendBtn.MouseButton1Click:Connect(send)
		input.FocusLost:Connect(function(enter) if enter then send() end end)
		task.spawn(function()
			while alive do
				pcall(fbReq,"PUT","users/"..UID,{name=lp.Name,display=lp.DisplayName,role=ROLE,seen={[".sv"]="timestamp"},place=game.PlaceId})
				task.wait(25)
			end
		end)
		task.spawn(function()
			local n,lastErr=0,nil
			while alive do
				if pages.Chat.Visible then
					local ok,e=pcall(function()
						if mode=="users" then
							n=n+1
							if n%2==1 then loadUsers() end
						else
							poll()
						end
					end)
					if not ok and e~=lastErr then lastErr=e Log("error","Chat: "..tostring(e)) end
				end
				task.wait(3)
			end
		end)
	end
	end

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
	Label(AB,"Ranss Hub v2.0 | Chat & Feedback menampilkan username dan status online ke owner.\nUser: "..lp.Name..(info.owner and " (Owner)" or ""))

	showTab("Terrain")
	applySize()

	-- ===== waktu key =====
	shutdown=function(msg)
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
