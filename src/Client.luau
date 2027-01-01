local shared = game:GetService("ReplicatedStorage")
local Rules = require(shared:WaitForChild("Rules"))
local makePiece = require(shared:WaitForChild("Pieces"))
local profile = require(shared:WaitForChild("Session")).new()
local makeHub = require(shared:WaitForChild("Hub"))
local hub, touch, warned, dangerId
local input = game:GetService("UserInputService")
local run = game:GetService("RunService")
local player = game.Players.LocalPlayer
while not workspace.CurrentCamera do workspace:GetPropertyChangedSignal("CurrentCamera"):Wait() end
local camera = workspace.CurrentCamera
local Art=require(shared:WaitForChild("Art"))
local V, CF = Vector3.new, CFrame.new
local selected, red, gold, dark = Art.bone,Art.signal,Art.brass,Art.ink
local names = {"Пешка","Конь","Ладья","Слон"}
local hints = {"Шаг вперёд   •   Удар по диагонали", "Прыжок Г через препятствия",
    "По прямой до упора • До "..Rules.slideRange.." клеток", "По диагонали до "..Rules.slideRange.." клеток"}
local state, form, hero, moves, busy
local guards, marks, dots = {}, {}, {}
local function point(id)
    local x,y = Rules.xy(id)
    return V((x-4)*6,0,(1-y)*6)
end

local gui = Instance.new("ScreenGui")
gui.Name = "Movement"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
-- Keep the solo board free of Roblox's chat and player list overlays.
local starterGui = game:GetService("StarterGui")
starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false)
starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
Art.scenery(gui)
local UI=require(shared:WaitForChild("Console"))
local Encounters=require(shared:WaitForChild("Encounters"))(Rules)
local Journey=require(shared:WaitForChild("Journey"))(Rules,Encounters)
local draw=require(shared:WaitForChild("Board"))(point)
local route=UI.route(gui)
local rpc=shared:WaitForChild("Expedition")
local status=rpc:InvokeServer("status")
local console,hint,stage
local function progress()
    local room
    if profile.running then
        room=(stage.practice and "Тренировка" or stage.title).."  •  Жизнь "..stage.health.."/"..Journey.maxHealth
        if stage.perks and stage.perks.shield then room..="  •  Щит "..stage.perks.shield end
    end
    route(status.total,room,status.offline)
end
progress()
local function returnHome(result)
    if busy or not profile.running then return end
    local message=profile:finish(result,stage.steps)
    progress()
    if profile.quest=="ready" and result=="win" then message="Финиш! +10 монет   •   Забери награду у коня" end
    console.show(false)
    touch=nil
    for _,p in marks do p:Destroy() end
    table.clear(marks)
    for _,z in zones do z:Destroy() end
    table.clear(zones)
    local lighting=game:GetService("Lighting")
    lighting.FogStart,lighting.FogEnd=120,215
    hub.enter(message)
end


local function mark(size,color)
    local p = Instance.new("Part")
    p.Anchored, p.CanCollide, p.CanQuery, p.CastShadow = true,false,false,false
    p.Material, p.Color, p.Size = if color==red or color==selected then Enum.Material.Neon else Enum.Material.SmoothPlastic,color,size
    p.Parent = workspace
    return p
end
local function ring(id,color,width)
    local p = mark(V(.09,width,width),color)
    p.Shape = Enum.PartType.Cylinder
    p.CFrame = CF(point(id)+V(0,.08,0))*CFrame.Angles(0,0,math.pi/2)
    return p
end
for i=1,10 do
    local dot = mark(V(.33,.33,.33),gold)
    dot.Shape, dot.Transparency = Enum.PartType.Ball,1
    dots[i] = dot
