-- Full-scale stage, separate from the playable board. Coordinates in studs.
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local PI=math.pi
local brass,edge,tarnish="ca8c41","ffcf79","684123"
local wood,oak,lacquer="47261b","743f26","1e1917"
local ink,paper,green,wine="201d1b","f7deac","193e37","852b28"
local metal,grain=Enum.Material.Metal,Enum.Material.Wood
local origin=V(-380,0,0)
local makePiece=require(script.Parent:WaitForChild("Pieces"))
local function build(skin)
    local stage=Instance.new("Model")
    stage.Name="Ход часов"
    local function piece(pose,w,h,d,color,material,shape,parent)
        local p=Instance.new("Part")
        p.Anchored,p.CanQuery,p.CanCollide,p.CanTouch=true,false,false,false
        p.Size=V(w,h,d)
        p.CFrame=pose+origin
        p.Material=material or Enum.Material.SmoothPlastic
        p.Color=typeof(color)=="Color3" and color or Color3.fromHex(color)
        p.Shape=shape or Enum.PartType.Block
        p.Parent=parent or stage
        return p
    end
    local function plate(pose,diameter,depth,c,parent)
        return piece(pose*R(0,PI/2,0),depth,diameter,diameter,c,metal,Enum.PartType.Cylinder,parent)
    end
    local function turned(pose,d,h,c,parent,mat)
        return piece(pose*R(0,0,PI/2),h,d,d,c,mat or metal,Enum.PartType.Cylinder,parent)
    end
    local function ball(pose,d,c,parent)
        return piece(pose,d,d,d,c,nil,Enum.PartType.Ball,parent)
    end
    local function group(pose,name)
        local m=Instance.new("Model",stage)
        m.Name=name
        m.WorldPivot=pose+origin
        return m
    end
    local function lamp(pos,tone,brightness,range)
        local holder=piece(pos,.1,.1,.1,ink)
        holder.Transparency=1
        local light=Instance.new("PointLight",holder)
        light.Color,light.Range,light.Brightness=Color3.fromHex(tone),range,brightness
        return light
    end
    -- The panelled back and a row of book bindings sit outside the focal plane.
    piece(F(0,8,-12),140,90,2,green,grain)
    for k=-2,2 do
        piece(F(0,k*7.4,-9),90,.57,5,wood,grain)
        piece(F(0,k*7.4,-6.45),90,.11,.15,brass)
    end
    for i=-22,22 do
        local x=i*1.42
        local h=4.25+((i+9)*13%9)*.28
        local binding=F(x,7.7+h/2,-8.4)
        piece(binding,1.34,h,3.1,({wine,ink,green,oak})[i%4+1],Enum.Material.Fabric)
        for _,y in {.42,.68,h-1.25} do
            piece(binding*F(0,y-h/2,1.55),1.32,.09,.06,brass)
        end
    end
    for j=-8,10 do
        piece(F(0,-.69,j*3),110,1,2.98,j%2==0 and wood or oak,grain)
    end
    -- Clock case. A turned pediment with a small winding finial.
    local face=F(0,9.05,0)
    piece(F(0,4.5,-1.65),11.4,9.1,2.8,wood,grain)
    plate(face*F(0,0,-1.45),11.4,3,wood).Material=grain
    piece(F(0,3,-.16),6,6,.14,lacquer)
    for _,side in {-1,1} do
        local x=side*4.9
        turned(F(x,2.45,.3),1.12,4.69,oak,nil,grain)
        for _,y in {.76,1.04,4.17,4.45} do
            turned(F(x,y,.44),1.38,.22,brass)
        end
        for j=-1,1 do
            piece(F(x+j*.29,2.6,.88),.045,3.1,.055,tarnish)
        end
    end
    for i,w in {13.2,12.9,12.4,12.2} do
        piece(F(0,-.3+i*.28,-.65),w,.29,4.08-i*.18,i==2 and brass or wood,i==2 and metal or grain)
    end
    for i,d in {1.57,1.18,.89,.64,1.1} do turned(F(0,14.38+i*.22,0),d,.22,brass) end
    ball(F(0,15.9,0),1.14,brass)
    for _,s in {-1,1} do
        local x=s*4.9
        turned(F(x,4.57,.3),1.49,.09,edge)
        turned(F(x,4.73,.3),1.22,.25,oak,nil,grain)
        turned(F(x,4.9,.3),1.02,.13,brass)
        ball(F(x,5.08,.3),.73,brass)
    end
    -- Recessed enamel chapter ring.
    for j,a in {{11.46,oak},{11.15,brass},{10.89,tarnish},{10.72,edge},{10.47,ink},
            {10.05,brass},{9.89,paper},{9.44,tarnish},{9.37,paper},{6.44,brass},{6.32,tarnish},{6.22,"efd299"}} do
        local p=plate(face*F(0,0,.12+j*.065),a[1],.1,a[2])
        if a[2]==paper or j==12 then p.Material=Enum.Material.SmoothPlastic end
    end
    for i=0,59 do
        local hour=i%5==0
        local a=face*R(0,0,-i*PI/30)
        piece(a*F(0,4.57,.76),hour and .115 or .052,hour and .44 or .2,.05,ink)
        if hour then
            piece(a*F(0,5.12,.52)*R(0,0,PI/4),.18,.18,.13,edge,metal)
        end
    end
    -- Roman chapter markers laid out on the dial rather than screen space.
    local dial=piece(face*F(0,0,.79),9.9,9.9,.02,ink)
    dial.Transparency=1
    local surface=Instance.new("SurfaceGui",dial)
    surface.Face=Enum.NormalId.Back
    surface.CanvasSize=Vector2.new(1000,1000)
    surface.LightInfluence=.82
    for i,s in {"XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"} do
        local a=(i-1)*PI/6
        local t=Instance.new("TextLabel",surface)
        t.BackgroundTransparency=1
        t.Size=UDim2.fromOffset(177,100)
        t.AnchorPoint=Vector2.new(.5,.5)
        t.Position=UDim2.fromOffset(500+386*math.sin(a),500-386*math.cos(a))
        t.Rotation=(i-1)*30+((i>=5 and i<=9) and 180 or 0)
        t.Font=Enum.Font.Garamond
        t.TextSize=96
        t.TextColor3=Color3.fromHex(ink)
        t.Text=s:gsub("III","I I I"):gsub("II","I I")
    end
    -- A small sunburst engraved on the inner dial.
    for i=1,36 do
        local radius=i%3==0 and 1.28 or .68
        piece(face*R(0,0,i*PI/18)*F(0,1.57+radius*.5,.86),.035,radius,.035,"aa763b")
    end
    local rotors={}
    local function wheel(pose,r,n,speed)
        local gear=group(pose,"Колесо")
        local function disk(d,z,c)
            plate(pose*F(0,0,z),d,.18,c,gear)
        end
        disk(2*r,0,tarnish)
        disk(1.94*r,.1,brass)
        disk(1.66*r,.21,ink)
        for i=1,n do
            local frame=pose*R(0,0,i*2*PI/n)
            piece(frame*F(0,r,0),r*PI/n,r*.25,.29,brass,metal,nil,gear)
        end
        for i=1,3 do
            piece(pose*R(0,0,i*PI/3)*F(0,0,.31),r*.115,r*1.73,.13,brass,metal,nil,gear)
        end
        disk(.58*r,.39,edge)
        disk(.35*r,.48,tarnish)
        disk(.2*r,.56,brass)
        table.insert(rotors,{gear,pose+origin,speed})
    end
    wheel(F(-7.12,6.65,-1.4),2.6,24,.15)
    wheel(F(-6.93,2.55,-1.18),1.37,12,-.30)
    wheel(F(7.35,6,-1.28),2.84,24,-.15)
    wheel(F(6.57,10.57,-1.74),1.7,14,.257)
    wheel(face*F(0,0,.97),1.42,20,-.17)
    local pend=F(0,4.3,.48)
    local swing=group(pend,"Маятник")
    piece(pend*F(0,-1.15,0),.16,2.7,.14,brass,metal,nil,swing)
    for i,d in {1.59,1.42,1.33} do
        plate(pend*F(0,-2.32,.12*i),d,.19,i==2 and tarnish or brass,swing)
    end
    local function hand(angle,length,width,z,c)
        local pose=face*F(0,0,z)*R(0,0,-angle)
        piece(pose*F(0,(length-.75)/2,0),width,length+.75,.09,c,metal)
        piece(pose*F(0,length-.39,0)*R(0,0,PI/4),width*2,width*2,.1,c)
        plate(pose*F(0,length*.7,0),width*3,.14,c)
        plate(pose*F(0,length*.7,.066),width*1.66,.1,brass)
    end
    hand(-PI*.306,3.19,.24,1.63,ink)
    hand(PI/3,4.37,.17,1.77,ink)
    local sweep=piece(face,.073,5.96,.06,wine)
    plate(face*F(0,0,2.04),.59,.22,brass)
    plate(face*F(0,0,2.17),.26,.11,ink)
    -- Reading lamp with an enamel shade.
    local function readingLight(x,y,z)
        local base=F(x,y,z)
        turned(base*F(0,7,0),.17,13,ink)
        for i,d in {1.18,.76,1.32,1.45,2.1,2.85,3.6,4.28,4.5} do
            turned(base*F(0,2.25-.25*i,0),d,.29,(i==9 or i==3) and brass or green)
        end
        turned(base*F(0,-.18,0),4,.1,"ffd186",nil,Enum.Material.Neon)
        ball(base*F(0,-.36,0),1.1,"ffd48b").Material=Enum.Material.Neon
        return lamp(base*F(0,-1.08,0),"ffbe6e",2.1,15)
    end
    local bulb=readingLight(-6.9,15.45,2)
    lamp(F(3.9,9.5,6),"ffe7c2",.50,14)
    lamp(F(8.9,2.6,2),"ffac56",.82,10)
    lamp(F(5,6,10),"ffd195",.56,8)
    lamp(F(-5.3,6.8,11),"ffdfb1",.91,12)
    -- A travel board on green felt, with a pawn paused mid-journey.
    local board=F(-1.75,.04,8)*R(0,-.24,0)
    piece(board,13.7,.46,10.6,wood,grain)
    piece(board*F(0,.25,0),13.3,.08,10.2,brass,metal)
    piece(board*F(0,.3,0),13.15,.07,10,green)
    for x=1,8 do
        for j=1,6 do
            piece(board*F((x-4.5)*1.55,.36,(j-3.5)*1.55),1.54,.12,1.54,
                (x+j)%2==0 and "cca273" or "304738",grain)
        end
    end
    for j=1,3 do
        local cover=F(7.3,j*.89-.63,5.05)*R(0,.14*j-.45,0)
        local leather=({wine,green,wood})[j]
        for _,h in {-1,1} do piece(cover*F(0,.34*h,0),6.1,.13,4.3,leather,grain) end
        piece(cover,5.8,.62,4.1,"d8b580",grain)
        piece(cover*F(0,0,2.06),6.05,.8,.23,leather)
        for _,x in {-2.56,-2.28,2.28,2.56} do
            piece(cover*F(x,0,2.19),.08,.78,.06,brass)
        end
        piece(cover*F(0,0,2.19),2.35,.37,.04,brass)
        piece(cover*F(0,0,2.22),2.22,.29,.04,leather)
    end
    -- Inkwell and quill.
    local well=F(6.35,2.77,5.3)
    for i,d in {1.74,1.58,1.45,.88,1.02} do
        turned(well*F(0,.29*i,0),d,.31,i==5 and brass or ink)
    end
    local quill=well*F(0,1.5,0)*R(0,.25,-.44)
    piece(quill*F(0,2.25,0),.08,4.6,.09,brass)
    for i=1,17 do
        local w=.19+.73*math.sin(i*PI/17)^.75
        piece(quill*F(.13,i*.195+1.16,0)*R(0,0,.25),w,.24,.1,i%3==0 and "ca9b62" or paper)
    end
    -- Turned pawn with a travelling scarf. Keep its actual base on the square.
    local pos=board*F(-.775,.425,.775)*R(0,-.10,0)
    for i=1,3 do
        local shadow=turned(pos*F(i*.08,.006+i*.004,-i*.12),2.72+i*.38,.018,ink,nil,Enum.Material.SmoothPlastic)
        shadow.Transparency=.76
        shadow.CastShadow=false
    end
    local function classicPawn()
        local tint=Color3.fromHex("fff0c7")
        local pawn=group(pos,"Путник")
        for i,a in {{2.91,.22,ink},{2.78,.14,brass},{2.65,.2},{2.37,.22},{1.99,.14},{1.83,.15,brass}} do
            local y=({.11,.29,.46,.65,.83,.975})[i]
            turned(pos*F(0,y,0),a[1],a[2],a[3] or tint,pawn,Enum.Material.SmoothPlastic)
        end
        for i=0,12 do
            turned(pos*F(0,1.12+i*.125,0),1.06+.61*(1-i/12)^2,.14,tint,pawn,Enum.Material.SmoothPlastic)
        end
        turned(pos*F(0,2.61,0),1.68,.18,brass,pawn)
        turned(pos*F(0,2.75,0),1.89,.17,tint,pawn,Enum.Material.SmoothPlastic)
        for i=1,3 do
            turned(pos*F(0,2.85+i*.126,0)*R(.04*i,0,-.08),1.85-.08*i,.22,"9f2e23",pawn,Enum.Material.Fabric)
        end
        ball(pos*F(.87,2.99,.37),.56,wine,pawn)
        for i=1,7 do
            piece(pos*F(.87+i*.21,2.95-i*.11,.37-.17*i)*R(.26,.48,-.36),.42,.53,.19,i==6 and brass or wine,Enum.Material.Fabric,nil,pawn)
        end
        local head=pos*F(0,4.16,0)
        ball(head,2.43,tint,pawn)
        local eyes={}
        for _,s in {-1,1} do
            local eye=head*F(s*.44,.05,1.1)
            table.insert(eyes,ball(eye,.29,ink,pawn))
            table.insert(eyes,ball(eye*F(-.04,.05,.135),.071,paper,pawn))
        end
        return pawn,eyes
    end
    local pawn,eyes
    if skin.style=="classic" then
        pawn,eyes=classicPawn()
    else
        pawn=makePiece(1,false,nil,nil,skin,stage)
        pawn:PivotTo(pos+origin)
        eyes={}
        for _,p in pawn:GetChildren() do
            if p.Name=="Eye" then table.insert(eyes,p) end
        end
    end
    -- Fallen pieces of the movement on the felt mat.
    for _,a in {{5,10,1.23},{7.2,11,.79},{-8,6,1.56}} do
        local pivot=F(a[1],-.04,a[2])
        turned(pivot,a[3]*2,.23,brass)
        turned(pivot*F(0,.13,0),a[3]*1.25,.09,tarnish)
        for i=1,14 do
            piece(pivot*R(0,i*PI/7,0)*F(a[3],0,0),.4,.21,.19,brass,metal)
        end
    end
    local motes=Instance.new("ParticleEmitter")
    motes.Texture="rbxasset://textures/particles/sparkles_main.dds"
    motes.Color=ColorSequence.new(Color3.fromHex("ffdb96"))
    motes.Size=NumberSequence.new(.12)
    motes.LightEmission=.64
    motes.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.4,.26),NumberSequenceKeypoint.new(1,1)})
    motes.Speed=NumberRange.new(.18,.56)
    motes.Lifetime=NumberRange.new(5,9)
    motes.Rate=16
    motes.SpreadAngle=Vector2.new(145,145)
    local emitter=piece(F(-1,7,7),23,16,9,ink)
    emitter.Transparency=1
    motes.Parent=emitter
    local function animate(t)
        for _,rotor in rotors do rotor[1]:PivotTo(rotor[2]*R(0,0,t*rotor[3])) end
        swing:PivotTo((pend+origin)*R(0,0,.39*math.sin(t*PI)))
        local phase=t%1
        local tick=math.floor(t)+1-math.exp(-phase*26)*math.cos(phase*29)
        sweep.CFrame=(face+origin)*R(0,0,-tick*PI/30)*F(0,1.55,1.92)
        pawn:PivotTo((pos+origin)*R(0,.1*math.sin(.88*t),.023*math.sin(1.75*t)))
        local shut=t%4.7<.124
        for i,p in eyes do p.Transparency=shut and 1 or 0 end
        bulb.Brightness=1.28+.055*math.sin(t*3.1)
    end
    return stage,animate,origin
end
return build
