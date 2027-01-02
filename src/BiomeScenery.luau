-- Five rows per bay. Local X runs along the wall, +Z faces the player.
local F,R,V,rgb=CFrame.new,CFrame.Angles,Vector3.new,Color3.fromRGB
local pi=math.pi
local metal,wood,lit,stone=Enum.Material.Metal,Enum.Material.Wood,Enum.Material.Neon,Enum.Material.Slate
local ink,iron,brass=rgb(24,22,21),rgb(72,70,62),rgb(176,117,60)
local styles={
    default={rgb(65,39,26),rgb(249,183,94),wood},
    shifting={rgb(57,48,38),rgb(231,154,56),metal},
    lightOnly={rgb(32,34,53),rgb(167,142,232),stone},
    molten={rgb(58,32,25),rgb(255,111,34),Enum.Material.Brick},
    overdrive={rgb(24,46,43),rgb(92,207,171),stone},
}

local function build(parent,base,id,index)
    local shell,glow,material=table.unpack(styles[id])
    local bay=Instance.new("Model")
    bay.Name=id.." "..index
    local function block(p,w,h,d,c,mat,container)
        local b=Instance.new("Part")
        b.Anchored,b.CanCollide,b.CanTouch,b.CanQuery=true,false,false,false
        b.CastShadow=false
        b.Size,b.CFrame,b.Color,b.Material=V(w,h,d),base*p,c,mat or metal
        b.Parent=container or bay
        return b
    end
    local function disk(p,r,depth,c,mat,container)
        local b=block(p*R(0,pi/2,0),depth,r*2,r*2,c,mat,container)
        b.Shape=Enum.PartType.Cylinder
        return b
    end
    local function lamp(part)
        local l=Instance.new("PointLight")
        l.Color,l.Range,l.Brightness=glow,21,1.1
        l.Parent=part
    end
    local function rotor(p)
        local model=Instance.new("Model",bay)
        model.WorldPivot=base*p
        return model
    end
    local function gear(p,r,c,teeth)
        teeth=teeth or 12
        local model=rotor(p)
        disk(p,r,1.2,c,metal,model)
        disk(p*F(0,0,.65),r*.79,.2,ink,metal,model)
        for k=0,teeth/2-1 do
            local axis=p*R(0,0,k*2*pi/teeth)
            block(axis,r*2.7/teeth,2.24*r,1,c,metal,model)
            if k%2==0 then block(axis*F(0,0,.78),r*.17,r*1.65,.3,c,metal,model) end
        end
        disk(p*F(0,0,1),r*.26,.8,iron,metal,model)
        return model
    end

    block(F(0,7,-1),30,36,2,shell,material)
    block(F(-14.35,6,1),1.3,34,2,ink)
    block(F(0,-5,6),30,3,12,shell,material)
    -- Low machinery on the camera side stays below the playing surface.
    block(F(0,-5,78),30,3,30,shell,material)
    local animate
    if id=="default" then
        local face=F(0,8,2)
        disk(face,8,3,brass)
        disk(face*F(0,0,1.6),7.3,.5,ink)
        for k=0,11 do
            block(face*R(0,0,k*pi/6)*F(0,5.9,2),.36,k%3==0 and 2 or 1,.2,glow,lit)
        end
        local hour=face*R(0,0,index*1.3)
        block(hour*F(0,1.8,2.2),.65,4.6,.25,brass)
        local hand=block(face,.32,7,.25,glow,lit)
        lamp(disk(face*F(0,0,2.8),.76,.7,brass))
        for _,side in {-1,1} do
            block(F(10*side,6,2),.28,17,.4,brass)
            disk(F(10*side,side+1,2),1.25,2,brass)
        end
        local axle=F(0,-2,70)*R(-pi/2,0,0)
        local wheel=gear(axle,5,brass)
        animate=function(t)
            hand.CFrame=base*face*R(0,0,-math.floor(t)*pi/30)*F(0,2.3,2.5)
            wheel:PivotTo(base*axle*R(0,0,t*.32))
        end
    elseif id=="shifting" then
        local a,b=F(-4,6,3),F(6.8,12.24,3)
        local big,small=gear(a,7,brass),gear(b,4.66,iron,8)
        lamp(disk(a*F(0,0,1.5),.78,.24,glow,lit))
        for k=-2,2 do
            local p=F(k*5.7,-2,74)
            disk(p,1.35,20,iron)
            for _,z in {-8,8} do disk(p*F(0,0,z),1.48,1,brass) end
        end
        local piston=block(F(9,1,3),4,5,4,iron)
        block(F(9,0,3),1.5,9,1.5,brass)
        animate=function(t)
            big:PivotTo(base*a*R(0,0,t*.36))
            small:PivotTo(base*b*R(0,0,pi/6+pi/8-t*.54))
            piston.CFrame=base*F(9,1+1.6*math.sin(4.32*t),3)
        end
    elseif id=="lightOnly" then
        -- Leaded panes, a suspended cut-glass prism and a rack of glass sheets.
        for k=-2,2 do
            local h=18-2*math.abs(k)
            local p=F(k*4.8,h/2-2,1)
            block(p,4.7,h,1,ink)
            block(p*F(0,0,.6),4.15,h-.65,.24,k%2==0 and rgb(88,74,130) or rgb(56,96,115),lit)
            block(p*F(0,0,.85),.18,h,.25,iron)
        end
        for _,y in {2,10} do block(F(0,y,2),24,.38,.4,ink) end
        block(F(0,17,5),.18,13,.18,brass)
        local center=F(0,6,5)
        local prism=rotor(center)
        local cut=center*R(0,0,pi/4)
        block(cut,6,6,3,glow,Enum.Material.Glass,prism).Transparency=.34
        for _,sign in {-1,1} do
            block(cut*F(3*sign,0,0),.24,6,3.2,brass,metal,prism)
            block(cut*F(0,3*sign,0),6,.24,3.2,brass,metal,prism)
        end
        lamp(disk(center,1.5,1.4,glow,lit,prism))
        for k=-2,2 do
            local p=F(k*5.5,-2,72)*R(0,0,-.32)
            block(p,3.8,.7,15,rgb(68,78,112),Enum.Material.Glass).Transparency=.35
            block(p*F(1.9,0,0),.12,.55,15,rgb(112,92,158),Enum.Material.SmoothPlastic)
        end
        animate=function(t) prism:PivotTo(base*center*R(0,t*.46,0)) end
    elseif id=="molten" then
        local mouth=F(0,6,2)
        disk(mouth,9,3,iron)
        disk(mouth*F(0,0,1.6),7.8,.6,ink)
        local fire=disk(mouth*F(0,0,2),6.8,.4,rgb(212,92,32),lit)
        lamp(fire)
        for k=-3,3 do block(mouth*F(k*2,0,2.65),.9,14,1,ink) end
        for _,y in {2,10} do block(F(0,y,5),15,.8,.9,iron) end
        block(F(0,-1.7,6),5,3.5,8,rgb(176,68,22),Enum.Material.SmoothPlastic)
        for _,z in {69,78} do
            block(F(0,-2.8,z),30,1,5,rgb(42,30,26),Enum.Material.Slate)
            block(F(0,-2.72,z),30,.9,1.8,rgb(176,68,22),Enum.Material.SmoothPlastic)
            for _,s in {-1,1} do block(F(0,-2.3,z+s*2.7),30,2,1,iron) end
        end
        for k=-1,1 do block(F(k*10,-1,74),2,.5,20,ink) end
        animate=function(t) fire.Color=rgb(196,82,28):Lerp(rgb(232,138,54),.32+.14*math.sin(4*t)+.1*math.sin(7*t)) end
    elseif id=="overdrive" then
        -- Castellated sentry tower with a tracking search lens.
        block(F(0,6,2),14,20,4,rgb(49,71,64),stone)
        block(F(0,15,3),17,2,6,iron)
        for k=-2,2 do block(F(k*3.5,17,3),2,3,6,iron) end
        local socket=F(0,7,5)
        disk(socket,5.6,1.6,brass)
        disk(socket*F(0,0,1),5,.8,ink)
        local lens=rotor(socket)
        lamp(disk(socket*F(0,0,2),3.3,1,glow,lit,lens))
        block(socket*F(0,0,2.6),1.35,5,.3,ink,metal,lens)
        for _,s in {-1,1} do
            block(F(s*10,6,1),3,18,1,ink)
            block(F(s*10,6,1.6),.6,12,.3,glow,lit)
        end
        for k=-2,2 do
            local p=F(k*6,-2,73)
            block(p,5.5,2.5,12,iron)
            for _,s in {-1,1} do block(p*F(0,1.28,s*1.4)*R(0,s*.65,0),.35,.14,3.4,rgb(64,132,116),Enum.Material.SmoothPlastic) end
        end
        animate=function(t) lens:PivotTo(base*socket*R(0,.52*math.sin(t),0)) end
    end
    animate(index)
    bay.Parent=parent
    return {model=bay,animate=animate}
end

return function(parent,Rules)
    local bays={}
    local function update(first,last,seed)
        local lo,hi=math.floor(first/5)-1,math.floor(last/5)+1
        for i,bay in bays do
            if i<lo or i>hi or bay.seed~=seed then
                bay.model:Destroy()
                bays[i]=nil
            end
        end
        for i=lo,hi do
            if not bays[i] then
                local row=i*5+2
                local base=F(-40,0,-6*row)*R(0,pi/2,0)
                bays[i]=build(parent,base,Rules.biome(row,seed).id,i)
                bays[i].seed=seed
            end
        end
    end
    local function animate(t)
        for i,bay in bays do bay.animate(t+i) end
    end
    return update,animate
end
