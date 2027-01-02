-- Local coordinates in the workshop face the diagonal camera.
local V,CF,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local metal,wood,rust=Enum.Material.Metal,Enum.Material.Wood,Enum.Material.CorrodedMetal
local neon=Enum.Material.Neon
local iron,black,copper=rgb(64,63,54),rgb(23,23,20),rgb(139,84,48)
local red,amber=rgb(199,130,57),rgb(255,176,90)
local barrel=R(0,0,math.pi/2)
local toward=R(0,math.pi/2,0)

local function room(origin,w,d)
    local group=Instance.new("Model")
    group.Name="Часовая мастерская"
    local front=CF(origin)*R(0,math.pi/4,0)
    local rng=Random.new(147)
    local function part(pose,size,tint,material,cylinder)
        local p=Instance.new("Part")
        p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch=true,false,false,false
        p.Material=material or metal
        p.Color=tint
        if cylinder then p.Shape=Enum.PartType.Cylinder end
        p.Size=size
        p.CFrame=front*pose
        p.Parent=group
        return p
    end
    local function disc(pose,length,diameter,tint,material)
        return part(pose,V(length,diameter,diameter),tint,material,true)
    end
    local function lamp(p,color,power,range)
        local light=Instance.new("PointLight")
        light.Color,light.Brightness,light.Range=color,power,range
        light.Parent=p
        return light
    end
    local function wire(a,b,sag,radius)
        local prev=a
        for n=1,10 do
            local t=n/10
            local p=a:Lerp(b,t)-V(0,sag*4*t*(1-t),0)
            local length=(prev-p).Magnitude
            disc(CFrame.lookAt((p+prev)*.5,p)*toward,length+.07,radius,black)
            prev=p
        end
    end

    -- The oak workbench and a recessed black tray under the gaps.
    for i=-10,10 do
        local c=rng:NextInteger(85,118)
        part(CF(0,-4,i*4.5),V(150,1.8,4.46),rgb(c,c*.64,c*.41),wood)
    end
    local board=R(0,-math.pi/4,0)
    part(board*CF(0,-2.91,0),V(w*2+.4,.38,d*2+.4),rgb(14,12,10),Enum.Material.Slate)
    for i=0,3 do
        local side=board*R(0,i*math.pi/2,0)
        local length,edge=if i%2==0 then w else d,if i%2==0 then d else w
        local rail=side*CF(0,-1.62,edge+1.25)
        part(rail,V(2*length+2.5,3.2,2.52),rgb(78,47,30),wood)
        part(rail*CF(0,1.62,-1.05),V(length*2+.32,.1,.23),rgb(202,145,73))
        part(rail*CF(0,1.62,.97),V(length*2+4.5,.1,.15),copper)
        for j=-3,3 do
            local pos=rail*CF((length-1)*j/3,1.64,0)
            disc(pos*barrel,.13,.62,iron)
            part(pos*R(0,j*1.83,0)*CF(0,.08,0),V(.5,.04,.11),black)
        end
        for sign=-1,1,2 do
            part(rail*CF((length+.45)*sign,0,0),V(1.7,3.34,2.65),iron,rust)
        end
    end
    -- Machinery behind the workbench, grazing red light on the pipes.
    part(CF(0,5,-39),V(200,100,2),rgb(27,53,44),Enum.Material.Concrete)
    for i=-9,9 do
        part(CF(i*7,8,-37.4),V(.46,45,.8),iron,rust)
    end
    for _,y in {-.6,1.6,13} do
        disc(CF(0,y,-34),134,1.4,copper,rust)
        for x=-56,56,8 do disc(CF(x,y,-34),.6,1.87,iron) end
    end
    for _,s in {-1,1} do
        local x=s*24
        disc(CF(x,8,-31)*barrel,35,3.4,iron,rust)
        for y=0,21,7 do disc(CF(x,y,-31)*barrel,1,4.5,iron) end
        local panel=CF(s*13,6.8,-34.9)
        part(panel,V(10,7,3),iron,rust)
        part(panel*CF(0,0,1.55),V(9,6,.17),black)
        for i=-3,3 do
            part(panel*CF(i,1,1.7),V(.45,2.4,.15),iron)
            part(panel*CF(i,-1.44,1.77),V(.5,.44,.28),i%3==0 and red or copper,i%3==0 and neon or metal)
        end
        local strip=part(CF(17*s,1.8,-29),V(8,.42,.42),red,neon)
        lamp(strip,red,.65,14)
        wire(V(0,17,-37),V(x,12,-30),6,.22)
        wire(V(x,14,-30),V(43*s,21,-24),11,.37)
        -- Suspended enamel lamps flanking the table.
        local light=CF(s*27,6,-14)
        disc(light*CF(0,13,0)*barrel,25,.2,black)
        disc(light*CF(0,1.85,0)*barrel,1.8,1.55,copper,rust)
        for j=0,4 do
            disc(light*CF(0,1.06-j*.36,0)*barrel,.4,2.5+j*.87,iron)
        end
        local bulb=disc(light*CF(0,-.55,0)*barrel,.32,5.48,amber,neon)
        lamp(bulb,amber,1,21)
        -- Spare cogs and cable loops on the table.
        for n=1,3 do
            local hub=CF((24+n*2)*s,-2.85,5+n*3)
            local r=1+n*.48
            disc(hub*barrel,.44,r*2,copper,rust)
            disc(hub*CF(0,.25,0)*barrel,.08,r*1.2,black)
            disc(hub*CF(0,.32,0)*barrel,.2,r*.46,iron)
            for k=0,11 do
                part(hub*R(0,k*math.pi/6,0)*CF(0,0,r),V(r*.26,.4,.76),iron,rust)
            end
        end
        wire(V(37*s,-2.8,-16),V(22*s,-2.8,15),0,.46)
    end
    -- Diffuse overhead source. Nothing obstructs the camera ray.
    local fixture=part(CF(0,23,1),V(1,1,1),black)
    fixture.Transparency=1
    local key=Instance.new("SpotLight")
    key.Face=Enum.NormalId.Bottom
    key.Color=rgb(255,218,162)
    key.Range,key.Angle,key.Brightness=52,107,1.6
    key.Shadows=true
    key.Parent=fixture
    local bounce=part(CF(7,11,14),V(1,1,1),black)
    bounce.Transparency=1
    lamp(bounce,rgb(170,193,166),1.1,33)
    group.Parent=workspace
end

return function()
    room(V(180,0,0),22,18)
end