end
local nearby,threats
local zones={}
local function refresh()
    for _,p in marks do p:Destroy() end
    table.clear(marks)
    threats=Encounters.threats(state,stage.travellers)
    for id,zone in zones do
        if not threats[id] then zone:Destroy() zones[id]=nil end
    end
    for id in threats do
        if zones[id] then continue end
        local zone=mark(V(5.78,.05,5.78),red)
        zone.Position=point(id)+V(0,.19,0)
        zone.Transparency=.58
        zones[id]=zone
        for side=0,3 do
            local edge=mark(V(5.72,.06,.15),red)
            edge.CFrame=zone.CFrame*CFrame.Angles(0,side*math.pi/2,0)*CF(0,.03,2.78)
            edge.Parent=zone
        end
    end
    moves = Rules.moves(state,form)
    for id,kind in moves do
        local attack = kind == "attack"
        local danger = Rules.at(state,id)=="!"
        if attack then continue end
        marks[id] = ring(id, danger and red or dark,2.35)
        if threats[id] then marks[id].Position+=V(0,.22,0) end
        if not danger then
            local pin=ring(id,selected,1.84)
            pin.Position+=V(0,.1,0)
            pin.Parent=marks[id]
            local center=ring(id,dark,1.02)
            center.Position+=V(0,.2,0)
            center.Parent=marks[id]
        end
        if Rules.at(state,id)=="!" then marks[id].Position+=V(0,.06,0) end
    end
    local text = hints[form]
    if form==3 and state.perks.brakes then text="По прямой • Выбери от 1 до "..Rules.slideRange.." клеток" end
    if not next(moves) then text = "Нет ходов • Смени фигуру или нажми сброс" end
    for id in moves do if Rules.at(state,id)=="!" then text ..= "   •   Крест — ловушка" break end end
    if stage.lock and stage.limit-math.ceil(state.pos/7)<=5 then
        text=stage.lock=="boss" and "Смотритель • Включи оба крайних рычага" or "Встань на рычаг, чтобы поднять мост"
    elseif math.ceil(state.pos/7)==stage.front+1 and stage.front%25==0 then
        text="Контрольная точка   •   "..text
    end
    local x,y=Rules.xy(state.pos)
    nearby=nil
    for _,npc in stage.travellers do
        local close=Encounters.near(state.pos,npc.pos)
        if close or npc.hostile then
            if close then nearby=nearby or npc end
            marks[npc.pos]=ring(npc.pos,npc.hostile and red or gold,4.6)
            local sign=Instance.new("BillboardGui",marks[npc.pos])
            sign.Size=UDim2.fromOffset(48,24)
            sign.StudsOffset=V(0,6,0)
            sign.AlwaysOnTop=true
            local label=Instance.new("TextLabel",sign)
            label.Size=UDim2.fromScale(1,1)
            label.BorderSizePixel=0
            label.BackgroundColor3=dark
            label.TextColor3=selected
            label.Font=Enum.Font.Code
            label.TextSize=17
            label.Text=input.TouchEnabled and "..." or "E ..."
            if npc.hostile then
                label.BackgroundColor3=Color3.fromRGB(117,18,12)
                label.Text=if npc.cooldown>0 then "Z "..npc.cooldown elseif close and not input.TouchEnabled then "E !" else "!"
            end
        end
    end
    if nearby then text="Нажми на чёрную фигуру   •   Беседа или атака" end
    for id in moves do
        if threats[id] then text="Красная клетка   •   Враг ударит после хода" break end
    end
    if threats[state.pos] then text="Под прицелом   •   Уйди на безопасную клетку" end
    if nearby and nearby.hostile then text="Враг рядом   •   Нажми на него, чтобы атаковать" end
    console.update(form,stage.steps,string.char(64+x)..(y-1),stage.unlock,stage.furthest,Journey.target)
    hint.Text = text
end

local function selectForm(index)
    if busy or not profile.running then return end
    if stage.furthest<stage.unlock[index] then
        hint.Text=if stage.unlock[index]>=Journey.target then "До врат Рая можно дойти пешкой"
            else names[index].."  •  Дойди до ряда "..stage.unlock[index]
        return
    end
    if hero then hero:Destroy() end
    form = index
    warned=nil
    hero = makePiece(form,false,Color3.fromHex(string.format("%06x",profile.skins[profile.skin].color)))
    hero:PivotTo(CF(point(state.pos)))
    refresh()
