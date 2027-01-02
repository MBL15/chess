local s = Rules.new()
local id = Rules.id
assert(s.pos == id(4,2) and s.goal == id(4,7))
assert(not Rules.move(s,1,id(5,3)) and s.steps == 0)
assert(Rules.moves(s,1)[id(4,3)] == "step")
assert(Rules.moves(s,2)[id(2,3)] == "jump")
assert(not Rules.moves(s,2)[id(3,4)])
assert(Rules.moves(s,3)[id(4,4)] and not Rules.moves(s,3)[id(4,3)])
assert(Rules.moves(s,4)[id(5,3)] and Rules.moves(s,4)[id(6,4)])
assert(not Rules.moves(s,4)[id(2,4)])
assert(Rules.move(s,1,id(3,3)) == "attack" and not s.enemies[id(3,3)])
s.pos = id(4,4)
assert(Rules.moves(s,2)[id(3,6)] and not Rules.moves(s,3)[id(4,6)])
for from = 1,49 do
    s.pos = from
    if Rules.floor(Rules.xy(from)) and not s.enemies[from] then
        for form = 1,4 do
            for target,kind in Rules.moves(s,form) do
                assert(target ~= from and Rules.floor(Rules.xy(target)))
                assert(not s.enemies[target] or kind == "attack")
            end
        end
    end
end
s = Rules.new()
assert(Rules.move(s,3,id(4,4)))
assert(Rules.move(s,2,id(3,6)))
assert(Rules.move(s,4,s.goal) and s.steps == 3)
-- Check complete move sets against independent, destination-based rules.
for mask = 0,3 do
    s = Rules.new()
    if mask % 2 == 1 then s.enemies[id(3,3)] = nil end
    if mask >= 2 then s.enemies[id(7,5)] = nil end
    local function clear(x,y)
        return Rules.floor(x,y) and not s.enemies[id(x,y)]
    end
    for from = 1,49 do
        local x,y = Rules.xy(from)
        if not clear(x,y) then continue end
        s.pos = from
        local sets = {}
        for form = 1,4 do sets[form] = Rules.moves(s,form) end
        for dest = 1,49 do
            local a,b = Rules.xy(dest)
            local dx,dy = a-x,b-y
            local sx,sy = math.sign(dx),math.sign(dy)
            local distance = math.max(math.abs(dx),math.abs(dy))
            local onBoard = Rules.floor(a,b)
            local open = clear(a,b)
            local hasEnemy = onBoard and s.enemies[dest] == true
            local canLand = open or hasEnemy
            local ray = canLand and distance > 0 and distance <= 3
            for step = 1,distance-1 do
                if not clear(x+sx*step,y+sy*step) then ray = false end
            end
            local pawn = dy == 1 and ((dx == 0 and open) or (math.abs(dx) == 1 and hasEnemy))
            local knight = canLand and dx^2+dy^2 == 5
            local rook = ray and dx*dy == 0 and (hasEnemy or distance==3 or not clear(a+sx,b+sy))
            local bishop = ray and math.abs(dx) == math.abs(dy)
            assert((sets[1][dest] ~= nil) == pawn)
            assert((sets[2][dest] ~= nil) == knight)
            assert((sets[3][dest] ~= nil) == rook)
            assert((sets[4][dest] ~= nil) == bishop)
            for form = 1,4 do
                if sets[form][dest] then
                    assert((sets[form][dest] == "attack") == hasEnemy)
                end
            end
        end
    end
end
for _,brakes in {false,true} do
    local clear=Rules.new(table.create(7,"......."),{brakes=brakes},20,27)
    clear.pos=id(1,21)
    local rook=Rules.moves(clear,3)
    assert((rook[id(2,21)]~=nil)==brakes and rook[id(4,21)] and rook[id(1,24)])
    assert(not Rules.move(clear,3,id(5,21)) and not Rules.move(clear,3,id(1,25)))
    assert(not Rules.move(clear,4,id(5,25)) and Rules.move(clear,4,id(4,24)))
end
local profile = Session.new()
assert(not profile:equip(4))
assert(profile:equip(2) and profile.coins == 0)
assert(profile:equip(1) and profile:equip(2) and profile.coins == 0)
profile:talk()
profile:start()
s = Rules.new()
assert(Rules.move(s,3,s.trap))
profile:finish("death",1)
assert(profile.deaths == 1 and profile.skin == 2 and profile.quest == "active")
profile:start()
profile.jumped = true
profile:finish("win",3)
profile:finish("win",3)
assert(profile.coins == 10 and profile.best == 3 and profile.wins == 1)
profile:talk()
profile:talk()
assert(profile.coins == 25 and profile.quest == "done")

