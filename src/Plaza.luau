-- Local scenery for the floating chess courtyard.
local V,CF,R = Vector3.new,CFrame.new,CFrame.Angles
local navy,cream,gold,teal,rose = 0x393631,0xdec399,0xb18a54,0x505c4e,0x672c20
local function build(origin)
    local model = Instance.new("Model")
    model.Name = "Королевская площадь"
    local function part(x,y,z,w,h,d,c,rotation,shape)
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanQuery = true,false,false
        p.Color = Color3.fromHex(string.format("%06x",c))
        p.Size = V(w,h,d)
        p.CFrame = CF(origin+V(x,y,z))*(rotation or CF())
        p.Shape = shape or Enum.PartType.Block
        p.Material = if c==gold then Enum.Material.Metal elseif c==navy then Enum.Material.Slate
            elseif c==rose then Enum.Material.WoodPlanks else Enum.Material.Wood
        p.Parent = model
        return p
    end
    local function ball(x,y,z,w,c)
        return part(x,y,z,w,w,w,c,nil,Enum.PartType.Ball)
    end
    local function disc(x,y,z,w,h,c)
        return part(x,y,z,h,w,w,c,R(0,0,math.pi/2),Enum.PartType.Cylinder)
    end
    for i=-5,5 do
        for j=-4,4 do
            if math.abs(i)+math.abs(j) <= 8 then
                local edge = math.abs(i)==5 or math.abs(j)==4
                local color = if edge then navy elseif (i+j)%2==0 then cream else teal
                part(i*4,-.54,j*4,3.98,1.06,3.98,color)
                part(i*4,-2.36,j*4,3.96,2.4,3.96,navy)
                if edge then part(i*4,-1.13,j*4,4,.21,4,gold) end
            end
        end
    end
    for _,s in {-1,1} do
        for _,z in {-14,4,13} do
            local x = s*(z==4 and 20 or 17)
            -- Wind-bent thorn trees growing through the rim.
            local function branch(a,b,r)
                local m=(a+b)*.5
                part(m.X,m.Y,m.Z,r,r,(b-a).Magnitude,navy,CFrame.lookAt(a,b).Rotation)
            end
            local base=V(x,0,z)
            local bend=V(s*.65,3.5,.4)
            branch(base,base+bend,.77)
            local tip=base+V(-s*.65,6,-.6)
            branch(base+bend,tip,.45)
            branch(tip,tip+V(-s*.45,2.1,1),.26)
            branch(tip,tip+V(s*1.6,1.6,-1),.2)
            for _,side in {-1,1} do
                local endPoint=base+bend+V(side*2.15,1,1.1*side)
                branch(base+bend,endPoint,.36)
                branch(endPoint,endPoint+V(side*.48,2,-.4),.24)
                branch(endPoint,endPoint+V(side*1.4,.74,.5),.17)
            end
        end
        for _,z in {-6,11} do
            local x = s*(z==11 and 9 or 18.5)
            disc(x,.48,z,1.45,.95,navy)
            disc(x,2.5,z,.38,4,gold)
            disc(x,4.4,z,1.55,.45,navy)
            local bulb=part(x,5.3,z,1.02,1.54,1.02,0xff9a47,R(0,.785,0))
            bulb.Material=Enum.Material.Neon
            local light=Instance.new("PointLight",bulb)
            light.Color=bulb.Color
            light.Range,light.Brightness=10,1.25
            disc(x,6.18,z,1.45,.36,navy)
            ball(x,6.6,z,.6,gold)
        end
        -- Battlements behind the gate
        for _,x in {6,11} do
            local h = x==6 and 10 or 7
            disc(x*s,h/2,-15,4,h,navy)
            for y=1,h-2,2 do disc(x*s,y,-15,4.05,.14,0x505346) end
            part(x*s,h-2.6,-13.02,.52,1.9,.13,0xffce88).Material=Enum.Material.Neon
            disc(x*s,h,-15,4.5,.7,gold)
            disc(x*s,h-.8,-15,4.1,.9,navy)
            for i=1,6 do
                local a=i*math.pi/3
                part(x*s+1.62*math.cos(a),h+.84,-15+1.62*math.sin(a),1.1,1.1,1.1,navy,R(0,-a,0))
            end
            disc(x*s,h+2,-15,.18,4,navy)
            part(x*s+s*1.35,h+3,-15,2.65,1.45,.15,rose)
        end
    end
    part(0,5,-12,1.6,11.4,11.4,navy,R(0,math.pi/2,0),Enum.PartType.Cylinder)
    part(0,5,-11.1,.24,9.2,9.2,cream,R(0,math.pi/2,0),Enum.PartType.Cylinder)
    for i=0,23 do
        local a=i*math.pi/12
        part(5.1*math.sin(a),5+5.1*math.cos(a),-11.2,1.26,.85,.85,i%2==0 and gold or navy,R(0,0,-a))
        part(3.96*math.sin(a),5+3.96*math.cos(a),-10.9,.2,i%2==0 and .86 or .35,.12,navy,R(0,0,-a))
    end
    part(-1,5.78,-10.65,.42,3,.2,navy,R(0,0,.91))
    local hand=part(0,6.6,-10.5,.23,3.9,.15,rose)
    ball(0,5,-10.25,.84,gold)
    -- Striped market stand and counter
    for _,x in {-17,-9} do part(x,3.65,-4,.42,7.3,.42,gold) end
    for i=-4,4 do
        local c=i%2==0 and rose or cream
        part(-13+i*1.1,7.2,-4,1.1,.5,5,c,R(.22,0,0))
        ball(-13+i*1.1,6.56,-1.6,1.11,c)
    end
    part(-13,1,-1,8.6,2,1.5,rose)
    part(-13,2,-1,9,.35,1.9,gold)
    for i,c in {0x95bda5,0xce9277,0xb3a5bd} do ball(-17+i,2.62,-1,.88,c) end
    -- Trophy podium, circular spawn medallion
    for i=1,3 do
        local h=({2,3.5,1.25})[i]
        part(4+i*2.35,h/2,12,2.28,h,2.5,navy)
        part(4+i*2.35,h,12,2.34,.3,2.6,gold)
    end
    for _,r in {{9,navy},{8.5,gold},{8,teal},{6.9,navy}} do
        disc(0,.05+(9-r[1])*.045,6,r[1],.09,r[2])
    end
    for i=1,8 do
        local a=i*math.pi/4
        part(2.9*math.sin(a),.21,6+2.9*math.cos(a),.47,.07,.47,gold,R(0,a+.785,0))
    end
    model.Parent=workspace
    return model,function(now)
        hand.CFrame=CF(origin+V(0,5,-10.5))*R(0,0,-math.floor(now)*math.pi/30)*CF(0,1.53,0)
    end
end
return build
