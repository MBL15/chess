local shared=game:GetService("ReplicatedStorage")
local Rules=require(shared.Rules)
local Art=require(shared.Art)
local V,CF,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local brass,light,ink=Art.brass,rgb(100,233,193),Art.ink
local neon,metal,wood=Enum.Material.Neon,Enum.Material.Metal,Enum.Material.Wood
local rust,slate,glass=Enum.Material.CorrodedMetal,Enum.Material.Slate,Enum.Material.Glass
local smooth=Enum.Material.SmoothPlastic
local iron=rgb(78,76,72)
local amber=rgb(232,172,78)
local violet=rgb(176,142,226)
local ember=rgb(196,82,28)
local basalt=rgb(52,39,35)

local function biomeAccent(bId)
    if bId=="shifting" then return amber
    elseif bId=="lightOnly" then return violet
    elseif bId=="molten" then return ember
    elseif bId=="overdrive" then return light
    else return brass end
end

local function tilePalette(bId,even)
    if bId=="shifting" then
        return if even then rgb(88,96,94) else rgb(198,176,142),iron,slate
    elseif bId=="lightOnly" then
        return rgb(236,232,246),rgb(176,162,210),Enum.Material.Marble
    elseif bId=="molten" then
        return if even then rgb(92,72,66) else rgb(178,144,118),rgb(122,82,62),slate
    elseif bId=="overdrive" then
        return if even then rgb(62,96,88) else rgb(184,210,198),rgb(94,148,136),slate
    else
        return if even then rgb(66,108,80) else rgb(226,190,136),brass,wood
    end
