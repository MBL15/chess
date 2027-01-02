local shared = game:GetService("ReplicatedStorage")
local Rules = require(shared:WaitForChild("Rules"))
local Motion = require(shared:WaitForChild("SkinMotion"))
local makePiece = require(shared:WaitForChild("Pieces"))
local profile = require(shared:WaitForChild("Session")).new()
local makeHub = require(shared:WaitForChild("Hub"))
local hub, touch, warned, dangerId
local input = game:GetService("UserInputService")
local run = game:GetService("RunService")
local music = require(shared:WaitForChild("RunMusic"))()
local player = game.Players.LocalPlayer
while not workspace.CurrentCamera do workspace:GetPropertyChangedSignal("CurrentCamera"):Wait() end
local camera = workspace.CurrentCamera
local Art=require(shared:WaitForChild("Art"))
local V, CF = Vector3.new, CFrame.new
local selected, red, gold, dark = Art.bone,Art.signal,Art.brass,Art.ink
local names = {"Пешка","Конь","Ладья","Слон"}
local captureNames = {"Взять пешкой","Взять конём","Взять ладьёй","Взять слоном"}
local hints = {"Ходи вперёд • Бей по диагонали", "Прыгай буквой Г • Бей в точке посадки",
    "По прямой до "..Rules.slideRange.." клеток • Бей первую фигуру", "По диагонали до "..Rules.slideRange.." клеток • Бей первую фигуру"}
local state, form, hero, moves, busy
local guards, marks, dots = {}, {}, {}
local function point(id)
    local x,y = Rules.xy(id)
    return V((x-4)*6,0,(1-y)*6)
end

local gui = Instance.new("ScreenGui")
gui.Name = "Movement"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")
-- Keep the solo board free of Roblox's chat and player list overlays.
local starterGui = game:GetService("StarterGui")
starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false)
starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
Art.scenery()
local UI=require(shared:WaitForChild("Console"))
local Encounters=require(shared:WaitForChild("Encounters"))(Rules)
local Relics=require(shared:WaitForChild("Relics"))
local drawDrops,animateDrops=require(shared:WaitForChild("RelicModels")).board(point)
local Progression=require(shared:WaitForChild("Progression"))
local Journey=require(shared:WaitForChild("Journey"))(Rules,Encounters,Relics,Progression)
local draw,chargeWatchman=require(shared:WaitForChild("Board"))(point)
local route=UI.route(gui)
local rpc=shared:WaitForChild("Expedition")
local status=rpc:InvokeServer("status")
local console,hint,stage
local function attackCost() return Progression.cost(stage) end
local cover
local shakeUntil,lastBiomeId,lastBossBridge=0,nil,nil
local function biomeColor(bId)
    if bId=="shifting" then return Color3.fromRGB(232,174,82)
    elseif bId=="lightOnly" then return Color3.fromRGB(176,132,244)
    elseif bId=="molten" then return Color3.fromRGB(246,128,62)
    elseif bId=="overdrive" then return Color3.fromRGB(100,233,193)
    else return gold end
end
local function progress()
    local room,hp,maxHp,sh,bId,bossOn
    if profile.running then
        hp,maxHp=stage.health,Journey.maxHealth
        sh=stage.perks and stage.perks.shield or 0
        bId=stage.biome and stage.biome.id or nil
        bossOn=stage.boss and stage.boss.active or false
        if bossOn then
            room="Смотритель • "..(stage.boss.total-stage.boss.left).."/"..stage.boss.total
        else
            room=stage.practice and "Тренировка" or stage.title
        end
    end
    route(status.total,room,status.offline,hp,maxHp,sh,bId,bossOn)
    if cover then cover.refresh(status.total,status.offline) end
end
progress()
local zones,chaosMarks={},{}
local tweenService=game:GetService("TweenService")
local debris=game:GetService("Debris")
local function clearChaosMarks()
    for _,m in chaosMarks do m:Destroy() end
    table.clear(chaosMarks)
