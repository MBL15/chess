-- Travellers occupy cells without replacing the underlying board.
return function(Rules)
    local Encounters={}
    Encounters.cast={
        {name="Пешка-почтальон",line="Письмо из Рая. Адресовано пешке, которая ещё жива. Подходишь.",
            reply="В конверте предохранитель. Один раз спасёт от ловушки.",
            inspect="Сумка набита уведомлениями о просроченных ходах. Выглядит уставшей, но опасной не кажется.",
            hostileLine="Почту отменили. Теперь разношу только диагональные удары.",
            hostileInspect="Атакует на 1 клетку по диагонали вперёд (к тебе). После выпада отдыхает 2 хода (Z 2 → Z 1).",
            voice=2.1,gift="shield"},
        {name="Конь-ревизор",line="Меня послали проверить пропасти. Уже две проверил. Обе глубокие.",
            reply="Держи кофе. Теперь пешка перепрыгнет один провал.",
            inspect="В руках линейка с одним делением: «буква Г». В пропасть не смотрит, боится свалиться.",
            hostileLine="Акт о твоём нарушении подписан. Захожу с фланга буквой Г.",
            hostileInspect="Прыгает буквой Г через любые преграды. После выпада отдыхает 2 хода (Z 2 → Z 1).",
            voice=1.65,gift="coffee"},
        {name="Ладья-механик",line="Слышишь скрип? Это мои тормоза. Вчера я их изобрела. Сегодня попробую.",
            reply="Поставлю комплект и тебе. Ладью можно остановить раньше.",
            inspect="Пахнет машинным маслом и сомнительной гарантией. Колёса прикручены на честное слово.",
            hostileLine="Тормоза отказали. Перехожу в режим тарана по прямой.",
            hostileInspect="Бьёт по прямой до 3 клеток в любую сторону. После выпада отдыхает 2 хода (Z 2 → Z 1).",
            voice=1.05,gift="brakes"},
        {name="Слон-реставратор",line="Вчера склеил трещину на полу. Сегодня она привела семью.",
            reply="Возьми заклёпки. Хрупкие плиты под тобой больше не рухнут.",
            inspect="Весь в эпоксидном клее и обломках плитки. Бормочет про несанкционированные диагонали.",
            hostileLine="Ты пошёл не по той диагонали. Сейчас всё переклею обратно.",
            hostileInspect="Бьёт по диагонали до 3 клеток. После выпада отдыхает 2 хода (Z 2 → Z 1).",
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
                if Rules.at(state,id)~="!" then cells[id]=cells[id] or npc.pos end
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
                for _,dir in dirs do
                    for step=1,Rules.slideRange do
                        if not aim(x+step*dir[1],y+step*dir[2]) then break end
                    end
                end
            end
        end
        return cells
    end

    -- Three short lanes per checkpoint, always outside the guaranteed path.
    local function lane(seed,d)
        local n=d%25
        local stop=if n>=2 and n<=5 then 5 elseif n>=10 and n<=13 then 13
            elseif n>=17 and n<=20 then 20 else nil
        if not stop then return end
        local origin=d-n+stop
        if origin%777<=3 or origin%777==776 then return end
        local side=(seed+math.floor((origin-1)/5))%2==0 and -1 or 1
        return 4+side,origin
    end

    function Encounters.reserve(seed,d,line)
        local file=lane(seed,d)
        if not file then return line end
        return line:sub(1,file-1).."."..line:sub(file+1)
    end

    function Encounters.populate(game,seed,advance)
        local s=game.state
        local active={}
        for _,npc in game.travellers do
            local x,y=Rules.xy(npc.pos)
            if y>s.offset and y<=s.offset+#s.rows and not game.met[npc.origin] then
                if advance and npc.cooldown>0 then
                    npc.cooldown-=1
                elseif advance and y>s.offset+1 and y-1>npc.origin-3 and not Encounters.near(s.pos,npc.pos) then
                    local nextId=Rules.id(x,y-1)
                    if nextId~=s.pos and Rules.at(s,nextId)=="." then npc.pos=nextId end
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
                local hostile=d%25==13 or (d%25==20 and (seed+math.floor(d/25))%3==0)
                npc={origin=d,pos=Rules.id(file,d+1),kind=kind,hostile=hostile,cooldown=0}
            end
            if npc then
                table.insert(game.travellers,npc)
                s.enemies[npc.pos]=true
            end
        end
    end

    function Encounters.resolve(game,id,talk,from)
        for i,npc in game.travellers do
            if npc.pos~=id or not Encounters.near(from or game.state.pos,id) then continue end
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
