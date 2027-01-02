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
    local function draw(id,ch,seed)
        local cell=Instance.new("Folder",tiles)
        cell.Name=ch
        local base=CF(point(id))
        if ch=="_" then return cell end
        if ch=="B" then
            for _,x in {-2,2} do part(cell,base*CF(x,-1,0),V(.18,.18,5.8),brass) end
            return cell
        end
        local d=math.floor((id-1)/7)
        local bId=Rules.biome(d,seed).id
        local safe=Rules.biomeRowSafe(d)
        local darkGlass=bId=="lightOnly" and not safe and Rules.isDark(id) and ch~="_" and ch~="#" and ch~="B" and ch~="=" and ch~="K" and ch~="G"
        if darkGlass then
            local plate=part(cell,base*CF(0,-.2,0),V(5.86,.4,5.86),rgb(22,18,28),Enum.Material.Glass)
            plate.Transparency=.22
            for _,angle in {-1,1} do
                part(cell,base*CF(0,.05,0)*R(0,angle*.785,0),V(4.2,.08,.24),rgb(168,72,196),Enum.Material.Neon)
            end
            return cell
        end
        part(cell,base*CF(0,-1.65,0),V(5.92,2.4,5.92),rgb(43,38,33),Enum.Material.CorrodedMetal)
        local color=id%2==0 and rgb(51,88,63) or rgb(220,181,124)
        part(cell,base*CF(0,-.32,0),V(5.94,.37,5.94),color:Lerp(brass,.28),Enum.Material.Wood)
        part(cell,base*CF(0,-.08,0),V(5.77,.16,5.77),color,Enum.Material.Wood)
        if bId=="molten" and not safe and ch=="." then
            for _,side in {-1,1} do
                part(cell,base*CF(0,.02,side*2.72),V(5.7,.06,.24),rgb(226,108,42),Enum.Material.Neon)
            end
        end
        if ch=="!" then
            local trap=part(cell,base*CF(0,.09,0)*R(0,0,math.pi/2),V(.18,5,5),Art.signal,Enum.Material.Neon)
            trap.Shape=Enum.PartType.Cylinder
            for _,angle in {-1,1} do
                part(cell,base*CF(0,.23,0)*R(0,angle*.785,0),V(4,.25,.55),ink)
            end
        elseif ch=="G" then
            part(cell,base*CF(0,.08,0),V(5.95,.16,5.95),Art.bone,Enum.Material.Neon)
        elseif ch=="#" then
            part(cell,base*CF(0,.84,0),V(5.65,1.68,5.65),rgb(81,47,29),Enum.Material.Wood)
            part(cell,base*CF(0,1.75,0),V(4.75,.2,4.75),brass)
            part(cell,base*CF(0,1.90,0),V(4.45,.14,4.45),ink)
            if bId=="shifting" and not safe then
                part(cell,base*CF(0,.85,0),V(5.82,.26,5.82),rgb(245,172,72),Enum.Material.Neon)
            end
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
    local rails,watchers={},{}
    local updateScenery,animateScenery=require(shared:WaitForChild("BiomeScenery"))(tiles,Rules)
    local function slide(cell,rise)
        for _,p in cell:GetChildren() do
            local home=p.CFrame
            local low=home-V(0,9,0)
            if rise then p.CFrame=low end
            tween:Create(p,TweenInfo.new(.37,Enum.EasingStyle.Cubic,
                rise and Enum.EasingDirection.Out or Enum.EasingDirection.In),
                {CFrame=rise and home or low}):Play()
        end
        if not rise then debris:AddItem(cell,.4) end
    end
    local function rail(d,seed)
        local m=Instance.new("Model",tiles)
        local base=CF(0,0,-6*d)
        part(m,base*CF(0,-9,0),V(120,1,6),rgb(42,27,20),Enum.Material.Wood)
        local accent=brass:Lerp(Art.bone,math.floor(d/777)/10)
        local bId=Rules.biome(d,seed).id
        for _,side in {-1,1} do
            local edge=base*CF(side*22,-1.7,0)
            part(m,edge,V(2,3.3,6),ink)
            part(m,edge*CF(0,1.71,0),V(.22,.15,6),bId=="overdrive" and light or accent,bId=="overdrive" and Enum.Material.Neon or nil)

            if d%5==0 then
                part(m,edge*CF(0,1.8,0),V(1.7,.2,.4),d%25==0 and light or accent,Enum.Material.Neon)
            end
        end
        if d%5==0 then
            local source=part(m,base*CF(0,18,0),V(1,1,1),ink)
            source.Transparency=1
            local key=Instance.new("PointLight",source)
            key.Brightness,key.Range,key.Color=1.04,36,accent:Lerp(Color3.new(1,1,1),.48)
        end
        local isWatchman=d==41 or (d%777==0 and d<7777)
        if d>0 and (isWatchman or d%50==0) then
            local boss=isWatchman
            local npc=makePiece(boss and 3 or 4,boss,nil,boss)
            npc.Parent=m
            npc:ScaleTo(boss and 1.55 or 1.35)
            local home=base*CF(-27,-1,0)
            npc:PivotTo(home)
            part(m,base*CF(-27,-1.3,0),V(8,.6,6),boss and Art.signal or light,Enum.Material.Neon)
            if boss then
                local total=d==41 and 2 or 3
                local lamps={}
                for i=1,total do
                    local lamp=part(m,base*CF(-22.8,1.2+(i-1)*1.4,0),V(.55,.9,.9),Art.signal,Enum.Material.Neon)
                    lamp.Shape=Enum.PartType.Ball
                    lamps[i]=lamp
                end
                watchers[d]={model=npc,lamps=lamps,home=home,currentCF=home,targetCF=home,total=total,charging=false}
            end
        end
        if d==7777 then
            for _,side in {-1,1} do
                part(m,base*CF(side*20,10,-3),V(2,20,2),Art.bone,Enum.Material.Neon)
            end
            part(m,base*CF(0,20,-3),V(42,2,2),Art.bone,Enum.Material.Neon)
        end
        return m
    end
    local runService=game:GetService("RunService")
    local function chargeWatchman(bridge,strike,heroModel)
        local w=watchers[bridge]
        if not w or not strike then return end
        local origin=point(strike.from)
        local target=point(strike.to)
        local delta=target-origin
        local flat=V(delta.X,0,delta.Z)
        local unit=flat.Magnitude>.01 and flat.Unit or V(0,0,1)
        local face=CFrame.lookAt(origin,origin+unit)*R(0,math.pi,0)
        local len=math.max(1,flat.Magnitude)
        local flash=part(tiles,CFrame.lookAt((origin+target)*.5+V(0,1.2,0),target+V(0,1.2,0)),V(2.2,1.2,len),rgb(255,118,92),Enum.Material.Neon)
        flash.Transparency=.2
        tween:Create(flash,TweenInfo.new(.36,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
            {Transparency=1,Size=V(.15,.15,len)}):Play()
        debris:AddItem(flash,.4)
        w.charging=true
        local start=os.clock()
        repeat
            runService.RenderStepped:Wait()
            local t=math.min(1,(os.clock()-start)/.42)
            local swing=math.sin(t*math.pi)
            local pos=origin:Lerp(target,swing*.9)+V(0,swing*.9,0)
            w.model:PivotTo(CFrame.lookAt(pos,pos+unit)*R(0,math.pi,0)*R(-swing*.22,0,0))
            if t>.5 and heroModel then
                local recoil=math.sin((t-.5)*math.pi*2)
                heroModel:PivotTo(CF(target+unit*recoil*1.3)*CFrame.Angles(0,0,recoil*.42))
            end
        until t>=1
        if heroModel then heroModel:PivotTo(CF(target)) end
        w.currentCF=face
        w.charging=false
    end
    runService.RenderStepped:Connect(function(dt)
        animateScenery(os.clock())
        local alpha=math.min(1,dt*8)
        for _,w in watchers do
            if w.charging then continue end
            local dist=(w.currentCF.Position-w.targetCF.Position).Magnitude
            w.currentCF=w.currentCF:Lerp(w.targetCF,alpha)
            local hop=dist>.15 and math.abs(math.sin(os.clock()*16))*math.min(.45,dist*.08) or 0
            w.model:PivotTo(w.currentCF+V(0,hop,0))
        end
    end)
    local previous,lastSeed
    local floor=part(tiles,CF(0,-11,0),V(220,1,450),rgb(39,26,20),Enum.Material.Wood)
    return function(state,boss)
        floor.Position=point(state.pos)-V(0,11,0)
        if state.seed~=lastSeed then
            for d,m in rails do m:Destroy() rails[d]=nil end
            table.clear(watchers)
            for id,c in cells do c:Destroy() cells[id]=nil end
            previous=nil
            lastSeed=state.seed
        end
        local first,last=state.offset,state.offset+#state.rows-1
        updateScenery(first,last,state.seed)
        for d,m in rails do
            if d<first or d>last then
                watchers[d]=nil
                m:Destroy()
                rails[d]=nil
                for id=d*7+1,d*7+7 do
                    slide(cells[id],false)
                    cells[id]=nil
                end
            end
        end
        for d=first,last do
            if not rails[d] then rails[d]=rail(d,state.seed) end
            for id=d*7+1,d*7+7 do
                local ch=Rules.at(state,id)
                local old=cells[id]
                if not old or old.Name~=ch then
                    if old then
                        if ch=="_" then slide(old,false) else old:Destroy() end
                    end
                    cells[id]=draw(id,ch,state.seed)
                    if previous and d>previous or ch=="=" and old then slide(cells[id],true) end
                end
            end
        end
        local activeBridge=boss and boss.bridge
        local heroPos=point(state.pos)
        for d,w in watchers do
            if d==activeBridge and boss then
                local done=math.max(0,(boss.total or w.total)-(boss.left or 0))
                for i,lamp in w.lamps do lamp.Color=i<=done and light or Art.signal end
                if boss.active and boss.pos then
                    local bPos=point(boss.pos)
                    local look=V(heroPos.X,0,heroPos.Z)
                    w.targetCF=if (look-bPos).Magnitude>.01 then CFrame.lookAt(bPos,look)*R(0,math.pi,0) else CF(bPos)
                elseif boss.shutdown then
                    for _,lamp in w.lamps do lamp.Color=light end
                    w.targetCF=w.home*CF(0,-1.2,0)*R(.32,.2,0)
                else
                    w.targetCF=w.home
                end
            else
                w.targetCF=w.home
            end
        end
        previous=last
    end,chargeWatchman
end