end
local function returnHome(result)
    if busy or not profile.running then return end
    local message=profile:finish(result,stage.steps)
    music.stop()
    progress()
    if profile.quest=="ready" and result=="win" then message="Финиш! +10 монет   •   Забери награду у коня" end
    console.show(false)
    drawDrops({})
    touch=nil
    for _,p in marks do p:Destroy() end
    table.clear(marks)
    for _,z in zones do z:Destroy() end
    table.clear(zones)
    clearChaosMarks()
    local lighting=game:GetService("Lighting")
    lighting.FogStart,lighting.FogEnd=120,215
    hub.enter(message,status.total)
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
local function refresh()
    console.level(stage.progress,Progression.costs[stage.progress.level])
    for _,p in marks do p:Destroy() end
    table.clear(marks)
    clearChaosMarks()
    threats=Encounters.threats(state,stage.travellers)
    if stage.boss and stage.boss.active and stage.boss.pos then
        local bx,by=Rules.xy(stage.boss.pos)
        local y1=math.max(state.offset+1,stage.boss.start-2)
        local y2=math.min(state.limit,stage.boss.gate+1)
        for _,dir in {{1,0},{-1,0},{0,1},{0,-1}} do
            for step=1,Journey.bossRange do
                local fx,fy=bx+dir[1]*step,by+dir[2]*step
                if fy<y1 or fy>y2 or not Rules.floor(fx,fy,state) then break end
                local cid=Rules.id(fx,fy)
                if not Rules.isHazard(Rules.at(state,cid)) then threats[cid]=threats[cid] or "boss" end
            end
        end
    end
    for id,zone in zones do
        if not threats[id] then zone:Destroy() zones[id]=nil end
    end
    for id in threats do
        if zones[id] then continue end
        local zone=mark(V(5.78,.05,5.78),red)
        zone.Position=point(id)+V(0,.19,0)
        zone.Transparency=.72
        zones[id]=zone
        for side=0,3 do
            local edge=mark(V(5.72,.06,.16),red)
            edge.Transparency=.18
            edge.CFrame=zone.CFrame*CFrame.Angles(0,side*math.pi/2,0)*CF(0,.03,2.78)
            edge.Parent=zone
        end
    end
    moves = Rules.moves(state,form)
    local hasBreak,hasTimed=false,false
    for id,kind in moves do
        local attack = kind == "attack"
        local breaking = kind == "break"
        local tile = Rules.at(state,id)
        local danger = Rules.isHazard(tile)
        if tile=="P" or tile=="p" then hasTimed=true end
        if attack then continue end
        if breaking then
            hasBreak=true
            marks[id]=ring(id,gold,4.6)
            marks[id].Position+=V(0,.12,0)
            local inner=ring(id,dark,3.6)
            inner.Position+=V(0,.16,0)
            inner.Parent=marks[id]
            continue
        end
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
        if danger then marks[id].Position+=V(0,.06,0) end
    end
    local text = hints[form]
    if form>=3 then
        local range=Rules.range(state)
        text=(form==3 and "По прямой" or "По диагонали").." до "..range.." клеток • Бей первую фигуру"
        if form==3 and state.perks.brakes then text="По прямой • Выбери от 1 до "..range.." клеток" end
    end
    if not next(moves) then text = "Смени фигуру или начни заново" end
    if hasBreak then text = "Преграда — ударь фигурой, чтобы сломать" end
    for id in moves do if Rules.isHazard(Rules.at(state,id)) then text ..= "   •   Ловушка" break end end
    if hasTimed and not (stage.boss and stage.boss.active) then text = "Цикличная ловушка — бьёт через ход" end
    if stage.lock and stage.limit-math.ceil(state.pos/7)<=5 then
        text=stage.lock=="boss" and "Включи оба крайних рычага" or "Встань на рычаг, чтобы поднять мост"
    elseif math.ceil(state.pos/7)==stage.front+1 and stage.front%25==0 then
        text="Контрольная точка   •   "..text
    end
    local x,y=Rules.xy(state.pos)
    nearby=nil
    local anyCapture=false
    for _,npc in stage.travellers do
        local close=Encounters.near(state.pos,npc.pos)
        local canCapture=moves[npc.pos]=="attack" and stage.stamina>=attackCost()
        if canCapture then anyCapture=true end
        if close or npc.hostile or canCapture then
            if close then nearby=nearby or npc end
            marks[npc.pos]=ring(npc.pos,(npc.hostile or canCapture) and red or gold,4.6)
            local sign=Instance.new("BillboardGui",marks[npc.pos])
            sign.Size=UDim2.fromOffset(58,26)
            sign.StudsOffset=V(0,6,0)
            sign.AlwaysOnTop=true
            local label=Instance.new("TextLabel",sign)
            label.Size=UDim2.fromScale(1,1)
            label.BorderSizePixel=0
            label.BackgroundColor3=(npc.hostile or canCapture) and Color3.fromRGB(117,18,12) or dark
            label.TextColor3=selected
            label.Font=Enum.Font.SourceSansBold
            UI.plaque(label,true)
            label.TextSize=17
            if canCapture then
                label.Text=if npc.hostile and npc.cooldown>0 then "⚔ Z "..npc.cooldown elseif close and not input.TouchEnabled then "F ⚔" else "⚔"
            elseif npc.hostile then
                label.Text=if npc.cooldown>0 then "Z "..npc.cooldown elseif close and not input.TouchEnabled then "F !" else "!"
            else
                label.Text=input.TouchEnabled and "..." or "F ..."
            end
        end
    end
    if nearby then text="Нажми на фигуру рядом, чтобы заговорить" end
    for id in moves do
        if threats[id] then text="На красной клетке тебя ударят" break end
    end
    if threats[state.pos] then text="Уходи с красной клетки" end
    if stage.boss and stage.boss.active then
        if threats[state.pos]=="boss" then
            text="Смотритель на линии атаки! Уйди с его ряда или колонки"
        else
            text="Смотритель патрулирует доску • Отключи рубильники ("..stage.boss.left.."/"..stage.boss.total.." ост.)"
        end
    end
    if stage.biome and math.ceil(state.pos/7)==stage.front+1 and stage.front%25==0 then
        text=stage.biome.name.." • "..stage.biome.rule
    end
    if anyCapture and not nearby and not threats[state.pos] and not (stage.boss and stage.boss.active) then
        text="Фигура под ударом ⚔  •  Нажми, чтобы взять (−"..attackCost().." сил)"
    end
    if nearby and nearby.hostile then
        text=if stage.stamina<attackCost() then "Мало сил ("..stage.stamina.."/"..attackCost()..") • Обойди врага"
            else "Нажми на врага, чтобы атаковать"
    end
    local chaos=stage.chaos
    if chaos then
        if chaos.press and chaos.press.active and chaos.press.row>=y-2 then
            text="ПРЕСС НА ПЯТКАХ! Беги вперёд!"
        end
        if chaos.cataclysm and not chaos.cataclysm.fired then
            local catColor=biomeColor(chaos.cataclysm.biome)
            for _,cid in chaos.cataclysm.cells do
                local plate=mark(V(5.6,.14,5.6),catColor)
                plate.Position=point(cid)+V(0,.22,0)
                plate.Transparency=.36
                table.insert(chaosMarks,plate)
                for _,sx in {-2.3,2.3} do
                    local sp=mark(V(.22,2.4,.22),catColor)
                    sp.Position=point(cid)+V(sx,1.2,sx)
                    sp.Transparency=.35
                    table.insert(chaosMarks,sp)
                end
            end
            text=chaos.cataclysm.name.." • Уйди с подсвеченных клеток!"
        end
        if chaos.drop and not chaos.drop.landed then
            local pos=point(chaos.drop.pos)
            local beam=mark(V(24,2.8,2.8),red)
            beam.Shape=Enum.PartType.Cylinder
            beam.CFrame=CF(pos+V(0,12,0))*CFrame.Angles(0,0,math.pi/2)
            beam.Transparency=.58
            table.insert(chaosMarks,beam)
            local target=ring(chaos.drop.pos,red,5.2)
            target.Position+=V(0,.2,0)
            table.insert(chaosMarks,target)
            text="ДЕСАНТ КОНЯ! Отойди от красной мишени"
        end
        if chaos.sniper and not chaos.sniper.fired then
            local cells=chaos.sniper.cells
            for _,cid in cells do
                local bar=mark(V(5.7,.16,5.7),red)
                bar.Position=point(cid)+V(0,.24,0)
                bar.Transparency=.42
                table.insert(chaosMarks,bar)
            end
            if #cells>=1 then
                local p0=point(cells[1])
                local edgePos=p0+(if chaos.sniper.mode=="row" then V(-5,0,0) else V(0,0,4))
                local sniperModel=makePiece(chaos.sniper.kind,true,nil,true)
                sniperModel.Parent=workspace
                sniperModel:PivotTo(CF(edgePos+V(0,.35,0)))
                table.insert(chaosMarks,sniperModel)
            end
            text="СНАЙПЕР НА РЕЛЬСЕ! Уйди с красной линии"
        end
    end
    console.update(form,stage.steps,string.char(64+x)..(y-1),stage.unlock,stage.furthest,Journey.target,stage.stamina,Journey.maxStamina,attackCost())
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
    hero = makePiece(form,false,nil,nil,profile.skins[profile.skin])
    hero:PivotTo(CF(point(state.pos)))
    refresh()
