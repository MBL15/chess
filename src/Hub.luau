local shared = game:GetService("ReplicatedStorage")
local Motion = require(shared:WaitForChild("SkinMotion"))
local makePiece = require(shared:WaitForChild("Pieces"))
local build = require(shared:WaitForChild("Plaza"))
local input = game:GetService("UserInputService")
local V,CF = Vector3.new,CFrame.new
local origin = V(180,0,0)
local Art=require(shared:WaitForChild("Art"))
local UI=require(shared:WaitForChild("Console"))
local stations = {
    {title="Играть",pos=V(0,10,-10),stop=V(0,0,-9)},
    {title="Лавка",pos=V(-13,9,-3),stop=V(-13,0,2),npc=4,base=V(-12,0,-3)},
    {title="Задание",pos=V(12,8.5,-3),stop=V(12,0,1),npc=2,base=V(12,0,-3)},
    {title="Рекорды",pos=V(10,1,14),stop=V(8,0,8),npc=3,base=V(8.7,3.2,12)},
}
local function color(item)
    return Color3.fromHex(string.format("%06x",item.color))
end

return function(gui,profile,startRun)
    local _,clock,setRecord = build(origin)
    local root = Instance.new("Frame")
    root.BackgroundTransparency = 1
    root.Size = UDim2.fromScale(1,1)
    root.Parent = gui
    local wallet,tip,strip=UI.lobby(root)
    local avatar,location,dest,pending,dialog,flashUntil
    local fromMenu=false
    local function equip()
        wallet.Text = tostring(profile.coins)
        if avatar then avatar:Destroy() end
        avatar = makePiece(1,false,nil,nil,profile.skins[profile.skin])
    end
    local function close()
        if dialog then dialog:Destroy() dialog=nil end
        wallet.Parent.Visible=true
        strip.Visible=true
        for _,s in stations do s.button.Visible=true end
    end
    local function show(index)
        close()
        if index==1 then
            root.Visible=false
            avatar:Destroy()
            avatar=nil
            startRun()
            return
        end
        strip.Visible=false
        for _,s in stations do s.button.Visible=false end
        local backText=fromMenu and "К меню" or "На площадь"
        if index==3 then
            local messages={
                new="Я с этой пружиной уже влетел в часы. Прыгни конём и дойди до механика за один забег. Дам 15 монет.",
                active="Задание принято! Сделай ход конём и дойди до механика. Награда — 15 монет.",
                ready="Ну как, в сторону не тянет? Вот твои 15 монет.",
                done="Теперь моя очередь. Только отойди на пару клеток.",
            }
            local inspectLine="На последнем витке пружины застряла щепка с циферблата."
            local function knightOptions()
                local opts={}
                if profile.quest=="new" then
                    table.insert(opts,{label="Испытать пружину",tone="primary",onSelect=function(c)
                        profile:talk()
                        equip()
                        c.setTag("ЗАДАНИЕ")
                        c.say(messages[profile.quest])
                        c.setOptions(knightOptions())
                    end})
                elseif profile.quest=="ready" then
                    table.insert(opts,{label="Получить 15 монет",tone="primary",onSelect=function(c)
                        profile:talk()
                        equip()
                        c.setTag("ГОТОВО")
                        c.say(messages[profile.quest])
                        c.setOptions(knightOptions())
                    end})
                end
                table.insert(opts,{label="Осмотреть",tone="muted",onSelect=function(c)
                    c.say(inspectLine)
                end})
                table.insert(opts,{label=backText,tone="muted",onSelect=close})
                return opts
            end
            dialog=UI.dialogue(root,{
                name="Конь на пружине",
                tag=profile.quest=="ready" and "НАГРАДА +15" or (profile.quest=="done" and "ГОТОВО" or "ЗАДАНИЕ"),
                hostile=false,
                piece={form=2,enemy=false},
                voice=1.65,
                text=messages[profile.quest],
                options=knightOptions(),
                onCancel=close,
            })
            return
        end
        if index==2 then
            wallet.Parent.Visible=false
            dialog=UI.shop(root,profile,color,function(i)
                if profile:equip(i) then equip() end
            end,close,backText)
            return
        end
        local paper
        dialog,paper=UI.sheet(root,"Журнал Ладьи",296,close,backText)
        UI.note(paper,62,33,"За эту смену")
        UI.stat(paper,1,"Пройдено рубежей",profile.wins)
        UI.stat(paper,2,"Поражений",profile.deaths)
        UI.stat(paper,3,"Лучший результат в ходах",profile.best or "—")
    end
    local function go(i)
        if dialog or not root.Visible then return end
        dest,pending=stations[i].stop,i
    end
    for i,s in stations do
        s.button,s.caption=UI.sign(root,s.title,i,function() go(i) end)
        if s.npc then
            s.figure=makePiece(s.npc)
            s.figure:PivotTo(CF(origin+s.base))
        end
    end
    local hub={}
    local aim=V(2,3,2)
    function hub.enter(message,total)
        fromMenu=false
        if total then setRecord(total) end
        root.Visible=true
        close()
        location,dest,pending=V(0,0,6),nil,nil
        flashUntil=os.clock()+(message and 4 or 0)
        tip.Text=message or "Королевская площадь"
        equip()
    end
    function hub.click(camera,pos)
        if dialog or not root.Visible then return end
        local ray=camera:ViewportPointToRay(pos.X,pos.Y)
        if ray.Direction.Y>=0 then return end
        local p=ray.Origin-ray.Direction*(ray.Origin.Y/ray.Direction.Y)-origin
        for i,s in stations do
            local q=s.base or V(0,0,-12)
            if math.abs(p.X-q.X)<4.5 and p.Z>=q.Z-10 and p.Z<q.Z+2 then go(i) return end
        end
        if math.abs(p.X)<=19 and math.abs(p.Z)<=17 then
            dest,pending=V(math.clamp(p.X,-15,15),0,math.clamp(p.Z,0,9)),nil
        end
    end
    function hub.update(camera,dt)
        local size=camera.ViewportSize
        local distance=math.max(33*size.Y/size.X,22*size.Y/math.max(120,size.Y-90))/math.tan(math.rad(17))
        local target=if pending then stations[pending].stop*.44+V(0,3,0) else V(2,3,2)
        aim=aim:Lerp(target,1-math.exp(-5*dt))
        local focus=origin+aim
        local lighting=game:GetService("Lighting")
        lighting.FogStart,lighting.FogEnd=distance+14,distance+72
        camera.CFrame=CFrame.lookAt(focus+Art.cameraOffset*distance,focus)
        camera.Focus=CF(focus)
        local now=os.clock()
        local springHeight=clock(now)

        for i,s in stations do

            if i==3 then
                local ready=profile.quest=="ready"
                s.caption.Text=ready and "Награда +15" or s.title
                local targetColor=ready and Color3.fromRGB(168,118,34) or Color3.fromRGB(16,22,20)
                if s.button:GetAttribute("BaseColor")~=targetColor then
                    s.button:SetAttribute("BaseColor",targetColor)
                    s.button.BackgroundColor3=targetColor
                    local inlay=s.button:FindFirstChild("Inlay")
                    local rim=inlay and inlay:FindFirstChildOfClass("UIStroke")
                    if rim then rim.Color=ready and Color3.fromRGB(250,234,198) or Color3.fromRGB(142,105,58) end
                end
                s.figure:PivotTo(CF(origin+s.base+V(0,springHeight,0)))
            end
        end
        for _,i in {2,4} do
            local s=stations[i]
            s.figure:PivotTo(CF(origin+s.base)*CFrame.Angles(0,.4+.18*math.sin(now+i),0))
        end
        if now>=flashUntil then
            tip.Text=if profile.quest=="ready" then "Конь ждёт тебя с наградой"
                elseif profile.quest=="active" then "Прыгни конём и дойди до механика"
                else "Нажми на часы, чтобы начать"
        end
        local function axis(a,b)
            return (input:IsKeyDown(a) and 1 or 0)-(input:IsKeyDown(b) and 1 or 0)
        end
        local k=Enum.KeyCode
        local right,back=axis(k.D,k.A),axis(k.S,k.W)
        local walk=V(right+back,0,back-right)
        local moving=false
        if not dialog and not input:GetFocusedTextBox() and walk.Magnitude>0 then
            dest,pending=nil,nil
            local nextPos=location+walk.Unit*dt*18
            location=V(math.clamp(nextPos.X,-15,15),0,math.clamp(nextPos.Z,-9,9))
            moving=true
        elseif dest then
            local delta=dest-location
            if delta.Magnitude<=dt*27 then
                location,dest=dest,nil
                local choice=pending
                pending=nil
                if choice then show(choice) end
            else
                moving=true
                location+=delta.Unit*dt*27
            end
        end
        if avatar and not dialog and not dest then
            for i,s in stations do
                if (location-s.stop).Magnitude<2.6 then
                    tip.Text="E   •   "..s.title
                    if input:IsKeyDown(k.E) then go(i) end
                end
            end
        end
        if avatar then
            local gait=moving and Motion.walk(profile.skins[profile.skin].style,now) or CF()
            avatar:PivotTo(CF(origin+location+V(0,.19,0))*gait)
        end
    end
    -- Only expose the existing local navigation. Economy and expedition stay untouched.
    function hub.open(i)
        fromMenu=i~=1
        show(i)
    end
    function hub.visible(on)
        root.Visible=on
        if not on then fromMenu=false end
    end
    function hub.inDialog() return dialog~=nil end
    return hub
end