local function approach(seed)
    local game=Journey.new(seed,0)
    local npc=game.travellers[1]
    local file,rank=Rules.xy(npc.pos)
    assert(rank==6 and not game:act("talk",npc.pos) and not game:act("strike",npc.pos))
    for d=1,2 do
        local old=npc.pos
        assert(game:act("move",1,id(4,d+1)))
        assert(npc.pos==id(file,rank-d) and game.state.enemies[npc.pos] and not game.state.enemies[old])
    end
    assert(Encounters.near(game.state.pos,npc.pos))
    return game,npc
end
for seed=1,4 do
    local game,npc=approach(seed)
    local gift=Encounters.cast[npc.kind].gift
    assert(game:act("talk",npc.pos)==gift and game.perks[gift])
    assert(game.total==2 and game.steps==2 and game.coins==0)
    assert(not game:act("strike",npc.pos) and not game:act("talk",npc.pos))
    assert(game:act("reset") and game.travellers[1].origin~=npc.origin)
    local fight,target=approach(seed)
    assert(fight:act("strike",target.pos)=="strike" and fight.coins==3)
    assert(fight.total==2 and not fight.state.enemies[target.pos])
    assert(not fight:act("strike",target.pos) and fight.coins==3)
    local pawn,guard=approach(seed)
    pawn.perks.bounty=true
    assert(pawn:act("move",1,guard.pos)=="coin" and pawn.coins==6)
    assert(pawn.state.pos==guard.pos and pawn.total==3 and not pawn.state.enemies[guard.pos])
    local skip,other=approach(seed)
    local waiting=other.pos
    assert(skip:act("move",1,id(4,4)) and waiting==other.pos)
end
local g=Journey.new(17,0)
assert(not g:act("move",1,g.state.pos))
local function blocked(game,form)
    local dest=assert(next(Rules.moves(game.state,form)))
    local steps=game.steps
    assert(not game:act("move",form,dest) and game.steps==steps)