end
local walkers={}
local function sync(data)
    stage=data
    status.total=data.total
    state=Rules.new(data.rows,data.perks,data.offset,data.limit)
    state.pos=data.pos
    draw(state)
    progress()
    local nextGuards={}
    for _,npc in data.travellers do
        state.enemies[npc.pos]=true
        local entry=walkers[npc.origin]
        if not entry or data.result=="start" or data.result=="reset" then
            if entry then entry.model:Destroy() end
            entry={model=makePiece(npc.kind,true,nil,npc.hostile),id=npc.pos}
            entry.model:PivotTo(CF(point(npc.pos)))
            walkers[npc.origin]=entry
        elseif entry.id~=npc.pos then
            entry.from=entry.model:GetPivot().Position
            entry.start=os.clock()
            entry.id=npc.pos
        end
        nextGuards[npc.pos]=entry.model
    end
    for origin,entry in walkers do
        if nextGuards[entry.id]~=entry.model then
            entry.model:Destroy()
            walkers[origin]=nil
        end
    end
    guards=nextGuards
end
local function loadBoard(data)
    sync(data)
    touch=nil
    console.show(true)
    busy=false
    selectForm(1)
end
local function reset()
    if busy or not profile.running then return end
    busy=true
    local data=rpc:InvokeServer("reset")
    if data then loadBoard(data) else busy=false end
end
local function startRun()
    busy=true
    task.defer(function()
        local data=rpc:InvokeServer("start")
        if not data then busy=false hub.enter("Повтори запуск") return end
        profile:start()
        loadBoard(data)
    end)
end
console=UI.console(gui,names,selectForm,reset,function() returnHome("leave") end)
hint=console.hint
hub=makeHub(gui,profile,startRun)
hub.enter()

local sound = Instance.new("Sound")
sound.SoundId = "rbxasset://sounds/action_jump_land.mp3"
sound.Volume = .45
sound.Parent = game:GetService("SoundService")
local function path(a,b,t)
    local height = ({state.perks.coffee and 3.8 or 1.7,7.6,0,.45})[form]
    return a:Lerp(b,t)+V(0,4*t*(1-t)*height,0)
end
local function enemyAttack(id,target)
    local enemy=guards[id]
    if not enemy then return end
    local origin=point(id)
    local start=os.clock()
    local struck=false
    repeat
        run.RenderStepped:Wait()
        local t=math.min(1,(os.clock()-start)/.5)
        local swing=math.sin(t*math.pi)
        enemy:PivotTo(CF(origin:Lerp(target,swing*.88)+V(0,swing*2,0))*CFrame.Angles(-swing*.4,0,0))
        if t>=.5 and not struck then
            struck=true
            sound.PlaybackSpeed=.55
            sound:Play()
        end
        if t>.5 then
            local recoil=math.sin((t-.5)*math.pi*2)
            hero:PivotTo(CF(target+(target-origin).Unit*recoil*1.1)*CFrame.Angles(0,0,recoil*.42))
        end
    until t>=1
    enemy:PivotTo(CF(origin))
    hero:PivotTo(CF(target))
