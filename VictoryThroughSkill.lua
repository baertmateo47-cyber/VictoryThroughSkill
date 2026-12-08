 return r
end
local function toggle(p,title,desc,key)
 local r=card(p,title,desc); local b=button(r,'',UDim2.new(1,-80,.5,-15),UDim2.fromOffset(65,30),function() state[key]=not state[key]; refresh[key]() end)
 refresh[key]=function() b.Text=state[key] and 'ON' or 'OFF'; b.BackgroundColor3=state[key] and gold or Color3.fromRGB(65,65,68); b.TextColor3=state[key] and dark or white end; refresh[key]()
end
local activeSlider=nil
connect(UIS.InputChanged,function(i) if activeSlider and i.UserInputType==Enum.UserInputType.MouseMovement then activeSlider(i.Position.X) end end)
connect(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then activeSlider=nil end end)
local function slider(p,title,key,min,max,step)
 local r=card(p,title); local value=label(r,'',UDim2.new(1,-195,0,0),UDim2.fromOffset(45,53),gold,13)
 local bar=make('TextButton',r,{Text='',Position=UDim2.new(1,-142,.5,-5),Size=UDim2.fromOffset(125,10),BackgroundColor3=Color3.fromRGB(70,70,73)}); round(bar,5)
 local fill=make('Frame',bar,{BackgroundColor3=gold,Size=UDim2.fromScale(0,1)}); round(fill,5)
 refresh[key]=function() value.Text=tostring(state[key]); fill.Size=UDim2.fromScale((state[key]-min)/(max-min),1) end
 local function update(x) local t=math.clamp((x-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1); state[key]=math.clamp(math.floor((min+t*(max-min))/step+.5)*step,min,max); refresh[key]() end
 connect(bar.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then activeSlider=update; update(i.Position.X) end end)
 refresh[key]()
end
local palette={Color3.fromRGB(255,50,50),Color3.fromRGB(0,255,90),Color3.fromRGB(60,150,255),gold,white,Color3.fromRGB(180,90,255),Color3.fromRGB(255,140,35),Color3.fromRGB(255,100,190),Color3.fromRGB(30,220,220),Color3.fromRGB(140,140,140),Color3.fromRGB(255,230,80),Color3.fromRGB(30,30,30)}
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
toggle(fov,'Enable FOV Circle','Visual only — no targeting','FOV'); slider(fov,'FOV Circle Size','FOVSize',20,500,5)
local circle=make('Frame',gui,{Name='VisualCircle',AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(state.FOVSize*2,state.FOVSize*2),BackgroundTransparency=1,Visible=false,ZIndex=1,Active=false})
-- Keep the circle behind the menu; it is only a cosmetic screen-centre overlay.
circle.ZIndex=1; window.ZIndex=2
make('UICorner',circle,{CornerRadius=UDim.new(1,0)})
make('UIStroke',circle,{Color=gold,Thickness=1.5,Transparency=.2})
local fovToggleRefresh=refresh.FOV
refresh.FOV=function() fovToggleRefresh(); circle.Visible=state.FOV end
local fovSizeRefresh=refresh.FOVSize
refresh.FOVSize=function() fovSizeRefresh(); circle.Size=UDim2.fromOffset(state.FOVSize*2,state.FOVSize*2) end
refresh.FOV(); refresh.FOVSize()
local capture=false
local kr=card(settingsPage,'Keybind','Keybind to open UI')
local kb
kb=button(kr,state.Keybind,UDim2.new(1,-145,.5,-16),UDim2.fromOffset(132,32),function() capture=true; kb.Text='Press a key' end)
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
local status=label(sidebar,'Session / JSON configs',UDim2.new(0,14,1,-40),UDim2.new(1,-25,0,30),muted,12)
local function action(title,fn) local r=card(settingsPage,title); button(r,'→',UDim2.new(1,-55,.5,-16),UDim2.fromOffset(38,32),fn) end
action('Save Config',function() local n=name.Text; if n=='' then return end; configs[n]=table.clone(state); selected=n; refresh.ConfigList(); status.Text='Config saved' end)
action('Load Config',function() local c=configs[selected or name.Text]; if not c then status.Text='Config not found'; return end; state=table.clone(c); for k,fn in pairs(refresh) do if k~='ConfigList' then fn() end end; status.Text='Config loaded' end)
action('Delete Config',function() configs[selected or name.Text]=nil; selected=nil; refresh.ConfigList(); status.Text='Config deleted' end)
local exportRow=card(settingsPage,'Config JSON','Copy to a text file; paste to restore')
local configText=make('TextBox',exportRow,{Text='',PlaceholderText='Config JSON',ClearTextOnFocus=false,Position=UDim2.new(1,-180,.5,-16),Size=UDim2.fromOffset(165,32),BackgroundColor3=dark,TextColor3=white,Font=Enum.Font.Gotham,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left}); round(configText)
local colorKeys={HitboxColor=true,TeamColor=true,EnemyColor=true}
local bounds={Cooldown={0,1000},HitboxSize={1,30},FOVSize={20,500}}
action('Export Config',function()
 local data={}
 for k,v in pairs(state) do if colorKeys[k] then data[k]={v.R,v.G,v.B} else data[k]=v end end
 configText.Text=Http:JSONEncode(data); status.Text='Copy JSON to save'
end)
action('Import Config',function()
 local ok,data=pcall(function() return Http:JSONDecode(configText.Text) end)
 if not ok or type(data)~='table' then status.Text='Invalid config'; return end
 local nextState=table.clone(state)
 for k,v in pairs(state) do
  local x=data[k]
  if colorKeys[k] and type(x)=='table' and type(x[1])=='number' and type(x[2])=='number' and type(x[3])=='number' then nextState[k]=Color3.new(math.clamp(x[1],0,1),math.clamp(x[2],0,1),math.clamp(x[3],0,1))
  elseif bounds[k] and type(x)=='number' and x==x then nextState[k]=math.clamp(x,bounds[k][1],bounds[k][2])
  elseif type(v)=='boolean' and type(x)=='boolean' then nextState[k]=x
  elseif k=='Keybind' and type(x)=='string' then local valid,key=pcall(function() return Enum.KeyCode[x] end); if valid and key and key~=Enum.KeyCode.Unknown then nextState[k]=x end end
 end
 state=nextState; for k,fn in pairs(refresh) do if k~='ConfigList' then fn() end end; status.Text='Config imported'
end)
connect(UIS.InputBegan,function(i,processed)
 if i.UserInputType~=Enum.UserInputType.Keyboard then return end
 if capture then capture=false; if i.KeyCode~=Enum.KeyCode.Escape and i.KeyCode~=Enum.KeyCode.Unknown then state.Keybind=i.KeyCode.Name end; refresh.Keybind(); return end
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
gui.Destroying:Connect(function() activeSlider=nil; for _,c in ipairs(connections) do c:Disconnect() end; table.clear(connections) end)
