-- Horological Brass & Deep Enamel UI suite for Pawn Odyssey.
-- Covers lobby dock, merchant atelier, relic vault, mechanic draft,
-- ledger sheets, Overchess dialogue, gameplay HUD, banners, and endings.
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

-- Unified palette: deep enameled workshop slate + brushed brass + ivory ink.
local ink=rgb(16,22,20)          -- obsidian / caseBg
local wellBg=rgb(10,15,14)       -- recessed trays, counters, sockets
local cardBg=rgb(24,33,30)       -- elevated interactive cards
local cardActive=rgb(31,61,49)   -- equipped / emerald active surface
local paper=rgb(250,234,198)     -- crisp ivory ink & primary light highlight
local cream=rgb(218,194,152)     -- warm secondary body text
local mutedText=rgb(148,134,112) -- captions & locked labels
local gold=rgb(232,180,96)       -- brushed brass highlight
local rule=rgb(142,105,58)       -- antique bronze hairline
local red=rgb(156,40,32)         -- wax seal crimson
local signal=rgb(226,74,56)      -- danger / hostile highlight
local emerald=rgb(78,204,148)    -- ready / equipped / shield
local teal=rgb(86,228,198)       -- relic charge energy
local white=rgb(255,255,255)

local bold,serif,bodyFont=Enum.Font.SourceSansBold,Enum.Font.Garamond,Enum.Font.RobotoCondensed
local monoFont=Enum.Font.RobotoMono

local uiSound=Instance.new("Sound")
uiSound.SoundId="rbxasset://sounds/action_jump_land.mp3"
uiSound.Volume=.06
uiSound.Parent=SoundService
local function playTick(speed,vol)
    uiSound.PlaybackSpeed=speed or 2.2
    uiSound.Volume=vol or .05
    uiSound:Play()
end

-- Display metadata for skins, relics, and mechanic upgrades.
local skinMeta={
    classic={
        tag="КЛАССИКА",
        subtitle="Фарфор мастерской",
        desc="Чёткий классический шаг и латунные искры при взятии.",
        quip="Старый добрый фарфор. Никаких лишних шестерёнок.",
        tint=rgb(232,180,96),
    },
    garden={
        tag="БОТАНИКА",
        subtitle="Садовый горшок",
        desc="Высокая прыгучая дуга и шлейф розовых лепестков.",
        quip="Свежая рассада. Прыгает выше, оставляет лепестки.",
        tint=rgb(108,196,126),
    },
    diver={
        tag="СКАФАНДР",
        subtitle="Медный водолаз",
        desc="Тяжёлый разгон и шлейф морских пузырей.",
        quip="Тяжёлая медь — зато в Литейной не жмёт.",
        tint=rgb(84,198,196),
    },
    astral={
        tag="АСТРАЛ",
        subtitle="Звёздный астролябий",
        desc="Парит в полёте, вращается и сыплет звёздами.",
        quip="Собрано по звёздным часам. Крутится в воздухе сама.",
        tint=rgb(184,140,242),
    },
}

local relicMeta={
    spring={tag="+1 сила / ряд",accent=rgb(86,228,198)},
    die={tag="+1 монета",accent=rgb(232,180,96)},
    coil={tag="+12 сил / удар",accent=rgb(104,172,255)},
    heart={tag="+1 ♥ / 25 р.",accent=rgb(236,92,108)},
    badge={tag="+2 мон. / враг",accent=rgb(232,180,96)},
    key={tag="+15 сил / рычаг",accent=rgb(246,188,88)},
}

local upgradeMeta={
    brakes={tag="МЕХАНИКА",glyph="◆",accent=rgb(104,188,242)},
    coffee={tag="МЕХАНИКА",glyph="▲",accent=rgb(238,176,84)},
    repair={tag="ЗАЩИТА",glyph="❖",accent=rgb(108,208,148)},
    shield={tag="ЗАЩИТА",glyph="✚",accent=rgb(86,228,198)},
    profit={tag="ЭКОНОМИКА",glyph="◈",accent=rgb(242,196,92)},
    bounty={tag="ЭКОНОМИКА",glyph="⚔",accent=rgb(236,104,88)},
    cash={tag="ЭКОНОМИКА",glyph="★",accent=rgb(250,214,116)},
}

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
local function edge(obj,c,t,alpha)
    local stroke=Instance.new("UIStroke")
    stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    stroke.LineJoinMode=Enum.LineJoinMode.Miter
    stroke.Color,stroke.Thickness=c,t or 1
    if alpha then stroke.Transparency=alpha end
    stroke.Parent=obj
    return stroke
end
local function sheen(obj,top,bot,rot)
    local existing=obj:FindFirstChildOfClass("UIGradient")
    if existing then return existing end
    local g=Instance.new("UIGradient")
    g.Color=ColorSequence.new(top or white,bot or rgb(192,188,180))
    g.Rotation=rot or 90
    g.Parent=obj
    return g
end
local function topHighlight(obj,alpha)
    local h=box(obj,P(6,1),U(1,-12,0,1),paper)
    h.BackgroundTransparency=alpha or .8
    return h
end
local function biomeDotColor(biomeId,bossActive)
    if bossActive then return signal end
    if biomeId=="shifting" then return rgb(232,174,82)
    elseif biomeId=="lightOnly" then return rgb(176,132,244)
    elseif biomeId=="molten" then return rgb(246,128,62)
    elseif biomeId=="overdrive" then return rgb(100,233,193)
    else return gold end
end
local function label(parent,pos,size,value,c,max,font,left)
    local t=box(parent,pos,size,nil,"TextLabel")
    t.Text,t.TextScaled,t.TextColor3=value,true,c or paper
    t.Font=font or bodyFont
    if left then t.TextXAlignment=Enum.TextXAlignment.Left end
    Instance.new("UITextSizeConstraint",t).MaxTextSize=max or 16
    return t
end
local function pillBadge(parent,pos,size,text,accent,bgColor,maxSize)
    local pill=round(box(parent,pos,size,bgColor or wellBg),math.floor(size.Y.Offset/2))
    local stroke=edge(pill,accent or rule,1,.22)
    local t=label(pill,P(6,0),U(1,-12,1,0),text,accent or paper,maxSize or 11,bold)
    return pill,t,stroke
end
local function disc(parent,x,y,d,c)
    return round(centre(box(parent,P(x,y),P(d,d),c)),d)
end
local function coinBadge(parent,x,y,d)
    local outer=disc(parent,x,y,d,gold)
    disc(parent,x,y,math.max(4,d-6),red)
    local gem=centre(box(parent,P(x,y),P(math.max(3,math.floor(d*.32)),math.max(3,math.floor(d*.32))),gold))
    gem.Rotation=45
    return outer
end
local function ornateDivider(parent,pos,width,accent)
    local holder=box(parent,pos,P(width,8))
    local c=accent or rule
    local half=math.max(4,width*.5-12)
    box(holder,P(0,3),P(half,1),c).BackgroundTransparency=.22
    box(holder,P(width-half,3),P(half,1),c).BackgroundTransparency=.22
    local d1=centre(box(holder,P(width*.5,3.5),P(6,6),gold))
    d1.Rotation=45
    local d2=centre(box(holder,P(width*.5,3.5),P(3,3),c==rule and red or paper))
    d2.Rotation=45
    return holder
end

-- Ebonised horological case with beveled brass lip. Keeps parent clickable.
function UI.plaque(face,compact)
    local inset=compact and 3 or 5
    round(face,inset+3)
    edge(face,rgb(6,8,7),compact and 1.5 or 2).LineJoinMode=Enum.LineJoinMode.Bevel
    local lip=round(box(face,P(inset,inset),U(1,-2*inset,1,-2*inset)),inset)
    lip.Name="Inlay"
    lip.Active=false
    local rim=edge(lip,compact and rule or gold,1)
    topHighlight(face,compact and .86 or .78)
    if not compact then
        for _,cx in {0,1} do
            for _,cy in {0,1} do
                local rivet=centre(box(lip,S(cx,cy),P(5,5),gold))
                rivet.Rotation=45
                rivet.Active=false
            end
        end
    end
    return rim
end

local function resolveTone(tone)
    if tone=="primary" then return gold,ink,paper
    elseif tone=="danger" then return red,paper,rgb(255,152,130)
    elseif tone=="emerald" then return rgb(38,108,78),paper,emerald
    elseif tone=="ghost" then return rgb(22,30,27),cream,gold
    elseif tone=="cream" or tone==cream then return cream,ink,paper
    elseif tone==paper then return paper,ink,gold
    elseif typeof(tone)=="Color3" then
        local lum=tone.R*.299+tone.G*.587+tone.B*.114
        return tone,lum>.56 and ink or paper,paper
    else return cardBg,paper,gold end
end

local function button(parent,pos,size,title,fn,tone)
    local baseTone,textColor,hoverRim=resolveTone(tone)
    local f=box(parent,pos,size,baseTone,"TextButton")
    f:SetAttribute("BaseColor",baseTone)
    f:SetAttribute("HoverRim",hoverRim)
    sheen(f,white,rgb(198,194,186))
    local scale=Instance.new("UIScale",f)
    local t=label(f,P(8,1),U(1,-16,1,-2),title,textColor,16,bold)
    local rim=UI.plaque(f,true)
    if tone=="primary" then rim.Color=paper elseif tone=="emerald" then rim.Color=emerald end
    local hovered,pressed=false,false
    local function baseColor()
        return f:GetAttribute("BaseColor") or baseTone
    end
    local function applyVisual()
        local b=baseColor()
        local targetColor=if pressed then b:Lerp(rgb(0,0,0),.14) elseif hovered then b:Lerp(gold,.16) else b
        local targetScale=if pressed then .968 elseif hovered then 1.024 else 1
        tween:Create(f,TweenInfo.new(.11,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundColor3=targetColor}):Play()
        tween:Create(scale,TweenInfo.new(.11,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=targetScale}):Play()
        local hr=f:GetAttribute("HoverRim") or paper
        rim.Color=if hovered or pressed then hr else (if tone=="primary" then paper elseif tone=="emerald" then emerald else rule)
    end
    f.MouseEnter:Connect(function()
        hovered=true
        playTick(2.6,.028)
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
        playTick(1.85,.075)
        fn()
    end)
    return f,t,rim
end

local function shade(parent,kind,targetAlpha)
    local goal=targetAlpha or .36
    local dim=box(parent,P(0,0),S(1,1),rgb(6,8,7),kind)
    dim.Active=true
    dim.BackgroundTransparency=1
    local topBar=box(dim,P(-100,-100),U(1,200,0,100),rgb(6,8,7))
    topBar.BackgroundTransparency=1
    tween:Create(dim,TweenInfo.new(.18),{BackgroundTransparency=goal}):Play()
    tween:Create(topBar,TweenInfo.new(.18),{BackgroundTransparency=goal}):Play()
    return dim
end

