-- Workshop hardware. All hit targets remain standard Roblox buttons.
local UI={}
local Art=require(script.Parent:WaitForChild("Art"))
local Pieces=require(script.Parent:WaitForChild("Pieces"))
local UserInput=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local SoundService=game:GetService("SoundService")
local rgb,U,P,S=Color3.fromRGB,UDim2.new,UDim2.fromOffset,UDim2.fromScale
local coal,iron,brass,bone=rgb(15,13,11),rgb(70,63,52),Art.brass,Art.bone
local orange,red,ink=rgb(255,154,64),rgb(151,46,26),rgb(46,31,20)
local function box(parent,pos,size,c,kind)
    local f=Instance.new(kind or "Frame")
    f.BackgroundColor3=c
    f.BorderSizePixel=0
    f.Position,f.Size=pos,size
    if kind=="TextButton" then f.Text="" f.AutoButtonColor=false end
    f.Parent=parent
    return f
end
local function centred(obj)
    obj.AnchorPoint=Vector2.new(.5,.5)
    return obj
end
local function line(parent,pos,size,c)
    return box(parent,pos,size,c)
end
local function edge(obj,c,t)
    local stroke=Instance.new("UIStroke")
    stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    stroke.LineJoinMode=Enum.LineJoinMode.Miter
    stroke.Color,stroke.Thickness=c,t or 1
    stroke.Parent=obj
end
local function curve(obj,r)
    Instance.new("UICorner",obj).CornerRadius=UDim.new(0,r)
    return obj
end
local function shade(obj,top,bottom)
    local g=Instance.new("UIGradient")
    g.Color=ColorSequence.new(top,bottom)
    g.Rotation=90
    g.Parent=obj
end
local white=rgb(255,255,255)
local function printOn(parent,pos,size,value,c,max,font)
    local t=box(parent,pos,size,coal,"TextLabel")
    t.BackgroundTransparency=1
    t.Font=font or Enum.Font.Code
    t.TextColor3,t.TextScaled,t.Text=c,true,value or ""
    Instance.new("UITextSizeConstraint",t).MaxTextSize=max or 17
    return t
end
local function circle(parent,pos,d,c)
    return curve(centred(box(parent,pos,P(d,d),c)),d)
end
local function screw(parent,pos,angle)
    local head=circle(parent,pos,7,rgb(163,144,116))
    shade(head,white,iron)
    edge(head,coal)
    centred(line(head,S(.5,.5),P(6,1),coal)).Rotation=angle
end
local function chassis(parent,pos,size)
    local body=curve(box(parent,pos,size,iron),5)
    shade(body,white,rgb(86,79,71))
    edge(body,coal,3)
    line(body,P(4,1),U(1,-8,0,1),rgb(153,135,107))
    for _,x in {0,1} do
        for _,y in {0,1} do
            screw(body,U(x,x==0 and 8 or -8,y,y==0 and 9 or -9),32+x*47+y*82)
        end
    end
    return body
end
local function lens(parent,pos,on)
    local socket=circle(parent,pos,11,coal)
    edge(socket,rgb(133,109,76))
    local bulb=circle(socket,S(.5,.5),8,on and orange or rgb(76,41,20))
    shade(bulb,white,rgb(179,107,55))
    circle(bulb,S(.39,.29),2,bone).BackgroundTransparency=.34
    return bulb
end
local function display(parent,pos,size)
    local glass=curve(box(parent,pos,size,rgb(29,20,13)),3)
    edge(glass,coal,2)
    shade(glass,rgb(92,88,84),white)
    line(glass,P(1,1),U(1,-2,0,1),rgb(67,50,33))
    return printOn(glass,P(5,2),U(1,-10,1,-4),"",orange,17)
