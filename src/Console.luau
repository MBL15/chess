-- Book cover, score sheet, game controls and tactile workshop hardware.
local UI={}
local Art=require(script.Parent:WaitForChild("Art"))
local SoundService=game:GetService("SoundService")
local Pieces=require(script.Parent:WaitForChild("Pieces"))
local Relics=require(script.Parent:WaitForChild("Relics"))
local RelicModels=require(script.Parent:WaitForChild("RelicModels"))
local UserInput=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local rgb,U,P,S=Color3.fromRGB,UDim2.new,UDim2.fromOffset,UDim2.fromScale
local ink,paper,red,gold=rgb(19,32,29),rgb(252,229,185),rgb(126,39,30),rgb(223,172,94)
local muted,rule,cream=rgb(80,63,41),rgb(170,129,76),rgb(229,199,147)
local white=rgb(255,255,255)
local bold,serif,bodyFont=Enum.Font.SourceSansBold,Enum.Font.Garamond,Enum.Font.RobotoCondensed

local uiSound=Instance.new("Sound")
uiSound.SoundId="rbxasset://sounds/action_jump_land.mp3"
uiSound.Volume=.06
uiSound.Parent=SoundService
local function playTick(speed,vol)
    uiSound.PlaybackSpeed=speed or 2.2
    uiSound.Volume=vol or .05
    uiSound:Play()
end

local function box(parent,pos,size,c,kind)
    local f=Instance.new(kind or "Frame")
    f.BorderSizePixel=0
    f.Position,f.Size=pos,size
    f.BackgroundColor3=c or ink
    if not c then f.BackgroundTransparency=1 end
    if kind=="TextButton" then f.Text="" f.AutoButtonColor=false end
    f.Parent=parent
    return f
end
local function centre(f)
    f.AnchorPoint=Vector2.new(.5,.5)
    return f
end
local function round(f,r)
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,r)
    return f
end
local function edge(obj,c,t)
    local stroke=Instance.new("UIStroke")
    stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    stroke.LineJoinMode=Enum.LineJoinMode.Miter
    stroke.Color,stroke.Thickness=c,t or 1
    stroke.Parent=obj
    return stroke
end
local function sheen(obj,top,bot)
    local existing=obj:FindFirstChildOfClass("UIGradient")
    if existing then return existing end
    local g=Instance.new("UIGradient")
    g.Color=ColorSequence.new(top or white,bot or rgb(196,184,168))
    g.Rotation=90
    g.Parent=obj
    return g
end
local function topHighlight(obj,alpha)
    local h=box(obj,P(4,1),U(1,-8,0,1),paper)
    h.BackgroundTransparency=alpha or .76
    return h
end
local function biomeDotColor(biomeId,bossActive)
    if bossActive then return Art.signal end
    if biomeId=="shifting" then return rgb(232,174,82)
    elseif biomeId=="lightOnly" then return rgb(176,132,244)
    elseif biomeId=="molten" then return rgb(246,128,62)
    elseif biomeId=="overdrive" then return rgb(100,233,193)
    else return gold end
end

-- Ebonised case with a recessed brass lip. Keep the entire face clickable.
function UI.plaque(face,compact)
    local inset=compact and 3 or 5
    round(face,inset+2)
    edge(face,rgb(36,24,16),compact and 1.5 or 2).LineJoinMode=Enum.LineJoinMode.Bevel
    local lip=round(box(face,P(inset,inset),U(1,-2*inset,1,-2*inset)),inset)
    lip.Name="Inlay"
    local rim=edge(lip,compact and rule or gold,1)
    if not compact then
        topHighlight(face,.72)
        for _,x in {0,1} do
            local stud=centre(box(lip,S(x,.5),P(6,6),gold))
            stud.Rotation=45
        end
    end
    return rim
end
local function label(parent,pos,size,value,c,max,font,left)
    local t=box(parent,pos,size,nil,"TextLabel")
    t.Text,t.TextScaled,t.TextColor3=value,true,c or ink
    t.Font=font or bodyFont
    if left then t.TextXAlignment=Enum.TextXAlignment.Left end
    Instance.new("UITextSizeConstraint",t).MaxTextSize=max or 16
    return t
end
local function button(parent,pos,size,title,fn,tone)
    local baseTone=tone or ink
    local f=box(parent,pos,size,baseTone,"TextButton")
    f:SetAttribute("BaseColor",baseTone)
    sheen(f,white,rgb(206,196,182))
    topHighlight(f,.78)
    local scale=Instance.new("UIScale",f)
    local t=label(f,P(8,1),U(1,-16,1,-2),title,(baseTone==cream or baseTone==paper) and ink or paper,17,bold)
    local rim=UI.plaque(f,true)
    local hovered,pressed=false,false
    local function baseColor()
        return f:GetAttribute("BaseColor") or baseTone
    end
    local function applyVisual()
        local b=baseColor()
        local targetColor=if pressed then b:Lerp(rgb(0,0,0),.12) elseif hovered then b:Lerp(gold,.14) else b
        local targetScale=if pressed then .97 elseif hovered then 1.022 else 1
        tween:Create(f,TweenInfo.new(.12,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundColor3=targetColor}):Play()
        tween:Create(scale,TweenInfo.new(.12,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=targetScale}):Play()
        rim.Color=if hovered or pressed then paper else rule
    end
    f.MouseEnter:Connect(function()
        hovered=true
        playTick(2.6,.03)
        applyVisual()
    end)
    f.MouseLeave:Connect(function()
        hovered,pressed=false,false
        if t:GetAttribute("Y") then t.Position=P(t.Position.X.Offset,t:GetAttribute("Y")) end
        applyVisual()
    end)
    f.MouseButton1Down:Connect(function()
        pressed=true
        if not t:GetAttribute("Y") then t:SetAttribute("Y",t.Position.Y.Offset) end
        t.Position=P(t.Position.X.Offset,t:GetAttribute("Y")+2)
        applyVisual()
    end)
    local function release()
        pressed=false
        if t:GetAttribute("Y") then t.Position=P(t.Position.X.Offset,t:GetAttribute("Y")) end
        applyVisual()
    end
    f.MouseButton1Up:Connect(release)
    f.Activated:Connect(function()
        release()
        playTick(1.85,.08)
        fn()
    end)
    return f,t
end

local function reveal(item)
    item.Position=U(.5,0,.5,22)
    tween:Create(item,TweenInfo.new(.24,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=S(.5,.5)}):Play()
end
local function binding(page)
    UI.plaque(page,false).Color=rule
    centre(box(page,P(23,6),P(12,18),red))
    reveal(page)
end
local function shade(parent,kind,targetAlpha)
    local goal=targetAlpha or .30
    local dim=box(parent,P(0,0),S(1,1),rgb(14,11,8),kind)
    dim.Active=true
    dim.BackgroundTransparency=1
    local topBar=box(dim,P(-100,-100),U(1,200,0,100),rgb(14,11,8))
    topBar.BackgroundTransparency=1
    tween:Create(dim,TweenInfo.new(.2),{BackgroundTransparency=goal}):Play()
    tween:Create(topBar,TweenInfo.new(.2),{BackgroundTransparency=goal}):Play()
    return dim
