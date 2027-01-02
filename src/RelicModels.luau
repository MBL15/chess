local F,R,V,rgb=CFrame.new,CFrame.Angles,Vector3.new,Color3.fromRGB
local brass,teal,steel=rgb(246,175,71),rgb(86,239,209),rgb(47,52,54)
local red,blue=rgb(227,74,93),rgb(92,161,255)
local pi=math.pi
local Models={}
function Models.make(id,parent)
    local model=Instance.new("Model")
    model.Name=id
    local function part(p,size,c,shape)
        local b=Instance.new("Part")
        b.Anchored,b.CanCollide,b.CanQuery,b.CanTouch,b.CastShadow=true,false,false,false,false
        b.CFrame,b.Size,b.Color=p,size,c
        b.Material=if c==teal or c==blue then Enum.Material.Neon else Enum.Material.Metal
        b.Shape=shape or Enum.PartType.Block
        b.Parent=model
    end
    local function disk(p,d,h,c)
        part(p*R(0,0,pi/2),V(h,d,d),c,Enum.PartType.Cylinder)
    end
    if id=="spring" then
        for i=0,19 do
            local angle=i*pi/4
            part(R(0,angle,0)*F(0,-.8+i*.084,.62)*R(0,0,.17),V(.63,.21,.23),brass)
        end
        for _,s in {-1,1} do disk(F(0,s*.92,0),1.77,.2,teal) end
    elseif id=="die" then
        part(F(0,-.62,0),V(1.9,.45,1.52),brass)
        part(F(0,-.33,0),V(1.59,.23,1.28),steel)
        disk(F(0,.15,0),.59,.88,brass)
        part(F(0,.75,0),V(1.42,.84,1.42),red,Enum.PartType.Ball)
    elseif id=="coil" then
        disk(F(),1.14,1.67,blue)
        for i=-2,2 do disk(F(0,i*.32,0),1.32,.1,brass) end
        for _,s in {-1,1} do disk(F(0,s*.89,0),1.54,.26,steel) end
    elseif id=="heart" then
        part(F(0,-.16,0)*R(0,0,pi/4),V(1.46,1.46,.75),red)
        for _,s in {-1,1} do disk(F(s*.51,.36,0)*R(pi/2,0,0),1.46,.75,red) end
        part(F(0,0,.41),V(.79,.22,.11),brass)
        part(F(0,0,.41),V(.22,.79,.11),brass)
    elseif id=="badge" then
        for _,s in {-1,1} do part(F(s*.39,.56,0)*R(0,0,-s*.44),V(.65,1.2,.25),red) end
        disk(F(0,-.32,.1)*R(pi/2,0,0),1.68,.37,brass)
        part(F(0,-.32,.32)*R(0,0,pi/4),V(.7,.7,.18),teal)
    elseif id=="key" then
        disk(F(0,.59,0)*R(pi/2,0,0),1.27,.41,brass)
        disk(F(0,.59,0)*R(pi/2,0,0),.59,.46,steel)
        part(F(0,-.54,0),V(.35,1.39,.38),brass)
        for _,y in {-.57,-1.06} do part(F(.35,y,0),V(.68,.27,.39),brass) end
    end
    model.WorldPivot=F()
    model.Parent=parent
    return model
end

function Models.board(point)
    local visible={}
    local function update(drops)
        local keep={}
        for _,drop in drops do
            local pos=drop.pos
            keep[pos]=true
            local old=visible[pos]
            if old and old.Name==drop.id then continue end
            if old then old:Destroy() end
            local model=Models.make(drop.id,workspace)
            model:PivotTo(F(point(pos)+V(0,2,0)))
            local halo=Instance.new("Part")
            halo.Anchored,halo.CanCollide,halo.CanTouch,halo.CanQuery,halo.CastShadow=true,false,false,false,false
            halo.Shape,halo.Material,halo.Color=Enum.PartType.Cylinder,Enum.Material.Neon,teal
            halo.Size,halo.Transparency=V(.07,2.85,2.85),.6
            halo.CFrame=F(point(pos)+V(0,.38,0))*R(0,0,pi/2)
            halo.Parent=workspace
            model.Destroying:Once(function() halo:Destroy() end)
            visible[pos]=model
        end
        for pos,model in visible do
            if not keep[pos] then model:Destroy() visible[pos]=nil end
        end
    end
    local function animate(t)
        for pos,model in visible do
            model:PivotTo(F(point(pos)+V(0,2.05+.24*math.sin(3*t+pos),0))*R(0,.52+.67*math.sin(t+pos),.13))
        end
    end
    return update,animate
end
return Models