end
local walkers={}
local function sync(data)
    stage=data
    status.total=data.total
    state=Rules.new(data.rows,data.perks,data.offset,data.limit)
    state.biomeActive=true
    state.seed=data.seed
    state.pos=data.pos
    state.bossPos=(data.boss and data.boss.active) and data.boss.pos or nil
    draw(state,data.boss,data.chaos)
    drawDrops(data.drops)
    console.bag(data.bag)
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
    lastBiomeId=data.biome and data.biome.id or nil
    lastBossBridge=data.boss and data.boss.active and data.boss.bridge or nil
    sync(data)
    touch=nil
    console.show(true,profile.skins[profile.skin])
    busy=false
    selectForm(1)
    if data.biome then
        hint.Text=data.biome.name.." • "..data.biome.rule
        UI.banner(gui,data.biome.name,data.biome.rule,biomeColor(data.biome.id))
    end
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
        music.start()
        loadBoard(data)
    end)
end
local closeBuild
local function openBuild()
    if busy or not profile.running or stage.offer then return end
    busy=true
    touch,warned=nil,nil
    closeBuild=UI.build(gui,stage,function(action,id)
        local data=rpc:InvokeServer(action,id)
        if data then
            stage=data
            drawDrops(data.drops)
            state.perks=data.perks
            console.bag(data.bag)
            progress()
        end
        return data
    end,function()
        closeBuild=nil
        refresh()
        busy=false
    end)