end
local function disc(parent,x,y,d,c)
    return round(centre(box(parent,P(x,y),P(d,d),c)),d)
end
local function ornateRule(parent,y,w)
    local cx=16+w*.5
    box(parent,P(16,y),P(w*.5-12,1),rule)
    box(parent,P(cx+12,y),P(w*.5-12,1),rule)
    centre(box(parent,P(cx,y+.5),P(7,7),gold)).Rotation=45
    centre(box(parent,P(cx,y+.5),P(3,3),red)).Rotation=45
end
local function portraitModel(portrait,piece)
    local viewport=Instance.new("ViewportFrame")
    viewport.BackgroundTransparency=1
    viewport.Size=S(1,1)
    viewport.Ambient=rgb(180,181,184)
    viewport.LightDirection=Vector3.new(.5,-.7,-1)
    viewport.Parent=portrait
    local cam=Instance.new("Camera",viewport)
    cam.FieldOfView=38
    cam.CFrame=CFrame.lookAt(Vector3.new(2,3.6,9.6),Vector3.new(0,2.6,0))
    viewport.CurrentCamera=cam
    local model=Pieces(piece.form,piece.enemy,piece.tint,piece.aggressive,piece.skin,viewport)
    if piece.skin and piece.skin.style~="classic" then cam.FieldOfView=42 end
    return model,viewport,cam
end

