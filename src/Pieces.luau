local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local ivory = Color3.fromRGB(255,244,206)
local gold = Color3.fromRGB(180,141,83)
local ink = Color3.fromRGB(24,22,19)
local teal = Color3.fromRGB(48,63,52)

return function(form, enemy, tint, aggressive)
    local model = Instance.new("Model")
    model.Name = enemy and "Guard" or "Hero"
    local angry = if aggressive == nil then enemy else aggressive
    local body = enemy and (angry and Color3.fromRGB(48,26,24) or Color3.fromRGB(39,35,32)) or tint or ivory
    local function part(size, offset, color, shape)
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.Size = size
        p.CFrame = offset
        p.Color = color
        p.Material = if color==gold then Enum.Material.Metal elseif color==body then Enum.Material.Wood else Enum.Material.SmoothPlastic
        p.Shape = shape or Enum.PartType.Block
        p.Parent = model
        return p
    end
    local function disc(y,w,h,color)
        return part(V(h,w,w),CF(0,y,0)*rot(0,0,math.pi/2),color,Enum.PartType.Cylinder)
    end
    local function ball(x,y,z,d,color)
        return part(V(d,d,d),CF(x,y,z),color,Enum.PartType.Ball)
    end
    disc(.18,3.45,.32,ink)
    disc(.39,3.36,.12,enemy and angry and Color3.fromRGB(204,40,22) or gold)
    disc(.56,3.16,.22,body)
    disc(.72,2.77,.16,body)
    local eyeY,eyeZ = 2.7,1.1
    if form == 1 then
        for i=0,6 do disc(.86+i*.18,1.34+.85*(1-i/6)^2,.2,body) end
        disc(2.07,2.06,.17,gold)
        disc(2.22,2.25,.17,body)
        ball(0,3.26,0,2.35,body)
        eyeY,eyeZ=3.36,1.02
    elseif form == 2 then
        for i=0,23 do
            local a = i*math.pi/4
            part(V(.28,.28,.69),CF(.74*math.cos(a),.78+i*.06,.74*math.sin(a))*rot(0,-a,0),ink)
        end
        part(V(2.2,2,2),CF(0,2.9,-.3)*rot(-.22,0,0),body)
        part(V(2.1,1.04,1.7),CF(0,2.46,1.05)*rot(.16,0,0),body)
        for _,sign in {-1,1} do
            part(V(.53,1,.6),CF(sign*.72,4,-.54)*rot(0,0,-sign*.19),body)
            ball(sign*.54,2.64,1.89,.22,ink)
        end
        part(V(.62,2.5,.68),CF(0,3,-1.34),teal)
        eyeY,eyeZ = 3.35,.66
    elseif form == 3 then
        disc(1.83,2.7,2.25,body)
        disc(2.96,3.25,.42,gold)
        for i=0,5 do
            part(V(.9,.76,.76),rot(0,i*math.pi/3,0)*CF(0,3.46,1.17),body)
        end
        for _,x in {-1.42,1.42} do
            for _,z in {-.92,.92} do
                part(V(.6,1.2,1.2),CF(x,.6,z),ink,Enum.PartType.Cylinder)
                part(V(.66,.5,.5),CF(x,.6,z),gold,Enum.PartType.Cylinder)
            end
        end
        eyeY,eyeZ = 2,1.27
    else
        disc(1.4,1.6,1.4,body)
        disc(1.98,2.5,.36,teal)
        ball(0,3,0,2.36,body)
        part(V(1.48,1.48,1.48),CF(0,3.76,0)*rot(0,0,.785),body)
        part(V(.21,1.15,.22),CF(.32,3.91,.8)*rot(0,0,-.55),ink)
        ball(0,4.87,0,.55,gold)
        eyeY,eyeZ = 2.94,1.06
    end
    for _,sign in {-1,1} do
        local eyeColor = if enemy and angry then Color3.fromRGB(236,53,22)
            elseif enemy then Color3.fromRGB(255,214,132)
            else ink
        local eye=ball(sign*.45,eyeY,eyeZ,.38,eyeColor)
        if enemy and angry then
            eye.Material=Enum.Material.Neon
            part(V(.74,.16,.2),CF(sign*.46,eyeY+.32,eyeZ)*rot(0,0,sign*.34),ink)
        else
            ball(sign*.45-.045,eyeY+.09,eyeZ+.17,.13,ivory)
        end
    end
    model.WorldPivot = CF()
    model.Parent = workspace
    return model
end
