-- Client-only choreography. Board coordinates and combat outcomes come from the server.
local Motion={}
local V,F,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local sin,pi=math.sin,math.pi
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local ball=Enum.PartType.Ball
local gold,ivory=rgb(255,187,78),rgb(255,239,189)
local leaf,petal=rgb(125,215,119),rgb(255,145,176)
local aqua,foam=rgb(75,222,215),rgb(193,251,255)
local violet=rgb(192,139,255)
local heights={1.7,7.6,0,.45}

-- The preview dots trace the same curve as the actual move, independent of easing.
function Motion.path(style,form,coffee,a,b,u)
    local height=if form==1 and coffee then 3.8 else heights[form]
    local arc=4*u*(1-u)
    local lift=height*arc
    local offset=0
    if style=="garden" then
        lift+=arc*(form==3 and .35 or 1.05)
        offset=.52*sin(pi*2*u)*arc
    elseif style=="diver" then
        lift*=if form==2 then 1 else .68
    elseif style=="astral" then
        lift+=1.35*sin(pi*u)
        offset=.78*arc
    end
    local p=a:Lerp(b,u)+V(0,lift,0)
    if offset==0 then return p end
    local d=(b-a).Unit
    return p+V(-d.Z,0,d.X)*offset
end

function Motion.move(style,form,coffee,a,b,t)
    if t>=1 then return F(b) end
    local u=t*t*(3-2*t)
    local wave=sin(pi*t)
    local pitch,yaw,roll=.18,0,0
    if style=="garden" then
        u=.5-.5*math.cos(pi*t)
        pitch=.35*math.cos(pi*t)
        roll=.32*sin(2*pi*t)
        yaw=.48*sin(2*pi*t)
    elseif style=="diver" then
        u=t*t
        pitch=.38*(t-.35)
        roll=.08*sin(4*pi*t)
        yaw=-.17*wave
    elseif style=="astral" then
        yaw=2*pi*u
        roll=.22*wave
        pitch=.05
    else
        if form==3 then u=t*t yaw=.44*wave end
        roll=.12*sin(2*pi*t)
    end
    local d=(b-a).Unit
    local p=Motion.path(style,form,coffee,a,b,u)
    return F(p)*R(d.Z*wave*pitch,yaw,roll-d.X*wave*pitch)
end

function Motion.settle(style,b,t)
    if t>=1 then return F(b) end
    local wave=sin(pi*t)
    if style=="diver" then return F(b)*R(.07*wave,0,0) end
    if style=="astral" then return F(b+V(0,.18*wave,0))*R(0,.14*wave,0) end
    local spring=style=="garden" and .38 or .13
    return F(b+V(0,spring*wave,0))*R(0,0,spring*.46*sin(2*pi*t))
end

function Motion.walk(style,t)
    local bounce=math.abs(sin(12*t))
    if style=="garden" then return F(0,1.15*bounce,0)*R(0,0,.28*sin(12*t)) end
    if style=="diver" then return F(0,.28*bounce,0)*R(.1*bounce,0,.1*sin(12*t)) end
    if style=="astral" then return F(0,.7+.22*sin(t*5),0)*R(0,.46*sin(t*4),0) end
    return F(0,.82*bounce,0)*R(0,0,.15*bounce)
end

-- Melee returns to the starting square. All styles make contact at the midpoint.
function Motion.strike(style,a,delta,t)
    if t>=1 then return F(a) end
    local d=delta.Unit
    local reach=sin(pi*t)
    local y,yaw,lean=.26*reach,0,.32
    if style=="garden" then
        y=1.18*reach
        yaw=.46*sin(2*pi*t)
    elseif style=="diver" then
        reach=reach^4
        y=.12*reach
        lean=.46
    elseif style=="astral" then
        y=1.38*reach
        yaw=2*pi*t
        lean=.1
    end
    return F(a+delta*(.48*reach)+V(0,y,0))*R(d.Z*reach*lean,yaw,-d.X*reach*lean)
end

-- Short-lived geometric effects use no textures and never intercept a board ray.
local function mote(from,to,size,finish,color,duration,shape,alpha)
    local p=Instance.new("Part")
    p.Name="SkinFX"
    p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=true,false,false,false,false
    p.Material=Enum.Material.Neon
    if shape then p.Shape=shape end
    p.Color,p.CFrame,p.Size,p.Transparency=color,from,size,alpha or .06
    p.Parent=workspace
    Debris:AddItem(p,duration+.05)
    Tween:Create(p,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
        {CFrame=to,Size=finish,Transparency=1}):Play()
end
local function bubble(p,d,h)
    local size=V(d,d,d)
    mote(p,p+V(0,h,0),size,size*1.35,aqua,.44,ball,.45)
    local glint=p+V(.17*d,.29*d,.26*d)
    mote(glint,glint+V(0,h,0),size*.27,size*.12,foam,.44,ball)
end
local function star(p,to,r,c,life)
    for i=0,1 do
        local axis=R(0,pi/4,i*pi/2)
        local size=V(.17,r,.17)
        mote(p*axis,to*axis,size,size*.38,c,life)
    end
end

function Motion.trail(style,pos,i)
    local side=i%2==0 and 1 or -1
    local p=F(pos+V(side*.69,.49,0))
    if style=="garden" then
        mote(p*R(0,i,0),p*F(side*.85,.45,.28)*R(.8,i+2,1.4),
            V(.48,.22,.93),V(.23,.1,.51),i%3==0 and petal or leaf,.35,ball)
    elseif style=="diver" then
        bubble(p,.38+.1*(i%3),1.65)
    elseif style=="astral" then
        star(p,p*F(side*.45,.68,0),1.12,i%3==0 and gold or violet,.36)
    else
        mote(p,p*F(0,.65,0)*R(0,1,1),V(.34,.34,.34),V(.1,.1,.1),gold,.21)
    end
end

function Motion.impact(style,pos)
    local center=F(pos+V(0,1.28,0))
    if style=="classic" then
        for i=1,10 do
            local ray=center*R(0,i*pi/5,0)*R(-.26-.34*(i%2),0,0)
            mote(ray*F(0,0,.8),ray*F(0,0,3.8),V(.2,.2,2),V(.1,.1,.5),i%2==0 and ivory or gold,.29)
        end
    elseif style=="garden" then
        for i=1,8 do
            local axis=center*R(0,i*pi/4,0)
            mote(axis*F(0,0,.55),axis*F(0,1,3.35)*R(-.86,0,0),
                V(.91,.42,2.4),V(1.35,.35,1.91),petal,.46,ball)
            mote(axis*F(0,-.8,1),axis*F(0,-.62,3.74)*R(0,.8,0),
                V(.64,.21,1.6),V(.36,.14,1),leaf,.36,ball)
        end
    elseif style=="diver" then
        for i=1,10 do
            local axis=center*R(0,i*pi/5,0)
            mote(axis*F(0,-.85,1),axis*F(0,-.94,3.85),V(.88,.34,.46),V(2.4,.15,.25),foam,.32)
            bubble(axis*F(0,0,1.8+.28*(i%3)),.61+.23*(i%3),2+i%4)
        end
    elseif style=="astral" then
        -- A five-point constellation drawn parallel to the board.
        for i=1,5 do
            local axis=center*R(0,i*2*pi/5,0)
            local tip=axis*F(0,.5,2.65)
            star(tip,tip*F(0,2.3,.7),1.62,gold,.46)
            local chord=axis*R(0,2*pi/5,0)*F(0,-.83,.82)
            mote(chord,chord*F(0,.8,0),V(5.04,.13,.16),V(5.4,.06,.09),violet,.43)
        end
    end
end
return Motion