end
local function button(parent,pos,size,caption,fn,tone)
    local base=curve(box(parent,pos,size,coal,"TextButton"),4)
    edge(base,rgb(106,92,71))
    local cap=curve(box(base,P(2,2),U(1,-4,1,-7),tone or iron),3)
    shade(cap,white,rgb(182,172,158))
    line(cap,P(2,1),U(1,-4,0,1),bone).BackgroundTransparency=.55
    local text=printOn(cap,P(4,1),U(1,-8,1,-2),caption,tone==bone and ink or bone,16,Enum.Font.GothamBold)
    local function press(down)
        cap.Position=P(2,down and 5 or 2)
    end
    base.MouseButton1Down:Connect(function() press(true) end)
    base.MouseButton1Up:Connect(function() press(false) end)
    base.MouseLeave:Connect(function() press(false) end)
    base.Activated:Connect(function() press(false) fn() end)
    return base,text,cap
end
local function drum(parent,pos,width)
    local face=curve(box(parent,pos,P(width,28),coal),2)
    edge(face,rgb(141,114,80))
    local digits=printOn(face,P(1,0),U(1,-2,1,0),"0000",bone,23)
    line(face,S(0,.5),U(1,0,0,1),coal).BackgroundTransparency=.35
    return digits
end

function UI.console(gui,names,selectForm,reset,leave)
    local body=chassis(gui,U(.5,0,1,-6),U(.98,0,0,110))
    body.AnchorPoint=Vector2.new(.5,1)
    Instance.new("UISizeConstraint",body).MaxSize=Vector2.new(792,110)
    local centre=centred(box(body,S(.5,.5),U(1,-224,1,-16),coal))
    centre.BackgroundTransparency=1
    local hint=display(centre,P(1,2),U(1,-2,0,29))
    local exit=button(gui,U(1,-122,0,5),P(114,39),"В хаб",leave)
    local keys={}
    for i=1,5 do
        local _,text,cap=button(centre,U((i-1)/5,2,0,37),U(.2,-4,0,56),names[i] or "Сброс",
            function() if i==5 then reset() else selectForm(i) end end,i==5 and red or iron)
        text.Position=P(2,17)
        text.Size=U(1,-4,1,-19)
        local digit=printOn(cap,P(6,2),P(14,16),i==5 and "R" or tostring(i),bone,14)
        local light=lens(cap,U(1,-12,0,11),false)
        keys[i]={cap=cap,text=text,digit=digit,light=light}
    end
    local dial=circle(body,U(0,59,.5,0),88,coal)
    edge(dial,brass,2)
    local face=circle(dial,S(.5,.5),76,rgb(224,187,129))
    shade(face,white,rgb(183,152,112))
    for n=0,30 do
        local angle=math.rad(-120+n*8)
        local tick=centred(line(face,S(.5+.418*math.sin(angle),.5-.418*math.cos(angle)),P(n%5==0 and 2 or 1,n%5==0 and 8 or 4),n>24 and red or ink))
        tick.Rotation=-120+n*8
    end
    local axle=box(face,P(0,0),S(1,1),coal)
    axle.BackgroundTransparency=1
    line(axle,S(.5,.5),P(2,30),red).AnchorPoint=Vector2.new(.5,1)
    circle(face,S(.5,.5),7,coal)
    local count=drum(face,S(.5,.736),38)
    centred(count.Parent)
    count.Parent.Size=P(58,17)
    printOn(face,S(.16,.86),S(.68,.14),"ХОДЫ",ink,11)
    local meter=box(body,U(1,-101,0,11),P(84,88),coal)
    edge(meter,brass)
    printOn(meter,P(2,3),P(80,17),"КЛЕТКА",bone,13)
    local cell=printOn(meter,P(2,19),P(80,43),"",orange,36)
    for i=1,9 do line(meter,P(4,19+4*i),P(76,1),coal).BackgroundTransparency=.69 end
    for i=0,6 do line(meter,P(10+i*10,66),P(4,14),iron) end
    local compact=display(gui,U(.5,0,0,65),P(124,29))
    compact.Parent.AnchorPoint=Vector2.new(.5,.5)
    local api={hint=hint}
    local function layout()
        local narrow=body.AbsoluteSize.X<595
        dial.Visible,meter.Visible=not narrow,not narrow
        compact.Parent.Visible=body.Visible and narrow
        centre.Size=U(1,narrow and -30 or -224,1,-16)
        exit.Size=P(narrow and 82 or 114,39)
        exit.Position=U(1,narrow and -86 or -122,0,5)
    end
    body:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    function api.show(on)
        body.Visible,exit.Visible=on,on
        layout()
    end
    function api.update(index,steps,square,unlock,furthest,target)
        axle.Rotation=-120+steps%31*8
        count.Text=string.format("%02d",steps)
        cell.Text=square
        compact.Text=square.."  /  "..steps.." х."
        for i,k in keys do
            local active=i==index
            local locked=unlock[i] and furthest<unlock[i]
            k.cap.BackgroundColor3=locked and coal or active and bone or (i==5 and red or iron)
            k.text.TextColor3=locked and rgb(161,151,131) or active and ink or bone
            k.digit.TextColor3=locked and brass or k.text.TextColor3
            k.digit.Size=locked and U(1,-29,0,16) or P(14,16)
            k.digit.Text=locked and (unlock[i]>=target and "—" or "Ряд "..unlock[i]) or (i==5 and "R" or tostring(i))
            k.light.BackgroundColor3=locked and coal or active and rgb(255,176,46) or rgb(79,35,18)
        end
    end
    api.show(false)
    return api