end
local function finishTurn(oldLevel)
    busy=false
    if stage.progress.level>oldLevel then openBuild() end
end
local closeBag
local function openBag()
    if busy or not profile.running then return end
    busy=true
    touch,warned=nil,nil
    closeBag=UI.inventory(gui,stage.bag,stage.stamina,Journey.maxStamina,function(action,id)
        local data=rpc:InvokeServer(action,id)
        if data then
            stage.bag,stage.stamina,stage.drops=data.bag,data.stamina,data.drops
            drawDrops(data.drops)
            console.bag(data.bag)
        end
        return data
    end,function()
        closeBag=nil
        refresh()
        busy=false
    end,attackCost)
end
console=UI.console(gui,names,selectForm,reset,function() returnHome("leave") end,openBag,openBuild)
hint=console.hint
hub=makeHub(gui,profile,startRun)
hub.enter(nil,status.total)
cover=require(shared:WaitForChild("Cover"))(gui,profile,hub)
progress()

local sound = Instance.new("Sound")
sound.SoundId = "rbxasset://sounds/action_jump_land.mp3"
sound.Volume = .45
sound.Parent = game:GetService("SoundService")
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
    if moves[id]=="attack" and stage.stamina<attackCost() then
        hint.Text="Мало сил ("..stage.stamina.."/"..attackCost()..") • Нельзя взять фигуру"
        return
    end
    if Rules.isHazard(Rules.at(state,id)) and (not warned or dangerId~=id or os.clock()>warned) then
        dangerId=id
        warned=os.clock()+4
        hint.Text="Ловушка! Нажми ещё раз, чтобы рискнуть"
        return
    end
    warned=nil
    local a,b = point(state.pos),point(id)
    local capture=moves[id]=="attack"
    local breaking=moves[id]=="break"
    local style=profile.skins[profile.skin].style
    local trailIndex,hit=0,false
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
        local pose=Motion.move(style,form,state.perks.coffee,a,b,t)
        hero:PivotTo(pose)
        local sample=math.floor(t*duration/.055)
        if sample>trailIndex and t<.94 then
            trailIndex=sample
            Motion.trail(style,pose.Position,sample)
        end
        if (capture or breaking) and not hit and t>=.84 then
            hit=true
            Motion.impact(style,b)
        end
        if capture and guards[id] then guards[id]:PivotTo(CF(b+V(0,-5*t^5,0))) end
    until t >= 1
    local settle=os.clock()
    repeat
        run.RenderStepped:Wait()
        local t=math.min(1,(os.clock()-settle)/.095)
        hero:PivotTo(Motion.settle(style,b,t))
    until t>=1
    if gain>0 then UI.reward(gui,gain) end
    if result=="break" then
        sound.PlaybackSpeed=.82
        sound:Play()
    elseif result=="boost" then
        sound.PlaybackSpeed=1.95
        sound:Play()
    else
        sound.PlaybackSpeed = ({1.35,.93,.7,1.75})[form]
        sound:Play()
    end
    if data.attacker then
        hint.Text="Удар противника!"
        enemyAttack(data.attacker,b)
    end
    if data.boss and data.boss.strike then
        shakeUntil=os.clock()+.3
        sound.PlaybackSpeed=.42
        sound:Play()
        chargeWatchman(data.boss.bridge,data.boss.strike,hero)
    elseif data.boss and data.boss.active and data.boss.from and data.boss.pos and data.boss.from~=data.boss.pos then
        sound.PlaybackSpeed=.62
        sound:Play()
    end
    if data.boss and data.boss.shutdown then
        sound.PlaybackSpeed=1.6
        sound:Play()
    end
    -- Dramatic animations for fired Chaos Director events.
    if data.chaos then
        local c=data.chaos
        if c.sniper and c.sniper.fired and #c.sniper.cells>=2 then
            shakeUntil=os.clock()+.3
            sound.PlaybackSpeed=.45
            sound:Play()
            local p1=point(c.sniper.cells[1])
            local p2=point(c.sniper.cells[#c.sniper.cells])
            local proj=makePiece(c.sniper.kind,true,nil,true)
            proj.Parent=workspace
            local streak=mark(V(1.8,.6,(p2-p1).Magnitude),red)
            streak.CFrame=CFrame.lookAt((p1+p2)*.5+V(0,1.2,0),p2+V(0,1.2,0))
            tweenService:Create(streak,TweenInfo.new(.34,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Transparency=1}):Play()
            debris:AddItem(streak,.38)
            local st=os.clock()
            repeat
                run.RenderStepped:Wait()
                local u=math.min(1,(os.clock()-st)/.3)
                proj:PivotTo(CF(p1:Lerp(p2,u)+V(0,.5,0)))
            until u>=1
            proj:Destroy()
        end
        if c.drop and c.drop.landed then
            shakeUntil=os.clock()+.28
            sound.PlaybackSpeed=.52
            sound:Play()
            local dp=point(c.drop.pos)
            local dk=makePiece(2,true,nil,true)
            dk.Parent=workspace
            local st=os.clock()
            repeat
                run.RenderStepped:Wait()
                local u=math.min(1,(os.clock()-st)/.24)
                dk:PivotTo(CF(dp+V(0,(1-u*u)*26,0)))
            until u>=1
            dk:Destroy()
            local wave=mark(V(.2,2,2),red)
            wave.Shape=Enum.PartType.Cylinder
            wave.CFrame=CF(dp+V(0,.25,0))*CFrame.Angles(0,0,math.pi/2)
            tweenService:Create(wave,TweenInfo.new(.34,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=V(.1,10,10),Transparency=1}):Play()
            debris:AddItem(wave,.38)
        end
        if c.cataclysm and c.cataclysm.fired then
            shakeUntil=os.clock()+.28
            sound.PlaybackSpeed=.48
            sound:Play()
            local cc=biomeColor(c.cataclysm.biome)
            for _,cid in c.cataclysm.cells do
                local col=mark(V(4.2,10,4.2),cc)
                col.Position=point(cid)+V(0,5,0)
                col.Transparency=.22
                tweenService:Create(col,TweenInfo.new(.38,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Transparency=1,Size=V(.6,14,.6)}):Play()
                debris:AddItem(col,.42)
            end
        end
        if c.mimic then
            shakeUntil=os.clock()+.28
            sound.PlaybackSpeed=.65
            sound:Play()
            Motion.impact(style,point(c.mimic.from))
        end
        if c.press and c.press.hit then
            shakeUntil=os.clock()+.32
            sound.PlaybackSpeed=.4
            sound:Play()
        end
    end
    local result=data.result
    local oldLevel=stage.progress.level
    local revived=data.progress.revived and not stage.progress.revived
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
                if nextRoom.coins>stage.coins then UI.reward(gui,nextRoom.coins-stage.coins) end
                profile.coins+=nextRoom.coins-stage.coins
                sync(nextRoom)
                refresh()
                finishTurn(oldLevel)
                return true
            end
            sending=false
            return false
        end)
        return
    elseif result=="heaven" then
        music.stop()
        console.show(false)
        UI.heaven(gui,data.steps,function()
            busy=false
            returnHome("heaven")
        end)
        return
    elseif result=="death" then
        music.stop()
        local byBoss=data.boss and data.boss.hit
        hint.Text=if byBoss then "Смотритель выбил тебя с доски" elseif data.attacker then "Враг выбил тебя с доски" else "Пешка попала в ловушку"
        for i=1,20 do
            local drop=if data.attacker or byBoss then V(i*.18,.5*i-.064*i*i,0) else V(0,-i*i*.034,0)
            hero:PivotTo(CF(b+drop)*CFrame.Angles(0,0,i*.16))
            task.wait(.025)
        end
        console.show(false)
        UI.death(gui,data.steps,data.attacker or byBoss,function()
            busy=false
            returnHome("death")
        end)
        return
    elseif result=="win" then
        hint.Text="Забег окончен  •  "..data.steps.." ходов  •  +10 монет"
        task.wait(1.1)
        busy=false
        returnHome("win")
        return
    elseif result=="hit" then hint.Text=(data.boss and data.boss.hit and "Удар Смотрителя" or "Удар врага").."   •   Осталось жизней "..data.health
    elseif result=="blocked" then hint.Text="Предохранитель поглотил удар"
    elseif result=="boss" then hint.Text="Смотритель отступил   •   +10 монет"
    elseif data.boss and data.boss.shutdown then hint.Text="Смотритель отключён! Переходи через мост"
    elseif result=="coin" then hint.Text="Монеты +"..gain.."   •   В кошельке "..profile.coins
    elseif result=="saved" then hint.Text=revived and "Последний рубеж • Ты выжил!" or "Сгорел предохранитель"
    elseif result=="break" then hint.Text="Преграда разрушена"
    elseif result=="boost" then hint.Text="Импульсная плита   •   +15 сил"
    elseif result=="switch" and not stage.lock then hint.Text="Мост открыт"
    elseif Rules.at(state,id)=="F" and not state.perks.repair then hint.Text="После ухода плита разрушится"
    end
    local opened={}
    for i,rank in data.unlock do
        if previousRank<rank and data.furthest>=rank then
            table.insert(opened,names[i].." ["..i.."]")
        end
    end
    if data.boss and data.boss.active then
        if data.boss.bridge~=lastBossBridge then
            lastBossBridge=data.boss.bridge
            UI.banner(gui,"Смотритель","Отключи рубильники ("..data.boss.total.."), чтобы открыть мост",Art.signal)
        end
    else
        lastBossBridge=nil
    end
    if data.biome and data.biome.id~=lastBiomeId then
        lastBiomeId=data.biome.id
        hint.Text=data.biome.name.." • "..data.biome.rule
        UI.banner(gui,data.biome.name,data.biome.rule,biomeColor(data.biome.id))
    elseif #opened>0 then
        hint.Text="Новые фигуры   •   "..table.concat(opened,", ").."   •   "..hint.Text
    end
    if data.pickup=="charge" then
        UI.banner(gui,"+1 заряд","Сумка [E]   •   Восстанови до "..Relics.charge.." сил")
    elseif data.pickup then
        for _,item in Relics.list do
            if item.id==data.pickup then
                UI.banner(gui,item.name,"Надень в сумке [E]   •   "..item.text)
                break
            end
        end
    end
    if data.chaos then
        if data.chaos.mimic then
            local src=data.chaos.mimic.source
            UI.banner(gui,src=="coin" and "МИМИК!" or "ЗАСАДА!",
                src=="coin" and "Монета оказалась зубастой!" or "Из преграды выскочил враг!",Art.signal)
        elseif data.chaos.betrayal then
            UI.banner(gui,"ОБИДЕЛСЯ!",data.chaos.betrayal.name.." переходит в атаку!",Art.signal)
        elseif data.chaos.press and data.chaos.press.hit then
            hint.Text="Пресс догнал тебя! Беги вперёд"
        end
    end
    finishTurn(oldLevel)
end

-- InputObject.Position excludes the top bar, viewport coordinates include it.
local function touchPosition(key)
    local inset = game:GetService("GuiService"):GetGuiInset()
    return Vector2.new(key.Position.X,key.Position.Y) + inset
end
local function pick(pos)
    for _,drop in stage.drops do
        if moves[drop.pos] then
            local screen,visible=camera:WorldToViewportPoint(point(drop.pos)+V(0,2,0))
            if visible and (Vector2.new(screen.X,screen.Y)-pos).Magnitude<13 then return drop.pos end
        end
    end
    for _,npc in stage.travellers do
        if Encounters.near(state.pos,npc.pos) or moves[npc.pos]=="attack" then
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
    if Rules.forbiddenDark(x,y,state) then return id end
    if moves[id] then return id end
    if Rules.floor(x,y,state) and state.enemies[id] then return id end
    if state.bossPos and id==state.bossPos then return id end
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
    local capture=moves[id]=="attack" and captureNames[form] or false
    local active=stage.bag.active
    local reward=(state.perks.bounty and 6 or 3)+(active.badge and 2 or 0)+Progression.bonusCoins(stage)
    local regen=Progression.regen(stage)
    UI.meeting(gui,person,npc.kind,reward,capture,state.perks[person.gift],npc.hostile,stage.stamina,attackCost(),regen,function(action)
        console.show(true)
        if not action then busy=false return end
        if capture and action=="strike" then busy=false move(id) return end
        local data=rpc:InvokeServer(action,id)
        if not data then busy=false hint.Text="Повтори действие" return end
        local gain=data.coins-stage.coins
        profile.coins+=gain
        if gain>0 then UI.reward(gui,gain) end
        local model=guards[id]
        local origin=point(state.pos)
        local delta=point(id)-origin
        local style=profile.skins[profile.skin].style
        local hit=false
        local start=os.clock()
        repeat
            run.RenderStepped:Wait()
            local t=math.min(1,(os.clock()-start)/.38)
            local arc=math.sin(t*math.pi)
            if action=="strike" then
                hero:PivotTo(Motion.strike(style,origin,delta,t))
                if t>=.5 then
                    if not hit then
                        hit=true
                        Motion.impact(style,point(id))
                    end
                    local fall=2*t-1
                    model:PivotTo(CF(point(id)+delta*fall+V(0,8*fall*(1-fall)-6*fall*fall,0))*CFrame.Angles(fall*4,0,0))
                end
            else
                model:PivotTo(CF(point(id)+V(0,-6*t^4,0))*CFrame.Angles(arc*.6,0,0))
            end
        until t>=1
        hero:PivotTo(CF(origin))
        local oldLevel=stage.progress.level
        sync(data)
        refresh()
        hint.Text=if gain>0 then "+"..gain.." монет"
            elseif data.result=="shield" then "Получен предохранитель" else person.reply
        finishTurn(oldLevel)
    end)
end
local keys = {Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four}
local function click(pos)
    if busy then return end
    if not profile.running then if not cover.active() then hub.click(camera,pos) end return end
    local id=pick(pos)
    if id then
        local px,py=Rules.xy(id)
        if Rules.forbiddenDark(px,py,state) then
            hint.Text="Стекольня • На тёмные клетки нельзя наступать!"
            return
        end
    end
    if state.bossPos and id==state.bossPos then
        hint.Text="Смотритель бронирован! Отключи рубильники ("..(stage.boss and stage.boss.left or 0).." ост.)"
        return
    end
    for _,npc in stage.travellers do
        if npc.pos==id then
            if Encounters.near(state.pos,id) then meet(npc)
            elseif moves[id]=="attack" then move(id)
            else hint.Text="Подойди ближе или выбери фигуру, которая бьёт эту клетку" end
            return
        end
    end
    move(id)
end
input.InputBegan:Connect(function(key,processed)
    if not processed and profile.running and key.KeyCode==Enum.KeyCode.T then
        if closeBuild then closeBuild() else openBuild() end
        return
    end
    if not processed and profile.running and key.KeyCode==Enum.KeyCode.E then
        if closeBag then closeBag() else openBag() end
        return
    end
    if processed or busy then return end
    local index = table.find(keys,key.KeyCode)
    if index and profile.running then selectForm(index)
    elseif key.KeyCode==Enum.KeyCode.F and profile.running and nearby then meet(nearby)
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
    if not profile.running then if not cover.update(camera,dt) then hub.update(camera,dt) end return end
    animateDrops(os.clock())
    for _,entry in walkers do
        if entry.start then
            local t=math.min(1,(os.clock()-entry.start)/.26)
            entry.model:PivotTo(CF(entry.from:Lerp(point(entry.id),t)+V(0,math.sin(t*math.pi)*1.25,0)))
            if t>=1 then entry.start=nil end
        end
    end
    if warned and os.clock()>warned then warned=nil refresh() end
    local available = math.max(100,size.Y-196)
    local distance = math.max(43*size.Y/size.X,24*size.Y/available+4)/math.tan(math.rad(17))
    if stage and stage.boss and stage.boss.active then distance*=1.12 end
    local focus = hero:GetPivot().Position*V(.14,0,1)+V(3,0,-3)
    local lighting=game:GetService("Lighting")
    lighting.FogStart,lighting.FogEnd=distance+18,distance+58
    local base = CFrame.lookAt(focus+Art.cameraOffset*distance,focus)
    local shake=if os.clock()<shakeUntil then V(math.sin(os.clock()*71)*.6,math.cos(os.clock()*63)*.4,0) else V()
    camera.CFrame = base*CF(shake.X,-distance*math.tan(math.rad(17))*64/size.Y+shake.Y,0)
    camera.Focus = CF(focus)
    local hover
    if not busy and (touch or input.MouseEnabled) then
        hover = pick(touch and touchPosition(touch) or input:GetMouseLocation())
        if not moves[hover] or (moves[hover]=="attack" and stage.stamina<attackCost()) then hover=nil end
    end
    for id,p in marks do p.Transparency = if id == hover then 0 else .19 end
    for i,dot in dots do
        dot.Transparency = hover and 0 or 1
        if hover then dot.Position = Motion.path(profile.skins[profile.skin].style,form,state.perks.coffee,point(state.pos),point(hover),i/11)+V(0,.36,0) end
    end
end)
print("Pawn Odyssey ready")