end
local function move(id)
    if busy or not profile.running or not moves[id] then return end
    if Rules.at(state,id)=="!" and (not warned or dangerId~=id or os.clock()>warned) then
        dangerId=id
        warned=os.clock()+4
        hint.Text="Смертельная ловушка! Нажми ещё раз для входа"
        return
    end
    warned=nil
    local a,b = point(state.pos),point(id)
    busy = true
    local data=rpc:InvokeServer("move",form,id)
    if not data then busy=false return end
    if form==2 then profile.jumped=true end
    local gain=data.coins-stage.coins
    profile.coins+=gain
    local duration = ({.32,.62,.22+(b-a).Magnitude/56,.36})[form]
    local start = os.clock()
    repeat
        run.RenderStepped:Wait()
        local t = math.min(1,(os.clock()-start)/duration)
        local u = if form == 3 then t*t else t*t*(3-2*t)
        local tilt = math.sin(t*math.pi)
        local p = path(a,b,u)
        hero:PivotTo(CF(p)*CFrame.Angles(-tilt*.18,form == 3 and tilt*.44 or 0,-tilt*(b-a).Unit.X*.26))
        if form == 4 then
            local spark = mark(V(.6,.11,.6),gold)
            spark.Position = p+V(0,.24,0)
            game:GetService("Debris"):AddItem(spark,.23)
        end
        if guards[id] then guards[id]:PivotTo(CF(b+V(0,-5*t^5,0))) end
    until t >= 1
    sound.PlaybackSpeed = ({1.35,.93,.7,1.75})[form]
    sound:Play()
    if data.attacker then
        hint.Text="Удар противника!"
        enemyAttack(data.attacker,b)
    end
    local result=data.result
    local previousRank=stage.furthest
    status.total=data.total
    if result=="offer" or result=="boss" then
        profile:milestone(stage.steps+1)
    end
    sync(data)
    refresh()
    if result=="offer" then
        local sending=false
        UI.choose(gui,data.offer,Journey.upgrades,function(index)
            if sending then return false end
            sending=true
            local nextRoom=rpc:InvokeServer("choose",index)
            if nextRoom then
                profile.coins+=nextRoom.coins-stage.coins
                sync(nextRoom)
                refresh()
                busy=false
                return true
            end
            sending=false
            return false
        end)
        return
    elseif result=="heaven" then
        console.show(false)
        UI.heaven(gui,function()
            busy=false
            returnHome("heaven")
        end)
        return
    elseif result=="death" then
        hint.Text=data.attacker and "Враг выбил тебя с доски" or "Ловушка! Возвращаемся на площадь"
        for i=1,20 do
            hero:PivotTo(CF(b+V(0,-i*i*.034,0))*CFrame.Angles(0,0,i*.16))
            task.wait(.025)
        end
        busy=false
        returnHome("death")
        return
    elseif result=="win" then
        hint.Text="Забег окончен  •  "..data.steps.." ходов  •  +10 монет"
        task.wait(1.1)
        busy=false
        returnHome("win")
        return
    elseif result=="hit" then hint.Text="Удар врага   •   Осталось жизней "..data.health
    elseif result=="blocked" then hint.Text="Предохранитель поглотил удар"
    elseif result=="boss" then hint.Text="Смотритель отступил   •   +10 монет"
    elseif result=="coin" then hint.Text="Монеты +"..gain.."   •   В кошельке "..profile.coins
    elseif result=="saved" then hint.Text="Предохранитель сгорел. Ты жив!"
    elseif result=="switch" and not stage.lock then hint.Text="Мост поднят   •   Вперёд"
    elseif Rules.at(state,id)=="F" and not state.perks.repair then hint.Text="После ухода плита разрушится"
    end
    local opened={}
    for i,rank in data.unlock do
        if previousRank<rank and data.furthest>=rank then
            table.insert(opened,names[i].." ["..i.."]")
        end
    end
    if #opened>0 then
        hint.Text="Новые фигуры   •   "..table.concat(opened,", ").."   •   "..hint.Text
    end
    busy = false
end

-- InputObject.Position excludes the top bar, viewport coordinates include it.
local function touchPosition(key)
    local inset = game:GetService("GuiService"):GetGuiInset()
    return Vector2.new(key.Position.X,key.Position.Y) + inset
end
local function pick(pos)
    for _,npc in stage.travellers do
        if Encounters.near(state.pos,npc.pos) then
            for _,height in {2.5,6} do
                local screen=camera:WorldToViewportPoint(point(npc.pos)+V(0,height,0))
                if (Vector2.new(screen.X,screen.Y)-pos).Magnitude<21 then return npc.pos end
            end
        end
    end
    local ray = camera:ViewportPointToRay(pos.X,pos.Y)
    if ray.Direction.Y >= 0 then return end
    local p = ray.Origin-ray.Direction*(ray.Origin.Y/ray.Direction.Y)
    local x,y = math.round(p.X/6)+4,1-math.round(p.Z/6)
    local id=Rules.id(x,y)
    if Rules.floor(x,y,state) and (moves[id] or state.enemies[id]) then return id end
