local input=game:GetService("UserInputService")
local lighting=game:GetService("Lighting")
local shared=script.Parent
local build=require(shared.Bench)
local V,F=Vector3.new,CFrame.new
local S,P,U=UDim2.fromScale,UDim2.fromOffset,UDim2.new
local hex=Color3.fromHex
local ivory,amber,umber=hex("ffeac1"),hex("e8b467"),hex("17130e")
local function panel(parent,x,y,w,h,color,kind)
    local f=Instance.new(kind or "Frame")
    f.AnchorPoint=Vector2.new(.5,.5)
    f.Position,f.Size=P(x,y),P(w,h)
    f.BackgroundColor3=color or umber
    f.BorderSizePixel=0
    if not color then f.BackgroundTransparency=1 end
    f.Parent=parent
    return f
end
local function text(parent,x,y,w,h,caption,color,size,font)
    local t=panel(parent,x,y,w,h,nil,"TextLabel")
    t.Font=font or Enum.Font.Garamond
    t.TextColor3,t.TextSize,t.Text=color,size,caption
    t.TextStrokeTransparency=.77
    t.TextStrokeColor3=umber
    return t
end
local function bead(parent,x,y,d,c)
    local f=panel(parent,x,y,d,d,c)
    Instance.new("UICorner",f).CornerRadius=UDim.new(1,0)
    return f
end
-- Title is local. Clients without EditableImage still get the two type lines.
local function lettering(parent)
    local image=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(900,430)})
    assert(image)
    local data=require(shared.Lettering)
    local out=buffer.create(900*430*4)
    local ptr=0
    for i=1,#data,4 do
        local word=tonumber(data:sub(i,i+3),16)
        local alpha=word%16
        local count=math.floor(word/16)
        if alpha~=0 then
            for p=ptr,ptr+count-1 do
                local x,y=p%900,math.floor(p/900)
                local engraving=if y>295 and (x+y)%7==0 then 14 else 0
                local r,g,b=if y>295 then 234 else 255,if y>295 then 182 else 234,if y>295 then 101 else 189
                buffer.writeu32(out,p*4,alpha*17*16777216+(b-engraving)*65536+(g-engraving)*256+r-engraving)
            end
        end
        ptr+=count
    end
    assert(ptr==900*430)
    image:WritePixelsBuffer(Vector2.zero,image.Size,out)
    local title=panel(parent,180,110,345,165,nil,"ImageLabel")
    title.ImageContent=Content.fromObject(image)
end
local function mark(root)
    local stamp=panel(root,180,224,1,1)
    for _,sign in {-1,1} do
        panel(stamp,sign*83,0,115,1,amber)
        panel(stamp,sign*146,0,5,5,amber).Rotation=45
        panel(stamp,sign*32,0,6,6,amber).Rotation=45
    end
    for i=-4,4 do
        local a=i*.33
        panel(stamp,math.sin(a)*21,-math.cos(a)*21,1,i%2==0 and 7 or 4,amber).Rotation=math.deg(a)
    end
    bead(stamp,0,-7,12,amber)
    panel(stamp,0,1,14,2,amber)
    for j=1,5 do panel(stamp,0,1+2*j,6+j*j*.47,2,amber) end
    panel(stamp,0,15,21,3,amber)
    return stamp