local function cabinet(parent,w,h,accent)
    local panel=centre(box(parent,S(.5,.5),P(w,h),ink))
    panel.Active=true
    sheen(panel,rgb(255,255,255),rgb(174,172,166))
    local rim=UI.plaque(panel,false)
    rim.Color=accent or rule
    local scale=Instance.new("UIScale",panel)
    scale.Scale=.95
    panel.Position=U(.5,0,.5,18)
    tween:Create(panel,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=S(.5,.5)}):Play()
    tween:Create(scale,TweenInfo.new(.24,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
    return panel,rim,scale
end

local function portraitModel(portrait,piece)
    local viewport=Instance.new("ViewportFrame")
    viewport.BackgroundTransparency=1
    viewport.Size=S(1,1)
    viewport.Ambient=rgb(184,180,174)
    viewport.LightColor=rgb(255,242,216)
    viewport.LightDirection=Vector3.new(.45,-.72,-1)
    viewport.Parent=portrait
    local cam=Instance.new("Camera",viewport)
    cam.FieldOfView=38
    cam.CFrame=CFrame.lookAt(Vector3.new(2,3.6,9.6),Vector3.new(0,2.6,0))
    viewport.CurrentCamera=cam
    local model=Pieces(piece.form,piece.enemy,piece.tint,piece.aggressive,piece.skin,viewport)
    if piece.skin and piece.skin.style~="classic" then cam.FieldOfView=42 end
    return model,viewport,cam
end

local function pulseWallet(walletScale,deltaParent,deltaText,deltaColor)
    walletScale.Scale=1.12
    tween:Create(walletScale,TweenInfo.new(.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
    if deltaParent and deltaText then
        local pop=label(deltaParent,U(.5,-36,0,-10),P(72,20),deltaText,deltaColor or signal,15,bold)
        pop.ZIndex=6
        tween:Create(pop,TweenInfo.new(.65,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=U(.5,-36,0,-30),TextTransparency=1}):Play()
        Debris:AddItem(pop,.7)
    end
end

-- =============================================================================
-- HUB / PLAZA HUD
-- =============================================================================
function UI.lobby(root)
    local wallet=box(root,U(1,-138,0,10),P(128,44),ink)
    sheen(wallet,white,rgb(184,182,174))
    UI.plaque(wallet,true).Color=gold
    coinBadge(wallet,24,22,24)
    local wScale=Instance.new("UIScale",wallet)
    -- Keep amount as a direct child of wallet (Hub toggles wallet.Parent.Visible).
    local amount=label(wallet,P(44,2),P(74,40),"",paper,21,bold)
    amount:GetPropertyChangedSignal("Text"):Connect(function()
        pulseWallet(wScale)
    end)

    local strip=centre(box(root,U(.5,0,1,-86),U(.94,0,0,38),ink))
    sheen(strip,white,rgb(186,184,176))
    Instance.new("UISizeConstraint",strip).MaxSize=Vector2.new(540,38)
    UI.plaque(strip,false).Color=rule
    for _,x in {0,1} do
        local gem=centre(box(strip,U(x,x==0 and 18 or -18,.5,0),P(6,6),gold))
        gem.Rotation=45
    end
    local tip=label(strip,P(30,0),U(1,-60,1,0),"",paper,15,bodyFont)
    return amount,tip,strip
end

local stationGlyphs={"▶","◈","✦","★"}
function UI.sign(root,title,i,fn)
    local dock=root:FindFirstChild("HubDock")
    if not dock then
        dock=box(root,U(.5,0,1,-12),U(.96,0,0,52))
        dock.Name="HubDock"
        dock.AnchorPoint=Vector2.new(.5,1)
        Instance.new("UISizeConstraint",dock).MaxSize=Vector2.new(744,52)
    end
    local tone=i==1 and "danger" or ink
    local b,t=button(dock,U((i-1)*.25,3,0,0),U(.25,-6,1,0),title,fn,tone)
    local glyph=label(b,P(10,0),P(18,52),stationGlyphs[i] or "◆",i==1 and paper or gold,14,bold)
    glyph.Size=U(0,18,1,0)
    t.Position=P(24,1)
    t.Size=U(1,-34,1,-2)
    if i==1 then
        for _,x in {0,1} do
            local d=centre(box(b,U(x,x==0 and 8 or -8,.5,0),P(5,5),gold))
            d.Rotation=45
        end
    end
    return b,t
end

-- =============================================================================
-- GAMEPLAY TOP ROUTE HUD
-- =============================================================================
function UI.route(gui)
    local bar=box(gui,P(9,8),U(1,-148,0,48),ink)
    sheen(bar,white,rgb(184,182,174))
    Instance.new("UISizeConstraint",bar).MaxSize=Vector2.new(604,48)
    local rim=UI.plaque(bar,false)

    local counter=round(box(bar,P(11,9),U(0,108,1,-18),wellBg),4)
    edge(counter,rule,1)
    local count=label(counter,P(4,1),U(1,-8,1,-5),"",gold,16,monoFont)
    local track=round(box(counter,U(0,4,1,-4),U(1,-8,0,3),rgb(26,24,20)),2)
    local fill=round(box(track,P(0,0),S(0,1),gold),2)

    local dot=centre(box(bar,P(131,24),P(10,10),gold))
    dot.Rotation=45
    edge(dot,rgb(8,10,9),1)

    local text=label(bar,P(144,6),U(1,-258,1,-12),"",paper,17,bold,true)
    text.TextWrapped=true

    local statusBox=box(bar,U(1,-110,0,8),P(100,32))
    local pips={}
    local pipRow=box(statusBox,P(0,0),P(100,17))
    for i=1,3 do
        local pip=centre(box(pipRow,P(24+(i-1)*26,9),P(12,12),signal))
        pip.Rotation=45
        local stroke=edge(pip,gold,1)
        pips[i]={shape=pip,stroke=stroke}
    end
    local shieldPill=round(box(statusBox,P(8,18),P(84,14),cardActive),7)
    edge(shieldPill,emerald,1,.1)
    shieldPill.Visible=false
    local shieldText=label(shieldPill,P(4,0),U(1,-8,1,0),"",rgb(212,255,236),11,bold)

    local lastHealth
    local function fit()
        local w=bar.AbsoluteSize.X
        local compact=w<400
        counter.Size=U(0,compact and 78 or 108,1,-18)
        dot.Position=P(compact and 100 or 131,24)
        statusBox.Size=P(compact and 74 or 100,32)
        statusBox.Position=U(1,compact and -82 or -110,0,8)
        pipRow.Size=P(compact and 74 or 100,17)
        for i,p in pips do
            p.shape.Position=P(compact and (16+(i-1)*21) or (24+(i-1)*26),9)
            p.shape.Size=P(compact and 10 or 12,compact and 10 or 12)
        end
        shieldPill.Size=P(compact and 68 or 84,14)
        shieldPill.Position=P(compact and 3 or 8,18)
        text.Position=P(compact and 112 or 144,6)
        text.Size=U(1,compact and -196 or -258,1,-12)
    end
    bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()

    return function(total,room,warning,health,maxHealth,shield,biomeId,bossActive)
        bar.Visible=room~=nil
        count.Text=total.." / 7777"
        text.Text=(room or "")..(warning and " (лок.)" or "")
        local bColor=biomeDotColor(biomeId,bossActive)
        dot.BackgroundColor3=bColor
        rim.Color=bossActive and signal or (if biomeId and biomeId~="default" then bColor:Lerp(rule,.45) else gold)
        fill.BackgroundColor3=bossActive and signal or gold
        tween:Create(fill,TweenInfo.new(.32,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
            {Size=S(math.clamp(total/7777,0,1),1)}):Play()
        local maxHp=maxHealth or 3
        local hp=health or maxHp
        for i,p in pips do
            p.shape.Visible=i<=maxHp
            local full=i<=hp
            p.shape.BackgroundColor3=full and signal or rgb(32,26,24)
            p.stroke.Color=full and gold or rgb(82,68,52)
            if lastHealth and hp<lastHealth and i==hp+1 then
                local rest=bar.AbsoluteSize.X<400 and 10 or 12
                p.shape.Size=P(18,18)
                tween:Create(p.shape,TweenInfo.new(.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out),
                    {Size=P(rest,rest)}):Play()
            end
        end
        lastHealth=hp
        local sh=shield or 0
        shieldPill.Visible=sh>0
        if sh>0 then shieldText.Text="◈ Щит "..sh end
    end
end

-- =============================================================================
-- GAMEPLAY BOTTOM CONSOLE
-- =============================================================================
UI.build=require(script.Parent:WaitForChild("BuildUI"))(box,label,button,shade,UI.plaque,ink,cardBg,paper,gold,emerald,bold)
function UI.console(gui,names,selectForm,reset,leave,openBag,openBuild)
    local level,levelText=button(gui,U(1,-132,0,62),P(123,40),"Таланты",openBuild,ink)
    levelText.Size=U(1,-12,1,-9)
    levelText.Position=P(6,1)
    local xpFill=box(box(level,U(0,8,1,-8),U(1,-16,0,3),wellBg),P(0,0),S(0,1),gold)
    local exit=button(gui,U(1,-132,0,8),P(123,48),"На площадь",leave,ink)
    local body=box(gui,U(.5,0,1,-9),U(1,-16,0,128),ink)
    sheen(body,white,rgb(182,180,174))
    UI.plaque(body,false)
    body.AnchorPoint=Vector2.new(.5,1)
    Instance.new("UISizeConstraint",body).MaxSize=Vector2.new(756,128)

    -- Top row (aligned y=8, h=32): hint box + Bag button side by side.
    local hintBox=round(box(body,P(12,8),U(1,-148,0,32),wellBg),5)
    edge(hintBox,rule,1,.18)
    local hint=label(hintBox,P(10,0),U(1,-20,1,0),"",paper,14,bodyFont,true)
    hint.TextWrapped=true

    local pack,packText,packRim=button(body,U(1,-128,0,8),P(116,32),"Сумка",openBag,cardBg)
    packText.Position=P(6,0)
    packText.Size=U(1,-18,1,0)
    local packDot=centre(box(pack,U(1,-10,.5,0),P(6,6),emerald))
    packDot.Rotation=45
    packDot.Visible=false

    -- Middle row (y=45, h=17): Stamina gauge with 65-attack notch.
    local staminaRow=box(body,P(12,45),U(1,-24,0,17))
    local staminaLabel=label(staminaRow,P(0,0),P(118,17),"СИЛЫ  100/100",paper,12,bold,true)
    local staminaTrack=round(box(staminaRow,P(122,4),U(1,-122,0,9),wellBg),4)
    edge(staminaTrack,rule,1,.35)
    local staminaFill=round(box(staminaTrack,P(0,0),S(1,1),emerald),4)
    sheen(staminaFill,white,rgb(176,176,176))
    local staminaMark=centre(box(staminaTrack,S(.65,.5),P(2,13),paper))

    -- Bottom row (y=66, h=53): Coordinate odometer + 4 piece buttons + Reset.
    local statsBox=round(box(body,P(12,66),P(94,53),wellBg),5)
    edge(statsBox,rule,1,.12)
    local squareLabel=label(statsBox,P(4,4),U(1,-8,0,26),"",gold,20,monoFont)
    local stepsLabel=label(statsBox,P(4,30),U(1,-8,0,19),"",cream,12,bodyFont)

    local keys=box(body,P(112,66),U(1,-124,0,53))
    local buttons={}
    for i=1,5 do
        local b,t=button(keys,U((i-1)*.2,2,0,0),U(.2,-4,1,0),names[i] or "Сброс",function()
            if i==5 then reset() else selectForm(i) end
        end,i==5 and "danger" or cardBg)
        local activeBar=round(box(b,P(10,3),U(1,-20,0,3),gold),2)
        activeBar.ZIndex=3
        activeBar.Visible=false
        local keyCap=round(box(b,P(6,6),U(1,-12,0,16),wellBg),3)
        keyCap.BackgroundTransparency=.22
        keyCap.ZIndex=3
        edge(keyCap,rule,1,.5)
        local keyText=label(keyCap,P(2,0),U(1,-4,1,0),"",gold,11,bold)
        keyText.ZIndex=4
        t.Position=P(2,22)
        t.Size=U(1,-4,0,27)
        t.ZIndex=2
        local icon
        if i<5 then
            icon=box(b,P(2,2),P(40,49))
            local figure=portraitModel(icon,{form=i})
            figure:PivotTo(CFrame.Angles(0,-.28,0))
        end
        buttons[i]={icon=icon,b=b,t=t,key=keyText,keyCap=keyCap,activeBar=activeBar}
    end

    local api={hint=hint}
    function api.level(p,need)
        local prefix=UserInput.TouchEnabled and "" or "[T] "
        levelText.Text=prefix..(p.points>0 and "Таланты +"..p.points or "Ур. "..p.level.." • Билд")
        levelText.TextColor3=p.points>0 and emerald or paper
        xpFill.Size=S(need and p.xp/need or 1,1)
    end
    function api.bag(bag)
        local count=0
        for _ in bag.active do count+=1 end
        local hasReady=(bag.charges and bag.charges>0) or (next(bag.owned)~=nil)
        packText.Text=(UserInput.TouchEnabled and "Сумка " or "[E] Сумка ")..count.."/"..Relics.slots
        local color=if bag.charges and bag.charges>0 then rgb(28,82,66) elseif next(bag.owned) then rgb(28,60,50) else cardBg
        pack:SetAttribute("BaseColor",color)
        pack.BackgroundColor3=color
        packRim.Color=hasReady and teal or rule
        packDot.Visible=hasReady
        packDot.BackgroundColor3=(bag.charges and bag.charges>0) and teal or emerald
    end
    local displayedSkin
    function api.show(on,skin)
        if on and skin and skin~=displayedSkin then
            displayedSkin=skin
            for i=1,4 do
                local icon=buttons[i].icon
                local old=icon:FindFirstChildOfClass("ViewportFrame")
                if old then old:Destroy() end
                local figure=portraitModel(icon,{form=i,skin=skin})
                figure:PivotTo(CFrame.Angles(0,-.28,0))
            end
        end
        local was=body.Visible
        body.Visible,exit.Visible,level.Visible=on,on,on
        if on and not was then
            body.Position=U(.5,0,1,20)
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
        staminaLabel.Text=if need==0 then "УДАР БЕСПЛАТНО" else (ready and "СИЛЫ  " or "УСТАЛ  ")..cur.."/"..cap
        staminaLabel.TextColor3=ready and paper or rgb(246,144,108)
        tween:Create(staminaFill,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
            Size=S(cap>0 and cur/cap or 0,1),
            BackgroundColor3=ready and emerald or rgb(212,86,52),
        }):Play()
        staminaMark.Position=S(cap>0 and math.clamp(need/cap,0,1) or 0,.5)
        for i,k in buttons do
            local locked=unlock[i] and furthest<unlock[i]
            local active=i==index
            if k.icon then
                local vp=k.icon:FindFirstChildOfClass("ViewportFrame")
                if vp then
                    vp.ImageTransparency=locked and .58 or 0
                    vp.ImageColor3=if active then rgb(138,108,82) else white
                end
            end
            local col=if active then paper elseif i==5 then red elseif locked then rgb(28,24,22) else cardActive
            k.b:SetAttribute("BaseColor",col)
            k.b.BackgroundColor3=col
            k.t.TextColor3=if active then ink elseif locked then mutedText else paper
            k.activeBar.Visible=active
            k.keyCap.BackgroundColor3=if active then red elseif locked then rgb(20,18,16) else wellBg
            k.key.TextColor3=if active then paper elseif locked then gold else gold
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
            k.t.Size=U(1,-left-4,0,27)
            k.keyCap.Position=P(left+2,6)
            k.keyCap.Size=U(1,-left-8,0,16)
        end
        local small=w<520
        statsBox.Position=P(small and 10 or 12,small and 8 or 66)
        statsBox.Size=P(small and 72 or 94,small and 32 or 53)
        squareLabel.Position=P(3,small and 1 or 4)
        squareLabel.Size=U(1,-6,0,small and 16 or 26)
        stepsLabel.Position=P(3,small and 17 or 30)
        stepsLabel.Size=U(1,-6,0,small and 13 or 19)
        hintBox.Position=P(small and 88 or 12,8)
        hintBox.Size=U(1,small and -198 or -148,0,32)
        pack.Position=U(1,small and -104 or -128,0,8)
        pack.Size=P(small and 94 or 116,32)
        keys.Position=P(small and 10 or 112,66)
        keys.Size=U(1,small and -20 or -124,0,53)
    end
    body:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    resize()
    api.show(false)
    return api
end

-- =============================================================================
-- RELIC VAULT / INVENTORY
-- =============================================================================
function UI.inventory(gui,bag,stamina,cap,request,close,cost)
    local need=cost()
    local dim=shade(gui,nil,.44)
    dim.ZIndex=20
    local panel,_,scale=cabinet(dim,792,532,gold)
    panel.Name="RelicVault"

    local invTitle=label(panel,P(20,9),P(250,34),"Сумка реликвий",paper,28,serif,true)
    local collectedPill,collectedText=pillBadge(panel,P(276,17),P(104,22),"0 / "..#Relics.list,gold,wellBg,11)
    local closeCaption=UserInput.TouchEnabled and "Закрыть" or "Закрыть [E]"

    local rows={}
    local sockets={}
    local spinModels={}
    local sending=false
    local alive=true
    local renderConn,keyConn

    local function done()
        if sending or not alive then return end
        alive=false
        dim:Destroy()
        close()
    end
    dim.Destroying:Connect(function()
        alive=false
        if renderConn then renderConn:Disconnect() renderConn=nil end
        if keyConn then keyConn:Disconnect() keyConn=nil end
    end)

    button(panel,U(1,-140,0,12),P(120,36),closeCaption,done,"ghost")
    local headerRule=ornateDivider(panel,P(20,56),752,rule)

    -- Top Tray A: Active Loadout Sockets (2)
    local loadoutTray=round(box(panel,P(18,70),P(396,102),wellBg),6)
    edge(loadoutTray,rule,1,.18)
    local loadoutTitle=label(loadoutTray,P(12,6),U(1,-24,0,16),"АКТИВНЫЕ СЛОТЫ",gold,11,bold,true)
    local render
    local function send(action,id)
        if sending or not alive then return end
        sending=true
        local result=request(action,id)
        sending=false
        if not alive then return end
        if not result then
            playTick(.8,.07)
            return
        end
        bag,stamina=result.bag,result.stamina
        render()
    end

    for s=1,Relics.slots do
        local sock=round(box(loadoutTray,P(8+(s-1)*194,25),P(186,69),cardBg,"TextButton"),5)
        local rim=edge(sock,rule,1,.35)
        local viewBox=round(box(sock,P(5,5),P(56,59),wellBg),4)
        edge(viewBox,rule,1,.4)
        local view=Instance.new("ViewportFrame")
        view.BackgroundTransparency=1
        view.Size=S(1,1)
        view.Ambient=rgb(190,184,174)
        view.LightColor=rgb(255,244,218)
        view.LightDirection=Vector3.new(.5,-.6,-1)
        view.Parent=viewBox
        local cam=Instance.new("Camera",view)
        cam.FieldOfView=35
        cam.CFrame=CFrame.lookAt(Vector3.new(2.3,1.8,4.6),Vector3.zero)
        view.CurrentCamera=cam

        local emptyGlyph=label(viewBox,P(0,0),S(1,1),"◇",mutedText,22,bold)
        local sName=label(sock,P(67,10),U(1,-73,0,22),"Пустой слот",mutedText,16,bold,true)
        local sHint=label(sock,P(67,33),U(1,-73,0,26),"Нажми на реликвию ниже",mutedText,12,bodyFont,true)
        sHint.TextWrapped=true

        local entry={btn=sock,rim=rim,view=view,emptyGlyph=emptyGlyph,name=sName,hint=sHint,id=nil,model=nil}
        sock.Activated:Connect(function()
            if entry.id then
                playTick(1.7,.07)
                send("equip",entry.id)
            end
        end)
        sock.MouseEnter:Connect(function()
            if entry.id then
                playTick(2.6,.025)
                tween:Create(rim,TweenInfo.new(.12),{Color=paper}):Play()
            end
        end)
        sock.MouseLeave:Connect(function()
            tween:Create(rim,TweenInfo.new(.12),{Color=entry.id and emerald or rule}):Play()
        end)
        sockets[s]=entry
    end

    -- Top Tray B: Stamina & Charge Core
    local energyTray=round(box(panel,P(426,70),P(348,102),wellBg),6)
    edge(energyTray,teal,1,.42)
    label(energyTray,P(12,6),P(160,16),"ЗАПАС СИЛ И ЗАРЯДЫ",teal,11,bold,true)
    local chargePill,chargePillText=pillBadge(energyTray,U(1,-102,0,5),P(90,19),"×0",teal,cardBg,11)

    local stamReadout=label(energyTray,P(12,26),U(1,-24,0,18),"",paper,14,bold,true)
    local stamTrack=round(box(energyTray,P(12,46),U(1,-24,0,10),rgb(22,28,26)),5)
    edge(stamTrack,rule,1,.35)
    local stamFill=round(box(stamTrack,P(0,0),S(1,1),emerald),5)
    sheen(stamFill,white,rgb(172,172,172))
    local attackMark=centre(box(stamTrack,S(cap>0 and math.clamp(need/cap,0,1) or .65,.5),P(2,14),paper))

    local chargeBtn,chargeBtnText=button(energyTray,P(12,62),U(1,-24,0,32),"",function() send("charge") end,"emerald")
    local energyNote=label(energyTray,P(12,62),U(1,-24,0,32),"",cream,13,bodyFont)
    energyNote.TextWrapped=true

    -- Relic Vault Cards (6)
    for i,item in Relics.list do
        local meta=relicMeta[item.id] or {tag="",accent=gold}
        local card=round(box(panel,P(0,0),P(372,96),cardBg),6)
        local rim=edge(card,rule,1,.32)
        local stripe=round(box(card,P(0,12),P(4,72),meta.accent),2)

        local niche=round(box(card,P(11,10),P(72,76),wellBg),5)
        local nicheRim=edge(niche,meta.accent,1,.45)
        local view=Instance.new("ViewportFrame")
        view.BackgroundTransparency=1
        view.Size=S(1,1)
        view.Ambient=rgb(190,184,174)
        view.LightColor=rgb(255,244,218)
        view.LightDirection=Vector3.new(.5,-.6,-1)
        view.Parent=niche
        local cam=Instance.new("Camera",view)
        cam.FieldOfView=35
        cam.CFrame=CFrame.lookAt(Vector3.new(2.4,1.9,4.7),Vector3.zero)
        view.CurrentCamera=cam
        local model=RelicModels.make(item.id,view)
        spinModels[i]={model=model,owned=false,phase=i*1.1}

        local nameLbl=label(card,P(91,10),P(176,22),item.name,paper,19,bold,true)
        local tagPill,tagLbl=pillBadge(card,P(91,34),P(116,18),meta.tag,meta.accent,wellBg,10)
        local desc=label(card,P(91,55),P(176,34),item.text,cream,12,bodyFont,true)
        desc.TextWrapped=true

        local activeMark=label(card,U(1,-102,0,10),P(90,16),"◆ НАДЕТО",emerald,11,bold)
        local use,caption=button(card,U(1,-100,0,30),P(88,38),"Надеть",function() send("equip",item.id) end,"emerald")
        local stateBadge=round(box(card,U(1,-100,0,30),P(88,38),wellBg),5)
        edge(stateBadge,rule,1,.45)
        local stateText=label(stateBadge,P(4,0),U(1,-8,1,0),"Не найдено",mutedText,12,bold)
        stateText.TextWrapped=true

        rows[i]={
            panel=card,rim=rim,stripe=stripe,niche=niche,nicheRim=nicheRim,
            view=view,name=nameLbl,tagPill=tagPill,tagLbl=tagLbl,desc=desc,
            activeMark=activeMark,use=use,caption=caption,stateBadge=stateBadge,stateText=stateText,
            meta=meta,item=item,
        }
    end

    local footerNote=label(panel,U(0,18,1,-24),U(1,-36,0,16),"Дубликат даёт +"..Relics.charge.." сил в запас   •   При "..Relics.reserve.." зарядах дубликаты не появляются",mutedText,12,bodyFont)

    local relicById={}
    for _,item in Relics.list do relicById[item.id]=item end

    render=function()
        local activeIds={}
        local count,found=0,0
        for _,item in Relics.list do
            if bag.owned[item.id] then found+=1 end
            if bag.active[item.id] then
                count+=1
                table.insert(activeIds,item.id)
            end
        end
        collectedText.Text="Собрано "..found.." / "..#rows
        loadoutTitle.Text="АКТИВНЫЕ СЛОТЫ  ("..count.." / "..Relics.slots..")"
        chargePillText.Text="Заряды ×"..(bag.charges or 0)
        chargePill.Visible=true

        for s,entry in sockets do
            local id=activeIds[s]
            if entry.id~=id then
                if entry.model then entry.model:Destroy() entry.model=nil end
                entry.id=id
                if id then entry.model=RelicModels.make(id,entry.view) end
            end
            if id then
                local item=relicById[id]
                local meta=relicMeta[id] or {tag="",accent=emerald}
                entry.emptyGlyph.Visible=false
                entry.btn.BackgroundColor3=cardActive
                entry.rim.Color=emerald
                entry.rim.Thickness=1.5
                entry.name.Text=item and item.name or id
                entry.name.TextColor3=paper
                entry.hint.Text=meta.tag.." • Снять"
                entry.hint.TextColor3=emerald
            else
                entry.emptyGlyph.Visible=true
                entry.btn.BackgroundColor3=rgb(16,22,20)
                entry.rim.Color=rule
                entry.rim.Thickness=1
                entry.name.Text="Пустой слот"
                entry.name.TextColor3=mutedText
                entry.hint.Text=found>count and "Выбери реликвию ниже" or "Ищи на доске"
                entry.hint.TextColor3=mutedText
            end
        end

        for i,c in rows do
            local id=c.item.id
            local on,owned=bag.active[id]==true,bag.owned[id]==true
            spinModels[i].owned=owned
            c.panel.BackgroundColor3=if on then cardActive elseif owned then cardBg else rgb(18,23,21)
            c.rim.Color=if on then emerald elseif owned then gold else rule
            c.rim.Thickness=if on then 1.8 else 1
            c.rim.Transparency=if on or owned then .08 else .55
            c.stripe.BackgroundColor3=if on then emerald elseif owned then c.meta.accent else rgb(64,62,58)
            c.nicheRim.Color=if on then emerald elseif owned then c.meta.accent else rule
            c.nicheRim.Transparency=if owned then .12 else .62
            c.view.ImageTransparency=owned and 0 or .65
            c.view.ImageColor3=owned and white or rgb(132,126,118)
            c.name.TextColor3=owned and paper or mutedText
            c.desc.TextColor3=owned and cream or rgb(120,114,102)
            c.activeMark.Visible=on

            local canToggle=owned and (on or count<Relics.slots)
            c.use.Visible=canToggle
            c.stateBadge.Visible=not canToggle
            if canToggle then
                c.caption.Text=on and "Снять" or "Надеть"
                local bCol=on and red or rgb(38,108,78)
                c.use:SetAttribute("BaseColor",bCol)
                c.use.BackgroundColor3=bCol
                c.use:SetAttribute("HoverRim",on and rgb(255,152,130) or emerald)
            else
                c.stateText.Text=owned and "Слоты заняты" or "Не найдено"
                c.stateText.TextColor3=owned and gold or mutedText
            end
        end

        local ratio=cap>0 and math.clamp(stamina/cap,0,1) or 0
        need=cost()
        attackMark.Position=S(math.clamp(need/cap,0,1),.5)
        local ready=stamina>=need
        stamReadout.Text=(ready and "Силы  " or "Устал  ")..stamina.." / "..cap
        stamReadout.TextColor3=ready and paper or rgb(246,144,108)
        tween:Create(stamFill,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
            Size=S(ratio,1),
            BackgroundColor3=ready and emerald or rgb(212,86,52),
        }):Play()

        local canCharge=(bag.charges or 0)>0 and stamina<cap
        chargeBtn.Visible=canCharge
        energyNote.Visible=not canCharge
        if canCharge then
            chargeBtnText.Text="◈ Зарядить   +"..math.min(cap-stamina,Relics.charge).." сил"
        elseif stamina>=cap then
            energyNote.Text="Силы полностью восстановлены"
            energyNote.TextColor3=emerald
        else
            energyNote.Text="Дубликат реликвии даёт заряд (+"..Relics.charge.." сил)"
            energyNote.TextColor3=mutedText
        end
    end

    local function fit()
        local size=dim.AbsoluteSize
        local wide=size.X>size.Y*1.12
        if wide then
            local w,h=792,532
            panel.Size=P(w,h)
            scale.Scale=math.clamp(math.min((size.X-16)/w,(size.Y-16)/h),.01,1.18)
            headerRule.Position=P(20,56)
            headerRule.Size=P(752,8)
            invTitle.Size=P(250,34)
            collectedPill.Position=P(276,17)
            collectedPill.Size=P(104,22)
            loadoutTray.Position=P(18,70)
            loadoutTray.Size=P(396,102)
            for s,entry in sockets do
                entry.btn.Position=P(8+(s-1)*194,25)
                entry.btn.Size=P(186,69)
            end
            energyTray.Position=P(426,70)
            energyTray.Size=P(348,102)
            for i,c in rows do
                local col=(i-1)%2
                local row=math.floor((i-1)/2)
                c.panel.Position=P(18+col*384,186+row*106)
                c.panel.Size=P(372,96)
                c.stripe.Size=P(4,72)
                c.niche.Position=P(11,10)
                c.niche.Size=P(72,76)
                c.name.Position=P(91,10)
                c.name.Size=P(176,22)
                c.tagPill.Position=P(91,34)
                c.tagPill.Size=P(116,18)
                c.desc.Position=P(91,55)
                c.desc.Size=P(176,34)
                c.activeMark.Position=U(1,-102,0,10)
                c.use.Position=U(1,-100,0,30)
                c.use.Size=P(88,38)
                c.stateBadge.Position=U(1,-100,0,30)
                c.stateBadge.Size=P(88,38)
            end
            footerNote.Position=U(0,18,1,-24)
            footerNote.Size=U(1,-36,0,16)
        else
            local w,h=416,742
            panel.Size=P(w,h)
            scale.Scale=math.clamp(math.min((size.X-12)/w,(size.Y-12)/h),.01,1.18)
            headerRule.Position=P(18,56)
            headerRule.Size=P(380,8)
            invTitle.Size=P(240,26)
            collectedPill.Position=P(20,36)
            collectedPill.Size=P(104,17)
            loadoutTray.Position=P(18,70)
            loadoutTray.Size=P(380,94)
            for s,entry in sockets do
                entry.btn.Position=P(8+(s-1)*186,25)
                entry.btn.Size=P(178,61)
            end
            energyTray.Position=P(18,172)
            energyTray.Size=P(380,98)
            for i,c in rows do
                c.panel.Position=P(18,280+(i-1)*72)
                c.panel.Size=P(380,64)
                c.stripe.Size=P(4,44)
                c.niche.Position=P(10,6)
                c.niche.Size=P(50,52)
                c.name.Position=P(68,5)
                c.name.Size=P(126,20)
                c.tagPill.Position=P(198,6)
                c.tagPill.Size=P(82,17)
                c.desc.Position=P(68,26)
                c.desc.Size=P(212,33)
                c.activeMark.Position=U(1,-96,0,4)
                c.use.Position=U(1,-94,0,20)
                c.use.Size=P(84,34)
                c.stateBadge.Position=U(1,-94,0,20)
                c.stateBadge.Size=P(84,34)
            end
            footerNote.Position=U(0,16,1,-22)
            footerNote.Size=U(1,-32,0,16)
        end
    end
    dim:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()
    render()

    keyConn=UserInput.InputBegan:Connect(function(inp,processed)
        if processed or not alive then return end
        if inp.KeyCode==Enum.KeyCode.Escape then done() end
    end)

    local t0=os.clock()
    renderConn=RunService.RenderStepped:Connect(function()
        if not alive then return end
        local t=os.clock()-t0
        for _,sm in spinModels do
            local speed=sm.owned and .9 or .25
            sm.model:PivotTo(CFrame.Angles(0,t*speed+sm.phase,.11))
        end
        for s,entry in sockets do
            if entry.model then
                entry.model:PivotTo(CFrame.Angles(0,t*1.25+s*1.5,.11))
            end
        end
    end)
    return done
end

-- =============================================================================
-- LEDGER / SHEET (Records, etc.)
-- =============================================================================
function UI.sheet(root,title,height,close,backText)
    local dim=shade(root,nil,.38)
    dim.ZIndex=20
    local page,_,scale=cabinet(dim,376,height+12,gold)
    local function fit()
        scale.Scale=math.clamp(math.min(1.16,(root.AbsoluteSize.X-18)/376,(root.AbsoluteSize.Y-16)/(height+12)),.01,1.18)
    end
    dim:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()
    label(page,P(20,12),P(336,42),title,paper,30,serif)
    ornateDivider(page,P(20,56),336,rule)
    local keyConn
    local function onClose()
        if keyConn then keyConn:Disconnect() keyConn=nil end
        if close then close() end
    end
    dim.Destroying:Connect(function()
        if keyConn then keyConn:Disconnect() keyConn=nil end
    end)
    if close then
        button(page,U(0,20,1,-58),P(336,42),backText or "На площадь",onClose,"ghost")
        keyConn=UserInput.InputBegan:Connect(function(inp,processed)
            if processed then return end
            if inp.KeyCode==Enum.KeyCode.Escape then onClose() end
        end)
    end
    return dim,page
end
function UI.note(parent,y,h,value)
    local t=label(parent,P(20,y),P(336,h),value,cream,14,bodyFont)
    t.TextWrapped=true
    return t
end
function UI.stat(parent,i,title,value)
    local y=96+(i-1)*44
    local row=round(box(parent,P(20,y),P(336,38),wellBg),5)
    edge(row,rule,1,.32)
    label(row,P(14,0),P(228,38),title,cream,15,bodyFont,true)
    local badge=round(box(row,U(1,-88,0,6),P(78,26),cardBg),4)
    edge(badge,gold,1,.28)
    label(badge,P(4,0),U(1,-8,1,0),tostring(value),gold,18,monoFont)
end

-- =============================================================================
-- MERCHANT SHOP — HOROLOGICAL ATELIER ("Лавка Слона")
-- =============================================================================
function UI.shop(root,profile,color,equip,close,backText)
    local dim=shade(root,nil,.44)
    dim.ZIndex=20
    local case,_,scale=cabinet(dim,792,524,gold)
    case.Name="BishopShop"

    local alive=true
    local renderConn,keyConn
    local function finish()
        if not alive then return end
        alive=false
        close()
    end
    dim.Destroying:Connect(function()
        alive=false
        if renderConn then renderConn:Disconnect() renderConn=nil end
        if keyConn then keyConn:Disconnect() keyConn=nil end
    end)

    -- Header
    local titleLbl=label(case,P(20,8),P(260,31),"Лавка Слона",paper,30,serif,true)
    local subLbl=label(case,P(21,37),P(260,17),"Ателье фигур и анимаций хода",cream,12,bodyFont,true)

    local wallet=box(case,U(1,-268,0,12),P(116,36),wellBg)
    UI.plaque(wallet,true).Color=gold
    coinBadge(wallet,20,18,22)
    local wScale=Instance.new("UIScale",wallet)
    local balance=label(wallet,P(36,0),P(72,36),"",paper,20,bold)

    local backBtn=button(case,U(1,-142,0,12),P(122,36),backText or "На площадь",finish,"ghost")
    local headerDiv=ornateDivider(case,P(20,60),752,rule)

    -- Left Zone: Showcase Pedestal + Form Tabs + Info + Primary CTA
    local showcase=box(case,P(18,74),P(324,364))

    local stageFrame=round(box(showcase,P(0,0),P(324,198),wellBg),7)
    local stageRim=edge(stageFrame,gold,1.5,.25)
    local stageWash=box(stageFrame,P(2,2),U(1,-4,1,-4),ink)
    round(stageWash,6)
    local stageGrad=Instance.new("UIGradient",stageWash)
    stageGrad.Rotation=90
    local pedestalGlow=round(centre(box(stageFrame,S(.5,.84),P(142,20),gold)),20)
    pedestalGlow.BackgroundTransparency=.72
    local stageShadow=round(centre(box(stageFrame,S(.5,.86),P(102,13),rgb(6,8,7))),20)
    stageShadow.BackgroundTransparency=.32
    local stageTag,stageTagText,stageTagStroke=pillBadge(stageFrame,P(10,10),P(98,20),"",gold,wellBg,10)
    local stageHint=label(stageFrame,U(1,-144,1,-22),P(134,16),"Нажми, чтобы повернуть",mutedText,11,bodyFont)
    stageHint.TextXAlignment=Enum.TextXAlignment.Right
    local stageViewHost=box(stageFrame,P(2,2),U(1,-4,1,-4))
    local stageClick=box(stageFrame,P(0,0),S(1,1),nil,"TextButton")
    stageClick.BackgroundTransparency=1
    stageTag.ZIndex=3
    stageTagText.ZIndex=4
    stageHint.ZIndex=3
    stageClick.ZIndex=5

    local tabs=round(box(showcase,P(0,206),P(324,32),wellBg),5)
    edge(tabs,rule,1,.32)
    local tabKeys={}

    local infoCard=round(box(showcase,P(0,246),P(324,64),cardBg),6)
    local infoRim=edge(infoCard,rule,1,.28)
    local infoStripe=round(box(infoCard,P(0,10),P(4,44),gold),2)
    local infoName=label(infoCard,P(14,4),P(176,27),"",paper,24,serif,true)
    local infoSub=label(infoCard,U(1,-132,0,8),P(120,20),"",gold,12,bold)
    infoSub.TextXAlignment=Enum.TextXAlignment.Right
    local infoDesc=label(infoCard,P(14,32),U(1,-24,0,28),"",cream,13,bodyFont,true)
    infoDesc.TextWrapped=true

    local ctaBox=box(showcase,P(0,318),P(324,46))
    local ctaBtn,ctaText=button(ctaBox,P(0,0),S(1,1),"",function() end,"primary")
    local ctaEquipped=round(box(ctaBox,P(0,0),S(1,1),cardActive),6)
    edge(ctaEquipped,emerald,1.5,.1)
    label(ctaEquipped,P(8,0),U(1,-16,1,0),"✓   Надето на все фигуры",paper,16,bold)
    local ctaLocked=round(box(ctaBox,P(0,0),S(1,1),wellBg,"TextButton"),6)
    local lockedRim=edge(ctaLocked,rule,1,.35)
    local lockedFill=round(box(ctaLocked,P(2,2),U(0,0,1,-4),rgb(92,42,32)),5)
    lockedFill.BackgroundTransparency=.35
    local lockedText=label(ctaLocked,P(8,0),U(1,-16,1,0),"",cream,15,bold)

    -- Right Zone: 2x2 Collection Grid
    local grid=box(case,P(356,74),P(418,364))
    local cards={}

    -- Bottom Zone: Bishop Merchant Counter
    local counter=round(box(case,P(18,448),P(756,62),wellBg),6)
    edge(counter,rule,1,.22)
    local bishopBox=round(box(counter,P(6,5),P(56,52),cardBg),5)
    edge(bishopBox,gold,1,.35)
    local bishopModel=portraitModel(bishopBox,{form=4,enemy=false})
    local merchantBadge,merchantName=pillBadge(counter,P(70,8),P(116,17),"СЛОН-МАСТЕР",gold,cardBg,10)
    local quipLbl=label(counter,P(70,27),U(1,-82,0,30),"",paper,15,bodyFont,true)
    quipLbl.TextWrapped=true

    local form=1
    local inspected=profile.skin or 1
    local spinAngle=-.45
    local spinVel=0
    local talkUntil=0
    local showcaseView,showcaseModel

    local function sayQuip(text)
        quipLbl.Text=text
        talkUntil=os.clock()+1.1
    end
    local function metaFor(item)
        return skinMeta[item.style] or {tag="НАБОР",subtitle=item.name,desc="",quip="Хороший выбор.",tint=color(item)}
    end

    local function refreshUI()
        balance.Text=tostring(profile.coins)
        local item=profile.skins[inspected]
        local meta=metaFor(item)
        local tint=meta.tint
        local owned=profile.owned[inspected]==true
        local isEquipped=profile.skin==inspected
        local price=item.price
        local canBuy=owned or profile.coins>=price

        stageRim.Color=isEquipped and emerald or tint
        stageGrad.Color=ColorSequence.new(ink:Lerp(tint,.28),wellBg)
        pedestalGlow.BackgroundColor3=tint
        stageTagText.Text=meta.tag
        stageTagText.TextColor3=tint
        stageTagStroke.Color=tint
        infoStripe.BackgroundColor3=tint
        infoRim.Color=isEquipped and emerald or tint
        infoRim.Transparency=.42
        infoName.Text=item.name
        infoSub.Text=meta.subtitle
        infoSub.TextColor3=tint
        infoDesc.Text=meta.desc

        ctaEquipped.Visible=isEquipped
        ctaBtn.Visible=not isEquipped and canBuy
        ctaLocked.Visible=not isEquipped and not canBuy
        if ctaBtn.Visible then
            if owned then
                ctaBtn:SetAttribute("BaseColor",gold)
                ctaBtn.BackgroundColor3=gold
                ctaBtn:SetAttribute("HoverRim",paper)
                ctaText.TextColor3=ink
                ctaText.Text="Надеть набор  «"..item.name.."»"
            else
                ctaBtn:SetAttribute("BaseColor",red)
                ctaBtn.BackgroundColor3=red
                ctaBtn:SetAttribute("HoverRim",gold)
                ctaText.TextColor3=paper
                ctaText.Text="Купить за "..price.." монет"
            end
        elseif ctaLocked.Visible then
            local ratio=price>0 and math.clamp(profile.coins/price,0,1) or 0
            lockedFill.Visible=ratio>.03
            if ratio>.03 then lockedFill.Size=U(ratio,-4,1,-4) end
            lockedText.Text="Нужно ещё "..(price-profile.coins).." монет  ("..profile.coins.."/"..price..")"
        end

        for i,c in cards do
            local sk=profile.skins[i]
            local m=metaFor(sk)
            local cOwned=profile.owned[i]==true
            local cEq=profile.skin==i
            local cSel=inspected==i
            c.panel.BackgroundColor3=if cSel then rgb(32,44,39) elseif cEq then cardActive else cardBg
            c.rim.Color=if cSel then gold elseif cEq then emerald else rule
            c.rim.Thickness=if cSel then 2.4 elseif cEq then 1.6 else 1
            c.rim.Transparency=if cSel or cEq then 0 else .45
            if cEq then
                c.statusBg.BackgroundColor3=cardActive
                c.statusStroke.Color=emerald
                c.statusText.TextColor3=emerald
                c.statusText.Text="✓  НАДЕТО"
            elseif cOwned then
                c.statusBg.BackgroundColor3=wellBg
                c.statusStroke.Color=gold
                c.statusText.TextColor3=cream
                c.statusText.Text="В КОЛЛЕКЦИИ"
            elseif profile.coins>=sk.price then
                c.statusBg.BackgroundColor3=rgb(64,34,26)
                c.statusStroke.Color=gold
                c.statusText.TextColor3=gold
                c.statusText.Text=sk.price.."  ◈"
            else
                c.statusBg.BackgroundColor3=wellBg
                c.statusStroke.Color=rgb(98,64,54)
                c.statusText.TextColor3=mutedText
                c.statusText.Text=sk.price.."  ◈"
            end
            c.tagText.Text=m.tag
        end
    end

    local function rebuildShowcase()
        if showcaseView then showcaseView:Destroy() showcaseView=nil showcaseModel=nil end
        local item=profile.skins[inspected]
        local model,view,cam=portraitModel(stageViewHost,{form=form,skin=item})
        showcaseView,showcaseModel=view,model
        local focus=Vector3.new(0,item.style=="classic" and ({2.25,2.55,1.98,2.55})[form] or 2.55,0)
        local dist=item.style=="classic" and ({8.0,9.0,7.7,8.9})[form] or 8.55
        cam.CFrame=CFrame.lookAt(focus+Vector3.new(0,1.65,dist),focus)
        model:PivotTo(CFrame.Angles(0,spinAngle,0))
    end

    local function rebuildCards(index)
        form=index
        for i,k in tabKeys do
            local active=i==index
            k.face.BackgroundColor3=active and gold or ink
            k.text.TextColor3=active and ink or cream
            k.stroke.Transparency=active and .1 or 1
        end
        for _,c in cards do
            if c.view then c.view:Destroy() end
            local model,view,cam=portraitModel(c.stage,{form=index,skin=c.skin})
            c.view=view
            local focus=Vector3.new(0,c.skin.style=="classic" and ({2.25,2.55,1.98,2.55})[index] or 2.58,0)
            local dist=c.skin.style=="classic" and ({8.8,9.9,8.4,9.8})[index] or 9.35
            cam.CFrame=CFrame.lookAt(focus+Vector3.new(0,1.85,dist),focus)
            model:PivotTo(CFrame.Angles(0,-.52,0))
            c.camera=cam
            c.rest=cam.CFrame
            c.turn=CFrame.lookAt(focus+Vector3.new(-dist*.72,1.45,dist*.68),focus)
        end
        rebuildShowcase()
    end

    local function attemptEquip(i)
        local prevOwned=profile.owned[i]==true
        local prevSkin=profile.skin
        local prevCoins=profile.coins
        local item=profile.skins[i]
        equip(i)
        local nowOwned=profile.owned[i]==true
        local nowSkin=profile.skin
        if not prevOwned and nowOwned then
            playTick(2.4,.09)
            pulseWallet(wScale,wallet,"−"..(prevCoins-profile.coins),signal)
            local flash=round(box(stageFrame,P(2,2),U(1,-4,1,-4),gold),6)
            flash.BackgroundTransparency=.45
            flash.ZIndex=4
            tween:Create(flash,TweenInfo.new(.45,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
            Debris:AddItem(flash,.5)
            spinVel=7.2
            sayQuip("Отличная покупка! «"..item.name.."» уже на твоих фигурах.")
        elseif nowSkin~=prevSkin then
            playTick(2.1,.08)
            spinVel=4.2
            sayQuip("Набор «"..item.name.."» надет. Красивого хода!")
        end
        refreshUI()
    end

    ctaBtn.Activated:Connect(function()
        attemptEquip(inspected)
    end)
    ctaLocked.Activated:Connect(function()
        playTick(.85,.07)
        local item=profile.skins[inspected]
        sayQuip("Не хватает "..(item.price-profile.coins).." монет. Пройди рубеж или забери награду у Коня.")
        local x0=ctaLocked.Position.X.Offset
        local y0=ctaLocked.Position.Y.Offset
        task.spawn(function()
            for _,ox in {-5,5,-3,3,0} do
                if not alive then return end
                ctaLocked.Position=P(x0+ox,y0)
                task.wait(.032)
            end
        end)
        lockedRim.Color=signal
        task.delay(.35,function() if alive then lockedRim.Color=rule end end)
    end)
    stageClick.Activated:Connect(function()
        playTick(2.5,.045)
        spinVel=math.min(12,spinVel+6.5)
    end)

    for i,name in {"Пешка","Конь","Ладья","Слон"} do
        local key=round(box(tabs,U((i-1)/4,2,0,3),U(.25,-4,1,-6),ink,"TextButton"),4)
        local st=edge(key,paper,1,1)
        local text=label(key,P(2,0),U(1,-4,1,0),name,cream,14,bold)
        tabKeys[i]={face=key,text=text,stroke=st}
        key.Activated:Connect(function()
            if form~=i then playTick(2.3,.05) rebuildCards(i) end
        end)
    end

    for i,item in profile.skins do
        local meta=metaFor(item)
        local tint=meta.tint
        local panel=round(box(grid,P(0,0),P(203,176),cardBg,"TextButton"),6)
        local rim=edge(panel,rule,1,.45)
        sheen(panel,white,rgb(186,184,178))

        local stage=round(box(panel,P(5,5),P(193,108),ink:Lerp(tint,.22)),5)
        local sGrad=Instance.new("UIGradient",stage)
        sGrad.Color=ColorSequence.new(ink:Lerp(tint,.3),wellBg)
        sGrad.Rotation=90
        local shadow=round(centre(box(stage,S(.5,.87),P(78,12),rgb(6,8,7))),20)
        shadow.BackgroundTransparency=.4

        local tagPill,tagText=pillBadge(panel,P(10,10),P(80,17),meta.tag,tint,wellBg,9)
        tagPill.ZIndex=3
        tagText.ZIndex=4

        local nameLbl=label(panel,P(10,117),P(150,22),item.name,paper,18,bold,true)
        local swatch=disc(panel,182,128,13,tint)
        edge(swatch,paper,1,.35)

        local statusBg=round(box(panel,P(8,144),P(187,25),wellBg),4)
        local statusStroke=edge(statusBg,rule,1,.25)
        local statusText=label(statusBg,P(4,0),U(1,-8,1,0),"",gold,12,bold)

        local card={
            panel=panel,rim=rim,skin=item,stage=stage,tagPill=tagPill,tagText=tagText,
            nameLbl=nameLbl,swatch=swatch,statusBg=statusBg,statusStroke=statusStroke,
            statusText=statusText,
        }
        cards[i]=card

        local function tilt(active)
            if card.camera then
                tween:Create(card.camera,TweenInfo.new(.28,Enum.EasingStyle.Sine),
                    {CFrame=active and card.turn or card.rest}):Play()
            end
        end
        panel.MouseEnter:Connect(function()
            playTick(2.6,.024)
            if inspected~=i then rim.Color=gold rim.Transparency=.2 end
            if UserInput.MouseEnabled then tilt(true) end
        end)
        panel.MouseLeave:Connect(function()
            if inspected~=i then
                rim.Color=profile.skin==i and emerald or rule
                rim.Transparency=profile.skin==i and 0 or .45
            end
            if UserInput.MouseEnabled then tilt(false) end
        end)
        panel.Activated:Connect(function()
            if inspected==i then
                if profile.owned[i] and profile.skin~=i then
                    attemptEquip(i)
                else
                    playTick(2.3,.04)
                    spinVel=math.min(10,spinVel+5.2)
                end
            else
                inspected=i
                playTick(2.2,.055)
                rebuildShowcase()
                refreshUI()
                sayQuip(metaFor(item).quip)
            end
        end)
    end

    local function fit()
        local size=dim.AbsoluteSize
        local narrow=size.X<size.Y*1.14
        if not narrow then
            local w,h=792,524
            case.Size=P(w,h)
            scale.Scale=math.clamp(math.min((size.X-16)/w,(size.Y-16)/h),.01,1.22)
            titleLbl.Size=P(260,31)
            subLbl.Visible=true
            wallet.Position=U(1,-268,0,12)
            wallet.Size=P(116,36)
            backBtn.Position=U(1,-142,0,12)
            backBtn.Size=P(122,36)
            headerDiv.Position=P(20,60)
            headerDiv.Size=P(752,8)

            showcase.Position=P(18,74)
            showcase.Size=P(324,364)
            stageFrame.Position=P(0,0)
            stageFrame.Size=P(324,198)
            tabs.Position=P(0,206)
            tabs.Size=P(324,32)
            infoCard.Position=P(0,246)
            infoCard.Size=P(324,64)
            infoName.Position=P(14,4)
            infoName.Size=P(176,27)
            infoSub.Position=U(1,-132,0,8)
            infoSub.Size=P(120,20)
            infoSub.TextXAlignment=Enum.TextXAlignment.Right
            infoDesc.Position=P(14,32)
            infoDesc.Size=U(1,-24,0,28)
            ctaBox.Position=P(0,318)
            ctaBox.Size=P(324,46)

            grid.Position=P(356,74)
            grid.Size=P(418,364)
            for i,c in cards do
                c.panel.Position=P(((i-1)%2)*215,math.floor((i-1)/2)*188)
                c.panel.Size=P(203,176)
                c.stage.Size=P(193,108)
                c.nameLbl.Position=P(10,117)
                c.nameLbl.Size=P(150,22)
                c.swatch.Position=P(182,128)
                c.statusBg.Position=P(8,144)
                c.statusBg.Size=P(187,25)
            end

            counter.Position=P(18,448)
            counter.Size=P(756,62)
        else
            local w,h=436,730
            case.Size=P(w,h)
            scale.Scale=math.clamp(math.min((size.X-12)/w,(size.Y-12)/h),.01,1.2)
            titleLbl.Size=P(176,34)
            subLbl.Visible=false
            wallet.Position=U(1,-244,0,12)
            wallet.Size=P(102,36)
            backBtn.Position=U(1,-132,0,12)
            backBtn.Size=P(114,36)
            headerDiv.Position=P(18,58)
            headerDiv.Size=P(400,8)

            showcase.Position=P(18,72)
            showcase.Size=P(400,234)
            stageFrame.Position=P(0,0)
            stageFrame.Size=P(194,190)
            infoCard.Position=P(204,0)
            infoCard.Size=P(196,128)
            infoName.Position=P(12,6)
            infoName.Size=P(172,26)
            infoSub.Position=P(12,32)
            infoSub.Size=P(172,18)
            infoSub.TextXAlignment=Enum.TextXAlignment.Left
            infoDesc.Position=P(12,54)
            infoDesc.Size=P(172,64)
            ctaBox.Position=P(204,136)
            ctaBox.Size=P(196,54)
            tabs.Position=P(0,198)
            tabs.Size=P(400,34)

            grid.Position=P(18,316)
            grid.Size=P(400,326)
            for i,c in cards do
                c.panel.Position=P(((i-1)%2)*206,math.floor((i-1)/2)*168)
                c.panel.Size=P(194,156)
                c.stage.Size=P(184,94)
                c.nameLbl.Position=P(8,101)
                c.nameLbl.Size=P(144,21)
                c.swatch.Position=P(174,111)
                c.statusBg.Position=P(6,125)
                c.statusBg.Size=P(182,24)
            end

            counter.Position=P(18,652)
            counter.Size=P(400,62)
        end
    end
    dim:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()
    rebuildCards(form)
    refreshUI()
    sayQuip(metaFor(profile.skins[inspected]).quip)

    keyConn=UserInput.InputBegan:Connect(function(inp,processed)
        if processed or not alive then return end
        local k=inp.KeyCode
        local digits={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four}
        local d=table.find(digits,k)
        if d then
            if form~=d then playTick(2.3,.05) rebuildCards(d) end
        elseif k==Enum.KeyCode.Left or k==Enum.KeyCode.A then
            inspected=(inspected-2)%#profile.skins+1
            playTick(2.2,.045)
            rebuildShowcase()
            refreshUI()
            sayQuip(metaFor(profile.skins[inspected]).quip)
        elseif k==Enum.KeyCode.Right or k==Enum.KeyCode.D then
            inspected=inspected%#profile.skins+1
            playTick(2.2,.045)
            rebuildShowcase()
            refreshUI()
            sayQuip(metaFor(profile.skins[inspected]).quip)
        elseif k==Enum.KeyCode.Escape then
            finish()
        end
    end)

    local t0=os.clock()
    renderConn=RunService.RenderStepped:Connect(function(dt)
        if not alive then return end
        local t=os.clock()-t0
        spinAngle+=dt*(.48+spinVel)
        spinVel*=math.exp(-3.4*dt)
        if showcaseModel then
            showcaseModel:PivotTo(CFrame.new(0,math.sin(t*2.1)*.05,0)*CFrame.Angles(0,spinAngle,0))
        end
        if bishopModel then
            local talking=os.clock()<talkUntil
            local bob=talking and math.abs(math.sin(t*14))*.16 or math.sin(t*1.9)*.05
            local yaw=math.sin(t*1.2)*.14
            local pitch=talking and -math.abs(math.sin(t*14))*.08 or 0
            bishopModel:PivotTo(CFrame.new(0,bob,0)*CFrame.Angles(pitch,yaw,0))
        end
    end)
    return dim
end

-- =============================================================================
-- OVERCHESS DIALOGUE & ENCOUNTER MENU
-- =============================================================================
function UI.dialogue(gui,config)
    local hostile=config.hostile==true
    local accent=hostile and signal or gold
    local innerTone=hostile and rgb(186,52,36) or rule
    local dim=box(gui,P(0,0),S(1,1),rgb(5,6,6),"TextButton")
    dim.BackgroundTransparency=1
    dim.ZIndex=20
    tween:Create(dim,TweenInfo.new(.2),{BackgroundTransparency=.62}):Play()

    local panel=box(dim,U(.5,0,1,24),U(.95,0,1,-24),ink)
    sheen(panel,white,rgb(176,174,168))
    panel.AnchorPoint=Vector2.new(.5,1)
    panel.Active=true
    panel.ZIndex=21
    Instance.new("UISizeConstraint",panel).MaxSize=Vector2.new(738,318)
    UI.plaque(panel,false).Color=innerTone
    tween:Create(panel,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=U(.5,0,1,-12)}):Play()

    local portraitBox=round(box(panel,P(14,14),U(0,156,1,-28),wellBg),6)
    portraitBox.ZIndex=22
    edge(portraitBox,hostile and signal or rule,1.2)

    local vpBack=round(box(portraitBox,P(3,3),U(1,-6,1,-32),hostile and rgb(36,12,12) or rgb(18,26,23)),5)
    vpBack.ZIndex=22
    local vpGrad=Instance.new("UIGradient",vpBack)
    vpGrad.Color=ColorSequence.new(hostile and rgb(54,18,16) or rgb(28,42,36),wellBg)
    vpGrad.Rotation=90

    local viewport=Instance.new("ViewportFrame")
    viewport.BackgroundTransparency=1
    viewport.BorderSizePixel=0
    viewport.Position=P(3,3)
    viewport.Size=U(1,-6,1,-32)
    viewport.Ambient=hostile and rgb(178,124,112) or rgb(178,168,148)
    viewport.LightColor=hostile and rgb(255,204,178) or rgb(255,236,198)
    viewport.LightDirection=Vector3.new(-.5,-.7,-1)
    viewport.ZIndex=23
    viewport.Parent=portraitBox

    local cam=Instance.new("Camera")
    cam.FieldOfView=36
    cam.CFrame=CFrame.lookAt(Vector3.new(2.3,4,10),Vector3.new(0,2.5,0))
    cam.Parent=viewport
    viewport.CurrentCamera=cam

    local model
    if config.piece then
        model=Pieces(config.piece.form,config.piece.enemy,config.piece.tint,config.piece.aggressive,config.piece.skin)
        model.Parent=viewport
        model:PivotTo(CFrame.new())
    end

    local badge=round(box(portraitBox,U(0,3,1,-27),U(1,-6,0,24),hostile and rgb(118,20,14) or cardActive),4)
    badge.ZIndex=23
    edge(badge,hostile and signal or gold,1,.35)
    local badgeText=label(badge,P(4,0),U(1,-8,1,0),config.tag or (hostile and "АГРЕССИВНЫЙ" or "МИРНЫЙ"),
        hostile and rgb(255,224,208) or paper,11,bold)
    badgeText.ZIndex=24

    local right=box(panel,P(182,14),U(1,-196,1,-28))
    right.ZIndex=22

    local header=label(right,P(2,0),U(.68,0,0,26),config.name or "",
        hostile and rgb(255,118,92) or paper,22,serif,true)
    header.ZIndex=23

    local statusHint=label(right,U(.68,0,0,0),U(.32,0,0,26),"[Esc] закрыть",
        mutedText,12,bodyFont)
    statusHint.TextXAlignment=Enum.TextXAlignment.Right
    statusHint.ZIndex=23

    local div1=box(right,P(0,29),U(1,0,0,1),innerTone)
    div1.BackgroundTransparency=.25
    div1.ZIndex=23

    local speechTray=round(box(right,P(0,35),U(1,0,0,70),wellBg),5)
    speechTray.ZIndex=23
    edge(speechTray,innerTone,1,.5)

    local textBtn=box(speechTray,P(0,0),S(1,1),nil,"TextButton")
    textBtn.BackgroundTransparency=1
    textBtn.ZIndex=24

    local textLabel=box(textBtn,P(10,7),U(1,-28,1,-14),nil,"TextLabel")
    textLabel.BackgroundTransparency=1
    textLabel.Font=bodyFont
    textLabel.TextColor3=paper
    textLabel.TextScaled=true
    textLabel.TextWrapped=true
    textLabel.TextXAlignment=Enum.TextXAlignment.Left
    textLabel.TextYAlignment=Enum.TextYAlignment.Top
    textLabel.Text=""
    textLabel.MaxVisibleGraphemes=0
    textLabel.ZIndex=25
    Instance.new("UITextSizeConstraint",textLabel).MaxTextSize=17

    local nextMark=label(textBtn,U(1,-18,1,-18),P(14,14),"▼",accent,12,bodyFont)
    nextMark.Visible=false
    nextMark.ZIndex=25

    local choicesFrame=box(right,P(0,113),U(1,0,1,-113))
    choicesFrame.ZIndex=23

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
        header.Size=U(statusHint.Visible and .68 or 1,0,0,26)
        if tiny then
            right.Position=P(14,14)
            right.Size=U(1,-28,1,-28)
            return
        end
        local pw=narrow and 98 or 156
        cam.FieldOfView=narrow and 52 or 36
        portraitBox.Size=U(0,pw,1,-28)
        right.Position=P(pw+26,14)
        right.Size=U(1,-(pw+40),1,-28)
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
            row.bar.Visible=isSel
            if opt.tone=="danger" then
                row.btn.BackgroundTransparency=isSel and 0 or .55
                row.btn.BackgroundColor3=isSel and rgb(124,28,22) or rgb(42,16,14)
                row.stroke.Color=isSel and rgb(255,142,118) or rgb(128,44,34)
                row.stroke.Transparency=isSel and 0 or .4
                row.label.TextColor3=isSel and rgb(255,228,214) or rgb(248,118,92)
                row.bar.BackgroundColor3=rgb(255,142,118)
                row.arrow.TextColor3=rgb(255,186,162)
            elseif opt.tone=="disabled" then
                row.btn.BackgroundTransparency=isSel and .25 or .62
                row.btn.BackgroundColor3=rgb(26,28,26)
                row.stroke.Color=rgb(78,74,66)
                row.stroke.Transparency=isSel and .3 or .7
                row.label.TextColor3=isSel and rgb(172,158,140) or mutedText
                row.bar.BackgroundColor3=mutedText
                row.arrow.TextColor3=mutedText
            elseif opt.tone=="muted" then
                row.btn.BackgroundTransparency=isSel and .1 or .55
                row.btn.BackgroundColor3=isSel and rgb(36,46,42) or wellBg
                row.stroke.Color=isSel and gold or rule
                row.stroke.Transparency=isSel and .2 or .65
                row.label.TextColor3=isSel and paper or cream
                row.bar.BackgroundColor3=gold
                row.arrow.TextColor3=gold
            else
                row.btn.BackgroundTransparency=isSel and 0 or .32
                row.btn.BackgroundColor3=isSel and cardActive or cardBg
                row.stroke.Color=isSel and gold or rule
                row.stroke.Transparency=isSel and 0 or .42
                row.label.TextColor3=isSel and paper or cream
                row.bar.BackgroundColor3=emerald
                row.arrow.TextColor3=gold
            end
            row.arrow.Visible=isSel
            row.keyCap.Visible=not touchOnly
            row.keyCap.BackgroundColor3=if isSel and opt.tone=="danger" then red elseif isSel then ink else wellBg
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
        local height=math.clamp(math.floor((choicesFrame.AbsoluteSize.Y+4)/count)-4,1,42)
        for i,row in optionRows do
            row.btn.Position=P(0,(i-1)*(height+4))
            row.btn.Size=U(1,0,0,height)
            local left=touchOnly and 26 or 52
            row.label.Position=P(left,0)
            row.label.Size=U(1,-left-10,1,0)
        end
    end
    choicesFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrangeRows)
    function controls.setOptions(options)
        for _,row in optionRows do row.btn:Destroy() end
        table.clear(optionRows)
        currentOptions=options or {}
        selected=math.clamp(selected,1,math.max(1,#currentOptions))
        for i,opt in currentOptions do
            local btn=round(box(choicesFrame,P(0,0),U(1,0,0,40),cardBg,"TextButton"),4)
            btn.ZIndex=24
            local stroke=edge(btn,rule,1)
            local bar=round(box(btn,P(0,6),U(0,3,1,-12),gold),2)
            bar.ZIndex=25
            bar.Visible=false
            local arrow=label(btn,P(7,0),U(0,14,1,0),"▸",gold,14,bold)
            arrow.ZIndex=25
            local keyCap=round(box(btn,P(23,0),P(22,20),wellBg),3)
            keyCap.AnchorPoint=Vector2.new(0,.5)
            keyCap.Position=U(0,23,.5,0)
            keyCap.ZIndex=25
            edge(keyCap,rule,1,.25)
            local keyLbl=label(keyCap,P(0,0),S(1,1),tostring(i),gold,11,bold)
            keyLbl.ZIndex=26
            local lbl=box(btn,P(52,0),U(1,-62,1,0),nil,"TextLabel")
            lbl.BackgroundTransparency=1
            lbl.Font=bodyFont
            lbl.TextScaled=true
            lbl.TextXAlignment=Enum.TextXAlignment.Left
            lbl.ZIndex=25
            Instance.new("UITextSizeConstraint",lbl).MaxTextSize=15
            btn.MouseEnter:Connect(function()
                if selected~=i then
                    selected=i
                    playTick(2.6,.026)
                    refreshOptions()
                end
            end)
            btn.Activated:Connect(function()
                selected=i
                refreshOptions()
                activate(i)
            end)
            optionRows[i]={btn=btn,bar=bar,label=lbl,stroke=stroke,arrow=arrow,keyCap=keyCap}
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
                playTick(2.5,.026)
                refreshOptions()
            end
        elseif code==Enum.KeyCode.Down or code==Enum.KeyCode.S then
            if #currentOptions>0 then
                selected=selected%#currentOptions+1
                playTick(2.5,.026)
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
        return {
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

-- =============================================================================
-- MECHANIC UPGRADE DRAFT ("Лавка механика")
-- =============================================================================
function UI.choose(gui,offer,upgrades,selectUpgrade)
    local dim=shade(gui,nil,.44)
    dim.ZIndex=20
    local count=math.max(1,#offer)
    local panel,_,scale=cabinet(dim,744,380,gold)
    panel.Name="MechanicDraft"

    local titleLbl=label(panel,P(22,10),P(290,32),"Лавка механика",paper,30,serif,true)
    local subLbl=label(panel,P(23,41),P(360,18),"Выбери одно улучшение для текущего забега",cream,13,bodyFont,true)
    local keyHint=pillBadge(panel,U(1,-128,0,18),P(106,24),"[1–"..count.."] выбрать",gold,wellBg,11)
    local div=ornateDivider(panel,P(20,66),704,rule)

    local alive=true
    local keyConn
    dim.Destroying:Connect(function()
        alive=false
        if keyConn then keyConn:Disconnect() keyConn=nil end
    end)

    local cards={}
    local function pick(i)
        local index=offer[i]
        if not alive or not index then return end
        playTick(1.9,.08)
        if selectUpgrade(index) then
            alive=false
            dim:Destroy()
        end
    end

    for i,index in offer do
        local item=upgrades[index]
        local meta=upgradeMeta[item[1]] or {tag="УЛУЧШЕНИЕ",glyph="◆",accent=gold}
        local card=round(box(panel,P(0,0),P(224,248),cardBg,"TextButton"),7)
        local rim=edge(card,rule,1.2,.28)
        sheen(card,white,rgb(184,182,176))
        local cScale=Instance.new("UIScale",card)

        local topBar=round(box(card,P(12,0),U(1,-24,0,4),meta.accent),2)
        local keyCap=round(box(card,U(1,-34,0,12),P(22,20),wellBg),3)
        edge(keyCap,rule,1,.3)
        label(keyCap,P(0,0),S(1,1),tostring(i),gold,11,bold)

        local emblemBg=disc(card,112,56,56,wellBg)
        edge(emblemBg,meta.accent,1.5,.2)
        local glyph=label(emblemBg,P(0,0),S(1,1),meta.glyph,meta.accent,26,bold)

        local tagPill=pillBadge(card,P(62,92),P(100,18),meta.tag,meta.accent,wellBg,10)
        local nameLbl=label(card,P(12,116),P(200,26),item[2],paper,21,bold)
        local descLbl=label(card,P(14,144),P(196,52),item[3],cream,14,bodyFont)
        descLbl.TextWrapped=true

        local pickBar=round(box(card,P(14,202),P(196,34),wellBg),5)
        local pickRim=edge(pickBar,meta.accent,1,.35)
        local pickText=label(pickBar,P(4,0),U(1,-8,1,0),"Выбрать",paper,14,bold)

        card.MouseEnter:Connect(function()
            playTick(2.5,.03)
            tween:Create(cScale,TweenInfo.new(.12,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=1.028}):Play()
            tween:Create(rim,TweenInfo.new(.12),{Color=gold,Transparency=0}):Play()
            tween:Create(pickBar,TweenInfo.new(.12),{BackgroundColor3=gold}):Play()
            pickText.TextColor3=ink
            pickRim.Color=paper
        end)
        card.MouseLeave:Connect(function()
            tween:Create(cScale,TweenInfo.new(.12,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=1}):Play()
            tween:Create(rim,TweenInfo.new(.12),{Color=rule,Transparency=.28}):Play()
            tween:Create(pickBar,TweenInfo.new(.12),{BackgroundColor3=wellBg}):Play()
            pickText.TextColor3=paper
            pickRim.Color=meta.accent
        end)
        card.Activated:Connect(function() pick(i) end)

        cards[i]={
            card=card,topBar=topBar,keyCap=keyCap,emblemBg=emblemBg,glyph=glyph,
            tagPill=tagPill,nameLbl=nameLbl,descLbl=descLbl,pickBar=pickBar,
        }
    end

    local footer=label(panel,U(0,20,1,-28),U(1,-40,0,18),"Улучшение действует до конца забега",mutedText,12,bodyFont)

    local function fit()
        local size=dim.AbsoluteSize
        local wide=size.X>=600
        if wide then
            local w=count*224+(count-1)*18+36
            local h=380
            panel.Size=P(w,h)
            scale.Scale=math.clamp(math.min((size.X-16)/w,(size.Y-16)/h),.01,1.18)
            div.Size=P(w-40,8)
            keyHint.Visible=not UserInput.TouchEnabled
            for i,c in cards do
                c.card.Position=P(18+(i-1)*242,84)
                c.card.Size=P(224,248)
                c.topBar.Position=P(12,0)
                c.topBar.Size=U(1,-24,0,4)
                c.emblemBg.Position=P(112,56)
                c.tagPill.Position=P(62,92)
                c.nameLbl.Position=P(12,116)
                c.nameLbl.Size=P(200,26)
                c.nameLbl.TextXAlignment=Enum.TextXAlignment.Center
                c.descLbl.Position=P(14,144)
                c.descLbl.Size=P(196,52)
                c.descLbl.TextXAlignment=Enum.TextXAlignment.Center
                c.pickBar.Position=P(14,202)
                c.pickBar.Size=P(196,34)
            end
            footer.Position=U(0,20,1,-28)
        else
            local w=388
            local h=116+count*108
            panel.Size=P(w,h)
            scale.Scale=math.clamp(math.min((size.X-14)/w,(size.Y-14)/h),.01,1.16)
            div.Size=P(w-40,8)
            keyHint.Visible=false
            for i,c in cards do
                c.card.Position=P(18,84+(i-1)*108)
                c.card.Size=P(352,96)
                c.topBar.Position=P(0,12)
                c.topBar.Size=P(4,72)
                c.emblemBg.Position=P(44,48)
                c.tagPill.Position=P(84,12)
                c.nameLbl.Position=P(84,33)
                c.nameLbl.Size=P(190,22)
                c.nameLbl.TextXAlignment=Enum.TextXAlignment.Left
                c.descLbl.Position=P(84,56)
                c.descLbl.Size=P(254,34)
                c.descLbl.TextXAlignment=Enum.TextXAlignment.Left
                c.pickBar.Position=U(1,-90,0,34)
                c.pickBar.Size=P(78,30)
            end
            footer.Position=U(0,20,1,-24)
        end
    end
    dim:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()

    local hotkeys={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three}
    keyConn=UserInput.InputBegan:Connect(function(inp,processed)
        if processed or not alive then return end
        local idx=table.find(hotkeys,inp.KeyCode)
        if idx and offer[idx] then pick(idx) end
    end)
end

-- =============================================================================
-- ENDINGS ("Врата Рая" / "Часы остановились")
-- =============================================================================
local function ending(gui,won,steps,reason,close)
    local dim=shade(gui,nil,.48)
    dim.ZIndex=20
    local accent=won and gold or signal
    local page,_,scale=cabinet(dim,416,326,accent)
    local function fit()
        scale.Scale=math.clamp(math.min(1.22,(gui.AbsoluteSize.X-18)/416,(gui.AbsoluteSize.Y-16)/326),.01,1.22)
    end
    dim:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()

    -- Horological clock emblem with beveled brass bezel.
    disc(page,208,58,82,wellBg)
    edge(disc(page,208,58,80,wellBg),accent,2,.2)
    edge(disc(page,208,58,72,ink),rule,1,.35)
    for i=0,11 do
        local a=i*math.pi/6
        centre(box(page,P(208+30*math.sin(a),58-30*math.cos(a)),P(2,i%3==0 and 8 or 5),i%3==0 and paper or accent)).Rotation=i*30
    end
    for _,angle in {won and -52 or 165,won and 47 or 132} do
        local hand=box(page,P(208,58),P(3,24),accent)
        hand.AnchorPoint=Vector2.new(.5,1)
        hand.Rotation=angle
    end
    disc(page,208,58,8,paper)

    label(page,P(16,108),P(384,46),won and "Врата Рая" or "Часы остановились",paper,38,serif)
    label(page,P(16,154),P(384,26),reason,accent,16,bold)
    local statBox=round(box(page,P(76,188),P(264,40),wellBg),5)
    edge(statBox,rule,1,.25)
    label(statBox,P(12,0),U(1,-24,1,0),"Ходов за забег   •   "..steps,paper,17,monoFont)
    button(page,P(88,246),P(240,48),"На площадь",function()
        dim:Destroy()
        close()
    end,won and "primary" or "danger")
end
function UI.heaven(gui,steps,close)
    ending(gui,true,steps,"Все 7777 шагов пройдены",close)
end
function UI.death(gui,steps,attacker,close)
    ending(gui,false,steps,attacker and "Удар противника" or "Ловушка",close)
end

-- =============================================================================
-- REWARD POP & BIOME/RELIC BANNER
-- =============================================================================
function UI.reward(gui,amount)
    local pill=round(centre(box(gui,S(.5,.34),P(108,40),ink)),20)
    pill.ZIndex=15
    edge(pill,gold,1.5)
    coinBadge(pill,21,20,22)
    local t=label(pill,P(38,0),P(62,40),"+"..amount,gold,22,bold,true)
    local s=Instance.new("UIScale",pill)
    s.Scale=.72
    tween:Create(s,TweenInfo.new(.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
    tween:Create(pill,TweenInfo.new(.95,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=S(.5,.21),BackgroundTransparency=1}):Play()
    tween:Create(t,TweenInfo.new(.95),{TextTransparency=1}):Play()
    Debris:AddItem(pill,1.0)
end

local activeBanner
function UI.banner(gui,title,subtitle,accentColor)
    if activeBanner and activeBanner.Parent then activeBanner:Destroy() end
    local accent=accentColor or gold
    local card=centre(box(gui,U(.5,0,0,46),U(.92,0,0,60),ink))
    card.Active=false
    card.ZIndex=12
    Instance.new("UISizeConstraint",card).MaxSize=Vector2.new(446,60)
    sheen(card,white,rgb(176,174,168))
    local rim=UI.plaque(card,false)
    rim.Color=accent
    for _,x in {0,1} do
        local g=centre(box(card,U(x,x==0 and 18 or -18,.5,0),P(6,6),accent))
        g.Rotation=45
    end
    local t1=label(card,P(28,7),U(1,-56,0,26),"◆  "..string.upper(title or "").."  ◆",accent,18,serif)
    local t2=label(card,P(28,33),U(1,-56,0,19),subtitle or "",paper,13,bodyFont)
    activeBanner=card
    card.BackgroundTransparency=1
    t1.TextTransparency=1
    t2.TextTransparency=1
    tween:Create(card,TweenInfo.new(.26,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=U(.5,0,0,88),BackgroundTransparency=.03}):Play()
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
