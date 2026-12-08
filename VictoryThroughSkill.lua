-- Victory Through Skill V2: standalone UI prototype for Roblox Studio.
-- LocalScript in StarterPlayerScripts. Gameplay toggles are UI only.
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local pg = Players.LocalPlayer:WaitForChild('PlayerGui')
local old = pg:FindFirstChild('VictoryThroughSkillV2')
if old then old:Destroy() end
local gold = Color3.fromRGB(218,180,76)
local dark = Color3.fromRGB(17,17,19)
local panel = Color3.fromRGB(34,34,37)
local white = Color3.fromRGB(240,240,240)
local muted = Color3.fromRGB(165,165,170)
local connections = {}
local function connect(signal, fn)
 local c = signal:Connect(fn); table.insert(connections,c); return c
end
local function make(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent; return o
end
local function round(o,n) make('UICorner',o,{CornerRadius=UDim.new(0,n or 9)}) end
local gui=make('ScreenGui',pg,{Name='VictoryThroughSkillV2',ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local window=make('Frame',gui,{Size=UDim2.fromOffset(760,480),Position=UDim2.new(.5,-380,.5,-240),BackgroundColor3=dark,ClipsDescendants=true}); round(window,12)
make('UIStroke',window,{Color=gold,Thickness=1})
local function label(parent,text,pos,size,color,sz)
 return make('TextLabel',parent,{Text=text,Position=pos,Size=size,BackgroundTransparency=1,TextColor3=color or white,Font=Enum.Font.Gotham,TextSize=sz or 14,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(parent,text,pos,size,fn)
 local b=make('TextButton',parent,{Text=text,Position=pos,Size=size,BackgroundColor3=panel,TextColor3=white,Font=Enum.Font.GothamMedium,TextSize=14,AutoButtonColor=true}); round(b); if fn then connect(b.Activated,fn) end; return b
end
local header=make('Frame',window,{Size=UDim2.new(1,0,0,60),BackgroundColor3=Color3.fromRGB(24,24,26)})
label(header,'◆',UDim2.fromOffset(15,8),UDim2.fromOffset(36,42),gold,28)
label(header,'Victory Through Skill',UDim2.fromOffset(60,8),UDim2.fromOffset(290,24),gold,18)
label(header,'V2  •  Interface preview',UDim2.fromOffset(60,31),UDim2.fromOffset(280,20),muted,12)
local sidebar=make('Frame',window,{Position=UDim2.fromOffset(0,60),Size=UDim2.new(0,205,1,-60),BackgroundColor3=Color3.fromRGB(22,22,24)})
local content=make('Frame',window,{Position=UDim2.fromOffset(205,60),Size=UDim2.new(1,-205,1,-60),BackgroundTransparency=1})
local pages, tabs, refresh={}, {}, {}
local function page(name,index)
 local p=make('ScrollingFrame',content,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,ScrollBarImageColor3=gold,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false})
 make('UIPadding',p,{PaddingTop=UDim.new(0,14),PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14),PaddingBottom=UDim.new(0,14)})
 make('UIListLayout',p,{Padding=UDim.new(0,9),SortOrder=Enum.SortOrder.LayoutOrder})
 pages[name]=p
 tabs[name]=button(sidebar,name,UDim2.fromOffset(10,12+(index-1)*53),UDim2.new(1,-20,0,45),function()
 for n,v in pairs(pages) do v.Visible=n==name; tabs[n].TextColor3=n==name and gold or white end
 end)
 return p
end
local welcome=page('Welcome',1)
local main=page('Main',2)
local esp=page('ESP Highlights',3)
local fov=page('FOV',4)
local settingsPage=page('Settings',5)
welcome.Visible=true; tabs.Welcome.TextColor3=gold
local state={Triggerbot=false,Cooldown=0,Hitbox=false,HitboxSize=5,HitboxColor=Color3.fromRGB(255,60,60),Chams=false,TeamColor=Color3.fromRGB(0,255,90),EnemyColor=Color3.fromRGB(255,50,50),FOV=false,FOVSize=100,Keybind='LeftControl'}
local function card(p,title,desc)
 local r=make('Frame',p,{Size=UDim2.new(1,0,0,desc and 73 or 53),BackgroundColor3=panel}); round(r,12)
 label(r,title,UDim2.fromOffset(14,8),UDim2.new(1,-200,0,26),white,16)
 if desc then label(r,desc,UDim2.fromOffset(14,35),UDim2.new(1,-120,0,24),muted,12) end
 return r
end
local function toggle(p,title,desc,key)
 local r=card(p,title,desc); local b=button(r,'',UDim2.new(1,-80,.5,-15),UDim2.fromOffset(65,30),function() state[key]=not state[key]; refresh[key]() end)
 refresh[key]=function() b.Text=state[key] and 'ON' or 'OFF'; b.BackgroundColor3=state[key] and gold or Color3.fromRGB(65,65,68); b.TextColor3=state[key] and dark or white end; refresh[key]()
end
local function slider(p,title,key,min,max,step)
 local r=card(p,title); local value=label(r,'',UDim2.new(1,-195,0,0),UDim2.fromOffset(45,53),gold,13)
 local bar=make('TextButton',r,{Text='',Position=UDim2.new(1,-142,.5,-5),Size=UDim2.fromOffset(125,10),BackgroundColor3=Color3.fromRGB(70,70,73)}); round(bar,5)
 local fill=make('Frame',bar,{BackgroundColor3=gold,Size=UDim2.fromScale(0,1)}); round(fill,5)
 refresh[key]=function() value.Text=tostring(state[key]); fill.Size=UDim2.fromScale((state[key]-min)/(max-min),1) end
 local active=false
 local function update(x) local t=math.clamp((x-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1); state[key]=math.clamp(math.floor((min+t*(max-min))/step+.5)*step,min,max); refresh[key]() end
 connect(bar.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then active=true; update(i.Position.X) end end)
 connect(UIS.InputChanged,function(i) if active and i.UserInputType==Enum.UserInputType.MouseMovement then update(i.Position.X) end end)
 connect(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then active=false end end); refresh[key]()
end
local palette={Color3.fromRGB(255,50,50),Color3.fromRGB(0,255,90),Color3.fromRGB(60,150,255),gold,white,Color3.fromRGB(180,90,255)}
local function color(p,title,key)
 local r=card(p,title); local index=0
 local b=button(r,'',UDim2.new(1,-54,.5,-16),UDim2.fromOffset(32,32),function() index=index%#palette+1; state[key]=palette[index]; refresh[key]() end)
 refresh[key]=function() b.BackgroundColor3=state[key] end; refresh[key]()
end
toggle(main,'Trigger Bot','Interface preview', 'Triggerbot')
slider(main,'Trigger Bot Cooldown','Cooldown',0,1000,10)
toggle(main,'Enable Hitbox Expander','Interface preview','Hitbox')
slider(main,'Hitbox Size','HitboxSize',1,30,1)
color(main,'Hitbox Color','HitboxColor')
toggle(esp,'Enable Chams Highlighter','Interface preview','Chams')
color(esp,'Team Color Highlight','TeamColor'); color(esp,'Enemy Color Highlight','EnemyColor')
toggle(fov,'Enable FOV Circle','Interface preview','FOV'); slider(fov,'FOV Circle Size','FOVSize',20,500,5)
local capture=false
local kr=card(settingsPage,'Keybind','Keybind to open UI')
local kb=button(kr,state.Keybind,UDim2.new(1,-145,.5,-16),UDim2.fromOffset(132,32),function() capture=true end)
refresh.Keybind=function() kb.Text=state.Keybind end
local nr=card(settingsPage,'Config Name')
local name=make('TextBox',nr,{Text='default',ClearTextOnFocus=false,Position=UDim2.new(1,-165,.5,-16),Size=UDim2.fromOffset(150,32),BackgroundColor3=dark,TextColor3=white,Font=Enum.Font.Gotham,TextSize=14}); round(name)
local configs,selected={},nil
local list=card(settingsPage,'All Configs')
local picker=button(list,'--',UDim2.new(1,-165,.5,-16),UDim2.fromOffset(150,32),function()
 local keys={}; for k in pairs(configs) do table.insert(keys,k) end; table.sort(keys)
 if #keys==0 then return end
 local i=table.find(keys,selected) or 0; selected=keys[i%#keys+1]; name.Text=selected; refresh.ConfigList()
end)
refresh.ConfigList=function() picker.Text=selected or '--' end
local status=label(sidebar,'Session configs only',UDim2.new(0,14,1,-40),UDim2.new(1,-25,0,30),muted,12)
local function action(title,fn) local r=card(settingsPage,title); button(r,'→',UDim2.new(1,-55,.5,-16),UDim2.fromOffset(38,32),fn) end
action('Save Config',function() local n=name.Text; if n=='' then return end; configs[n]=table.clone(state); selected=n; refresh.ConfigList(); status.Text='Config saved' end)
action('Load Config',function() local c=configs[selected or name.Text]; if not c then status.Text='Config not found'; return end; state=table.clone(c); for k,fn in pairs(refresh) do if k~='ConfigList' then fn() end end; status.Text='Config loaded' end)
action('Delete Config',function() configs[selected or name.Text]=nil; selected=nil; refresh.ConfigList(); status.Text='Config deleted' end)
connect(UIS.InputBegan,function(i,processed)
 if i.UserInputType~=Enum.UserInputType.Keyboard then return end
 if capture then capture=false; state.Keybind=i.KeyCode.Name; refresh.Keybind(); return end
 if not processed and i.KeyCode.Name==state.Keybind then window.Visible=not window.Visible end
end)
button(header,'—',UDim2.new(1,-119,0,13),UDim2.fromOffset(32,32),function() window.Visible=false end)
local large=false
button(header,'□',UDim2.new(1,-80,0,13),UDim2.fromOffset(32,32),function() large=not large; window.Size=large and UDim2.fromScale(.9,.85) or UDim2.fromOffset(760,480); window.Position=large and UDim2.fromScale(.05,.075) or UDim2.new(.5,-380,.5,-240) end)
button(header,'×',UDim2.new(1,-41,0,13),UDim2.fromOffset(32,32),function() gui:Destroy() end)
local dragging,start,original=false,nil,nil
connect(header.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true; start=i.Position; original=window.Position end end)
connect(UIS.InputChanged,function(i) if dragging and i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-start; window.Position=UDim2.new(original.X.Scale,original.X.Offset+d.X,original.Y.Scale,original.Y.Offset+d.Y) end end)
connect(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
gui.Destroying:Connect(function() for _,c in ipairs(connections) do c:Disconnect() end end)