end
return function(gui,profile,hub)
    local ui=Instance.new("ScreenGui")
    ui.Name="Титульный лист"
    ui.IgnoreGuiInset=true
    ui.DisplayOrder=-2
    ui.ResetOnSpawn=false
    ui.Parent=gui.Parent
    local veil=panel(ui,0,0,1,1,hex("100e0a"))
    veil.Size,veil.Position=S(1,1),S(.5,.5)
    local wash=Instance.new("UIGradient",veil)
    local root=panel(ui,0,0,360,540)
    local scale=Instance.new("UIScale",root)
    local logo=panel(root,180,124,360,248)
    if not pcall(lettering,logo) then
        text(logo,180,90,350,106,"PAWN",ivory,114)
        text(logo,180,162,350,60,"O D Y S S E Y",amber,53)
    end
    local crest=mark(logo)
    local logoScale=Instance.new("UIScale",logo)
    local list=panel(root,180,385,340,258)
    local listScale=Instance.new("UIScale",list)
    local balancePill=panel(root,180,520,336,30,hex("101614"))
    Instance.new("UICorner",balancePill).CornerRadius=UDim.new(0,15)
    local balanceStroke=Instance.new("UIStroke",balancePill)
    balanceStroke.Color=hex("8e693a")
    balanceStroke.Thickness=1
    balanceStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    local balance=text(balancePill,168,15,320,26,"",amber,15,Enum.Font.RobotoCondensed)
    local buttons={}
    local selected,hover=1,nil
    local state="menu"
    local total,offline=0,false
    local pending,transition=0,0
    local cover={}
    local function choose(i)
        if state~="menu" then return end
        selected=i
        pending=i
        state="leaving"
        transition=0
    end
    local uiSound=Instance.new("Sound")
    uiSound.SoundId="rbxasset://sounds/action_jump_land.mp3"
    uiSound.Volume=.05
    uiSound.Parent=game:GetService("SoundService")
    local function tick(speed,vol)
        uiSound.PlaybackSpeed=speed or 2.4
        uiSound.Volume=vol or .04
        uiSound:Play()
    end
    for i,title in {"Играть","Лавка","Задание","Рекорды"} do
        local y=34+(i-1)*59
        local b=panel(list,170,y,316,58,nil,"TextButton")
        b.Text=""
        b.AutoButtonColor=false
        local pill=panel(b,158,29,282,48,amber)
        pill.BackgroundTransparency=1
        Instance.new("UICorner",pill).CornerRadius=UDim.new(0,6)
        local pillStroke=Instance.new("UIStroke",pill)
        pillStroke.Color=amber
        pillStroke.Thickness=1
        pillStroke.Transparency=1
        pillStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        local name=text(b,158,29,300,52,title,ivory,29,Enum.Font.RobotoCondensed)
        local pointer=panel(b,158,30,1,1)
        for _,s in {-1,1} do
            panel(pointer,s*112,0,10,10,amber).Rotation=45
            panel(pointer,s*135,0,31,1,amber)
        end
        local beacon
        if i==3 then
            beacon=panel(b,258,29,9,9,hex("ffda7a"))
            beacon.Rotation=45
            beacon.Visible=false
            local bStroke=Instance.new("UIStroke",beacon)
            bStroke.Color=umber
            bStroke.Thickness=1
        end
        b.MouseEnter:Connect(function() hover=i tick(2.6,.03) end)
        b.MouseLeave:Connect(function() if hover==i then hover=nil end end)
        b.MouseButton1Down:Connect(function() name.Position=P(158,32) end)
        b.MouseButton1Up:Connect(function() name.Position=P(158,29) end)
        b.MouseLeave:Connect(function() name.Position=P(158,29) end)
        b.Activated:Connect(function() tick(1.8,.08) choose(i) end)
        buttons[i]={label=name,indicator=pointer,pill=pill,pillStroke=pillStroke,beacon=beacon,weight=0}
    end
    local stage,animate,origin=build(profile.skins[profile.skin])
    local saved={}
    local look={Brightness=.5,Ambient=hex("594f49"),OutdoorAmbient=hex("837567"),FogStart=57,FogEnd=93}
    for key in look do saved[key]=lighting[key] end
    local function light(values)
        for key,value in values do lighting[key]=value end
    end
    local function setVisible(on)
        ui.Enabled=on
        stage.Parent=if on then workspace else nil
        light(on and look or saved)
        hub.visible(not on)
    end
    setVisible(true)
    local lastSkin=profile.skin
    local function refresh()
        if profile.skin~=lastSkin then
            lastSkin=profile.skin
            stage:Destroy()
            stage,animate,origin=build(profile.skins[lastSkin])
            if ui.Enabled then stage.Parent=workspace end
        end
        local word=total==0 and "Играть" or (total==7777 and "Тренировка" or "Продолжить")
        buttons[1].label.Text=word
        buttons[3].label.Text=profile.quest=="ready" and "Награда" or "Задание"
        if buttons[3].beacon then buttons[3].beacon.Visible=profile.quest=="ready" end
        local n=profile.coins
        local wordCoins=if n%100>=11 and n%100<=14 then "монет" elseif n%10==1 then "монета"
            elseif n%10>=2 and n%10<=4 then "монеты" else "монет"
        balance.Text=string.format("%d  /  7777    ·    %d %s",total,n,wordCoins)..(offline and "    (локально)" or "")
    end
    local back
    function cover.refresh(value,localOnly)
        if back then back.Visible=false end
        total,offline=value,localOnly
        refresh()
    end
    function cover.active() return state~="square" end
    input.InputBegan:Connect(function(key,handled)
        if handled or input:GetFocusedTextBox() or profile.running then return end
        local k=key.KeyCode
        if state=="square" then
            if k==Enum.KeyCode.Tab and not hub.inDialog() then state="returning" end
            return
        end
        if state~="menu" then return end
        if k==Enum.KeyCode.Up or k==Enum.KeyCode.Down then
            hover=nil
            selected=(selected+(k==Enum.KeyCode.Up and -2 or 0))%4+1
        elseif k==Enum.KeyCode.Return or k==Enum.KeyCode.Space or k==Enum.KeyCode.E then
            choose(hover or selected)
        elseif table.find({Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D},k) then
            choose(5)
        end
    end)
    local portrait
    local function fit(w,h)
        local narrow=w/h<.97
        if portrait~=narrow then
            portrait=narrow
            crest.Visible=not portrait
            local function k(t,v) return NumberSequenceKeypoint.new(t,v) end
            wash.Rotation=portrait and 90 or 0
            wash.Transparency=NumberSequence.new(if portrait then
                {k(0,.01),k(.20,.1),k(.32,1),k(.577,1),k(.665,.085),k(1,.01)}
                else {k(0,.025),k(.25,.07),k(.39,.12),k(.55,.92),k(.77,1),k(1,.83)})
        end
        if portrait then
            local s=math.min(w/354,h/725,1.35)
            root.Position=S(.5,.5)
            scale.Scale=s
            logoScale.Scale=.575
            listScale.Scale=.82
            logo.Position=P(180,270+(-h*.5+52)/s+73)
            list.Position=P(180,270+h*.5/s-135)
            balancePill.Position=P(180,270+h*.5/s-24)
        else
            local small=h<494
            scale.Scale=math.min(w*.399/360,small and (h-52)/453 or (h-66)/555,1.75)
            logoScale.Scale=small and .66 or 1
            listScale.Scale=small and 1.06 or 1
            root.Position=U(.246,0,.5,15)
            logo.Position=P(180,small and 123 or 124)
            list.Position=P(180,small and 345 or 385)
            balancePill.Position=P(180,small and 487 or 520)
        end
    end
    local function cameraPose(camera,t,zoom)
        local size=camera.ViewportSize
        local ratio=size.X/size.Y
        local height=portrait and math.max(44,18/ratio) or math.max(23.5,27/ratio)
        local shift=portrait and 0 or -ratio*height*.191
        local focus=origin+V(shift,portrait and 4.35 or 5.95,0)
        local distance=height/(2*math.tan(math.rad(17)))
        local drift=math.sin(t*.31)*.013
        local home=CFrame.lookAt(focus+V(.155+drift,.225,1).Unit*distance,focus)
        local toward=origin+V(pending==2 and 6 or pending==3 and -5 or 0,8,0)
        local close=CFrame.lookAt(toward+V(2,1,19),toward)
        camera.CFrame=home:Lerp(close,zoom)
        camera.Focus=F(focus)
    end
    local touchOnly=input.TouchEnabled and not input.KeyboardEnabled
    back=text(gui,0,0,touchOnly and 110 or 146,46,touchOnly and "Меню" or "Меню  [Tab]",ivory,17,Enum.Font.RobotoCondensed)
    back.Position=U(0,touchOnly and 64 or 82,0,31)
    back.Visible=false
    back.BackgroundColor3=umber
    back.BackgroundTransparency=0
    local backScale=Instance.new("UIScale",back)
    local backRim=require(shared.Console).plaque(back,true)
    local backButton=panel(back,touchOnly and 55 or 73,23,touchOnly and 110 or 146,46,nil,"TextButton")
    backButton.Text=""
    backButton.MouseEnter:Connect(function() backRim.Color=ivory backScale.Scale=1.03 tick(2.6,.03) end)
    backButton.MouseLeave:Connect(function() backRim.Color=hex("aa814c") backScale.Scale=1 end)
    backButton.MouseButton1Down:Connect(function() backScale.Scale=.96 end)
    backButton.MouseButton1Up:Connect(function() backScale.Scale=1 end)
    backButton.Activated:Connect(function()
        tick(1.8,.08)
        if state=="square" and not profile.running and not hub.inDialog() then state="returning" end
    end)
    function cover.update(camera,dt)
        back.Visible=state=="square" and not hub.inDialog() and not profile.running
        if state=="square" then return false end
        if state=="dialog" then
            if hub.inDialog() then
                animate(os.clock())
                cameraPose(camera,os.clock(),1)
                return true
            end
            state="returning"
        end
        if state=="returning" then
            setVisible(true)
            state="menu"
            selected,hover=1,nil
            refresh()
        end
        local size=ui.AbsoluteSize
        fit(size.X,size.Y)
        local time=os.clock()
        animate(time)
        if state=="leaving" then
            transition=math.min(1,transition+dt/.48)
        else
            transition=math.max(0,transition-dt/.5)
        end
        local amount=transition^2*(3-2*transition)
        cameraPose(camera,time,amount)
        root.Position-=UDim2.fromScale(amount*.65,0)
        veil.BackgroundTransparency=amount
        for i,item in buttons do
            local target=(hover or selected)==i and 1 or 0
            item.weight+=(target-item.weight)*math.min(1,dt*15)
            item.label.TextColor3=ivory:Lerp(amber,item.weight)
            item.label.TextSize=27+item.weight*4
            item.pill.BackgroundTransparency=1-item.weight*.16
            item.pillStroke.Transparency=1-item.weight*.58
            item.indicator.Visible=item.weight>.45
            if item.beacon and item.beacon.Visible then
                local pulse=.5+.5*math.sin(time*4.5)
                item.beacon.Size=P(8+pulse*3,8+pulse*3)
            end
        end
        if transition==1 and state=="leaving" then
            if pending==1 or pending==5 then
                state="square"
                setVisible(false)
                if pending==1 then hub.open(1) end
                return false
            end
            state="dialog"
            ui.Enabled=false
            hub.visible(true)
            hub.open(pending)
        end
        return true
    end
    return cover
end
