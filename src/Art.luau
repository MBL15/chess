-- Visual treatment shared by the plaza and board.
local Art = {}
local rgb,V,CF,R = Color3.fromRGB,Vector3.new,CFrame.new,CFrame.Angles
Art.ink = rgb(24,26,25)
Art.bone = rgb(245,231,193)
Art.brass = rgb(204,166,107)
Art.signal = rgb(207,59,39)
Art.jade = rgb(48,98,79)

local function stroke(obj,c,width)
    local line=Instance.new("UIStroke")
    line.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    line.Color,line.Thickness=c,width
    line.Parent=obj
end

function Art.plate(obj)
    obj.Font=Enum.Font.Code
    obj.TextColor3=Art.bone
    Instance.new("UICorner",obj).CornerRadius=UDim.new(0,3)
    stroke(obj,rgb(123,99,69),1.5)
    local gradient=Instance.new("UIGradient")
    gradient.Rotation=90
    gradient.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,rgb(255,255,255)),
        ColorSequenceKeypoint.new(.09,rgb(238,237,221)),
        ColorSequenceKeypoint.new(.94,rgb(202,198,186)),
        ColorSequenceKeypoint.new(1,rgb(167,150,132)),
    })
    gradient.Parent=obj
end

local function box(parent,x,y,w,h,c)
    local p=Instance.new("Frame")
    p.AnchorPoint=Vector2.new(.5,.5)
    p.Position=UDim2.fromScale(x,y)
    p.Size=UDim2.fromScale(w,h)
    p.BorderSizePixel=0
    p.BackgroundColor3=c
    p.Parent=parent
    return p
end
local function round(p)
    Instance.new("UICorner",p).CornerRadius=UDim.new(.5,0)
    return p
end
local function text(parent,x,y,w,h,caption,c)
    local t=Instance.new("TextLabel")
    t.AnchorPoint=Vector2.new(.5,.5)
    t.Position=UDim2.fromScale(x,y)
    t.Size=UDim2.fromScale(w,h)
    t.BackgroundTransparency=1
    t.Font=Enum.Font.Code
    t.TextScaled=true
    t.TextColor3=c
    t.Text=caption
    t.Parent=parent
    return t
end

function Art.instruments(gui)
    local root=box(gui,.5,.5,1,1,Art.ink)
    root.BackgroundTransparency=1
    root.Visible=false
    local dial=round(box(root,.095,.46,0,0,Art.ink))
    stroke(dial,Art.brass,2)
    local face=round(box(dial,.5,.5,.86,.86,rgb(218,194,149)))
    stroke(face,rgb(109,86,52),3)
    for i=0,39 do
        local a=i*math.pi/20
        local tick=box(face,.5+.435*math.sin(a),.5-.435*math.cos(a),.014,i%5==0 and .093 or .042,Art.ink)
        tick.Rotation=i*9
    end
    -- Rotate about a fixed axle rather than the centre of the needle.
    local axle=box(face,.5,.5,1,1,Art.ink)
    axle.BackgroundTransparency=1
    local needle=box(axle,.5,.5,.024,.39,Art.signal)
    needle.AnchorPoint=Vector2.new(.5,1)
    round(box(face,.5,.5,.105,.105,Art.ink))
    local counter=box(face,.5,.685,.45,.2,Art.ink)
    local count=text(counter,.5,.5,.95,.9,"00",Art.bone)
    text(dial,.5,1.17,.92,.16,"Х О Д Ы",Art.ink)
    local card=box(root,.905,.46,0,0,Art.ink)
    stroke(card,Art.brass,2)
    text(card,.5,.19,.91,.16,"КЛЕТКА",Art.brass)
    local cell=text(card,.5,.51,.85,.39,"D2",Art.bone)
    box(card,.5,.745,.84,.013,Art.brass)
    local name=text(card,.5,.87,.9,.16,"",Art.bone)
    return function(active,steps,square,form)
        local size=root.AbsoluteSize
        local d=math.min(146,size.X*.155,size.Y*.26)
        root.Visible=active and d>86 and size.X>size.Y*1.27
        if not root.Visible then return end
        dial.Size=UDim2.fromOffset(d,d)
        card.Size=UDim2.fromOffset(d*.82,d)
        count.Text=string.format("%02d",steps)
        axle.Rotation=(steps%40)*9
        cell.Text=square
        name.Text=form
    end