end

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
        p.Material=material or metal
        p.Parent=parent
        return p
    end

    -- Solid walls (#): tall architectural silhouettes with bright beveled crowns.
    local function drawWall(cell,base,bId,safe)
        if bId=="shifting" then
            for _,s in {-1,1} do
                part(cell,base*CF(s*2.2,.08,0),V(.5,.18,5.6),brass)
            end
            part(cell,base*CF(0,1.15,0),V(5.2,2.3,5.1),rgb(114,120,124))
            part(cell,base*CF(0,1.18,0),V(5.42,.14,5.32),safe and brass or amber,smooth)
            part(cell,base*CF(0,2.38,0),V(4.6,.24,4.6),rgb(152,158,162))
            local axle=part(cell,base*CF(0,2.68,0)*R(0,0,math.pi/2),V(.36,2.2,2.2),brass)
            axle.Shape=Enum.PartType.Cylinder
            part(cell,base*CF(0,2.92,0),V(.55,.16,1.8),ink)
        elseif bId=="lightOnly" then
            part(cell,base*CF(0,.34,0),V(5.2,.68,5.2),rgb(86,82,108),slate)
            part(cell,base*CF(0,.74,0),V(4.4,.18,4.4),rgb(206,194,228))
            local spire=part(cell,base*CF(0,2.1,0)*R(0,math.pi/4,0),V(2.55,2.75,2.55),rgb(164,146,216),glass)
            spire.Transparency=.22
            part(cell,base*CF(0,2.1,0)*R(0,math.pi/4,0),V(.75,2.35,.75),rgb(220,206,248),smooth)
            part(cell,base*CF(0,3.42,0)*R(0,math.pi/4,0),V(2.9,.2,2.9),brass)
        elseif bId=="molten" then
            part(cell,base*CF(0,1.2,0),V(5.1,2.4,5.1),rgb(108,96,92),metal)
            for side=0,3 do
                part(cell,base*R(0,side*math.pi/2,0)*CF(0,.62,2.54),V(1.4,.52,.18),ember,smooth)
            end
            part(cell,base*CF(0,2.5,0),V(5.6,.3,5.6),rgb(142,126,116),metal)
            for i=-1,1 do
                part(cell,base*CF(i*1.35,2.72,0),V(.48,.18,4.3),basalt,smooth)
            end
        elseif bId=="overdrive" then
            part(cell,base*CF(0,1.2,0),V(5.3,2.4,5.3),rgb(102,122,116),slate)
            part(cell,base*CF(0,2.48,0),V(5.65,.22,5.65),rgb(142,158,152))
            for _,sx in {-1,1} do
                for _,sz in {-1,1} do
                    part(cell,base*CF(sx*2.1,2.92,sz*2.1),V(1.25,.72,1.25),rgb(168,186,180))
                end
            end
            part(cell,base*CF(0,1.3,2.66),V(2.6,.2,.14),rgb(94,218,184),smooth)
            part(cell,base*CF(2.66,1.3,0),V(.14,.2,2.6),rgb(94,218,184),smooth)
        else
            part(cell,base*CF(0,1.2,0),V(5.35,2.4,5.35),rgb(96,58,36),wood)
            for _,sx in {-1,1} do
                for _,sz in {-1,1} do
                    part(cell,base*CF(sx*2.55,1.2,sz*2.55),V(.38,2.46,.38),brass)
                end
            end
            part(cell,base*CF(0,2.5,0),V(4.9,.24,4.9),brass)
            part(cell,base*CF(0,2.68,0),V(4.2,.16,4.2),ink)
            part(cell,base*CF(0,2.92,0)*R(0,math.pi/4,0),V(.95,.36,.95),brass)
        end
    end

    -- Breakable barricades (D): unified low (~1.35 stud) warm gold/brass banded silhouette.
    local function drawBreakable(cell,base,bId)
        if bId=="shifting" then
            part(cell,base*CF(0,.12,0),V(4.65,.24,4.65),rgb(136,132,124))
            for _,sx in {-1,1} do
                for _,sz in {-1,1} do
                    part(cell,base*CF(sx*1.95,.76,sz*1.95),V(.38,1.18,.38),rgb(136,132,124))
                end
            end
            local cog=part(cell,base*CF(0,.76,0)*R(0,0,math.pi/2),V(.48,2.85,2.85),brass,smooth)
            cog.Shape=Enum.PartType.Cylinder
            part(cell,base*CF(0,1.38,0),V(4.5,.2,4.5),brass)
        elseif bId=="lightOnly" then
            part(cell,base*CF(0,.14,0),V(4.6,.28,4.6),brass)
            local shards={
                {CF(-.85,.82,.2)*R(.16,.3,.28),V(1.4,1.45,1.25),rgb(218,184,118)},
                {CF(.9,.76,-.3)*R(-.22,-.2,-.24),V(1.35,1.35,1.15),rgb(186,148,236)},
                {CF(0,.98,0)*R(.08,.65,-.08),V(1.45,1.72,1.35),rgb(228,196,136)},
            }
            for _,sh in shards do
                local p=part(cell,base*sh[1],sh[2],sh[3],glass)
                p.Transparency=.18
            end
        elseif bId=="molten" then
            part(cell,base*CF(0,.66,0),V(4.5,1.32,4.5),rgb(168,128,96),slate)
            for _,sx in {-1,1} do
                for _,sz in {-1,1} do
                    part(cell,base*CF(sx*2.12,.66,sz*2.12),V(.34,1.38,.34),brass)
                end
            end
            part(cell,base*CF(0,.66,0)*R(0,math.pi/4,0),V(4.75,.28,.45),rgb(148,76,42),smooth)
            part(cell,base*CF(0,.66,0)*R(0,-math.pi/4,0),V(4.75,.28,.45),rgb(148,76,42),smooth)
            part(cell,base*CF(0,1.36,0),V(4.65,.14,4.65),brass)
        elseif bId=="overdrive" then
            for _,sx in {-1,1} do
                part(cell,base*CF(sx*2.1,.78,0),V(.72,1.56,1.3),rgb(148,158,156))
                part(cell,base*CF(sx*2.1,1.48,0),V(.52,.22,.82),brass)
            end
            local panel=part(cell,base*CF(0,.82,0),V(3.6,1.16,.26),rgb(232,182,78),glass)
            panel.Transparency=.25
            part(cell,base*CF(0,.82,0)*R(0,0,.35),V(3.2,.14,.3),brass,smooth)
            part(cell,base*CF(0,.74,0)*R(0,0,-.42),V(2.5,.14,.3),brass,smooth)
        else
            part(cell,base*CF(0,.68,0),V(4.5,1.36,4.5),rgb(164,112,64),wood)
            for _,s in {-1,1} do
                part(cell,base*CF(0,.68,s*2.28)*R(0,0,.58),V(4.4,.26,.16),rgb(92,54,28),wood)
                part(cell,base*CF(0,.68,s*2.28)*R(0,0,-.58),V(4.4,.26,.16),rgb(92,54,28),wood)
            end
            for _,sx in {-1,1} do
                for _,sz in {-1,1} do
                    part(cell,base*CF(sx*2.15,.68,sz*2.15),V(.32,1.42,.32),brass)
                end
            end
            part(cell,base*CF(0,1.4,0),V(4.65,.16,4.65),brass)
        end
    end

    -- Timed hazards (P armed / p retracted): exclusive sharp crimson signal when armed.
    local function drawTimed(cell,base,bId,armed)
        local accent=biomeAccent(bId)
        local plate=part(cell,base*CF(0,.05,0),V(4.6,.1,4.6),ink,smooth)
        if not armed then
            part(cell,base*CF(0,.11,0),V(3.5,.08,3.5),iron,smooth)
            for _,sx in {-1,1} do
                for _,sz in {-1,1} do
                    part(cell,base*CF(sx*1.3,.16,sz*1.3),V(.28,.1,.28),accent,smooth)
                end
            end
            return
        end
        local dangerRing=part(cell,base*CF(0,.1,0)*R(0,0,math.pi/2),V(.08,4.3,4.3),Art.signal,smooth)
        dangerRing.Shape=Enum.PartType.Cylinder
        if bId=="shifting" then
            local ram=part(cell,base*CF(0,.9,0)*R(0,0,math.pi/2),V(1.7,2.1,2.1),iron)
            ram.Shape=Enum.PartType.Cylinder
            part(cell,base*CF(0,1.88,0),V(2.8,.22,2.8),Art.signal,neon)
            for _,a in {-1,1} do
                part(cell,base*CF(0,2.04,0)*R(0,a*.785,0),V(2.6,.18,.34),Art.signal,neon)
            end
        elseif bId=="lightOnly" then
            part(cell,base*CF(0,.2,0),V(2.4,.3,2.4),rgb(62,56,78),slate)
            part(cell,base*CF(0,1.35,0)*R(0,math.pi/4,0),V(.9,2.4,.9),Art.signal,neon)
            for _,a in {-1,1} do
                part(cell,base*CF(0,1.0,0)*R(a*.25,a*.785,0),V(.35,1.8,.35),Art.signal,neon)
            end
        elseif bId=="molten" then
            for i=-1,1 do
                part(cell,base*CF(i*1.35,.22,0),V(.38,.26,3.9),iron)
            end
            part(cell,base*CF(0,1.15,0)*R(0,math.pi/4,0),V(1.2,2.2,1.2),Art.signal,neon)
            part(cell,base*CF(0,2.2,0)*R(0,math.pi/4,0),V(.65,.9,.65),Art.signal,neon)
        elseif bId=="overdrive" then
            part(cell,base*CF(0,1.05,0),V(.65,1.95,.65),iron)
            for k=1,3 do
                local coil=part(cell,base*CF(0,.46*k+.12,0)*R(0,0,math.pi/2),V(.16,2.5-k*.38,2.5-k*.38),k==3 and Art.signal or iron,k==3 and neon or metal)
                coil.Shape=Enum.PartType.Cylinder
            end
            part(cell,base*CF(0,2.15,0),V(.45,.45,.45),Art.signal,neon)
        else
            for _,sx in {-1,1} do
                for _,sz in {-1,1} do
                    part(cell,base*CF(sx*1.05,.95,sz*1.05),V(.5,1.7,.5),iron)
                    part(cell,base*CF(sx*1.05,1.9,sz*1.05),V(.36,.36,.36),Art.signal,neon)
                end
            end
        end
        plate.Color=rgb(42,20,18)
    end

    -- Static traps (!): dark recessed plate + crisp exclusive crimson X.
    local function drawTrap(cell,base,bId)
        local plate=part(cell,base*CF(0,.07,0)*R(0,0,math.pi/2),V(.14,4.8,4.8),ink,smooth)
        plate.Shape=Enum.PartType.Cylinder
        for _,angle in {-1,1} do
            part(cell,base*CF(0,.19,0)*R(0,angle*.785,0),V(3.85,.18,.48),Art.signal,neon)
        end
        local clampColor=if bId=="shifting" or bId=="overdrive" then iron elseif bId=="lightOnly" then violet else brass
        for _,sx in {-1,1} do
            for _,sz in {-1,1} do
                part(cell,base*CF(sx*1.9,.18,sz*1.9),V(.42,.2,.42),clampColor,smooth)
            end
        end
    end

    local function draw(id,ch,seed,isMimic)
        local cell=Instance.new("Folder",tiles)
        cell.Name=isMimic and "$M" or ch
        local base=CF(point(id))
        local d=math.floor((id-1)/7)
        local bId=Rules.biome(d,seed).id
        local safe=Rules.biomeRowSafe(d)

        -- Chasms (_): unmistakable dark negative space far below board surface.
        if ch=="_" then
            if bId=="molten" then
                part(cell,base*CF(0,-7.2,0),V(5.96,.4,5.96),rgb(138,44,16),smooth)
                for _,sz in {-1,1} do
                    part(cell,base*CF(0,-3.6,sz*2.82),V(5.96,6.4,.3),basalt,smooth)
                end
            elseif bId=="shifting" then
                part(cell,base*CF(0,-5.5,0),V(5.8,.32,.75),iron,smooth)
                part(cell,base*CF(0,-5.5,0),V(.75,.32,5.8),iron,smooth)
            elseif bId=="overdrive" then
                part(cell,base*CF(0,-5.5,0),V(.6,.22,5.8),iron,smooth)
            end
            return cell
        end

        if ch=="B" then
            local railColor=bId=="molten" and iron or brass
            for _,x in {-2,2} do part(cell,base*CF(x,-1,0),V(.18,.18,5.8),railColor) end
            return cell
        end

        -- Forbidden dark glass tiles in lightOnly (subtle muted violet cross, NO blinding neon).
        local darkGlass=bId=="lightOnly" and not safe and Rules.isDark(id) and ch~="_" and ch~="#" and ch~="D" and ch~="B" and ch~="=" and ch~="K" and ch~="G"
        if darkGlass then
            local plate=part(cell,base*CF(0,-.2,0),V(5.86,.4,5.86),rgb(36,30,54),glass)
            plate.Transparency=.28
            for _,angle in {-1,1} do
                part(cell,base*CF(0,.04,0)*R(0,angle*.785,0),V(3.8,.06,.18),rgb(112,82,158),smooth)
            end
            return cell
        end

        -- Calm matte walkable floor blocks with crisp checkerboard contrast.
        local underColor=if bId=="molten" then rgb(56,42,38) else rgb(54,48,44)
        part(cell,base*CF(0,-1.65,0),V(5.92,2.4,5.92),underColor,bId=="lightOnly" and slate or rust)
        local color,trim,mat=tilePalette(bId,id%2==0)
        part(cell,base*CF(0,-.32,0),V(5.94,.37,5.94),color:Lerp(trim,.25),mat)
        part(cell,base*CF(0,-.08,0),V(5.77,.16,5.77),color,mat)

        -- Subtle matte directional slide groove ONLY in shifting biome (zero neon on plain floors).
        if bId=="shifting" and not safe and ch=="." then
            for _,side in {-1,1} do
                part(cell,base*CF(0,.01,side*2.48),V(5.2,.04,.14),brass,smooth)
            end
        end

        if ch=="!" then
            drawTrap(cell,base,bId)
        elseif ch=="P" then
            drawTimed(cell,base,bId,true)
        elseif ch=="p" then
            drawTimed(cell,base,bId,false)
        elseif ch=="D" then
            drawBreakable(cell,base,bId)
        elseif ch=="G" then
            part(cell,base*CF(0,.08,0),V(5.95,.16,5.95),Art.bone,neon)
        elseif ch=="#" then
            drawWall(cell,base,bId,safe)
        elseif ch=="K" then
            part(cell,base*CF(0,.1,0),V(4,.25,4),ink)
            part(cell,base*CF(0,.27,0),V(3.4,.15,3.4),light,neon)
            part(cell,base*CF(0,.39,0),V(2.62,.12,2.62),ink)
            part(cell,base*CF(.45,1.26,0)*R(0,0,-.5),V(.32,2.1,.32),brass)
            part(cell,base*CF(.94,2.1,0),V(1,.7,.7),light,neon)
        elseif ch=="J" then
            local bezel=part(cell,base*CF(0,.08,0)*R(0,0,math.pi/2),V(.18,4.5,4.5),brass)
            bezel.Shape=Enum.PartType.Cylinder
            local ring=part(cell,base*CF(0,.14,0)*R(0,0,math.pi/2),V(.14,3.8,3.8),light,neon)
            ring.Shape=Enum.PartType.Cylinder
            local inner=part(cell,base*CF(0,.18,0)*R(0,0,math.pi/2),V(.12,2.55,2.55),ink)
            inner.Shape=Enum.PartType.Cylinder
            part(cell,base*CF(0,1.2,0)*R(.55,math.pi/4,.35),V(.95,.95,.95),light,neon)
        elseif ch=="j" then
            local bezel=part(cell,base*CF(0,.06,0)*R(0,0,math.pi/2),V(.14,4.2,4.2),iron)
            bezel.Shape=Enum.PartType.Cylinder
            local ring=part(cell,base*CF(0,.11,0)*R(0,0,math.pi/2),V(.08,3.1,3.1),rgb(52,66,62),smooth)
            ring.Shape=Enum.PartType.Cylinder
        elseif ch=="=" then
            local slatColor,slatMat=brass,wood
            if bId=="shifting" or bId=="overdrive" then slatColor,slatMat=iron,metal
            elseif bId=="molten" then slatColor,slatMat=rgb(112,72,52),rust
            elseif bId=="lightOnly" then slatColor,slatMat=rgb(196,182,232),glass end
            for i=-2,2 do
                local slat=part(cell,base*CF(0,.07,i*1.14),V(5.9,.15,1),slatColor,slatMat)
                if bId=="lightOnly" then slat.Transparency=.18 end
            end
        elseif ch=="F" then
            -- Matte dark cracks only (zero neon so crumbling tiles never look like traps!).
            local crackColor=if bId=="molten" then rgb(112,48,28) elseif bId=="lightOnly" then rgb(92,76,126) else rgb(32,26,24)
            for i=-2,2 do
                part(cell,base*CF(i,.06,i%2*.7)*R(0,i%2==0 and -.58 or .58,0),V(1.48,.08,.23),crackColor,smooth)
            end
        elseif ch=="$" then
            local pose=base*CF(0,1.3,0)*R(0,-math.pi/4,0)
            local coin=part(cell,pose,V(.4,2,2),rgb(245,186,54))
            coin.Shape=Enum.PartType.Cylinder
            if isMimic then
                part(cell,pose*CF(.23,0,0),V(.12,1.28,.4),Art.signal,neon)
                for _,fz in {-.36,.36} do
                    part(cell,pose*CF(.25,-.28,fz),V(.14,.28,.16),Art.bone)
                end
            else
                part(cell,pose*CF(.23,0,0),V(.1,1.18,.27),Art.bone,neon)
            end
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
        part(m,base*CF(0,-9,0),V(120,1,6),rgb(42,27,20),wood)
        local accent=brass:Lerp(Art.bone,math.floor(d/777)/10)
        local bId=Rules.biome(d,seed).id
        for _,side in {-1,1} do
            local edge=base*CF(side*22,-1.7,0)
            part(m,edge,V(2,3.3,6),ink)
            part(m,edge*CF(0,1.71,0),V(.22,.15,6),bId=="overdrive" and light or accent,bId=="overdrive" and neon or nil)

            if d%5==0 then
                part(m,edge*CF(0,1.8,0),V(1.7,.2,.4),d%25==0 and light or accent,neon)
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
            part(m,base*CF(-27,-1.3,0),V(8,.6,6),boss and Art.signal or light,neon)
            if boss then
                local total=d==41 and 2 or 3
                local lamps={}
                for i=1,total do
                    local lamp=part(m,base*CF(-22.8,1.2+(i-1)*1.4,0),V(.55,.9,.9),Art.signal,neon)
                    lamp.Shape=Enum.PartType.Ball
                    lamps[i]=lamp
                end
                watchers[d]={model=npc,lamps=lamps,home=home,currentCF=home,targetCF=home,total=total,charging=false}
            end
        end
        if d==7777 then
            for _,side in {-1,1} do
                part(m,base*CF(side*20,10,-3),V(2,20,2),Art.bone,neon)
            end
            part(m,base*CF(0,20,-3),V(42,2,2),Art.bone,neon)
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
        local flash=part(tiles,CFrame.lookAt((origin+target)*.5+V(0,1.2,0),target+V(0,1.2,0)),V(2.2,1.2,len),rgb(255,118,92),neon)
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
    local pressModel,pressTargetZ,pressCurZ
    local function ensurePress()
        if pressModel then return pressModel end
        local pm=Instance.new("Model")
        pm.Name="Пресс"
        local beam=part(pm,CF(0,2.1,0),V(44,4.2,2.6),basalt,rust)
        part(pm,CF(0,4.3,0),V(44.4,.35,2.9),Art.signal,neon)
        for i=-6,6 do
            part(pm,CF(i*3.2,.85,-1.55)*R(.4,0,0),V(1.6,1.6,.9),iron)
            part(pm,CF(i*3.2,2.2,-1.35),V(.8,2.2,.25),ember,smooth)
        end
        for _,sx in {-21.5,21.5} do
            part(pm,CF(sx,2.8,1.5),V(2.8,6.5,4.2),iron)
        end
        pm.PrimaryPart=beam
        pressModel=pm
        return pm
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
        if pressModel and pressModel.Parent and pressTargetZ then
            pressCurZ=pressCurZ and (pressCurZ+(pressTargetZ-pressCurZ)*math.min(1,dt*7)) or pressTargetZ
            local jitter=math.sin(os.clock()*42)*.08
            pressModel:PivotTo(CF(jitter,2.1,pressCurZ))
        end
    end)
    local previous,lastSeed
    local floor=part(tiles,CF(0,-11,0),V(220,1,450),rgb(39,26,20),wood)
    return function(state,boss,chaos)
        floor.Position=point(state.pos)-V(0,11,0)
        if state.seed~=lastSeed then
            for d,m in rails do m:Destroy() rails[d]=nil end
            table.clear(watchers)
            for id,c in cells do c:Destroy() cells[id]=nil end
            if pressModel then pressModel.Parent=nil pressCurZ=nil pressTargetZ=nil end
            previous=nil
            lastSeed=state.seed
        end
        local mimicSet={}
        if chaos and chaos.mimicCoins then
            for _,cid in chaos.mimicCoins do mimicSet[cid]=true end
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
                local isMimic=ch=="$" and mimicSet[id]==true
                local key=isMimic and "$M" or ch
                local old=cells[id]
                if not old or old.Name~=key then
                    if old then
                        if ch=="_" then slide(old,false) else old:Destroy() end
                    end
                    cells[id]=draw(id,ch,state.seed,isMimic)
                    if previous and d>previous or ch=="=" and old then slide(cells[id],true) end
                end
            end
        end
        if chaos and chaos.press and chaos.press.active then
            local pm=ensurePress()
            pressTargetZ=-6*chaos.press.row+2.8
            if not pm.Parent then
                pressCurZ=pressTargetZ+8
                pm:PivotTo(CF(0,2.1,pressCurZ))
                pm.Parent=tiles
            end
        elseif pressModel then
            pressModel.Parent=nil
            pressTargetZ=nil
            pressCurZ=nil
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