end

function UI.lobby(root)
    local wallet=chassis(root,U(1,-9,0,8),P(172,46))
    wallet.AnchorPoint=Vector2.new(1,0)
    local coin=circle(wallet,P(30,23),20,brass)
    edge(coin,coal,2)
    circle(coin,S(.5,.5),9,iron)
    local amount=drum(wallet,P(45,9),66)
    printOn(wallet,P(112,8),P(46,30),"МОНЕТ",bone,13)
    local strip=chassis(root,U(.5,0,1,-8),U(.96,0,0,48))
    strip.AnchorPoint=Vector2.new(.5,1)
    Instance.new("UISizeConstraint",strip).MaxSize=Vector2.new(532,48)
    lens(strip,P(25,24),true)
    local tip=display(strip,P(39,7),U(1,-57,1,-14))
    return amount,tip,strip
end

function UI.sign(parent,title,primary,fn)
    local base,text,cap=button(parent,P(0,0),P(116,40),title,fn,primary and bone or iron)
    base.AnchorPoint=Vector2.new(.5,.5)
    text.Size=U(1,-22,1,-2)
    text.Position=P(11,1)
    for _,x in {0,1} do
        local offset=x==0 and 7 or -7
        screw(cap,U(x,offset,.5,0),x*76+20)
        line(base,U(x,offset,1,0),P(2,9),iron)
    end
    return base,text
end

function UI.sheet(root,title,height,close)
    local shadeLayer=box(root,P(0,0),S(1,1),coal)
    shadeLayer.BackgroundTransparency=.36
    shadeLayer.Active=true
    local board=centred(chassis(shadeLayer,S(.5,.5),P(382,height)))
    local scale=Instance.new("UIScale",board)
    local function resize()
        scale.Scale=math.min(1,(root.AbsoluteSize.X-12)/382,(root.AbsoluteSize.Y-24)/height)
    end
    shadeLayer:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    resize()
    local paper=box(board,P(15,15),U(1,-30,1,-30),rgb(238,216,173))
    shade(paper,white,rgb(209,193,166))
    edge(paper,ink)
    local clamp=centred(box(board,U(.5,0,0,16),P(128,24),rgb(142,123,93)))
    shade(clamp,white,iron)
    edge(clamp,coal)
    screw(clamp,S(.1,.5),42)
    screw(clamp,S(.9,.5),78)
    printOn(paper,P(18,19),P(316,35),title,ink,23,Enum.Font.GothamBold)
    line(paper,P(16,58),P(320,2),ink)
    if close then button(paper,U(0,16,1,-56),P(320,44),"На площадь",close) end
    return shadeLayer,paper
end

function UI.note(parent,y,h,value)
    local t=printOn(parent,P(19,y),P(314,h),value,ink,18)
    t.TextWrapped=true
    return t
end
function UI.action(parent,y,title,fn)
    button(parent,P(16,y),P(320,44),title,fn,red)
