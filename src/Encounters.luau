-- Travellers occupy cells without replacing the underlying board.
return function(Rules)
    local Encounters={}
    Encounters.cast={
        {name="Пешка-почтальон",line="Тебе письмо. Тут на обороте карандашом написано «Вскрыть до первой ловушки».",
            reply="Внутри предохранитель. Сгорит вместо тебя.",
            inspect="На сумке четыре раза зачёркнут один и тот же адрес. Последняя строчка — D0.",
            hostileLine="Стой. У меня приказ никого не пускать за этот ряд.",
            hostileInspect="Бьёт наискосок на клетку в твою сторону. Потом два хода отдыхает.",
            voice=2.1,gift="shield"},
        {name="Конь-ревизор",line="Подержи кружку. Я с ней уже второй раз мимо клетки приземляюсь.",
            reply="Допивай. Теперь пешкой можно перескочить через дыру в одну клетку.",
            inspect="Кружка привязана к седлу шнурком. Кофе остался на самом дне.",
            hostileLine="Отойди, я уже оттолкнулся!",
            hostileInspect="Прыгает буквой Г через препятствия. Между прыжками у тебя два хода.",
            voice=1.65,gift="coffee"},
        {name="Ладья-механик",line="Далеко тебя в прошлый раз унесло? Покажи колёса.",
            reply="Подтянула трос. Теперь ладью можно остановить на любой клетке по пути.",
            inspect="На боку мелом нарисована ладья. Рядом — стена. Между ними нет зазора.",
            hostileLine="С дороги! Трос лопнул!",
            hostileInspect="Бьёт по прямой на три клетки. Два хода уходит на разгон.",
            voice=1.05,gift="brakes"},
        {name="Слон-реставратор",line="Осторожно, я эту плитку только положил. Обойди по краю, ладно?",
            reply="Вот, вбей по углам. С этими заклёпками плиты под тобой больше не крошатся.",
            inspect="Под мышкой у него осколок с половиной буквы D.",
            hostileLine="Я же просил по краю.",
            hostileInspect="Бьёт по диагонали на три клетки. После удара два хода отдыхает.",
            voice=1.85,gift="repair"},
    }

    function Encounters.near(pos,other)
        local x,y=Rules.xy(pos)
        local a,b=Rules.xy(other)
        return math.max(math.abs(a-x),math.abs(b-y))==1
    end

    -- Both the client and the server use the position BEFORE the player's move.
    -- The recorded attacker is the one that performs the lunge.
    function Encounters.threats(state,travellers)
        local cells={}
        for _,npc in travellers do
            if not npc.hostile or npc.cooldown>0 then continue end
            local x,y=Rules.xy(npc.pos)
            if y>state.limit then continue end
            local function aim(a,b)
                if not Rules.floor(a,b,state) then return false end
                local id=Rules.id(a,b)
                if state.enemies[id] then return false end
                -- A trap already resolves the landing. Never charge twice.
                if not Rules.isHazard(Rules.at(state,id)) then cells[id]=cells[id] or npc.pos end
                return true
            end
            if npc.kind==1 then
                aim(x-1,y-1)
                aim(x+1,y-1)
            elseif npc.kind==2 then
                for dx=-2,2 do
                    for dy=-2,2 do
                        if math.abs(dx*dy)==2 then aim(x+dx,y+dy) end
                    end
                end
            else
                local dirs=if npc.kind==3 then {{1,0},{-1,0},{0,1},{0,-1}}
                    else {{1,1},{1,-1},{-1,1},{-1,-1}}
                local range=(state.biomeActive and Rules.biome(y-1,state.seed).id=="overdrive" and not Rules.biomeRowSafe(y-1)) and 5 or Rules.slideRange
                for _,dir in dirs do
                    for step=1,range do
                        if not aim(x+step*dir[1],y+step*dir[2]) then break end
                    end
                end
            end
        end
        return cells
    end

    -- Opening stretch keeps two encounters; later checkpoints spawn one per 25 rows.
    local function lane(seed,d)
        local n=d%25
        local stop=if n>=2 and n<=5 then 5 elseif n>=10 and n<=13 then 13
            elseif n>=17 and n<=20 then 20 else nil
        if not stop then return end
        local seg=math.floor(d/25)
        if seg==0 then
            if stop==20 then return end
        elseif seg==1 then
            local picked=({5,20})[(seed+seg)%2+1]
            if stop~=picked then return end
        else
            local picked=({5,13,20})[(seed+seg)%3+1]
            if stop~=picked then return end
        end
        local origin=d-n+stop
        if origin%777>=773 or origin%777<=3 then return end
        local side=(seed+math.floor((origin-1)/5))%2==0 and -1 or 1
        local file=4+side
        if Rules.biome(origin,seed).id=="lightOnly" and (origin*7+file)%2==0 then
            file=side==-1 and 2 or 6
        end
        return file,origin
    end
    Encounters.lane=lane

    function Encounters.reserve(seed,d,line)
        local file=lane(seed,d)
        if not file then return line end
        return line:sub(1,file-1).."."..line:sub(file+1)
    end

    function Encounters.spawnAmbush(game,pos,kind)
        game.ambushSeq=(game.ambushSeq or 0)-1
        local npc={origin=game.ambushSeq,pos=pos,kind=kind,hostile=true,cooldown=1}
        table.insert(game.travellers,npc)
        game.state.enemies[pos]=true
        return npc
    end

    function Encounters.populate(game,seed,advance)
        local s=game.state
        local active={}
        local px,py=Rules.xy(s.pos)
        for _,npc in game.travellers do
            local _,ny=Rules.xy(npc.pos)
            if ny>s.offset and ny<=s.offset+#s.rows and not game.met[npc.origin] and not (npc.origin<0 and ny<game.front-5) then
                s.enemies[npc.pos]=true
            end
        end
        for _,npc in game.travellers do
            local x,y=Rules.xy(npc.pos)
            if y>s.offset and y<=s.offset+#s.rows and not game.met[npc.origin] and not (npc.origin<0 and y<game.front-5) then
                if Encounters.near(s.pos,npc.pos) then npc.wasNear=true end
                if advance and npc.cooldown>0 then
                    npc.cooldown-=1
                elseif advance and not npc.hostile and npc.wasNear and npc.origin>=15 and py>y and (seed+npc.origin)%2==1 then
                    npc.hostile=true
                    npc.cooldown=1
                    game.betrayal={pos=npc.pos,name=Encounters.cast[npc.kind].name,kind=npc.kind}
                elseif advance and npc.hostile and npc.cooldown==0 and not Encounters.near(s.pos,npc.pos) and math.abs(y-py)<=6 then
                    local curDist=math.abs(x-px)+math.abs(y-py)
                    local bestDist,bestPos=curDist,nil
                    for dx=-1,1 do
                        for dy=-1,1 do
                            if dx==0 and dy==0 then continue end
                            local nx,ny=x+dx,y+dy
                            if ny<=s.offset or ny>s.offset+#s.rows then continue end
                            if nx==px and ny==py+1 then continue end
                            if Rules.biome(ny-1,seed).id=="lightOnly" and ny==py+1 and math.abs(nx-px)<=1 then continue end
                            local nid=Rules.id(nx,ny)
                            if nid~=s.pos and nid~=s.bossPos and not s.enemies[nid] and Rules.floor(nx,ny,s) and Rules.at(s,nid)=="." then
                                local dist=math.abs(nx-px)+math.abs(ny-py)
                                if dist<bestDist then bestDist,bestPos=dist,nid end
                            end
                        end
                    end
                    if bestPos then
                        s.enemies[npc.pos]=nil
                        npc.pos=bestPos
                        s.enemies[bestPos]=true
                    end
                elseif advance and not npc.hostile and y>s.offset+1 and y-1>npc.origin-3 and not Encounters.near(s.pos,npc.pos) then
                    local nextId=Rules.id(x,y-1)
                    if nextId~=s.pos and not s.enemies[nextId] and Rules.at(s,nextId)=="." and Rules.floor(x,y-1,s) then
                        s.enemies[npc.pos]=nil
                        npc.pos=nextId
                        s.enemies[nextId]=true
                    end
                end
                active[npc.origin]=npc
            end
        end
        game.travellers={}
        for d=s.offset,s.offset+#s.rows-1 do
            local file,origin=lane(seed,d)
            if origin~=d or game.met[d] then continue end
            local npc=active[d]
            if not npc and d>game.front then
                local kind=1+(seed+math.floor(d/25)*3+(d%25==5 and 0 or d%25==13 and 1 or 2))%4
                local hostile=d%25==13 or (d%25==20 and (seed+math.floor(d/25))%2==0)
                npc={origin=d,pos=Rules.id(file,d+1),kind=kind,hostile=hostile,cooldown=0}
            end
            if npc then
                table.insert(game.travellers,npc)
                s.enemies[npc.pos]=true
            end
        end
        for origin,npc in active do
            if origin<0 then
                table.insert(game.travellers,npc)
                s.enemies[npc.pos]=true
            end
        end
    end

    function Encounters.resolve(game,id,talk,capture)
        for i,npc in game.travellers do
            if npc.pos~=id or (not capture and not Encounters.near(game.state.pos,id)) then continue end
            if talk and npc.hostile then return end
            game.met[npc.origin]=true
            game.state.enemies[id]=nil
            table.remove(game.travellers,i)
            if talk then
                local gift=Encounters.cast[npc.kind].gift
                if gift=="shield" or game.perks[gift] then
                    game.perks.shield=(game.perks.shield or 0)+1
                    return "shield"
                end
                game.perks[gift]=true
                return gift
            end
            game.coins+=game.perks.bounty and 6 or 3
            return "strike"
        end
    end
    return Encounters
end