end
local function meet(npc)
    if busy then return end
    local id=npc.pos
    if not Encounters.near(state.pos,id) then
        hint.Text="Подойди на соседнюю клетку"
        return
    end
    busy=true
    warned=nil
    console.show(false)
    local person=Encounters.cast[npc.kind]
    local capture=moves[id]=="attack"
    UI.meeting(gui,person,npc.kind,state.perks.bounty and 6 or 3,capture,state.perks[person.gift],npc.hostile,function(action)
        console.show(true)
        if not action then busy=false return end
        if capture and action=="strike" then busy=false move(id) return end
        local data=rpc:InvokeServer(action,id)
        if not data then busy=false hint.Text="Повтори действие" return end
        local gain=data.coins-stage.coins
        profile.coins+=gain
        local model=guards[id]
        local origin=point(state.pos)
        local delta=point(id)-origin
        local start=os.clock()
        repeat
            run.RenderStepped:Wait()
            local t=math.min(1,(os.clock()-start)/.38)
            local arc=math.sin(t*math.pi)
            if action=="strike" then
                hero:PivotTo(CF(origin+delta*(.48*arc)))
                model:PivotTo(CF(point(id)+delta*t*t+V(0,arc*2-t*t*6,0))*CFrame.Angles(t*4,0,0))
            else
                model:PivotTo(CF(point(id)+V(0,-6*t^4,0))*CFrame.Angles(arc*.6,0,0))
            end
        until t>=1
        hero:PivotTo(CF(origin))
        sync(data)
        refresh()
        hint.Text=if gain>0 then "Добыча   •   +"..gain.." монет"
            elseif data.result=="shield" then "Получен предохранитель" else person.reply
        busy=false
    end)
end
local keys = {Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four}
local function click(pos)
    if busy then return end
    if not profile.running then hub.click(camera,pos) return end
    local id=pick(pos)
    for _,npc in stage.travellers do
        if npc.pos==id then meet(npc) return end
    end
    move(id)
end
input.InputBegan:Connect(function(key,processed)
    if processed or busy then return end
    local index = table.find(keys,key.KeyCode)
    if index and profile.running then selectForm(index)
    elseif key.KeyCode==Enum.KeyCode.E and profile.running and nearby then meet(nearby)
    elseif key.KeyCode == Enum.KeyCode.R and profile.running then reset()
    elseif key.UserInputType == Enum.UserInputType.MouseButton1 then click(input:GetMouseLocation())
    elseif key.UserInputType == Enum.UserInputType.Touch and not touch then touch = key end
end)
input.InputEnded:Connect(function(key)
    if key == touch then
        touch = nil
        click(touchPosition(key))
    end
end)

run:BindToRenderStep("Odyssey",Enum.RenderPriority.Camera.Value+1,function(dt)
    camera = workspace.CurrentCamera or camera
    local size = camera.ViewportSize
    if size.X < 2 or size.Y < 2 then return end
    camera.CameraType = Enum.CameraType.Scriptable
    camera.FieldOfView = 34
    if not profile.running then hub.update(camera,dt) return end
    for _,entry in walkers do
        if entry.start then
            local t=math.min(1,(os.clock()-entry.start)/.26)
            entry.model:PivotTo(CF(entry.from:Lerp(point(entry.id),t)+V(0,math.sin(t*math.pi)*1.25,0)))
            if t>=1 then entry.start=nil end
        end
    end
    if warned and os.clock()>warned then warned=nil refresh() end
    local available = math.max(100,size.Y-172)
    local distance = math.max(43*size.Y/size.X,24*size.Y/available+4)/math.tan(math.rad(17))
    local focus = hero:GetPivot().Position*V(.14,0,1)+V(3,0,-3)
    local lighting=game:GetService("Lighting")
    lighting.FogStart,lighting.FogEnd=distance+18,distance+58
    local base = CFrame.lookAt(focus+Art.cameraOffset*distance,focus)
    camera.CFrame = base*CF(0,-distance*math.tan(math.rad(17))*64/size.Y,0)
    camera.Focus = CF(focus)
    local hover
    if not busy and (touch or input.MouseEnabled) then
        hover = pick(touch and touchPosition(touch) or input:GetMouseLocation())
        if not moves[hover] or state.enemies[hover] then hover=nil end
    end
    for id,p in marks do p.Transparency = if id == hover then 0 else .19 end
    for i,dot in dots do
        dot.Transparency = hover and 0 or 1
        if hover then dot.Position = path(point(state.pos),point(hover),i/11)+V(0,.36,0) end
    end
end)
print("Pawn Odyssey ready")
