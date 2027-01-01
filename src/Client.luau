local shared = game:GetService("ReplicatedStorage")
local Rules = require(shared:WaitForChild("Rules"))
local makePiece = require(shared:WaitForChild("Pieces"))
local profile = require(shared:WaitForChild("Session")).new()
local makeHub = require(shared:WaitForChild("Hub"))
local hub, touch, warned
local input = game:GetService("UserInputService")
local run = game:GetService("RunService")
local player = game.Players.LocalPlayer
while not workspace.CurrentCamera do workspace:GetPropertyChangedSignal("CurrentCamera"):Wait() end
local camera = workspace.CurrentCamera
local Art=require(shared:WaitForChild("Art"))
local V, CF = Vector3.new, CFrame.new
local selected, red, gold, dark = Art.bone,Art.signal,Art.brass,Art.ink
local names = {"Пешка","Конь","Ладья","Слон"}
local hints = {"Шаг вперёд ↑   •   Удар по диагонали", "Прыжок Г через препятствия",
    "По прямой до упора", "Любая свободная клетка по диагонали"}
local state, form, hero, moves, busy
local guards, marks, buttons, dots = {}, {}, {}, {}
local function point(id)
    local x,y = Rules.xy(id)
    return V((x-4)*6,0,(4-y)*6)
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
local instruments=Art.instruments(gui)
local function panel(parent, size, pos, isButton)
    local obj = Instance.new(isButton and "TextButton" or "TextLabel")
    obj.Size, obj.Position = size,pos
    obj.BackgroundColor3 = dark
    obj.Text, obj.TextScaled = "",true
    obj.BorderSizePixel = 0
    Art.plate(obj)
    Instance.new("UITextSizeConstraint",obj).MaxTextSize = 17
    obj.Parent = parent
    return obj
end
local hint = panel(gui,UDim2.new(.94,0,0,34),UDim2.new(.5,0,1,-70))
hint.AnchorPoint = Vector2.new(.5,1)
Instance.new("UISizeConstraint",hint).MaxSize = Vector2.new(550,34)
local bar = Instance.new("Frame")
bar.BackgroundTransparency = 1
bar.Size,bar.Position = UDim2.new(.96,0,0,50),UDim2.new(.5,0,1,-12)
bar.AnchorPoint = Vector2.new(.5,1)
Instance.new("UISizeConstraint",bar).MaxSize = Vector2.new(610,50)
bar.Parent = gui
local leave = panel(gui,UDim2.fromOffset(116,34),UDim2.new(.5,-58,0,4),true)
leave.Text="В хаб"
local function returnHome(result)
    if busy or not profile.running then return end
    local message=profile:finish(result,state.steps)
    if profile.quest=="ready" and result=="win" then message="Финиш! +10 монет   •   Забери награду у коня" end
    bar.Visible,hint.Visible,leave.Visible=false,false,false
    touch=nil
    hub.enter(message)
end
leave.Activated:Connect(function() returnHome("leave") end)

local function mark(size,color)
    local p = Instance.new("Part")
    p.Anchored, p.CanCollide, p.CanQuery, p.CastShadow = true,false,false,false
    p.Material, p.Color, p.Size = Enum.Material.SmoothPlastic,color,size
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
local goal = ring(Rules.new().goal,gold,5)
local beacon = mark(V(1.38,1.38,1.38),gold)
beacon.Material=Enum.Material.Neon
local trap = ring(Rules.new().trap,red,5)
for _,angle in {-1,1} do
    local slash=mark(V(4,.3,.56),dark)
    slash.CFrame=CF(trap.Position+V(0,.15,0))*CFrame.Angles(0,angle*.785,0)
end
local function refresh()
    for _,p in marks do p:Destroy() end
    table.clear(marks)
    moves = Rules.moves(state,form)
    for id,kind in moves do
        local attack = kind == "attack"
        local danger = attack or id==state.trap
        marks[id] = ring(id, danger and red or dark,attack and 4.7 or 2.35)
        if not danger then
            local pin=ring(id,selected,1.84)
            pin.Position+=V(0,.1,0)
            pin.Parent=marks[id]
            local center=ring(id,dark,1.02)
            center.Position+=V(0,.2,0)
            center.Parent=marks[id]
        end
        if id==state.trap then marks[id].Position+=V(0,.06,0) end
        if attack then
            for _,angle in {-1,1} do
                local slash = mark(V(1.8,.29,.26),red)
                slash.CFrame = CF(point(id)+V(0,4.7,0))*CFrame.Angles(0,0,angle*.78)
                slash.Parent = marks[id]
            end
        end
    end
    local text = hints[form]
    if not next(moves) then text = "Нет ходов • Смени фигуру" end
    if moves[state.trap] then text ..= "   •   Крест — ловушка" end
    if state.pos == state.goal then text = "Финиш!   •   Ходов  "..state.steps.."   •   +10 монет" end
    hint.Text = text
end

local function selectForm(index)
    if busy then return end
    if hero then hero:Destroy() end
    form = index
    warned=nil
    hero = makePiece(form,false,Color3.fromHex(string.format("%06x",profile.skins[profile.skin].color)))
    hero:PivotTo(CF(point(state.pos)))
    for i,b in buttons do
        b.BackgroundColor3 = i == form and selected or dark
        b.TextColor3 = i == form and dark or Art.bone
    end
    refresh()
