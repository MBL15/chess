local shared = game:GetService("ReplicatedStorage")
local makePiece = require(shared:WaitForChild("Pieces"))
local build = require(shared:WaitForChild("Plaza"))
local input = game:GetService("UserInputService")
local V,CF = Vector3.new,CFrame.new
local origin = V(180,0,0)
local Art=require(shared:WaitForChild("Art"))
local UI=require(shared:WaitForChild("Console"))
local stations = {
    {title="В забег",pos=V(0,10,-10),stop=V(0,0,-9)},
    {title="Лавка",pos=V(-13,9,-3),stop=V(-13,0,2),npc=4,base=V(-12,0,-3)},
    {title="Задание",pos=V(12,7,-3),stop=V(12,0,1),npc=2,base=V(12,0,-3)},
    {title="Рекорды",pos=V(10,1,14),stop=V(8,0,8),npc=3,base=V(8.7,3.2,12)},
}
local function color(item)
    return Color3.fromHex(string.format("%06x",item.color))
end

return function(gui,profile,startRun)
    local _,clock = build(origin)
    local root = Instance.new("Frame")
    root.BackgroundTransparency = 1
    root.Size = UDim2.fromScale(1,1)
    root.Parent = gui
    local wallet,tip,strip=UI.lobby(root)
    local avatar,location,dest,pending,dialog,flashUntil
    local function equip()
        wallet.Text = string.format("%04d",profile.coins)
        if avatar then avatar:Destroy() end
        avatar = makePiece(1,false,color(profile.skins[profile.skin]))
    end
    local function close()
        if dialog then dialog:Destroy() dialog=nil end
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
        if index==3 then
            local messages={
                new="Я высоты боюсь. Прыгни конём и дойди до механика за один забег. Вернёшься — дам 15 монет!",
                active="Задание принято! Сделай ход конём и дойди до механика. Награда — 15 монет.",
                ready="Ты долетел! Я почти не зажмурился. Забирай свои 15 монет.",
                done="Спасибо за испытание пружины! Я пока потренируюсь на ковре.",
            }
            local inspectLine="Пружина скрипит, коленки дрожат. Боится высоты, но всё равно упорно ходит буквой Г."
            local function knightOptions()
                local opts={}
                if profile.quest=="new" then
                    table.insert(opts,{label="Принять задание",tone="primary",onSelect=function(c)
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
                table.insert(opts,{label="На площадь",tone="muted",onSelect=close})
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
        local shop=index==2
        local title=({"","Лавка Слона","","Ладья-инспектор"})[index]
        local paper
        dialog,paper=UI.sheet(root,title,shop and 389 or 296,close)
        if shop then
            UI.note(paper,61,28,"Цвет всех фигур   •   "..profile.coins.." монет")
            for i,item in profile.skins do
                local owned=profile.owned[i]
                local text=if profile.skin==i then "Надето" elseif owned then "Надеть"
                    elseif profile.coins<item.price then "Нужно "..item.price.." монет" else "Купить за "..item.price
                local canEquip=profile.skin~=i and (owned or profile.coins>=item.price)
                UI.swatch(paper,i,color(item),item.name,text,canEquip and function()
                    if profile:equip(i) then equip() show(index) end
                end or nil)
            end
        else
            UI.note(paper,62,33,"ЖУРНАЛ  /  ТЕКУЩАЯ СМЕНА")
            UI.note(paper,99,30,("Рубежей ............ %03d"):format(profile.wins))
            UI.note(paper,133,30,("Смертей ............ %03d"):format(profile.deaths))
            UI.note(paper,167,30,"Рекорд в ходах ..... "..(profile.best and string.format("%03d",profile.best) or "---"))
        end
    end
    local function go(i)
        if dialog or not root.Visible then return end
        dest,pending=stations[i].stop,i
    end
    for i,s in stations do
        s.button,s.caption=UI.sign(root,s.title,i==1,function() go(i) end)
        if s.npc then
            s.figure=makePiece(s.npc)
            s.figure:PivotTo(CF(origin+s.base))
        end
    end
    local hub={}
    function hub.enter(message)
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
        local focus=origin+V(2,3,2)
        camera.CFrame=CFrame.lookAt(focus+Art.cameraOffset*distance,focus)
        camera.Focus=CF(focus)
        local now=os.clock()
        clock(now)
        local width=math.clamp(size.X*.21,70,118)
        for i,s in stations do
            local pt=camera:WorldToScreenPoint(origin+s.pos)
            s.button.Size=UDim2.fromOffset(width,40)
            s.button.Position=UDim2.fromOffset(pt.X,pt.Y)
            if i==3 then
                s.caption.Text=profile.quest=="ready" and "+15 монет" or s.title
                s.figure:PivotTo(CF(origin+s.base+V(0,.45*math.abs(math.sin(3*now)),0)))
            end
        end
        if now>=flashUntil then tip.Text="Выбери вывеску   •   Механик каждые 50 рядов" end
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
            local hop=moving and .82*math.abs(math.sin(now*12)) or 0
            avatar:PivotTo(CF(origin+location+V(0,.19+hop,0))*CFrame.Angles(0,0,hop*.18))
        end
    end
    return hub
end