end
for form=2,4 do blocked(g,form) end
for d=1,3 do assert(g:act("move",1,id(4,d+1))) end
assert(g:act("move",2,id(5,2)) and g.total==3)
assert(g:act("move",2,id(4,4)) and g.total==3)
blocked(g,3)
blocked(g,4)
for d=4,6 do assert(g:act("move",1,id(4,d+1))) end
assert(g:act("move",3,id(4,4)) and g.total==6)
assert(g:act("move",3,id(4,7)) and g.total==6)
for d=7,10 do assert(g:act("move",1,id(4,d+1))) end
assert(g:act("reset") and g.total==10 and g.furthest==10)
assert(g:act("move",4,id(5,2)) and g.total==10)
assert(g:act("move",3,id(2,2)) and g.total==10)
assert(g:act("move",2,id(4,3)) and g.total==10)
for form=2,4 do blocked(Journey.new(17,g.total),form) end
local replay=Journey.new(29,53)
assert(replay.front==50 and replay.total==53)
assert(replay:act("move",1,id(4,52)) and replay.total==53)
local function solveBoss(game)
    assert(game.lock=="boss" and game.boss and game.boss.active)
    local bridge=game.boss.bridge
    local gateRank=game.boss.gate
    local startRank=game.boss.start
    local visited={}
    for _=1,30 do
        if game.lock~="boss" then break end
        local s=game.state
        local switches={}
        for r=startRank,gateRank do
            for fx=1,7 do
                local sid=id(fx,r+1)
                if Rules.at(s,sid)=="K" then table.insert(switches,{fx,r+1,sid}) end
            end
        end
        assert(#switches>0)
        local enemyThreats=Encounters.threats(s,game.travellers)
        local bossThreats=game.boss.cells or {}
        local bestScore,bestForm,bestDest=math.huge,nil,nil
        for form=1,4 do
            if game.furthest<game.unlock[form] then continue end
            for dest,kind in Rules.moves(s,form) do
                if kind=="attack" or Rules.at(s,dest)=="!" then continue end
                if enemyThreats[dest] then continue end
                local dx,dy=Rules.xy(dest)
                local hitPenalty=bossThreats[dest] and 1000 or 0
                local isSwitch=Rules.at(s,dest)=="K"
                if isSwitch and #switches==1 then hitPenalty=0 end
                local minDist=math.huge
                for _,sw in switches do
                    local dist=math.abs(sw[1]-dx)+math.abs(sw[2]-dy)
                    if dist<minDist then minDist=dist end
                end
                local score=hitPenalty+(isSwitch and -500 or minDist*10)+(visited[dest] or 0)*15
                if score<bestScore then
                    bestScore,bestForm,bestDest=score,form,dest
                end
            end
        end
        assert(bestForm and bestDest,"No boss move from "..game.state.pos)
        visited[bestDest]=(visited[bestDest] or 0)+1
        local res=game:act("move",bestForm,bestDest)
        assert(res and res~="death","Boss move died at "..bestDest)
    end
    assert(game.lock~="boss","Watchman not disabled before "..bridge)
    -- Walk onto the lowered bridge if we haven't stepped on it yet.
    local guard=0
    while game.front<bridge and guard<12 do
        guard+=1
        local s=game.state
        local curX,curY=Rules.xy(s.pos)
        local bestScore,bestForm,bestDest=math.huge,nil,nil
        for form=1,4 do
            if game.furthest<game.unlock[form] then continue end
            for dest,kind in Rules.moves(s,form) do
                if kind=="attack" or Rules.at(s,dest)=="!" then continue end
                local tx,ty=Rules.xy(dest)
                local targetY=bridge+1
                local score=math.abs(ty-targetY)*20+math.abs(tx-4)*2
                if ty>targetY then score+=500 end
                if score<bestScore then bestScore,bestForm,bestDest=score,form,dest end
            end
        end
        assert(bestForm and bestDest,"No path to bridge "..bridge)
        local res=game:act("move",bestForm,bestDest)
        assert(res and res~="death")
        if res=="boss" then break end
    end
    -- Re-center on file 4 on the bridge row (using only arena/bridge rows so front stays at bridge).
    local centerGuard,centerVisited=0,{}
    while centerGuard<12 do
        local s=game.state
        local curX,curY=Rules.xy(s.pos)
        if curX==4 and curY==bridge+1 then break end
        centerGuard+=1
        local bestScore,bestForm,bestDest=math.huge,nil,nil
        for form=1,4 do
            if game.furthest<game.unlock[form] then continue end
            for dest,kind in Rules.moves(s,form) do
                if kind=="attack" or Rules.at(s,dest)=="!" then continue end
                local tx,ty=Rules.xy(dest)
                if ty<gateRank+1 or ty>bridge+1 then continue end
                local score=math.abs(tx-4)*20+math.abs(ty-(bridge+1))*5+(centerVisited[dest] or 0)*40
                if score<bestScore then bestScore,bestForm,bestDest=score,form,dest end
            end
        end
        if not bestForm then break end
        centerVisited[bestDest]=(centerVisited[bestDest] or 0)+1
        assert(game:act("move",bestForm,bestDest)~="death")
    end
    return "boss"
end
local function walk(seed,initial,finish)
    local game=Journey.new(seed,initial)
    local gifts,bosses=0,0
    while game.front<finish do
        local x,curY=Rules.xy(game.state.pos)
        local d=curY
        if game.boss and game.boss.active and d>=game.boss.start then
            local res=solveBoss(game)
            if res=="boss" then bosses+=1 end
            continue
        end
        for i=#game.travellers,1,-1 do
            local npc=game.travellers[i]
            if npc.hostile and Encounters.near(game.state.pos,npc.pos) then
                assert(game:act("strike",npc.pos)=="strike")
            end
        end
        local lane=4
        if Rules.biome(d,seed).id=="lightOnly" and not Rules.biomeRowSafe(d) then
            lane=if d%2==1 then 4 else (((seed+math.floor(d/2))%2==0) and 3 or 5)
        elseif d>game.unlock[4] and ((d%25<14 and d%25>1) or (d%25>16 and d%25<24)) then
            lane+=((seed+math.floor(d/5))%2==0 and 1 or -1)
            if d%5==0 then lane=4 end
        end
        local dest=math.clamp(lane,x-1,x+1)
        local result=game:act("move",dest==x and 1 or 4,id(dest,d+1))
        assert(result and result~="death",seed.." rank "..d.." "..game.state.switches.." "..game.state.limit.." "..game.state.pos.." "..dest.." "..table.concat(game.state.rows,":"))
        assert(game.total==math.max(initial,d) and #game.state.rows<=27)
        if result=="offer" then
            assert(d%50==0 and not game:act("reset") and not game:act("choose",999))
            assert(game:act("choose",7)=="chosen")
            gifts+=1
        elseif result=="boss" then bosses+=1
        elseif d==7777 then assert(result=="heaven" and game.done) end
    end
    if initial==0 and finish==7777 then assert(gifts==155 and bosses==11,"gifts="..gifts.." bosses="..bosses) end
end
walk(17,0,7777)
walk(3,7776,7777)
for i=1,10 do
    walk(i,i*777-1,i*777+5)
end
for seed=1,16 do walk(seed,0,120) end
assert(Journey.new(17,7777).practice)

-- Exact red cells for each hostile form on a clear board.
do
    local board=Rules.new(table.create(7,"......."),{},0,7)
    local foe={pos=id(4,4),kind=1,hostile=true,cooldown=0}
    board.enemies[foe.pos]=true
    for kind=1,4 do
        foe.kind=kind
        local cells=Encounters.threats(board,{foe})
        for x=1,7 do
            for y=1,7 do
                local dx,dy=math.abs(x-4),math.abs(y-4)
                local expected=(kind==1 and dx==1 and y==3)
                    or (kind==2 and dx*dy==2)
                    or (kind==3 and (dx==0)~=(dy==0))
                    or (kind==4 and dx==dy and dx>0)
                assert(cells[id(x,y)]==(expected and foe.pos or nil), "Threat mismatch "..kind.." at "..x..","..y)
            end
        end
    end
    foe.kind=3
    Rules.set(board,id(4,2),"#")
    Rules.set(board,id(5,4),"!")
    board.enemies[id(2,4)]=true
    local cells=Encounters.threats(board,{foe})
    assert(cells[id(4,3)] and not cells[id(4,2)] and not cells[id(4,1)])
    assert(not cells[id(5,4)] and cells[id(6,4)])
    assert(cells[id(3,4)] and not cells[id(2,4)] and not cells[id(1,4)])
    foe.hostile=false
    assert(next(Encounters.threats(board,{foe}))==nil)
end

-- Hostile enemies: threats, cooldowns, shield block, lethal hit, strike, and checkpoint heal.
local function findHostile(game,origin)
    for _,npc in game.travellers do
        if npc.hostile and (not origin or npc.origin==origin) then return npc end
    end
end
local function threatenedBy(game,pos)
    for _,attacker in Encounters.threats(game.state,game.travellers) do
        if attacker==pos then return true end
    end
    return false
end
local function toFirstThreat(seed)
    local game=Journey.new(seed,0)
    for d=1,24 do
        local th=Encounters.threats(game.state,game.travellers)
        local dest=id(4,d+1)
        if th[dest] then
            return game,dest,th[dest],findHostile(game,nil)
        end
        assert(game:act("move",1,dest))
    end
    error("No hostile threat encountered on seed "..seed)
end
do
    local g,dest,attackerPos,foe=toFirstThreat(17)
    assert(foe and foe.hostile)
    assert(not g:act("talk",foe.pos))
    assert(threatenedBy(g,attackerPos))
    local foeOrigin=foe.origin
    local startHp=g.health
    assert(g:act("move",1,dest)=="hit")
    assert(g.health==startHp-1 and g.attacker==attackerPos)
    local after=findHostile(g,foeOrigin)
    assert(after and after.cooldown==2 and not threatenedBy(g,after.pos))
    local _,d0=Rules.xy(g.state.pos)
    assert(g:act("move",1,id(4,d0+1)))
    assert(findHostile(g,foeOrigin).cooldown==1 and not threatenedBy(g,findHostile(g,foeOrigin).pos))
    assert(g:act("move",1,id(4,d0+2)))
    local recovered=findHostile(g,foeOrigin)
    assert(recovered and recovered.cooldown==0 and threatenedBy(g,recovered.pos))

    -- Crossing checkpoint 25 restores +1 HP (never above maxHealth).
    for d=g.front+1,25 do
        for i=#g.travellers,1,-1 do
            local npc=g.travellers[i]
            if npc.hostile and Encounters.near(g.state.pos,npc.pos) then
                assert(g:act("strike",npc.pos)=="strike")
            end
        end
        local x=Rules.xy(g.state.pos)
        local lane=4
        if d>g.unlock[4] and ((d%25<14 and d%25>1) or (d%25>16 and d%25<24)) then
            lane+=((17+math.floor(d/5))%2==0 and 1 or -1)
            if d%5==0 then lane=4 end
        end
        local target=math.clamp(lane,x-1,x+1)
        assert(g:act("move",target==x and 1 or 4,id(target,d+1))~="death")
    end
    assert(g.health==Journey.maxHealth)

    -- Shield blocks a hostile lunge and is consumed.
    local sg,sDest=toFirstThreat(17)
    sg.perks.shield=1
    assert(sg:act("move",1,sDest)=="blocked")
    assert(sg.health==Journey.maxHealth and sg.perks.shield==nil)

    -- Lethal hit at 1 HP ends the run.
    local lg,lDest=toFirstThreat(17)
    lg.health=1
    assert(lg:act("move",1,lDest)=="death")
    assert(lg.health==0 and lg.done)

    -- Striking an adjacent hostile enemy removes it and its threats without taking damage.
    local fg,_,fAttackerPos,fFoe=toFirstThreat(17)
    assert(Encounters.near(fg.state.pos,fFoe.pos))
    assert(fg:act("strike",fFoe.pos)=="strike" and fg.coins==3 and fg.health==Journey.maxHealth)
    assert(not findHostile(fg,fFoe.origin) and not threatenedBy(fg,fAttackerPos))

    -- Bounty doubles strike reward against hostile enemies.
    local bg,_,_,bFoe=toFirstThreat(17)
    bg.perks.bounty=true
    assert(bg:act("strike",bFoe.pos)=="strike" and bg.coins==6)
end

for _,person in Encounters.cast do
    for _,field in {"name","line","reply","inspect","hostileLine","hostileInspect"} do
        assert(type(person[field])=="string" and #person[field]>0,"Missing dialogue field "..field)
    end
    assert(type(person.voice)=="number" and person.voice>0)
end

-- Stamina: costs on melee strike and pawn capture, regen on new rows only, no regen on reset, free talk.
do
    local sg,sNpc=approach(1)
    assert(sg.stamina==Journey.maxStamina)
    assert(sg:act("strike",sNpc.pos)=="strike")
    assert(sg.stamina==Journey.maxStamina-Journey.attackCost)

    -- Exhausted player cannot strike again.
    local ex,eNpc=approach(1)
    ex.stamina=Journey.attackCost-1
    local coinsBefore=ex.coins
    assert(not ex:act("strike",eNpc.pos))
    assert(ex.stamina==Journey.attackCost-1 and ex.coins==coinsBefore and ex.state.enemies[eNpc.pos])

    -- Peaceful talk succeeds even at 0 stamina and leaves stamina at 0.
    local tk,tNpc=approach(1)
    tk.stamina=0
    assert(tk:act("talk",tNpc.pos)==Encounters.cast[tNpc.kind].gift)
    assert(tk.stamina==0)

    -- Pawn diagonal capture costs attackCost and does not regen on the killing move.
    local cap,cGuard=approach(1)
    assert(cap:act("move",1,cGuard.pos)=="coin")
    assert(cap.stamina==Journey.maxStamina-Journey.attackCost)

    -- Exhausted pawn capture is rejected cleanly without moving or removing the enemy.
    local capEx,cGuard2=approach(1)
    capEx.stamina=Journey.attackCost-1
    local posBefore=capEx.state.pos
    assert(not capEx:act("move",1,cGuard2.pos))
    assert(capEx.state.pos==posBefore and capEx.stamina==Journey.attackCost-1 and capEx.state.enemies[cGuard2.pos])

    -- Advancing new rows regenerates staminaRegen per row (capped at maxStamina).
    local rg=Journey.new(17,0)
    rg.stamina=10
    assert(rg:act("move",1,id(4,2)))
    assert(rg.stamina==10+Journey.staminaRegen)
    assert(rg:act("move",1,id(4,3)))
    assert(rg.stamina==10+Journey.staminaRegen*2)
    assert(rg:act("move",1,id(4,4)))
    assert(rg.stamina==10+Journey.staminaRegen*3)
    -- Sideways/backward move and reset do NOT restore stamina.
    local afterAdvance=rg.stamina
    assert(rg:act("move",2,id(5,2)))
    assert(rg.stamina==afterAdvance)
    assert(rg:act("reset"))
    assert(rg.stamina==afterAdvance)
    -- Regen caps at maxStamina.
    rg.stamina=Journey.maxStamina-2
    for d=1,4 do assert(rg:act("move",1,id(4,d+1))) end
    assert(rg.stamina==Journey.maxStamina)
end

-- Encounter sparsity: 2 in the opening 0..24 stretch, then at most 1 per 25-row checkpoint.
do
    local g=Journey.new(17,0)
    local seenBySeg={}
    while g.front<100 do
        local x,curY=Rules.xy(g.state.pos)
        local d=curY
        for _,npc in g.travellers do
            local seg=math.floor(npc.origin/25)
            seenBySeg[seg]=seenBySeg[seg] or {}
            seenBySeg[seg][npc.origin]=true
        end
        if g.boss and g.boss.active and d>=g.boss.start then
            solveBoss(g)
            continue
        end
        for i=#g.travellers,1,-1 do
            local npc=g.travellers[i]
            if npc.hostile and Encounters.near(g.state.pos,npc.pos) then
                g:act("strike",npc.pos)
            end
        end
        local lane=4
        if Rules.biome(d,17).id=="lightOnly" and not Rules.biomeRowSafe(d) then
            lane=if d%2==1 then 4 else (((17+math.floor(d/2))%2==0) and 3 or 5)
        elseif d>g.unlock[4] and ((d%25<14 and d%25>1) or (d%25>16 and d%25<24)) then
            lane+=((17+math.floor(d/5))%2==0 and 1 or -1)
            if d%5==0 then lane=4 end
        end
        local dest=math.clamp(lane,x-1,x+1)
        assert(g:act("move",dest==x and 1 or 4,id(dest,d+1))~="death")
        if d%50==0 then assert(g:act("choose",7)=="chosen") end
    end
    for seg=0,3 do
        local count=0
        for _ in seenBySeg[seg] or {} do count+=1 end
        assert(count==(seg==0 and 2 or 1),"Unexpected encounter count in segment "..seg..": "..count)
    end
end

-- Watchman boss: short 2-switch arena (39-41) and full 3-switch arena (775-777).
do
    local function toWatchman(seed)
        local g=Journey.new(seed,0)
        while g.front<38 do
            local d=g.front+1
            for i=#g.travellers,1,-1 do
                local npc=g.travellers[i]
                if npc.hostile and Encounters.near(g.state.pos,npc.pos) then
                    g:act("strike",npc.pos)
                end
            end
            local x=Rules.xy(g.state.pos)
            local lane=4
            if Rules.biome(d,seed).id=="lightOnly" and not Rules.biomeRowSafe(d) then
                lane=if d%2==1 then 4 else (((seed+math.floor(d/2))%2==0) and 3 or 5)
            elseif d>g.unlock[4] and ((d%25<14 and d%25>1) or (d%25>16 and d%25<24)) then
                lane+=((seed+math.floor(d/5))%2==0 and 1 or -1)
                if d%5==0 then lane=4 end
            end
            local dest=math.clamp(lane,x-1,x+1)
            assert(g:act("move",dest==x and 1 or 4,id(dest,d+1))~="death")
        end
        return g
    end

    -- Spawns on the board as an impassable Rook, walks orthogonally, charges along its lines, blocks/kills/shuts down.
    local wg=toWatchman(17)
    assert(wg.boss and wg.boss.active and wg.boss.total==2 and wg.boss.left==2)
    local _,wy=Rules.xy(wg.boss.pos)
    assert(wg.state.bossPos==wg.boss.pos and wy>=wg.boss.start and wy<=wg.boss.gate+1)
    for form=1,4 do assert(not Rules.moves(wg.state,form)[wg.boss.pos]) end

    -- Moving toward Watchman's attack cross triggers a Rook charge hit, and Watchman relocates cleanly.
    local hitDest
    for _,form in {3,4,2,1} do
        for dest,kind in Rules.moves(wg.state,form) do
            if kind~="attack" and Rules.at(wg.state,dest)~="!" and wg.boss.cells[dest] then
                hitDest={form,dest}
                break
            end
        end
        if hitDest then break end
    end
    assert(hitDest,"Expected a reachable cell in Watchman Rook cross")
    local prevPos=wg.boss.pos
    local hp0=wg.health
    assert(wg:act("move",hitDest[1],hitDest[2])=="hit")
    assert(wg.boss.hit and wg.boss.strike.from==prevPos and wg.boss.strike.to==hitDest[2] and wg.health==hp0-1)
    assert(wg.boss.pos~=wg.state.pos and wg.state.bossPos==wg.boss.pos)
    local bpx,bpy=Rules.xy(prevPos)
    local bnx,bny=Rules.xy(wg.boss.pos)
    assert(bpx==bnx or bpy==bny)
    assert(math.max(math.abs(bpx-bnx),math.abs(bpy-bny))<=3)
    assert(Rules.at(wg.state,wg.boss.pos)~="K")

    -- Shield blocks Watchman charge.
    local sg=toWatchman(17)
    sg.perks.shield=1
    local sMove
    for _,form in {3,4,2,1} do
        for dest,kind in Rules.moves(sg.state,form) do
            if kind~="attack" and Rules.at(sg.state,dest)~="!" and sg.boss.cells[dest] then
                sMove={form,dest}
                break
            end
        end
        if sMove then break end
    end
    assert(sMove)
    local sHp=sg.health
    assert(sg:act("move",sMove[1],sMove[2])=="blocked")
    assert(sg.boss.hit and sg.health==sHp and sg.perks.shield==nil)

    -- Lethal charge at 1 HP ends the run.
    local lg=toWatchman(17)
    lg.health=1
    local lMove
    for _,form in {3,4,2,1} do
        for dest,kind in Rules.moves(lg.state,form) do
            if kind~="attack" and Rules.at(lg.state,dest)~="!" and lg.boss.cells[dest] then
                lMove={form,dest}
                break
            end
        end
        if lMove then break end
    end
    assert(lMove)
    assert(lg:act("move",lMove[1],lMove[2])=="death")
    assert(lg.health==0 and lg.done and lg.boss.hit)

    -- Solve short Watchman: disables on 2nd switch, removes bossPos, lowers bridge 41, awards +10 coins.
    local dg=toWatchman(17)
    local dc=dg.coins
    assert(solveBoss(dg)=="boss" and not dg.boss and not dg.state.bossPos and not dg.lock and dg.coins==dc+10)

    -- Full 3-switch Watchman at checkpoint 775 unlocks all 4 forms and opens bridge 777 only after 3 switches.
    local fg=Journey.new(1,775)
    assert(fg.front==775 and fg.lock=="boss")
    assert(fg.boss and fg.boss.active and fg.boss.total==3 and fg.boss.left==3)
    assert(fg.state.bossPos==fg.boss.pos and fg.boss.pos==id(4,777))
    for form=1,4 do assert(fg.furthest>=fg.unlock[form]) end
    local fc=fg.coins
    assert(solveBoss(fg)=="boss" and fg.coins==fc+10 and fg.front==777 and not fg.state.bossPos)
end

-- Chess-rule ranged captures for Knight, Rook, and Bishop (non-adjacent).
do
    local function setupEncounter(seed,posX,posY,targetX,targetY)
        local g=Journey.new(seed,0)
        g.furthest=12
        g.state.pos=id(posX,posY)
        for _,npc in g.travellers do g.state.enemies[npc.pos]=nil end
        local npc=assert(g.travellers[1])
        npc.pos=id(targetX,targetY)
        g.state.enemies[npc.pos]=true
        return g,npc
    end

    -- Knight captures from L-shape distance (non-adjacent) and respects stamina.
    local kg,kNpc=setupEncounter(1,3,1,5,2)
    assert(not Encounters.near(kg.state.pos,kNpc.pos))
    assert(Rules.moves(kg.state,2)[kNpc.pos]=="attack")
    kg.stamina=Journey.attackCost-1
    assert(not kg:act("move",2,kNpc.pos) and kg.state.enemies[kNpc.pos])
    kg.stamina=Journey.maxStamina
    kg.perks.bounty=true
    assert(kg:act("move",2,kNpc.pos)=="coin")
    assert(kg.state.pos==kNpc.pos and not kg.state.enemies[kNpc.pos] and kg.coins==6)
    assert(kg.stamina==Journey.maxStamina-Journey.attackCost)

    -- Rook captures straight down a clear ray (distance 3) and cannot pass through.
    local rg,rNpc=setupEncounter(1,4,1,4,4)
    assert(not Encounters.near(rg.state.pos,rNpc.pos))
    assert(Rules.moves(rg.state,3)[rNpc.pos]=="attack")
    assert(not Rules.moves(rg.state,3)[id(4,5)])
    assert(rg:act("move",3,rNpc.pos)=="coin")
    assert(rg.state.pos==rNpc.pos and not rg.state.enemies[rNpc.pos] and rg.coins==3)
    assert(rg.stamina==Journey.maxStamina-Journey.attackCost)

    -- Bishop captures along a clear diagonal (distance 2) and cannot pass through.
    local bg,bNpc=setupEncounter(1,2,1,4,3)
    assert(not Encounters.near(bg.state.pos,bNpc.pos))
    assert(Rules.moves(bg.state,4)[bNpc.pos]=="attack")
    assert(not Rules.moves(bg.state,4)[id(5,4)])
    assert(bg:act("move",4,bNpc.pos)=="coin")
    assert(bg.state.pos==bNpc.pos and not bg.state.enemies[bNpc.pos] and bg.coins==3)
    assert(bg.stamina==Journey.maxStamina-Journey.attackCost)

    -- Distant talk/strike without a chess capture still fails.
    local far,fNpc=setupEncounter(1,1,1,5,2)
    assert(not far:act("talk",fNpc.pos) and not far:act("strike",fNpc.pos))
end

-- Biomes: randomized per (seed, segment) with ~50% default, plus mechanics for all 5 biomes.
do
    local counts={}
    local sample={}
    local totalSamples=0
    for seed=1,40 do
        for seg=1,10 do
            local b=Rules.biome(seg*25,seed)
            counts[b.id]=(counts[b.id] or 0)+1
            totalSamples+=1
            if not sample[b.id] and seg>=2 then sample[b.id]={seed,seg*25} end
        end
    end
    local defShare=counts.default/totalSamples
    assert(defShare>=.4 and defShare<=.6,"default share out of range: "..defShare)
    for _,b in Rules.biomes do
        assert(counts[b.id] and counts[b.id]>0 and sample[b.id],"missing biome "..b.id)
    end
    -- Segment 0 never rolls lightOnly/molten/overdrive.
    for seed=1,50 do
        local b0=Rules.biome(0,seed).id
        assert(b0=="default" or b0=="shifting")
    end

    -- default: normal rules (no shifting, dark allowed, floor intact, slideRange 3).
    local ds,dd=sample.default[1],sample.default[2]
    local dg=Journey.new(ds,dd)
    assert(dg.biome.id=="default")
    local dRows={}
    for r=dd+1,dd+14 do dRows[r]=dg.state.rows[r+1-dg.state.offset] end
    assert(dg:act("move",1,id(4,dd+2)))
    assert(dg.wallPhase==1)
    for r=dd+1,dd+14 do assert(dRows[r]==dg.state.rows[r+1-dg.state.offset],"default row changed at "..r) end
    assert(not Rules.forbiddenDark(4,dd+2,dg.state))
    assert(dg:act("move",1,id(4,dd+3)))
    assert(Rules.at(dg.state,id(4,dd+2))==".")
    local dClear=Rules.new(table.create(8,"......."),{},dd,dd+8)
    dClear.biomeActive=true
    dClear.seed=ds
    dClear.pos=id(1,dd+2)
    assert(Rules.moves(dClear,3)[id(4,dd+2)]=="roll" and not Rules.moves(dClear,3)[id(5,dd+2)])
    assert(not Rules.moves(dClear,1)[id(1,dd+4)])

    -- shifting: walls oscillate on wallPhase without erroring or blocking safe lane.
    local ss,sd=sample.shifting[1],sample.shifting[2]
    local sg=Journey.new(ss,sd)
    assert(sg.biome.id=="shifting")
    local sRows={}
    for r=sd+1,sd+14 do sRows[r]=sg.state.rows[r+1-sg.state.offset] end
    assert(sg:act("move",1,id(4,sd+2)))
    assert(sg.wallPhase==1)
    local shiftedAny=false
    for r=sd+1,sd+14 do
        if sRows[r]~=sg.state.rows[r+1-sg.state.offset] then shiftedAny=true break end
    end
    assert(shiftedAny,"expected at least one shifting row to move walls")

    -- lightOnly: dark squares blocked, respawning at checkpoint unlocks Bishop immediately.
    local ls,ld=sample.lightOnly[1],sample.lightOnly[2]
    local lg=Journey.new(ls,ld)
    assert(lg.biome.id=="lightOnly" and lg.furthest>=lg.unlock[4])
    local darkFile=Rules.isDark(id(4,ld+2)) and 4 or 3
    local lightFile=darkFile==4 and 3 or 4
    assert(Rules.forbiddenDark(darkFile,ld+2,lg.state) and not Rules.floor(darkFile,ld+2,lg.state))
    assert(not Rules.forbiddenDark(lightFile,ld+2,lg.state))

    -- molten: leaving "." turns it into "_" even with repair perk; checkpoint row stays solid.
    local ms,md=sample.molten[1],sample.molten[2]
    local mg=Journey.new(ms,md)
    mg.perks.repair=true
    assert(mg.biome.id=="molten")
    assert(mg:act("move",1,id(4,md+2)))
    assert(Rules.at(mg.state,id(4,md+1))==".")
    assert(mg:act("move",1,id(4,md+3)))
    assert(Rules.at(mg.state,id(4,md+2))=="_")

    -- overdrive: Rook/Bishop slide up to 5, Pawn steps 2 on open floor.
    local osSeed,od=sample.overdrive[1],sample.overdrive[2]
    local oClear=Rules.new(table.create(8,"......."),{},od,od+8)
    oClear.biomeActive=true
    oClear.seed=osSeed
    oClear.pos=id(1,od+2)
    assert(Rules.biome(od+1,osSeed).id=="overdrive" and not Rules.biomeRowSafe(od+1))
    assert(Rules.moves(oClear,1)[id(1,od+4)]=="step")
    assert(Rules.moves(oClear,3)[id(6,od+2)]=="roll")
    assert(Rules.moves(oClear,4)[id(6,od+7)]=="glide")
end

-- Inventory is run-local. Only successful landings and server-approved actions count.
do
    local g=Journey.new(17,0)
    assert(not g:act("equip","spring") and not g:act("equip",{}) and not g:act("charge"))
    assert(g.drops[1].pos==id(4,3) and g.drops[1].id=="spring")
    assert(g:act("move",1,id(4,2)) and not g.pickup)
    assert(g:act("move",1,id(4,3)) and g.pickup=="spring")
    assert(g:act("equip","spring")=="equipped" and g.steps==2)
    g.stamina=0
    assert(g:act("move",1,id(4,4)) and g.stamina==3)
    assert(g:act("reset") and g.bag.active.spring)
    assert(g:act("move",1,id(4,2)) and g:act("move",1,id(4,3)))
    assert(not g.pickup and g.bag.charges==0)
    assert(Relics.take(g.bag,"spring")=="charge")
    g.stamina=100
    assert(not g:act("charge") and g.bag.charges==1)
    g.stamina=88
    assert(g:act("charge") and g.stamina==100 and g.bag.charges==0)
    for _,item in Relics.list do g.bag.owned[item.id]=true end
    assert(g:act("equip","die") and not g:act("equip","key"))
    assert(g:act("equip","spring")=="removed" and g:act("equip","key"))
    Rules.set(g.state,id(4,4),"$")
    assert(g:act("move",1,id(4,4)) and g.coins==2)
    g.stamina=1
    Rules.set(g.state,id(4,5),"K")
    assert(g:act("move",1,id(4,5)) and g.stamina==18)
    for _,action in {"strike","move"} do
        local fight,npc=approach(17)
        for _,name in {"coil","badge"} do
            Relics.take(fight.bag,name)
            assert(fight:act("equip",name))
        end
        assert(fight:act(action,action=="strike" and npc.pos or 1,npc.pos))
        assert(fight.stamina==47 and fight.coins==5)
    end
    local fresh=Journey.new(17,24)
    assert(not next(fresh.bag.owned))
    Relics.take(fresh.bag,"heart")
    assert(fresh:act("equip","heart"))
    fresh.health=1
    fresh.front=24
    fresh.state=Rules.new({".......","......."},fresh.perks,24,26)
    fresh.state.pos=id(4,25)
    assert(fresh:act("move",1,id(4,26)) and fresh.health==3)
    fresh.done=true
    assert(not fresh:act("equip","heart"))
end
return table.concat(Rules.rows)