end
local function reset()
    if busy then return end
    profile:start()
    touch=nil
    bar.Visible,hint.Visible,leave.Visible=true,true,true
    for _,g in guards do g:Destroy() end
    table.clear(guards)
    state = Rules.new()
    for id in state.enemies do
        guards[id] = makePiece(1,true)
        guards[id]:PivotTo(CF(point(id)))
    end
    selectForm(1)
end
for i=1,5 do
    local b = panel(bar,UDim2.new(.2,-4,1,0),UDim2.new((i-1)*.2,2,0,0),true)
    b.Text = names[i] or "Сброс"
    buttons[i] = b
    b.Activated:Connect(function()
        if i == 5 then reset() else selectForm(i) end
    end)
end
hub=makeHub(gui,panel,profile,reset)
bar.Visible,hint.Visible,leave.Visible=false,false,false
hub.enter()

local sound = Instance.new("Sound")
sound.SoundId = "rbxasset://sounds/action_jump_land.mp3"
sound.Volume = .45
sound.Parent = game:GetService("SoundService")
local function path(a,b,t)
    local height = ({1.7,7.6,0,.45})[form]
    return a:Lerp(b,t)+V(0,4*t*(1-t)*height,0)
end
local function move(id)
    if busy or not profile.running or not moves[id] then return end
    if id==state.trap and (not warned or os.clock()>warned) then
        warned=os.clock()+4
        hint.Text="Смертельная ловушка! Нажми ещё раз для входа"
        return
    end
    warned=nil
    local a,b = point(state.pos),point(id)
    local kind = Rules.move(state,form,id)
    if not kind then return end
    if kind=="jump" then profile.jumped=true end
    busy = true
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
    if guards[id] then guards[id]:Destroy() guards[id] = nil end
    sound.PlaybackSpeed = ({1.35,.93,.7,1.75})[form]
    sound:Play()
    refresh()
    if id==state.trap then
        hint.Text="Ловушка! Возвращаемся на площадь"
        for i=1,20 do
            hero:PivotTo(CF(b+V(0,-i*i*.034,0))*CFrame.Angles(0,0,i*.16))
            task.wait(.025)
        end
        busy=false
        returnHome("death")
        return
    elseif id==state.goal then
        task.wait(1.1)
        busy=false
        returnHome("win")
        return
    end
    busy = false
end

-- InputObject.Position excludes the top bar, viewport coordinates include it.
local function touchPosition(key)
    local inset = game:GetService("GuiService"):GetGuiInset()
    return Vector2.new(key.Position.X,key.Position.Y) + inset
end
local function pick(pos)
    local ray = camera:ViewportPointToRay(pos.X,pos.Y)
    if ray.Direction.Y >= 0 then return end
    local p = ray.Origin-ray.Direction*(ray.Origin.Y/ray.Direction.Y)
    local x,y = math.round(p.X/6)+4,4-math.round(p.Z/6)
    if Rules.floor(x,y) and moves[Rules.id(x,y)] then return Rules.id(x,y) end
    -- Allow tapping the upper half of a guard as well as its tile.
    for id,kind in moves do
        if kind == "attack" then
            local screen = camera:WorldToViewportPoint(point(id)+V(0,2.7,0))
            if (Vector2.new(screen.X,screen.Y)-Vector2.new(pos.X,pos.Y)).Magnitude < 16 then return id end
        end
    end
end
local keys = {Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four}
local function click(pos)
    if profile.running then move(pick(pos)) else hub.click(camera,pos) end
end
input.InputBegan:Connect(function(key,processed)
    if processed or busy then return end
    local index = table.find(keys,key.KeyCode)
    if index and profile.running then selectForm(index)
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
    if not profile.running then instruments(false) hub.update(camera,dt) return end
    local x,y=Rules.xy(state.pos)
    instruments(true,state.steps,string.char(64+x)..y,names[form])
    if warned and os.clock()>warned then warned=nil refresh() end
    local available = math.max(100,size.Y-154)
    local distance = 12 + math.max(25*size.Y/size.X,22*size.Y/available)/math.tan(math.rad(17))
    local focus = hero:GetPivot().Position*V(.055,0,.055)
    local base = CFrame.lookAt(focus+V(0,.938,.347)*distance,focus)
    camera.CFrame = base*CF(0,-distance*math.tan(math.rad(17))*64/size.Y,0)
    camera.Focus = CF(focus)
    local now = os.clock()
    beacon.CFrame = CF(goal.Position+V(0,2.3+.34*math.sin(3*now),0))*CFrame.Angles(.78,now,.78)
    beacon.Transparency = state.pos == state.goal and 1 or 0
    local hover
    if not busy and (touch or input.MouseEnabled) then
        hover = pick(touch and touchPosition(touch) or input:GetMouseLocation())
    end
    for id,p in marks do p.Transparency = if id == hover then 0 else .19 end
    for i,dot in dots do
        dot.Transparency = hover and 0 or 1
        if hover then dot.Position = path(point(state.pos),point(hover),i/11)+V(0,.36,0) end
    end
end)
print("Pawn Odyssey ready")
