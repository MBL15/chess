-- Alternative sculpted sets. All share the board's origin at the centre of the base.
local V,F,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local pi=math.pi
local dark,brass,bone=rgb(26,24,28),rgb(222,164,76),rgb(255,235,184)
local leaf,pine,rose=rgb(101,167,90),rgb(30,75,60),rgb(224,106,108)
local copper,sea,glass=rgb(145,66,34),rgb(27,55,61),rgb(82,195,186)
local night,plum,star=rgb(41,32,68),rgb(92,54,112),rgb(255,202,99)

return function(style,form,body,part,disc)
    local function block(p,x,y,z,c)
        return part(V(x,y,z),p,c)
    end
    local function oval(p,x,y,z,c)
        return part(V(x,y,z),p,c,Enum.PartType.Ball)
    end
    local function coin(p,d,h,c)
        return part(V(h,d,d),p*R(0,pi/2,0),c,Enum.PartType.Cylinder)
    end
    local function ring(n,r,y,fn)
        for i=0,n-1 do fn(R(0,2*pi*i/n,0)*F(0,y,r),i) end
    end
    local function gem(p,d,c)
        block(p*R(0,0,pi/4),d,d,d*.72,c)
    end
    local function eyes(y,z,c)
        for _,s in {-1,1} do
            local at=F(s*.42,y,z)
            oval(at,.34,.43,.28,c).Name="Eye"
            oval(at*F(-.05,.08,.12),.10,.10,.08,bone).Name="Eye"
        end
    end
    local function horse(y)
        block(F(0,y,-.28)*R(-.19,0,0),1.92,1.94,1.88,body)
        block(F(0,y-.42,1)*R(.15,0,0),1.92,1,1.58,body)
        for _,s in {-1,1} do
            oval(F(s*.46,y-.42,1.81),.18,.24,.14,dark)
            block(F(s*.62,y+1,-.58)*R(0,0,-s*.2),.42,.84,.55,body)
        end
        eyes(y+.34,.64,dark)
    end
    disc(.16,3.38,.28,dark)
    if style=="garden" then
        local function sprig(p,h,c)
            oval(p,.63,h,.38,c)
            block(p*F(0,0,.17),.055,h*.76,.05,pine)
        end
        local function bloom(p)
            for i=0,4 do
                oval(p*R(0,0,i*pi*.4)*F(0,.27,0),.38,.52,.24,rose)
            end
            oval(p*F(0,0,.14),.36,.36,.25,brass)
        end
        -- A ribbed flowerpot with a rolled lip.
        disc(.51,2.52,.52,pine)
        disc(.79,2.84,.22,body)
        disc(.95,3.02,.16,brass)
        ring(10,1.22,.55,function(p) block(p,.15,.46,.18,body) end)
        if form==1 then
            oval(F(0,1.65,0),1.54,1.96,1.54,pine)
            ring(7,.85,1.89,function(p) sprig(p*R(.91,0,0),1.65,leaf) end)
            oval(F(0,3.02,0),2.42,2.31,2.42,body)
            eyes(3.08,1.08,dark)
            sprig(F(-.38,4.46,0)*R(0,0,.84),1.34,leaf)
            sprig(F(.4,4.4,0)*R(0,0,-1.03),1.32,pine)
            bloom(F(.94,3.83,.56)*R(0,.65,0))
        elseif form==2 then
            oval(F(0,1.8,-.4),1.45,2.2,1.45,pine)
            horse(3.03)
            for i=0,4 do
                sprig(F(0,1.74+i*.62,-1.27)*R(-.87,0,0),1.6,i%2==0 and leaf or pine)
            end
            for _,s in {-1,1} do
                sprig(F(s*1.14,3.86,-.52)*R(0,0,-s*.68),1.83,leaf)
                bloom(F(s*1.03,3.06,0)*R(0,s*1.25,0))
            end
        elseif form==3 then
            disc(2.07,2.58,2.14,body)
            disc(2.91,3,.32,pine)
            ring(6,1.14,3.46,function(p)
                block(p,.86,.92,.72,body)
                sprig(p*F(0,.67,0)*R(.44,0,0),1.19,leaf)
            end)
            bloom(F(0,3.23,1.55))
            eyes(2.13,1.24,dark)
        else
            disc(1.81,1.58,1.65,pine)
            ring(6,.94,1.94,function(p) sprig(p*R(.55,0,0),2.08,leaf) end)
            oval(F(0,3.29,0),2.26,2.7,2.26,body)
            ring(5,.78,4.23,function(p) oval(p*R(-.29,0,0),1.04,1.82,.77,rose) end)
            gem(F(0,4.99,0),.51,brass)
            eyes(3.16,1.03,dark)
        end
    elseif style=="diver" then
        local function vent(p)
            coin(p,1.03,.22,copper)
            coin(p*F(0,0,.13),.79,.16,sea)
            for j=-1,1 do block(p*F(0,j*.2,.24),.61,.08,.09,brass) end
        end
        local function funnel(p,h)
            local function tube(y,d,len,c)
                part(V(len,d,d),p*F(0,y,0)*R(0,0,pi/2),c,Enum.PartType.Cylinder)
            end
            tube(0,.56,h,copper)
            tube(h/2,.77,.24,brass)
            tube(h/2+.13,.53,.04,dark)
        end
        disc(.46,3.3,.34,copper)
        disc(.76,2.85,.32,sea)
        ring(10,1.63,.47,function(p) coin(p,.19,.12,brass) end)
        if form==1 then
            disc(1.59,1.91,1.48,sea)
            disc(2.08,2.71,.31,brass)
            oval(F(0,3.28,0),2.86,2.72,2.86,body)
            coin(F(0,3.27,1.13),1.97,.46,copper)
            coin(F(0,3.27,1.38),1.69,.13,brass)
            coin(F(0,3.27,1.46),1.41,.1,sea)
            eyes(3.3,1.53,glass)
            for _,s in {-1,1} do vent(F(s*1.39,3.28,0)*R(0,s*pi/2,0)) end
            disc(4.61,.94,.21,copper)
            disc(4.78,.65,.16,glass)
        elseif form==2 then
            for i=0,5 do disc(.99+i*.21,1.54-i*.06,.23,i%2==0 and brass or sea) end
            horse(3.1)
            block(F(0,3.46,-.2),2.1,.69,1.71,sea)
            for _,s in {-1,1} do
                vent(F(s,3.27,-.28)*R(0,s*pi/2,0))
                funnel(F(s*.68,3.2,-1.38),2.97)
            end
            for k=0,3 do block(F(0,2.24+k*.69,-1.16)*R(.2,0,0),.36,.68,1.22,copper) end
        elseif form==3 then
            block(F(0,1.94,0),2.7,2.14,2.44,body)
            block(F(0,3.04,0),3.29,.35,2.97,sea)
            for _,s in {-1,1} do
                funnel(F(s*.97,3.77,-.46),1.25)
                vent(F(s*1.38,1.86,0)*R(0,s*pi/2,0))
                coin(F(s*.45,2.1,1.23),.77,.22,copper)
            end
            eyes(2.1,1.35,glass)
            block(F(0,3.45,.88),2.7,.58,.76,copper)
        else
            disc(1.61,1.76,1.52,body)
            disc(2.08,2.45,.25,brass)
            oval(F(0,3,0),2.31,2.36,2.31,body)
            block(F(0,3,1),1.9,.86,.37,sea)
            eyes(3,1.21,glass)
            funnel(F(0,4.09,0),1.26)
            coin(F(0,4.76,.29),1.19,1.21,copper)
            coin(F(0,4.76,.95),.89,.16,glass)
            vent(F(-1.1,3,0)*R(0,-pi/2,0))
        end
    elseif style=="astral" then
        local function sparkle(p,r)
            for i=0,3 do
                block(p*R(0,0,i*pi/4),.1,r*(i%2==0 and 2 or 1.24),.12,star)
            end
            gem(p,.38*r,bone)
        end
        disc(.44,3.19,.28,plum)
        disc(.65,2.99,.16,star)
        for i=0,5 do disc(.8+.18*i,2.87-.21*i,.21,i%2==0 and night or plum) end
        ring(8,1.24,1.06,function(p) gem(p,.26,star) end)
        if form==1 then
            oval(F(0,2.58,0),2.37,2.19,2.37,night)
            eyes(2.55,1.09,star)
            disc(3.19,3.52,.21,body)
            for j=0,7 do
                local d=2.49-.28*j
                oval(F(.014*j*j,3.3+j*.21,0),d,.68,d,body)
            end
            disc(3.52,2.36,.22,plum)
            sparkle(F(.97,4.94,0),.53)
        elseif form==2 then
            horse(2.92)
            for i=0,4 do
                gem(F(0,1.99+i*.53,-1.15)*R(0,pi/2,0),.92,plum)
            end
            for j=0,4 do
                local d=.56-.096*j
                block(F(0,3.96+j*.21,.38+j*.11)*R(.49,0,0),d,.34,d,star)
            end
            for _,s in {-1,1} do
                for j=0,2 do
                    oval(F(s*(1.12+j*.22),2.24+j*.24,-.42)*R(-.72,0,-s*.25),.39,1.78,.47,j==1 and body or plum)
                end
            end
        elseif form==3 then
            disc(2.36,2.57,1.52,body)
            disc(3.05,3.07,.31,plum)
            ring(6,1.18,3.68,function(p) gem(p,.85,body) end)
            sparkle(F(0,4.39,0),.69)
            eyes(2.39,1.22,night)
        else
            oval(F(0,2.94,0),2.06,2.71,2.06,night)
            eyes(2.82,.97,star)
            for _,s in {-1,1} do
                for j=0,4 do
                    local a=j*.48-.52
                    local d=.82-.13*j
                    oval(F(s*1.31*math.cos(a),3.62+1.48*math.sin(a),0)*R(0,0,s*a),d,1.15,d,body)
                end
            end
            sparkle(F(0,4.36,.68),.61)
            gem(F(0,1.91,.86),.48,star)
        end
    else
        error("Unknown piece style: "..tostring(style))
    end
end