end
function UI.swatch(parent,i,tint,name,status,fn)
    local y=91+(i-1)*50
    local row=box(parent,P(16,y),P(320,46),ink,"TextButton")
    row.BackgroundTransparency=.94
    local sample=curve(box(row,P(9,8),P(30,30),tint),3)
    edge(sample,ink)
    shade(sample,white,rgb(192,174,144))
    printOn(row,P(46,0),P(91,46),name,ink,16,Enum.Font.GothamBold).TextXAlignment=Enum.TextXAlignment.Left
    if fn then
        row.Activated:Connect(fn)
        button(row,P(141,3),P(176,40),status,fn)
    else
        local stamp=printOn(row,P(143,7),P(171,32),status,red,16)
        stamp.Rotation=-3
        edge(stamp,red)
    end
end
function UI.route(gui)
    local housing=chassis(gui,P(8,7),U(.65,-6,0,41))
    Instance.new("UISizeConstraint",housing).MaxSize=Vector2.new(442,41)
    local readout=display(housing,P(14,6),U(1,-28,1,-12))
    return function(total,room,warning)
        readout.Text=("%04d / 7777   •   %s"):format(total,room or "Путь в Рай")
        if warning then readout.Text..="  [локально]" end
        housing.Size=U(1,room and -140 or -204,0,41)
    end
end

