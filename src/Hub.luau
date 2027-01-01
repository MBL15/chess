local shared = game:GetService("ReplicatedStorage")
local makePiece = require(shared:WaitForChild("Pieces"))
local build = require(shared:WaitForChild("Plaza"))
local input = game:GetService("UserInputService")
local V,CF = Vector3.new,CFrame.new
local origin = V(180,0,0)
local Art=require(shared:WaitForChild("Art"))
local navy,gold,mint = Art.ink,Art.brass,Art.bone
local stations = {
    {title="В забег",pos=V(0,1,-9),stop=V(0,0,-9)},
    {title="Лавка",pos=V(-13,9,-3),stop=V(-13,0,2),npc=4,base=V(-12,0,-3)},
    {title="Задание",pos=V(12,7,-3),stop=V(12,0,1),npc=2,base=V(12,0,-3)},
    {title="Рекорды",pos=V(9,8,12),stop=V(8,0,8),npc=3,base=V(8.7,3.2,12)},
}
local function color(item)
    return Color3.fromHex(string.format("%06x",item.color))
end

return function(gui,panel,profile,startRun)
    local _,clock = build(origin)
    local root = Instance.new("Frame")
    root.BackgroundTransparency = 1
    root.Size = UDim2.fromScale(1,1)
    root.Parent = gui
    local function label(parent,text,x,y,w,h,tint,fn)
        local b = panel(parent,UDim2.fromOffset(w,h),UDim2.fromOffset(x,y),fn~=nil)
        b.Text = text
        b.TextWrapped = true
        if tint then b.BackgroundColor3,b.TextColor3=tint,navy end
        if fn then b.Activated:Connect(fn) end
        return b
    end
    local wallet = label(root,"",0,6,142,34,gold)
    wallet.AnchorPoint = Vector2.new(.5,0)
    wallet.Position = UDim2.new(.5,0,0,6)
    local tip = label(root,"",0,0,458,41)
    tip.AnchorPoint = Vector2.new(.5,1)
    tip.Position = UDim2.new(.5,0,1,-10)
    local avatar,location,dest,pending,dialog,flashUntil
    local function equip()
        wallet.Text = profile.coins.." монет"
        if avatar then avatar:Destroy() end
        avatar = makePiece(1,false,color(profile.skins[profile.skin]))
    end
    local function close()
        if dialog then dialog:Destroy() dialog=nil end
        tip.Visible=true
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
        tip.Visible=false
        for _,s in stations do s.button.Visible=false end
        local shop=index==2
        local height=shop and 330 or 216
        dialog=label(root,"",0,0,356,height)
        dialog.AnchorPoint=Vector2.new(.5,.5)
        dialog.Position=UDim2.fromScale(.5,.5)
        local scale=Instance.new("UIScale",dialog)
        scale.Scale=math.min(1,(root.AbsoluteSize.X-12)/356,(root.AbsoluteSize.Y-12)/height)
        local title=({"","Лавка Слона","Конь на пружине","Ладья-инспектор"})[index]
        label(dialog,title,12,10,332,32).TextColor3=gold
        label(dialog,"На площадь",14,height-57,328,44,mint,close)
        if shop then
            label(dialog,"Цвет всех фигур   •   "..profile.coins.." монет",14,44,328,26)
            for i,item in profile.skins do
                local owned=profile.owned[i]
                local text=if profile.skin==i then "Надето" elseif owned then "Надеть"
                    elseif profile.coins<item.price then "Нужно "..item.price.." монет" else "Купить за "..item.price
                label(dialog,item.name.."   ·   "..text,14,76+(i-1)*47,328,41,color(item),function()
                    if profile:equip(i) then equip() show(index) end
                end)
            end
        elseif index==3 then
            local message=({
                new="Я высоты боюсь. Прыгни конём и дойди до финиша за один забег. Вернёшься — дам 15 монет!",
                active="Задание принято! Сделай ход конём и заверши забег. Награда — 15 монет.",
                ready="Ты долетел! Я почти не зажмурился. Забирай свои 15 монет.",
                done="Спасибо за испытание пружины! Я пока потренируюсь на ковре.",
            })[profile.quest]
            label(dialog,message,19,45,318,76)
            if profile.quest=="new" or profile.quest=="ready" then
                label(dialog,profile.quest=="new" and "Принять" or "Получить 15 монет",14,120,328,34,gold,function()
                    profile:talk()
                    equip()
                    show(index)
                end)
            end
        else
            label(dialog,("За этот сеанс\nПобеды   %d     •     Смерти   %d\nЛучший результат в ходах   %s"):format(profile.wins,profile.deaths,profile.best or "—"),12,45,332,104)
        end
    end
    local function go(i)
        if dialog or not root.Visible then return end
        dest,pending=stations[i].stop,i
    end
    for i,s in stations do
        s.button=label(root,s.title,0,0,104,37,i==1 and mint or nil,function() go(i) end)
        s.button.AnchorPoint=Vector2.new(.5,.5)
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
        local distance=15+math.max(24*size.Y/size.X,20*size.Y/math.max(120,size.Y-90))/math.tan(math.rad(17))
        local focus=origin+V(0,3,-1)
        camera.CFrame=CFrame.lookAt(focus+V(0,.61,.792)*distance,focus)
        camera.Focus=CF(focus)
        local now=os.clock()
        clock(now)
        local width=math.clamp(size.X*.22,67,108)
        for i,s in stations do
            local pt=camera:WorldToScreenPoint(origin+s.pos)
            s.button.Size=UDim2.fromOffset(width,36)
            s.button.Position=UDim2.fromOffset(pt.X,pt.Y)
            if i==3 then
                s.button.Text=profile.quest=="ready" and "+15 монет" or s.title
                s.figure:PivotTo(CF(origin+s.base+V(0,.45*math.abs(math.sin(3*now)),0)))
            end
        end
        tip.Size=UDim2.fromOffset(math.min(460,size.X-18),40)
        if now>=flashUntil then tip.Text="Выбери место на площади   •   Финиш даёт 10 монет" end
        local function axis(a,b)
            return (input:IsKeyDown(a) and 1 or 0)-(input:IsKeyDown(b) and 1 or 0)
        end
        local k=Enum.KeyCode
        local walk=V(axis(k.D,k.A),0,axis(k.S,k.W))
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
