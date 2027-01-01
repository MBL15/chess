local shared=game:GetService("ReplicatedStorage")
local Rules=require(shared.Rules)
local Art=require(shared.Art)
local V,CF,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local brass,light,ink=Art.brass,rgb(100,233,193),Art.ink

return function(point)
    local board=workspace:WaitForChild("Board")
    for _,p in board:GetChildren() do p.LocalTransparencyModifier=1 end
    local tiles=Instance.new("Folder",workspace)
    tiles.Name="Конвейер"
    local cells={}
    local function part(parent,pose,size,color,material)
        local p=Instance.new("Part")
        p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch=true,false,false,false
        p.CFrame,p.Size,p.Color=pose,size,color
        p.Material=material or Enum.Material.Metal
        p.Parent=parent
        return p
    end
    local function draw(id,ch)
        local cell=Instance.new("Folder",tiles)
        cell.Name=ch
        local base=CF(point(id))
        if ch=="_" then return cell end
        if ch=="B" then
            for _,x in {-2,2} do part(cell,base*CF(x,-1,0),V(.18,.18,5.8),brass) end
            return cell
        end
        part(cell,base*CF(0,-1.65,0),V(5.92,2.4,5.92),rgb(43,38,33),Enum.Material.CorrodedMetal)
        local color=id%2==0 and rgb(71,85,74) or rgb(223,190,144)
        part(cell,base*CF(0,-.25,0),V(5.94,.5,5.94),color,Enum.Material.Wood)
        if ch=="!" then
            local trap=part(cell,base*CF(0,.09,0)*R(0,0,math.pi/2),V(.18,5,5),Art.signal,Enum.Material.Neon)
            trap.Shape=Enum.PartType.Cylinder
            for _,angle in {-1,1} do
                part(cell,base*CF(0,.23,0)*R(0,angle*.785,0),V(4,.25,.55),ink)
            end
        elseif ch=="G" then
            part(cell,base*CF(0,.08,0),V(5.95,.16,5.95),Art.bone,Enum.Material.Neon)
        elseif ch=="#" then
            part(cell,base*CF(0,.84,0),V(5.65,1.68,5.65),rgb(70,62,54),Enum.Material.CorrodedMetal)
            part(cell,base*CF(0,1.75,0),V(4.75,.2,4.75),ink)
        elseif ch=="K" then
            part(cell,base*CF(0,.1,0),V(4,.25,4),ink)
            part(cell,base*CF(0,.27,0),V(3.4,.15,3.4),light,Enum.Material.Neon)
            part(cell,base*CF(0,.39,0),V(2.62,.12,2.62),ink)
            part(cell,base*CF(.45,1.26,0)*R(0,0,-.5),V(.32,2.1,.32),brass)
            part(cell,base*CF(.94,2.1,0),V(1,.7,.7),light,Enum.Material.Neon)
        elseif ch=="=" then
            for i=-2,2 do part(cell,base*CF(0,.07,i*1.14),V(5.9,.15,1),brass,Enum.Material.Wood) end
        elseif ch=="F" then
            for i=-2,2 do
                part(cell,base*CF(i,.08,i%2*.7)*R(0,i%2==0 and -.58 or .58,0),V(1.48,.1,.23),ink)
            end
        elseif ch=="$" then
            local pose=base*CF(0,1.3,0)*R(0,-math.pi/4,0)
            local coin=part(cell,pose,V(.4,2,2),rgb(245,150,30))
            coin.Shape=Enum.PartType.Cylinder
            part(cell,pose*CF(.23,0,0),V(.1,1.18,.27),Art.bone,Enum.Material.Neon)
        end
        return cell
    end

    local makePiece=require(shared.Pieces)
    local tween=game:GetService("TweenService")
    local debris=game:GetService("Debris")
    local rails,gears={},{}
    local function slide(cell,rise)
        for _,p in cell:GetChildren() do
            local home=p.CFrame
            local low=home-V(0,9,0)
            if rise then p.CFrame=low end
            tween:Create(p,TweenInfo.new(.37,Enum.EasingStyle.Quad,
                rise and Enum.EasingDirection.Out or Enum.EasingDirection.In),
                {CFrame=rise and home or low}):Play()
        end
        if not rise then debris:AddItem(cell,.4) end
    end
    local function rail(d)
        local m=Instance.new("Model",tiles)
        local base=CF(0,0,-6*d)
        local accent=brass:Lerp(Art.bone,math.floor(d/777)/10)
        local lampColor=({brass,Art.signal,light,Art.bone})[math.floor(d/777)%4+1]
        for _,side in {-1,1} do
            local edge=base*CF(side*22,-1.7,0)
            part(m,edge,V(2,3.3,6),ink)
            part(m,edge*CF(0,1.71,0),V(.22,.15,6),accent)
            part(m,edge*CF(side*14,-2,0),V(26,1,6),rgb(76,46,31),Enum.Material.Wood)
            if d%5==0 then
                part(m,edge*CF(0,1.8,0),V(1.7,.2,.4),d%25==0 and light or accent,Enum.Material.Neon)
            end
        end
        local wall=base*CF(-39,2,0)
        part(m,wall,V(2,48,6),rgb(48,44,36),Enum.Material.CorrodedMetal)
        for _,h in {0,3,11} do
            part(m,wall*CF(1.6,h,0)*R(0,math.pi/2,0),V(6,1,1),brass).Shape=Enum.PartType.Cylinder
        end
        if d%5==0 then
            part(m,wall*CF(3,4,0),V(2,32,1.5),ink)
            local bulb=part(m,wall*CF(4.2,3,0),V(.5,5,.65),lampColor,Enum.Material.Neon)
            local glow=Instance.new("PointLight",bulb)
            glow.Range,glow.Brightness,glow.Color=24,2,lampColor
            local source=part(m,base*CF(0,18,0),V(1,1,1),ink)
            source.Transparency=1
            local key=Instance.new("PointLight",source)
            key.Brightness,key.Range,key.Color=1.65+d/10500,39,accent:Lerp(Color3.new(1,1,1),.48)
            local gear=Instance.new("Model",m)
            local hub=base*CF(28,-.85,0)
            gear.WorldPivot=hub
            for i=0,11 do
                part(gear,hub*R(0,i*math.pi/6,0)*CF(0,0,3.3),V(.92,.8,1.3),brass)
            end
            for i,radius in {6.5,4.9,1.8} do
                part(gear,hub*CF(0,.16*i,0)*R(0,0,math.pi/2),V(.9,radius,radius),i==2 and ink or brass).Shape=Enum.PartType.Cylinder
            end
            gears[d]=gear
        end
        if d>0 and (d%50==0 or d%777==0) then
            local boss=d%777==0
            local npc=makePiece(boss and 3 or 4,boss)
            npc.Parent=m
            npc:ScaleTo(boss and 2.4 or 1.35)
            npc:PivotTo(base*CF(-27,-1,0))
            part(m,base*CF(-27,-1.3,0),V(8,.6,6),boss and Art.signal or light,Enum.Material.Neon)
        end
        if d==7777 then
            for _,side in {-1,1} do
                part(m,base*CF(side*20,10,-3),V(2,20,2),Art.bone,Enum.Material.Neon)
            end
            part(m,base*CF(0,20,-3),V(42,2,2),Art.bone,Enum.Material.Neon)
        end
        return m
    end
    game:GetService("RunService").RenderStepped:Connect(function()
        local angle=os.clock()*.45
        for d,gear in gears do
            gear:PivotTo(CF(28,-.85,-6*d)*R(0,angle,0))
        end
    end)
    local previous
    return function(state)
        local first,last=state.offset,state.offset+#state.rows-1
        for d,m in rails do
            if d<first or d>last then
                gears[d]=nil
                m:Destroy()
                rails[d]=nil
                for id=d*7+1,d*7+7 do
                    slide(cells[id],false)
                    cells[id]=nil
                end
            end
        end
        for d=first,last do
            if not rails[d] then rails[d]=rail(d) end
            for id=d*7+1,d*7+7 do
                local ch=Rules.at(state,id)
                local old=cells[id]
                if not old or old.Name~=ch then
                    if old then
                        if ch=="_" then slide(old,false) else old:Destroy() end
                    end
                    cells[id]=draw(id,ch)
                    if previous and d>previous or ch=="=" and old then slide(cells[id],true) end
                end
            end
        end
        previous=last
    end
end