function UI.dialogue(gui,config)
    local hostile=config.hostile==true
    local accent=hostile and Art.signal or Art.bone
    local innerTone=hostile and rgb(142,38,22) or rgb(118,104,82)
    local obsidian=rgb(11,10,9)
    local dim=box(gui,P(0,0),S(1,1),rgb(5,4,3),"TextButton")
    dim.BackgroundTransparency=.72
    dim.ZIndex=10

    local panel=box(dim,U(.5,0,1,-12),U(.95,0,0,236),obsidian)
    panel.AnchorPoint=Vector2.new(.5,1)
    panel.Active=true
    panel.ZIndex=11
    Instance.new("UISizeConstraint",panel).MaxSize=Vector2.new(780,236)
    edge(panel,accent,2)

    local inner=box(panel,P(5,5),U(1,-10,1,-10),obsidian)
    inner.BackgroundTransparency=1
    inner.ZIndex=12
    edge(inner,innerTone,1)

    for i=1,11 do
        local scan=line(panel,U(0,6,i/12,0),U(1,-12,0,1),accent)
        scan.BackgroundTransparency=.94
        scan.ZIndex=12
    end

    local portraitBox=box(panel,P(11,11),U(0,152,1,-22),rgb(18,14,12))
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
    cam.CFrame=CFrame.lookAt(Vector3.new(1.6,3.2,6.2),Vector3.new(0,2.35,0))
    cam.Parent=viewport
    viewport.CurrentCamera=cam

    local model
    if config.piece then
        model=Pieces(config.piece.form,config.piece.enemy,config.piece.tint,config.piece.aggressive)
        model.Parent=viewport
        model:PivotTo(CFrame.new())
    end

    local badge=box(portraitBox,U(0,2,1,-26),U(1,-4,0,24),hostile and rgb(117,18,12) or rgb(28,24,20))
    badge.ZIndex=14
    local badgeText=printOn(badge,P(4,0),U(1,-8,1,0),config.tag or (hostile and "АГРЕССИВНЫЙ" or "МИРНЫЙ"),
        hostile and rgb(255,224,206) or Art.bone,12,Enum.Font.Code)
    badgeText.ZIndex=15

    local right=box(panel,P(173,11),U(1,-184,1,-22),obsidian)
    right.BackgroundTransparency=1
    right.ZIndex=13

    local header=printOn(right,P(0,0),U(.68,0,0,24),"[ "..string.upper(config.name or "").." ]",
        hostile and rgb(255,112,86) or Art.bone,15,Enum.Font.Code)
    header.TextXAlignment=Enum.TextXAlignment.Left
    header.ZIndex=14

    local statusHint=printOn(right,U(.68,0,0,0),U(.32,0,0,24),"[Esc] закрыть",
        rgb(166,154,132),12,Enum.Font.Code)
    statusHint.TextXAlignment=Enum.TextXAlignment.Right
    statusHint.ZIndex=14

    local div1=line(right,P(0,26),U(1,0,0,1),innerTone)
    div1.ZIndex=14

    local textBtn=box(right,P(0,30),U(1,0,0,66),obsidian,"TextButton")
    textBtn.BackgroundTransparency=1
    textBtn.ZIndex=14

    local textLabel=box(textBtn,P(2,0),U(1,-18,1,0),obsidian,"TextLabel")
    textLabel.BackgroundTransparency=1
    textLabel.Font=Enum.Font.Code
    textLabel.TextColor3=Art.bone
    textLabel.TextScaled=true
    textLabel.TextWrapped=true
    textLabel.TextXAlignment=Enum.TextXAlignment.Left
    textLabel.TextYAlignment=Enum.TextYAlignment.Top
    textLabel.Text=""
    textLabel.MaxVisibleGraphemes=0
    textLabel.ZIndex=15
    Instance.new("UITextSizeConstraint",textLabel).MaxTextSize=16

    local nextMark=printOn(textBtn,U(1,-14,1,-16),P(14,16),"▼",accent,13,Enum.Font.Code)
    nextMark.Visible=false
    nextMark.ZIndex=15

    local div2=line(right,P(0,99),U(1,0,0,1),innerTone)
    div2.ZIndex=14

    local choicesFrame=box(right,P(0,104),U(1,0,1,-104),obsidian)
    choicesFrame.BackgroundTransparency=1
    choicesFrame.ZIndex=14

    local blip=Instance.new("Sound")
    blip.SoundId="rbxasset://sounds/action_jump_land.mp3"
    blip.Volume=.14
    blip.Parent=SoundService

    local baseVoice=config.voice or 1.5
    local alive,speaking,cleaned=true,false,false
    local speechId,selected=0,1
    local currentOptions,optionRows={},{}
    local renderConn,keyConn
    local startClock=os.clock()

    local function layout()
        local narrow=panel.AbsoluteSize.X<540
        local pw=narrow and 96 or 152
        portraitBox.Size=U(0,pw,1,-22)
        right.Position=P(pw+21,11)
        right.Size=U(1,-(pw+32),1,-22)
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
                    if spoken%2==1 and blip then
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
                row.btn.BackgroundTransparency=isSel and 0 or .85
                row.btn.BackgroundColor3=isSel and rgb(118,24,18) or rgb(38,14,12)
                row.label.TextColor3=isSel and rgb(255,146,126) or rgb(244,92,70)
            elseif opt.tone=="muted" then
                row.btn.BackgroundTransparency=isSel and .15 or 1
                row.btn.BackgroundColor3=rgb(40,34,26)
                row.label.TextColor3=isSel and Art.bone or rgb(186,174,152)
            else
                row.btn.BackgroundTransparency=isSel and .1 or 1
                row.btn.BackgroundColor3=rgb(44,37,28)
                row.label.TextColor3=isSel and rgb(255,244,206) or Art.bone
            end
            row.label.Text=(isSel and "▸ " or "  ").."["..i.."] "..opt.label
        end
    end

    local function activate(index)
        local opt=currentOptions[index]
        if not alive or not opt then return end
        if opt.onSelect then opt.onSelect(controls) end
    end

    function controls.setOptions(options)
        for _,row in optionRows do row.btn:Destroy() end
        table.clear(optionRows)
        currentOptions=options or {}
        selected=math.clamp(selected,1,math.max(1,#currentOptions))
        local count=math.max(1,#currentOptions)
        local rowH=math.min(27,math.floor(110/count))
        for i,opt in currentOptions do
            local btn=box(choicesFrame,P(0,(i-1)*(rowH+2)),U(1,0,0,rowH),rgb(40,34,26),"TextButton")
            btn.BackgroundTransparency=1
            btn.ZIndex=15
            local lbl=box(btn,P(4,0),U(1,-8,1,0),obsidian,"TextLabel")
            lbl.BackgroundTransparency=1
            lbl.Font=Enum.Font.Code
            lbl.TextScaled=true
            lbl.TextXAlignment=Enum.TextXAlignment.Left
            lbl.ZIndex=16
            Instance.new("UITextSizeConstraint",lbl).MaxTextSize=15
            btn.MouseEnter:Connect(function()
                if selected~=i then selected=i refreshOptions() end
            end)
            btn.Activated:Connect(function()
                selected=i
                refreshOptions()
                activate(i)
            end)
            optionRows[i]={btn=btn,label=lbl}
        end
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
                refreshOptions()
            end
        elseif code==Enum.KeyCode.Down or code==Enum.KeyCode.S then
            if #currentOptions>0 then
                selected=selected%#currentOptions+1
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

function UI.meeting(gui,person,kind,reward,capture,duplicate,hostile,decide)
    local sent=false
    local dialogControls
    local function choose(action)
        if sent then return end
        sent=true
        if dialogControls then dialogControls.close() end
        decide(action)
    end
    local strikeLabel=(capture and "Взять пешкой" or (hostile and "Напасть первым" or "Напасть")).."  [+"..reward.." мон.]"
    local initialOptions
    local function buildPeaceful(talking)
        local opts={
            {label=talking and "Принять подарок и уйти" or "Поговорить",tone="primary",onSelect=function(c)
                if talking then choose("talk") return end
                c.say(duplicate and "Вижу, это у тебя уже есть. Тогда держи предохранитель от ловушки." or person.reply)
                c.setOptions(buildPeaceful(true))
            end},
            {label=strikeLabel,tone="danger",onSelect=function() choose("strike") end},
            {label="Осмотреть",tone="muted",onSelect=function(c)
                c.say(person.inspect or "Выглядит подозрительно спокойно.")
            end},
            {label="Пройти мимо",tone="muted",onSelect=function() choose(nil) end},
        }
        return opts
    end
    if hostile then
        initialOptions={
            {label=strikeLabel,tone="danger",onSelect=function() choose("strike") end},
            {label="Осмотреть",tone="muted",onSelect=function(c)
                c.say(person.hostileInspect or "Красные клетки под ударом. После выпада отдыхает 2 хода.")
            end},
            {label="Отступить на доску",tone="muted",onSelect=function() choose(nil) end},
        }
    else
        initialOptions=buildPeaceful(false)
    end
    _,dialogControls=UI.dialogue(gui,{
        name=person.name,
        tag=hostile and "АГРЕССИВНЫЙ · ПОД УДАРОМ" or "МИРНЫЙ",
        hostile=hostile,
        piece={form=kind,enemy=true,aggressive=hostile},
        voice=(person.voice or 1.5)*(hostile and .72 or 1),
        text=hostile and (person.hostileLine or "На службе у Короля. Переговоров не будет.") or person.line,
        options=initialOptions,
        onCancel=function() choose(nil) end,
    })
end

function UI.choose(gui,offer,upgrades,selectUpgrade)
    local layer,paper=UI.sheet(gui,"Лавка механика",#offer*83+126)
    UI.note(paper,61,28,"Выбери один подарок")
    for i,index in offer do
        local item=upgrades[index]
        local y=91+(i-1)*83
        button(paper,P(16,y),P(320,41),item[2],function()
            if selectUpgrade(index) then layer:Destroy() end
        end)
        UI.note(paper,y+41,38,item[3])
    end
end

function UI.heaven(gui,close)
    local sky=box(gui,P(0,0),S(1,1),rgb(255,244,204))
    sky.Active=true
    shade(sky,rgb(159,205,228),white)
    for i=0,30 do
        local ray=centred(box(sky,S(.5,.4),U(.018,0,3,0),white))
        ray.Rotation=i*6
        ray.BackgroundTransparency=.8
    end
    circle(sky,S(.5,.4),200,bone)
    for i=1,14 do
        local tread=centred(box(sky,S(.5,.52+.034*i),S(.1+.003*i*i,.036),white))
        shade(tread,white,rgb(201,176,136))
    end
    printOn(sky,S(.1,.22),S(.8,.19),"Р А Й",ink,62,Enum.Font.GothamBold)
    printOn(sky,S(.08,.42),S(.84,.09),"7777 / 7777   •   Путь окончен",ink,24)
    button(sky,U(.5,-110,1,-64),P(220,48),"В мастерскую",function()
        sky:Destroy()
        close()
    end)
end
return UI