end

function Art.scenery(gui)
    local lighting=game:GetService("Lighting")
    lighting.ClockTime=15
    lighting.Brightness=2.1
    lighting.Ambient=rgb(105,103,98)
    lighting.OutdoorAmbient=rgb(143,149,141)
    lighting.GlobalShadows=true
    local grade=Instance.new("ColorCorrectionEffect")
    grade.Contrast=.085
    grade.Saturation=-.24
    grade.TintColor=rgb(255,249,234)
    grade.Parent=lighting
    local overlay=Instance.new("ScreenGui")
    overlay.Name="Lens"
    overlay.IgnoreGuiInset=true
    overlay.DisplayOrder=-1
    overlay.ResetOnSpawn=false
    overlay.Parent=gui.Parent
    for _,angle in {0,90} do
        local shade=box(overlay,.5,.5,1,1,rgb(27,30,26))
        local g=Instance.new("UIGradient")
        g.Rotation=angle
        g.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,.68),NumberSequenceKeypoint.new(.21,1),
            NumberSequenceKeypoint.new(.79,1),NumberSequenceKeypoint.new(1,.68)})
        g.Parent=shade
    end
    local group=Instance.new("Folder")
    group.Name="Basalt"
    group.Parent=workspace
    local random=Random.new(147)
    local function rock(pos,size,color,rotation)
        local p=Instance.new("Part")
        p.Anchored,p.CanCollide,p.CanQuery,p.CastShadow=true,false,false,false
        p.Material=Enum.Material.Slate
        p.Size=size
        p.Color=color
        p.CFrame=CF(pos)*rotation
        p.Parent=group
        return p
    end
    -- A milky, layered cloud bank below both islands.
    local mist=rock(V(90,-58,0),V(900,1,900),rgb(158,195,192),CF())
    mist.Material=Enum.Material.SmoothPlastic
    for _,cx in {0,180} do
        for i=1,42 do
            local x,z=random:NextNumber(-100,100),random:NextNumber(-170,45)
            local p=rock(V(cx+x,-42+random:NextNumber(-9,9),z),V(random:NextNumber(27,81),8,random:NextNumber(12,39)),rgb(233,237,216),R(0,.15,0))
            Instance.new("SpecialMesh",p).MeshType=Enum.MeshType.Sphere
            p.Material=Enum.Material.SmoothPlastic
            p.Transparency=random:NextNumber(.54,.79)
        end
        local w,h=if cx==0 then 21 else 22,if cx==0 then 21 else 18
        for side=0,3 do
            local basis=R(0,math.pi/2*side,0)
            local length=side%2==0 and w or h
            local edge=side%2==0 and h or w
            for i=-length+1,length,2 do
                local depth=random:NextNumber(4,9)
                local out=edge+1.25
                if cx~=0 and math.abs(i)>length-4 then out-=2 end
                local v=V(cx,0,0)+basis*V(i,-depth*.5-.8,out)
                local tone=random:NextInteger(43,83)
                rock(v,V(2.9,depth,3.8),rgb(tone-6,tone,tone-2),basis*R(.12,random:NextNumber(-.4,.4),.12))
                rock(v+V(0,depth*.5,0),V(2.35,1.8,2.4),rgb(tone+23,tone+27,tone+17),
                    basis*R(random:NextNumber(-.6,.6),.42,random:NextNumber(-.5,.5)))
            end
        end
    end
    for _,p in workspace:WaitForChild("Board"):GetChildren() do
        if tonumber(p.Name) then p.Material=Enum.Material.Marble
        elseif p.Name=="Trim" then p.Material=Enum.Material.Metal
        else p.Material=Enum.Material.Slate end
    end
end
return Art