function UI.lobby(root)
    local wallet=box(root,U(1,-134,0,8),P(126,46),ink)
    sheen(wallet,white,rgb(190,180,165))
    UI.plaque(wallet,true)
    disc(wallet,26,23,26,gold)
    disc(wallet,26,23,19,red)
    centre(box(wallet,P(26,23),P(8,8),gold)).Rotation=45
    local wScale=Instance.new("UIScale",wallet)
    local amount=label(wallet,P(46,2),P(70,42),"",paper,20,bold)
    amount:GetPropertyChangedSignal("Text"):Connect(function()
        wScale.Scale=1.09
        tween:Create(wScale,TweenInfo.new(.2,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
    end)
    local strip=centre(box(root,U(.5,0,1,-86),U(.94,0,0,36),ink))
    sheen(strip,white,rgb(196,186,170))
    Instance.new("UISizeConstraint",strip).MaxSize=Vector2.new(520,36)
    UI.plaque(strip,false)
    local tip=label(strip,P(16,0),U(1,-32,1,0),"",paper,16)
    return amount,tip,strip
end
function UI.sign(root,title,i,fn)
    local dock=root:FindFirstChild("HubDock")
    if not dock then
        dock=box(root,U(.5,0,1,-12),U(.96,0,0,52))
        dock.Name="HubDock"
        dock.AnchorPoint=Vector2.new(.5,1)
        Instance.new("UISizeConstraint",dock).MaxSize=Vector2.new(740,52)
    end
    local b,t=button(dock,U((i-1)*.25,3,0,0),U(.25,-6,1,0),title,fn,i==1 and red or ink)
    if i==1 then
        for _,x in {0,1} do
            local d=centre(box(b,U(x,x==0 and 9 or -9,.5,0),P(5,5),gold))
            d.Rotation=45
        end
    end
    return b,t
end

function UI.route(gui)
    local bar=box(gui,P(9,8),U(1,-148,0,48),ink)
    sheen(bar,white,rgb(190,180,165))
    Instance.new("UISizeConstraint",bar).MaxSize=Vector2.new(596,48)
    UI.plaque(bar,false)

    local counter=round(box(bar,P(11,9),U(0,104,1,-18),rgb(46,33,22)),4)
    edge(counter,rule,1)
    local count=label(counter,P(4,1),U(1,-8,1,-5),"",gold,17,Enum.Font.RobotoMono)
    local track=round(box(counter,U(0,4,1,-3),U(1,-8,0,3),rgb(26,20,14)),2)
    local fill=round(box(track,P(0,0),S(0,1),gold),2)

    local dot=centre(box(bar,P(128,24),P(10,10),gold))
    dot.Rotation=45
    edge(dot,rgb(12,10,8),1)

    local text=label(bar,P(140,6),U(1,-254,1,-12),"",paper,18,bold,true)
    text.TextWrapped=true

    local statusBox=box(bar,U(1,-108,0,8),P(98,32))
    local pips={}
    local pipRow=box(statusBox,P(0,0),P(98,17))
    for i=1,3 do
        local pip=centre(box(pipRow,P(24+(i-1)*24,9),P(12,12),rgb(226,74,56)))
        pip.Rotation=45
        local stroke=edge(pip,gold,1)
        pips[i]={shape=pip,stroke=stroke}
    end
    local shieldPill=round(box(statusBox,P(10,18),P(78,15),rgb(34,76,62)),4)
    edge(shieldPill,rgb(112,218,178),1)
    shieldPill.Visible=false
    local shieldText=label(shieldPill,P(2,0),U(1,-4,1,0),"",rgb(210,255,236),11,bold)

    local lastHealth
    local function fit()
        local w=bar.AbsoluteSize.X
        local compact=w<390
        counter.Size=U(0,compact and 76 or 104,1,-18)
        dot.Position=P(compact and 98 or 128,24)
        statusBox.Size=P(compact and 72 or 98,32)
        statusBox.Position=U(1,compact and -80 or -108,0,8)
        pipRow.Size=P(compact and 72 or 98,17)
        for i,p in pips do
            p.shape.Position=P(compact and (16+(i-1)*20) or (24+(i-1)*24),9)
            p.shape.Size=P(compact and 10 or 12,compact and 10 or 12)
        end
        shieldPill.Size=P(compact and 66 or 78,15)
        shieldPill.Position=P(compact and 3 or 10,18)
        text.Position=P(compact and 110 or 140,6)
        text.Size=U(1,compact and -192 or -254,1,-12)
    end
    bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()

    return function(total,room,warning,health,maxHealth,shield,biomeId,bossActive)
        bar.Visible=room~=nil
        count.Text=total.." / 7777"
        text.Text=(room or "")..(warning and " (лок.)" or "")
        dot.BackgroundColor3=biomeDotColor(biomeId,bossActive)
        tween:Create(fill,TweenInfo.new(.32,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
            {Size=S(math.clamp(total/7777,0,1),1)}):Play()
        local maxHp=maxHealth or 3
        local hp=health or maxHp
        for i,p in pips do
            p.shape.Visible=i<=maxHp
            local full=i<=hp
            p.shape.BackgroundColor3=full and rgb(228,76,56) or rgb(34,26,22)
            p.stroke.Color=full and gold or rgb(96,78,56)
            if lastHealth and hp<lastHealth and i==hp+1 then
                p.shape.Size=P(17,17)
                tween:Create(p.shape,TweenInfo.new(.25,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
                    {Size=P(bar.AbsoluteSize.X<390 and 10 or 12,bar.AbsoluteSize.X<390 and 10 or 12)}):Play()
            end
        end
        lastHealth=hp
        local sh=shield or 0
        shieldPill.Visible=sh>0
        if sh>0 then shieldText.Text="Щит "..sh end
    end
end

function UI.console(gui,names,selectForm,reset,leave,openBag)
    local exit=button(gui,U(1,-130,0,8),P(121,48),"На площадь",leave)
    local body=box(gui,U(.5,0,1,-9),U(1,-16,0,128),ink)
    sheen(body,white,rgb(190,180,164))
    UI.plaque(body,false)
    body.AnchorPoint=Vector2.new(.5,1)
    Instance.new("UISizeConstraint",body).MaxSize=Vector2.new(752,128)

    local hintBox=round(box(body,P(12,8),U(1,-24,0,32),rgb(14,22,20)),4)
    edge(hintBox,rule,1)
    local hint=label(hintBox,P(8,0),U(1,-16,1,0),"",paper,15)
    hint.TextWrapped=true

    local staminaRow=box(body,P(12,43),U(1,-24,0,17))
    local staminaLabel=label(staminaRow,P(0,0),P(116,17),"СИЛЫ  100/100",paper,13,bold,true)
    local staminaTrack=round(box(staminaRow,P(120,4),U(1,-120,0,9),rgb(34,26,18)),4)
    edge(staminaTrack,rgb(96,76,50),1)
    local staminaFill=round(box(staminaTrack,P(0,0),S(1,1),rgb(138,206,120)),4)
    sheen(staminaFill,white,rgb(184,184,184))
    local staminaMark=centre(box(staminaTrack,S(.65,.5),P(2,13),paper))

    local statsBox=round(box(body,P(10,64),P(94,54),rgb(14,22,20)),4)
    edge(statsBox,rule,1)
    local squareLabel=label(statsBox,P(4,4),U(1,-8,0,26),"",gold,20,bold)
    local stepsLabel=label(statsBox,P(4,30),U(1,-8,0,20),"",paper,13)

    local keys=box(body,P(110,64),U(1,-120,0,54))
    local buttons={}
    for i=1,5 do
        local b,t=button(keys,U((i-1)*.2,2,0,0),U(.2,-4,1,0),names[i] or "Сброс",function()
            if i==5 then reset() else selectForm(i) end
        end,cream)
        local activeBar=round(box(b,P(10,3),U(1,-20,0,3),gold),2)
        activeBar.Visible=false
        local keyCap=round(box(b,P(6,6),U(1,-12,0,16),rgb(16,24,22)),3)
        keyCap.BackgroundTransparency=.35
        local keyText=label(keyCap,P(2,0),U(1,-4,1,0),"",gold,12,bold)
        t.Position=P(2,22)
        t.Size=U(1,-4,0,28)
        local icon
        if i<5 then
            icon=box(b,P(2,3),P(40,48))
            local figure=portraitModel(icon,{form=i})
            figure:PivotTo(CFrame.Angles(0,-.28,0))
        end
        buttons[i]={icon=icon,b=b,t=t,key=keyText,keyCap=keyCap,activeBar=activeBar}
    end
    local pack,packText=button(body,U(1,-115,0,6),P(105,36),"Сумка [E]",openBag)
    local api={hint=hint}
    function api.bag(bag)
        local count=0
        for _ in bag.active do count+=1 end
        packText.Text=(UserInput.TouchEnabled and "Сумка " or "[E] Сумка ")..count.."/"..Relics.slots
        local color=next(bag.owned) and rgb(42,85,68) or ink
        pack:SetAttribute("BaseColor",color)
        pack.BackgroundColor3=color
    end
    local displayedSkin
    function api.show(on,skin)
        if on and skin and skin~=displayedSkin then
            displayedSkin=skin
            for i=1,4 do
                local icon=buttons[i].icon
                icon.ViewportFrame:Destroy()
                local figure=portraitModel(icon,{form=i,skin=skin})
                figure:PivotTo(CFrame.Angles(0,-.28,0))
            end
        end
        local was=body.Visible
        body.Visible,exit.Visible=on,on
        if on and not was then
            body.Position=U(.5,0,1,18)
            tween:Create(body,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
                {Position=U(.5,0,1,-9)}):Play()
        end
    end
    function api.update(index,steps,square,unlock,furthest,target,stamina,maxStamina,attackCost)
        squareLabel.Text=square
        stepsLabel.Text="Ходы "..steps
        local cap=maxStamina or 100
        local cur=math.clamp(stamina or cap,0,cap)
        local need=attackCost or 65
        local ready=cur>=need
        staminaLabel.Text=(ready and "СИЛЫ  " or "УСТАЛ  ")..cur.."/"..cap
        staminaLabel.TextColor3=ready and paper or rgb(242,146,108)
        tween:Create(staminaFill,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
            Size=S(cap>0 and cur/cap or 0,1),
            BackgroundColor3=ready and rgb(138,206,120) or rgb(206,90,52),
        }):Play()
        staminaMark.Position=S(cap>0 and math.clamp(need/cap,0,1) or 0,.5)
        for i,k in buttons do
            local locked=unlock[i] and furthest<unlock[i]
            local active=i==index
            if k.icon then
                k.icon.ViewportFrame.ImageTransparency=locked and .55 or 0
                k.icon.ViewportFrame.ImageColor3=if active then rgb(133,102,77) else rgb(255,255,255)
            end
            local col=if active then paper elseif i==5 then red elseif locked then rgb(52,44,34) else rgb(42,72,54)
            k.b:SetAttribute("BaseColor",col)
            k.b.BackgroundColor3=col
            k.t.TextColor3=if active then ink elseif locked then rgb(198,180,148) else paper
            k.activeBar.Visible=active
            k.keyCap.BackgroundColor3=if active then red elseif locked then rgb(28,22,16) else rgb(16,28,22)
            k.key.TextColor3=if active then paper elseif locked then rgb(212,172,110) else gold
            k.key.Text=locked and (unlock[i]>=target and "—" or "Ряд "..unlock[i]) or (i==5 and "R" or tostring(i))
        end
    end
    local function resize()
        local w=body.AbsoluteSize.X
        local showIcons=w>=650
        for _,k in buttons do
            if not k.icon then continue end
            k.icon.Visible=showIcons
            local left=showIcons and 41 or 4
            k.t.Position=P(left,22)
            k.t.Size=U(1,-left-4,0,28)
            k.keyCap.Position=P(left+2,6)
            k.keyCap.Size=U(1,-left-8,0,16)
        end
        local small=w<520
        statsBox.Position=P(10,small and 8 or 64)
        statsBox.Size=P(small and 74 or 94,small and 32 or 54)
        squareLabel.Position=P(3,small and 1 or 4)
        squareLabel.Size=U(1,-6,0,small and 16 or 26)
        stepsLabel.Position=P(3,small and 16 or 30)
        stepsLabel.Size=U(1,-6,0,small and 14 or 20)
        hintBox.Position=P(small and 90 or 12,8)
        hintBox.Size=U(1,small and -212 or -134,0,32)
        keys.Position=P(small and 10 or 110,64)
        keys.Size=U(1,small and -20 or -120,0,54)
    end
    body:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    resize()
    api.show(false)
    return api
end

function UI.inventory(gui,bag,stamina,cap,request,close)
    local dim=shade(gui,nil,.14)
    dim.ZIndex=20
    local panel=centre(box(dim,S(.5,.5),P(380,590),rgb(54,36,26)))
    UI.plaque(panel,false)
    sheen(panel)
    reveal(panel)
    local scale=Instance.new("UIScale",panel)
    label(panel,P(18,9),P(180,35),"Инвентарь",paper,30,serif,true)
    local slots=label(panel,U(1,-171,0,11),P(155,30),"",gold,17,bold)
    local note=label(panel,P(15,44),U(1,-30,0,34),"",cream,15)
    note.TextWrapped=true
    local rows={}
    local sending=false
    local function done()
        if sending then return end
        dim:Destroy()
        close()
    end
    local render
    local function send(action,id)
        if sending then return end
        sending=true
        local result=request(action,id)
        sending=false
        if not result then note.Text="Не удалось применить. Попробуй ещё раз." return end
        bag,stamina=result.bag,result.stamina
        render()
    end
    for i,item in Relics.list do
        local row=round(box(panel,P(0,0),P(350,66),ink),4)
        local rim=edge(row,rule)
        local view=box(row,P(4,5),P(52,56),nil,"ViewportFrame")
        view.Ambient=rgb(185,175,161)
        local camera=Instance.new("Camera",view)
        camera.FieldOfView=35
        camera.CFrame=CFrame.lookAt(Vector3.new(2.4,1.9,4.7),Vector3.zero)
        view.CurrentCamera=camera
        RelicModels.make(item.id,view)
        label(row,P(57,3),P(194,22),item.name,paper,19,bold,true)
        local desc=label(row,P(57,24),P(194,39),item.text,cream,15,nil,true)
        desc.TextWrapped=true
        local use,caption=button(row,P(258,11),P(86,44),"Надеть",function() send("equip",item.id) end,cream)
        local state=label(row,P(255,10),P(91,46),"Не найдено",gold,14,bold)
        state.TextWrapped=true
        rows[i]={panel=row,rim=rim,view=view,use=use,caption=caption,state=state}
    end
    local charge,chargeText=button(panel,U(0,15,1,-59),P(214,44),"",function() send("charge") end,cream)
    local energy=label(panel,U(0,15,1,-59),P(214,44),"",paper,16,bold)
    button(panel,U(1,-139,1,-59),P(124,44),"Закрыть [E]",done)
    render=function()
        local count,found=0,0
        for _ in bag.active do count+=1 end
        for _ in bag.owned do found+=1 end
        slots.Text="Надето  "..count.." / "..Relics.slots
        note.Text=if found==0 then "Встань на клетку с реликвией. Сумка хранится до конца забега."
            elseif count>=Relics.slots then "Чтобы сменить реликвию, сначала сними одну из надетых."
            else "Собрано "..found.." из "..#rows.."  •  Повтор даёт заряд на +"..Relics.charge.." сил."
        for i,c in rows do
            local id=Relics.list[i].id
            local on,owned=bag.active[id],bag.owned[id]
            c.panel.BackgroundColor3=on and rgb(36,75,59) or ink
            c.rim.Color=on and gold or rule
            c.view.ImageTransparency=owned and 0 or .58
            c.use.Visible=owned==true and (on==true or count<Relics.slots)
            c.caption.Text=on and "Снять" or "Надеть"
            c.state.Visible=not c.use.Visible
            c.state.Text=owned and "В сумке" or "Не найдено"
        end
        charge.Visible=bag.charges>0 and stamina<cap
        chargeText.Text="Заряд ×"..bag.charges.."   •   +"..math.min(cap-stamina,Relics.charge).." сил"
        energy.Visible=not charge.Visible
        energy.Text="Силы "..stamina.."/"..cap.."   •   Заряды "..bag.charges
    end
    local function fit()
        local size=dim.AbsoluteSize
        local cols=size.X>size.Y*1.25 and 2 or 1
        local w,h=22+358*cols,152+74*math.ceil(#rows/cols)
        panel.Size=P(w,h)
        scale.Scale=math.clamp(math.min((size.X-12)/w,(size.Y-12)/h),.01,1.2)
        for i,c in rows do
            c.panel.Position=P(15+358*((i-1)%cols),80+74*math.floor((i-1)/cols))
        end
    end
    dim:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()
    render()
    -- The gameplay ScreenGui uses Global ordering. Keep the whole panel above the dimmer.
    panel.ZIndex=21
    for _,obj in panel:GetDescendants() do
        if obj:IsA("GuiObject") then obj.ZIndex=21 end
    end
    return done
end

function UI.sheet(root,title,height,close,backText)
    local dim=shade(root)
    local page=centre(box(dim,S(.5,.5),P(356,height-10),paper))
    sheen(page,white,rgb(232,216,184))
    binding(page)
    local scale=Instance.new("UIScale",page)
    local function fit()
        scale.Scale=math.min(1.16,(root.AbsoluteSize.X-18)/356,(root.AbsoluteSize.Y-16)/(height-10))
    end
    dim:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()
    label(page,P(18,10),P(320,44),title,ink,31,serif)
    ornateRule(page,57,324)
    if close then button(page,U(0,18,1,-58),P(320,44),backText or "На площадь",close) end
    return dim,page
end
function UI.note(parent,y,h,value)
    local t=label(parent,P(18,y),P(320,h),value,muted,16)
    t.TextWrapped=true
    return t
end
function UI.stat(parent,i,title,value)
    local y=91+(i-1)*40
    label(parent,P(20,y),P(230,39),title,ink,16,nil,true)
    label(parent,P(254,y),P(80,39),tostring(value),red,20,bold).TextXAlignment=Enum.TextXAlignment.Right
    box(parent,P(18,y+39),P(320,1),rule)
end
function UI.shop(root,profile,color,equip,close,backText)
    local dim=shade(root,nil,.18)
    local case=centre(box(dim,S(.5,.5),P(694,412),rgb(55,37,26)))
    case.Name="BishopShop"
    sheen(case,white,rgb(142,132,120))
    UI.plaque(case,false)
    reveal(case)
    local scale=Instance.new("UIScale",case)
    label(case,P(19,9),U(1,-157,0,45),"Лавка Слона",paper,34,serif,true)
    local wallet=box(case,U(1,-126,0,14),P(108,36),ink)
    UI.plaque(wallet,true)
    disc(wallet,22,18,21,gold)
    disc(wallet,22,18,15,rule)
    centre(box(wallet,P(22,18),P(7,7),paper)).Rotation=45
    local balance=label(wallet,P(38,1),P(60,34),"",paper,22,bold)
    local tabs=box(case,P(17,60),U(1,-34,0,44),rgb(26,20,16))
    local footer=box(case,U(0,17,1,-59),U(1,-34,0,44))
    button(footer,P(0,0),P(125,44),backText,close)
    label(footer,P(135,0),U(1,-135,1,0),"Один набор для всех фигур",cream,16).TextWrapped=true

    local cards,keys={},{}
    local form=1
    local function fit()
        local size=dim.AbsoluteSize
        local narrow=size.X<size.Y*1.12
        local cols=narrow and 2 or 4
        local w,h=cols*168+22,narrow and 652 or 412
        case.Size=P(w,h)
        scale.Scale=math.clamp(math.min((size.X-12)/w,(size.Y-12)/h),.01,1.3)
        for i,c in cards do
            c.panel.Position=P(17+(i-1)%cols*168,116+math.floor((i-1)/cols)*240)
        end
    end
    local function refresh()
        balance.Text=tostring(profile.coins)
        for i,c in cards do
            local chosen=profile.skin==i
            local owned=profile.owned[i]
            local price=profile.skins[i].price
            local canBuy=owned or profile.coins>=price
            c.rim.Color=chosen and gold or rule
            c.rim.Thickness=chosen and 3 or 1
            c.action.Visible=not chosen and canBuy
            c.actionText.Text=owned and "Выбрать" or "Купить за "..price
            c.stamp.Visible=not c.action.Visible
            c.stamp.BackgroundColor3=chosen and rgb(36,74,57) or rgb(67,43,32)
            c.status.Text=chosen and "Выбрано" or "Не хватает "..(price-profile.coins)
            c.price.Text=owned and "В коллекции" or "Цена  ·  "..price
        end
    end
    local function preview(index)
        form=index
        for i,key in keys do
            key.face.BackgroundColor3=i==index and gold or ink
            key.text.TextColor3=i==index and ink or cream
        end
        for _,c in cards do
            if c.view then c.view:Destroy() end
            local model,view,cam=portraitModel(c.stage,{form=index,skin=c.skin})
            c.view=view
            view.Ambient=rgb(161,157,150)
            view.LightColor=rgb(255,244,218)
            local focus=Vector3.new(0,c.skin.style=="classic" and ({2.25,2.55,1.98,2.55})[index] or 2.58,0)
            local distance=c.skin.style=="classic" and ({8.6,9.7,8.2,9.6})[index] or 9.15
            cam.CFrame=CFrame.lookAt(focus+Vector3.new(0,1.85,distance),focus)
            model:PivotTo(CFrame.Angles(0,-.52,0))
            c.camera=cam
            c.rest=cam.CFrame
            c.turned=false
            c.turn=CFrame.lookAt(focus+Vector3.new(-distance*.72,1.45,distance*.68),focus)
        end
    end
    for i,name in {"Пешка","Конь","Ладья","Слон"} do
        local key=round(box(tabs,U((i-1)/4,1,0,1),U(.25,-2,1,-2),ink,"TextButton"),4)
        local text=label(key,P(2,0),U(1,-4,1,0),name,cream,18,bold)
        keys[i]={face=key,text=text}
        key.Activated:Connect(function()
            if form~=i then playTick() preview(i) end
        end)
    end
    for i,item in profile.skins do
        local tint=color(item)
        local panel=round(box(case,P(0,0),P(156,228),paper),5)
        local rim=edge(panel,rule)
        sheen(panel,white,rgb(224,206,175))
        local stage=box(panel,P(4,4),P(148,119),ink:Lerp(tint,.21))
        sheen(stage,white,rgb(96,94,89))
        local shadow=round(centre(box(stage,S(.5,.87),P(84,13),rgb(12,10,8))),20)
        shadow.BackgroundTransparency=.45
        local chip=disc(panel,20,141,16,tint)
        edge(chip,muted)
        label(panel,P(36,125),P(116,30),item.name,ink,21,bold,true)
        local price=label(panel,P(10,153),P(136,23),"",muted,15)
        local action,actionText=button(panel,P(7,178),P(142,43),"",function()
            equip(i)
            refresh()
        end)
        local stamp=round(box(panel,P(7,178),P(142,43),ink),5)
        local status=label(stamp,P(4,0),U(1,-8,1,0),"",paper,17,bold)
        local card={panel=panel,rim=rim,skin=item,stage=stage,price=price,
            action=action,actionText=actionText,stamp=stamp,status=status}
        cards[i]=card
        local function turn(active)
            tween:Create(card.camera,TweenInfo.new(.32,Enum.EasingStyle.Sine),
                {CFrame=active and card.turn or card.rest}):Play()
        end
        stage.MouseEnter:Connect(function() if UserInput.MouseEnabled then turn(true) end end)
        stage.MouseLeave:Connect(function() if UserInput.MouseEnabled then turn(false) end end)
        stage.TouchTap:Connect(function()
            card.turned=not card.turned
            turn(card.turned)
        end)
    end
    dim:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()
    preview(form)
    refresh()
    return dim
end

function UI.dialogue(gui,config)
    local hostile=config.hostile==true
    local accent=hostile and Art.signal or gold
    local innerTone=hostile and rgb(168,48,30) or rule
    local obsidian=rgb(16,17,15)
    local dim=box(gui,P(0,0),S(1,1),rgb(5,4,3),"TextButton")
    dim.BackgroundTransparency=1
    dim.ZIndex=10
    tween:Create(dim,TweenInfo.new(.2),{BackgroundTransparency=.64}):Play()

    local panel=box(dim,U(.5,0,1,24),U(.95,0,1,-24),obsidian)
    sheen(panel,rgb(255,255,255),rgb(198,190,178))
    panel.AnchorPoint=Vector2.new(.5,1)
    panel.Active=true
    panel.ZIndex=11
    Instance.new("UISizeConstraint",panel).MaxSize=Vector2.new(728,314)
    edge(panel,rgb(36,24,16),2)
    tween:Create(panel,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=U(.5,0,1,-12)}):Play()

    local inner=box(panel,P(5,5),U(1,-10,1,-10))
    inner.ZIndex=12
    edge(inner,innerTone,1.5)
    for _,x in {0,1} do
        for _,y in {0,1} do
            local st=centre(box(inner,S(x,y),P(6,6),accent))
            st.Rotation=45
            st.ZIndex=13
        end
    end

    local portraitBox=box(panel,P(12,12),U(0,152,1,-24),rgb(18,14,12))
    portraitBox.ZIndex=13
    edge(portraitBox,hostile and Art.signal or innerTone,1)

    local viewport=Instance.new("ViewportFrame")
    viewport.BackgroundColor3=hostile and rgb(26,10,10) or rgb(16,15,13)
    viewport.BorderSizePixel=0
    viewport.Position=P(2,2)
    viewport.Size=U(1,-4,1,-30)
    viewport.Ambient=hostile and rgb(172,118,108) or rgb(168,152,130)
    viewport.LightColor=hostile and rgb(255,204,178) or rgb(255,228,186)
    viewport.LightDirection=Vector3.new(-.5,-.7,-1)
    viewport.ZIndex=14
    viewport.Parent=portraitBox

    local cam=Instance.new("Camera")
    cam.FieldOfView=36
    cam.CFrame=CFrame.lookAt(Vector3.new(2.3,4,10),Vector3.new(0,2.5,0))
    cam.Parent=viewport
    viewport.CurrentCamera=cam

    local model
    if config.piece then
        model=Pieces(config.piece.form,config.piece.enemy,config.piece.tint,config.piece.aggressive)
        model.Parent=viewport
        model:PivotTo(CFrame.new())
    end

    local badge=box(portraitBox,U(0,2,1,-26),U(1,-4,0,24),hostile and rgb(117,18,12) or rgb(32,27,22))
    badge.ZIndex=14
    local badgeText=label(badge,P(4,0),U(1,-8,1,0),config.tag or (hostile and "АГРЕССИВНЫЙ" or "МИРНЫЙ"),
        hostile and rgb(255,224,206) or Art.bone,12,bodyFont)
    badgeText.ZIndex=15

    local right=box(panel,P(176,12),U(1,-188,1,-24))
    right.ZIndex=13

    local header=label(right,P(0,0),U(.68,0,0,25),config.name or "",
        hostile and rgb(255,112,86) or Art.bone,21,bold,true)
    header.ZIndex=14

    local statusHint=label(right,U(.68,0,0,0),U(.32,0,0,25),"[Esc] закрыть",
        rgb(166,154,132),12,bodyFont)
    statusHint.TextXAlignment=Enum.TextXAlignment.Right
    statusHint.ZIndex=14

    local div1=box(right,P(0,27),U(1,0,0,1),innerTone)
    div1.ZIndex=14

    local textBtn=box(right,P(0,31),U(1,0,0,66),obsidian,"TextButton")
    textBtn.BackgroundTransparency=1
    textBtn.ZIndex=14

    local textLabel=box(textBtn,P(2,0),U(1,-18,1,0),obsidian,"TextLabel")
    textLabel.BackgroundTransparency=1
    textLabel.Font=bodyFont
    textLabel.TextColor3=Art.bone
    textLabel.TextScaled=true
    textLabel.TextWrapped=true
    textLabel.TextXAlignment=Enum.TextXAlignment.Left
    textLabel.TextYAlignment=Enum.TextYAlignment.Top
    textLabel.Text=""
    textLabel.MaxVisibleGraphemes=0
    textLabel.ZIndex=15
    Instance.new("UITextSizeConstraint",textLabel).MaxTextSize=18

    local nextMark=label(textBtn,U(1,-14,1,-16),P(14,16),"▼",accent,13,bodyFont)
    nextMark.Visible=false
    nextMark.ZIndex=15

    local div2=box(right,P(0,100),U(1,0,0,1),innerTone)
    div2.ZIndex=14

    local choicesFrame=box(right,P(0,105),U(1,0,1,-105))
    choicesFrame.ZIndex=14

    local blip=Instance.new("Sound")
    blip.SoundId="rbxasset://sounds/action_jump_land.mp3"
    blip.Volume=.055
    blip.Parent=SoundService

    local baseVoice=config.voice or 1.5
    local alive,speaking,cleaned=true,false,false
    local speechId,selected=0,1
    local currentOptions,optionRows={},{}
    local renderConn,keyConn
    local startClock=os.clock()

    local touchOnly=UserInput.TouchEnabled and not UserInput.KeyboardEnabled
    local function layout()
        local narrow=panel.AbsoluteSize.X<540
        local tiny=panel.AbsoluteSize.X<420
        portraitBox.Visible=not tiny
        statusHint.Visible=not narrow and not touchOnly
        header.Size=U(statusHint.Visible and .68 or 1,0,0,25)
        if tiny then
            right.Position=P(12,12)
            right.Size=U(1,-24,1,-24)
            return
        end
        local pw=narrow and 96 or 152
        cam.FieldOfView=narrow and 52 or 36
        portraitBox.Size=U(0,pw,1,-24)
        right.Position=P(pw+24,12)
        right.Size=U(1,-(pw+36),1,-24)
    end
    panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    layout()

    local function cleanup()
        if cleaned then return end
        cleaned=true
        alive=false
        speechId+=1
        if renderConn then renderConn:Disconnect() renderConn=nil end
        if keyConn then keyConn:Disconnect() keyConn=nil end
        if blip then blip:Destroy() blip=nil end
    end
    dim.Destroying:Connect(cleanup)

    local controls={}
    function controls.close()
        cleanup()
        if dim.Parent then dim:Destroy() end
    end
    function controls.setTag(newTag)
        badgeText.Text=newTag
    end
    function controls.skip()
        if not speaking then return false end
        speechId+=1
        textLabel.MaxVisibleGraphemes=-1
        speaking=false
        nextMark.Visible=true
        statusHint.Text="[Esc] закрыть"
        return true
    end
    function controls.say(newText)
        speechId+=1
        local myId=speechId
        local fullText=newText or ""
        textLabel.Text=fullText
        textLabel.MaxVisibleGraphemes=0
        speaking=true
        nextMark.Visible=false
        statusHint.Text="[Пробел] пропустить"
        local total=utf8.len(fullText) or #fullText
        task.spawn(function()
            local spoken=0
            for i=1,total do
                if not alive or speechId~=myId then return end
                textLabel.MaxVisibleGraphemes=i
                local startPos=utf8.offset(fullText,i)
                local nextPos=utf8.offset(fullText,i+1)
                local ch=if startPos then fullText:sub(startPos,nextPos and nextPos-1 or #fullText) else ""
                local isSpace=ch==" " or ch=="\n" or ch=="\t"
                local isPause=ch=="." or ch=="!" or ch=="?"
                if not isSpace and not isPause then
                    spoken+=1
                    if spoken%4==1 and blip then
                        blip.PlaybackSpeed=baseVoice*(.94+math.random()*.14)
                        blip:Play()
                    end
                end
                task.wait(if isPause and i<total then .08 else .022)
            end
            if alive and speechId==myId then
                textLabel.MaxVisibleGraphemes=-1
                speaking=false
                nextMark.Visible=true
                statusHint.Text="[Esc] закрыть"
            end
        end)
    end

    local function refreshOptions()
        for i,row in optionRows do
            local opt=currentOptions[i]
            local isSel=i==selected
            if opt.tone=="danger" then
                row.btn.BackgroundTransparency=isSel and 0 or .82
                row.btn.BackgroundColor3=isSel and rgb(126,28,20) or rgb(40,15,13)
                row.stroke.Color=isSel and rgb(255,126,104) or rgb(116,42,32)
                row.stroke.Transparency=isSel and 0 or .55
                row.label.TextColor3=isSel and rgb(255,214,202) or rgb(244,98,74)
                row.arrow.TextColor3=rgb(255,180,150)
            elseif opt.tone=="disabled" then
                row.btn.BackgroundTransparency=isSel and .25 or .65
                row.btn.BackgroundColor3=rgb(36,30,26)
                row.stroke.Color=rgb(92,78,66)
                row.stroke.Transparency=isSel and .35 or .75
                row.label.TextColor3=isSel and rgb(176,152,134) or rgb(142,124,108)
                row.arrow.TextColor3=rgb(156,136,118)
            elseif opt.tone=="muted" then
                row.btn.BackgroundTransparency=isSel and .12 or 1
                row.btn.BackgroundColor3=rgb(52,46,38)
                row.stroke.Color=rule
                row.stroke.Transparency=isSel and .25 or 1
                row.label.TextColor3=isSel and Art.bone or rgb(186,174,152)
                row.arrow.TextColor3=gold
            else
                row.btn.BackgroundTransparency=isSel and .08 or .78
                row.btn.BackgroundColor3=isSel and rgb(78,62,40) or rgb(34,29,22)
                row.stroke.Color=isSel and gold or rule
                row.stroke.Transparency=isSel and 0 or .65
                row.label.TextColor3=isSel and rgb(255,246,214) or Art.bone
                row.arrow.TextColor3=gold
            end
            row.arrow.Visible=isSel
            row.keyCap.Visible=not touchOnly
            row.keyCap.BackgroundColor3=if isSel and opt.tone=="danger" then red elseif isSel then rgb(32,26,18) else rgb(24,22,19)
            row.label.Text=opt.label
        end
    end

    local function activate(index)
        local opt=currentOptions[index]
        if not alive or not opt then return end
        playTick(1.8,.075)
        if opt.onSelect then opt.onSelect(controls) end
    end

    local function arrangeRows()
        local count=math.max(1,#optionRows)
        local height=math.clamp(math.floor((choicesFrame.AbsoluteSize.Y+3)/count)-3,1,46)
        for i,row in optionRows do
            row.btn.Position=P(0,(i-1)*(height+3))
            row.btn.Size=U(1,0,0,height)
            local left=touchOnly and 22 or 48
            row.label.Position=P(left,0)
            row.label.Size=U(1,-left-8,1,0)
        end
    end
    choicesFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrangeRows)
    function controls.setOptions(options)
        for _,row in optionRows do row.btn:Destroy() end
        table.clear(optionRows)
        currentOptions=options or {}
        selected=math.clamp(selected,1,math.max(1,#currentOptions))
        for i,opt in currentOptions do
            local btn=round(box(choicesFrame,P(0,0),U(1,0,0,44),rgb(60,53,43),"TextButton"),3)
            btn.BackgroundTransparency=1
            btn.ZIndex=15
            local stroke=edge(btn,rule,1)
            local arrow=label(btn,P(4,0),P(16,44),"▸",gold,15,bold)
            arrow.Size=U(0,16,1,0)
            arrow.ZIndex=16
            local keyCap=round(box(btn,P(21,0),P(22,20),rgb(24,22,19)),3)
            keyCap.AnchorPoint=Vector2.new(0,.5)
            keyCap.Position=U(0,21,.5,0)
            keyCap.ZIndex=16
            edge(keyCap,rule,1)
            local keyLbl=label(keyCap,P(0,0),S(1,1),tostring(i),gold,12,bold)
            keyLbl.ZIndex=17
            local lbl=box(btn,P(48,0),U(1,-56,1,0),obsidian,"TextLabel")
            lbl.BackgroundTransparency=1
            lbl.Font=bodyFont
            lbl.TextScaled=true
            lbl.TextXAlignment=Enum.TextXAlignment.Left
            lbl.ZIndex=16
            Instance.new("UITextSizeConstraint",lbl).MaxTextSize=15
            btn.MouseEnter:Connect(function()
                if selected~=i then
                    selected=i
                    playTick(2.6,.028)
                    refreshOptions()
                end
            end)
            btn.Activated:Connect(function()
                selected=i
                refreshOptions()
                activate(i)
            end)
            optionRows[i]={btn=btn,label=lbl,stroke=stroke,arrow=arrow,keyCap=keyCap}
        end
        arrangeRows()
        refreshOptions()
    end

    textBtn.Activated:Connect(function() controls.skip() end)
    dim.Activated:Connect(function()
        if config.onCancel then config.onCancel() end
    end)

    local hotkeys={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four}
    keyConn=UserInput.InputBegan:Connect(function(inputObj,processed)
        if processed or not alive or UserInput:GetFocusedTextBox() then return end
        local code=inputObj.KeyCode
        local digit=table.find(hotkeys,code)
        if digit and currentOptions[digit] then
            selected=digit
            refreshOptions()
            activate(digit)
        elseif code==Enum.KeyCode.Up or code==Enum.KeyCode.W then
            if #currentOptions>0 then
                selected=(selected-2)%#currentOptions+1
                playTick(2.5,.028)
                refreshOptions()
            end
        elseif code==Enum.KeyCode.Down or code==Enum.KeyCode.S then
            if #currentOptions>0 then
                selected=selected%#currentOptions+1
                playTick(2.5,.028)
                refreshOptions()
            end
        elseif code==Enum.KeyCode.Space or code==Enum.KeyCode.Return then
            if not controls.skip() then activate(selected) end
        elseif code==Enum.KeyCode.Escape then
            if config.onCancel then config.onCancel() end
        end
    end)

    renderConn=RunService.RenderStepped:Connect(function()
        if not alive then return end
        local t=os.clock()-startClock
        if model then
            local bob=math.sin(t*2.2)*.08
            local yaw=math.sin(t*1.4)*.14
            local pitch=hostile and -.1 or 0
            local roll=0
            if speaking then
                local hop=math.abs(math.sin(t*18))
                bob+=hop*.24
                pitch-=.14*hop
            end
            if hostile and math.sin(t*13)>.96 then
                roll=.09
            end
            model:PivotTo(CFrame.new(0,bob,0)*CFrame.Angles(pitch,yaw,roll))
        end
        if not speaking then
            nextMark.Visible=math.floor(t*2.5)%2==0
        end
    end)

    controls.setOptions(config.options)
    controls.say(config.text)
    return dim,controls
end

function UI.meeting(gui,person,kind,reward,capture,duplicate,hostile,stamina,attackCost,staminaRegen,decide)
    local sent=false
    local dialogControls
    local function choose(action)
        if sent then return end
        sent=true
        if dialogControls then dialogControls.close() end
        decide(action)
    end
    local curStam=stamina or 0
    local needStam=attackCost or 0
    local tired=curStam<needStam
    local baseStrike=if type(capture)=="string" then capture elseif capture then "Взять фигурой" elseif hostile then "Атаковать" else "Напасть"
    local strikeOption=if tired then
        {label=baseStrike.."  [мало сил: "..curStam.."/"..needStam.."]",tone="disabled",onSelect=function(c)
            local rows=math.ceil((needStam-curStam)/math.max(1,staminaRegen or 5))
            c.say("Слишком устал для удара. Пройди ещё "..rows.." новых рядов, чтобы восстановить силы.")
        end}
    else
        {label=baseStrike.."  +"..reward.."  (−"..needStam.." сил)",tone="danger",onSelect=function() choose("strike") end}
    local initialOptions
    local function buildPeaceful(talking)
        local opts={
            {label=talking and "Забрать подарок" or "Поговорить",tone="primary",onSelect=function(c)
                if talking then choose("talk") return end
                c.say(duplicate and "У тебя такой уже есть. Возьми запасной предохранитель." or person.reply)
                c.setOptions(buildPeaceful(true))
            end},
            strikeOption,
            {label="Осмотреть",tone="muted",onSelect=function(c)
                c.say(person.inspect or "Выглядит подозрительно спокойно.")
            end},
            {label="Пройти мимо",tone="muted",onSelect=function() choose(nil) end},
        }
        return opts
    end
    if hostile then
        initialOptions={
            strikeOption,
            {label="Осмотреть",tone="muted",onSelect=function(c)
                c.say(person.hostileInspect or "Красные клетки под ударом. После выпада отдыхает 2 хода.")
            end},
            {label="Отойти",tone="muted",onSelect=function() choose(nil) end},
        }
    else
        initialOptions=buildPeaceful(false)
    end
    _,dialogControls=UI.dialogue(gui,{
        name=person.name,
        tag=hostile and "ПРОТИВНИК" or "МИРНЫЙ",
        hostile=hostile,
        piece={form=kind,enemy=true,aggressive=hostile},
        voice=(person.voice or 1.5)*(hostile and .72 or 1),
        text=hostile and (person.hostileLine or "На службе у Короля. Переговоров не будет.") or person.line,
        options=initialOptions,
        onCancel=function() choose(nil) end,
    })
end

function UI.choose(gui,offer,upgrades,selectUpgrade)
    local layer,paper=UI.sheet(gui,"Лавка механика",#offer*88+126)
    UI.note(paper,62,26,"Выбери одно улучшение")
    for i,index in offer do
        local item=upgrades[index]
        local y=93+(i-1)*86
        local card=round(box(paper,P(16,y),P(324,80),rgb(242,217,169)),6)
        edge(card,rule,1)
        round(box(card,P(0,8),P(4,64),gold),2)
        button(card,P(10,6),P(304,38),item[2],function()
            if selectUpgrade(index) then layer:Destroy() end
        end)
        local desc=label(card,P(12,45),P(300,32),item[3],muted,14)
        desc.TextWrapped=true
    end
end

local function ending(gui,won,steps,reason,close)
    local dim=shade(gui,nil,.42)
    local page=centre(box(dim,S(.5,.5),P(404,312),ink))
    sheen(page,white,rgb(184,174,158))
    local scale=Instance.new("UIScale",page)
    local function fit()
        scale.Scale=math.min(1.24,(gui.AbsoluteSize.X-18)/404,(gui.AbsoluteSize.Y-12)/312)
    end
    dim:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()
    UI.plaque(page,false)
    reveal(page)
    local accent=won and gold or rgb(218,107,78)
    for i=0,11 do
        local a=i*math.pi/6
        centre(box(page,P(202+31*math.sin(a),54-31*math.cos(a)),P(2,7),accent)).Rotation=i*30
    end
    for _,angle in {won and -52 or 165,won and 47 or 132} do
        local hand=box(page,P(202,54),P(3,23),accent)
        hand.AnchorPoint=Vector2.new(.5,1)
        hand.Rotation=angle
    end
    disc(page,202,54,8,paper)
    label(page,P(10,98),P(384,48),won and "Врата Рая" or "Часы остановились",paper,39,serif)
    label(page,P(12,148),P(380,28),reason,gold,17,bold)
    local statBox=round(box(page,P(76,182),P(252,36),rgb(14,22,20)),4)
    edge(statBox,rule,1)
    label(statBox,P(8,0),U(1,-16,1,0),"Ходов за забег   •   "..steps,paper,16,bold)
    button(page,P(82,238),P(240,48),"На площадь",function()
        dim:Destroy()
        close()
    end,won and cream or red)
end
function UI.heaven(gui,steps,close)
    ending(gui,true,steps,"Все 7777 шагов пройдены",close)
end
function UI.death(gui,steps,attacker,close)
    ending(gui,false,steps,attacker and "Удар противника" or "Ловушка",close)
end
function UI.reward(gui,amount)
    local pill=round(centre(box(gui,S(.5,.34),P(102,38),ink)),18)
    edge(pill,gold,1.5)
    disc(pill,20,19,20,gold)
    disc(pill,20,19,14,red)
    centre(box(pill,P(20,19),P(6,6),gold)).Rotation=45
    local t=label(pill,P(34,0),P(62,38),"+"..amount,gold,22,bold,true)
    local s=Instance.new("UIScale",pill)
    s.Scale=.72
    tween:Create(s,TweenInfo.new(.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
    tween:Create(pill,TweenInfo.new(.92,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=S(.5,.21),BackgroundTransparency=1}):Play()
    tween:Create(t,TweenInfo.new(.92),{TextTransparency=1}):Play()
    Debris:AddItem(pill,.98)
end

local activeBanner
function UI.banner(gui,title,subtitle,accentColor)
    if activeBanner and activeBanner.Parent then activeBanner:Destroy() end
    local accent=accentColor or gold
    local card=centre(box(gui,U(.5,0,0,46),U(.92,0,0,58),ink))
    card.Active=false
    card.ZIndex=8
    Instance.new("UISizeConstraint",card).MaxSize=Vector2.new(440,58)
    sheen(card,white,rgb(184,174,160))
    local rim=UI.plaque(card,false)
    rim.Color=accent
    local t1=label(card,P(16,6),U(1,-32,0,26),"◆  "..string.upper(title or "").."  ◆",accent,18,serif)
    local t2=label(card,P(16,32),U(1,-32,0,19),subtitle or "",paper,13,bodyFont)
    t1.ZIndex,t2.ZIndex=9,9
    activeBanner=card
    card.BackgroundTransparency=1
    t1.TextTransparency=1
    t2.TextTransparency=1
    tween:Create(card,TweenInfo.new(.26,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=U(.5,0,0,86),BackgroundTransparency=.04}):Play()
    tween:Create(t1,TweenInfo.new(.24),{TextTransparency=0}):Play()
    tween:Create(t2,TweenInfo.new(.24),{TextTransparency=0}):Play()
    task.delay(2.5,function()
        if activeBanner~=card or not card.Parent then return end
        tween:Create(card,TweenInfo.new(.38,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=U(.5,0,0,72),BackgroundTransparency=1}):Play()
        tween:Create(t1,TweenInfo.new(.32),{TextTransparency=1}):Play()
        tween:Create(t2,TweenInfo.new(.32),{TextTransparency=1}):Play()
        Debris:AddItem(card,.42)
    end)
end
return UI
