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
for d=4,7 do assert(g:act("move",1,id(4,d+1))) end
blocked(g,3)
assert(g:act("move",1,id(4,9)))
assert(g:act("move",3,id(4,6)) and g.total==8)
assert(g:act("move",3,id(4,9)) and g.total==8)
assert(g:act("move",1,id(4,10)))
blocked(g,4)
if g.state.enemies[id(4,11)] then assert(g:act("strike",id(4,11))) end
assert(g:act("move",1,id(4,11)))
assert(g:act("reset") and g.total==10 and g.furthest==10)
assert(g:act("move",4,id(5,2)) and g.total==10)
assert(g:act("move",3,id(2,2)) and g.total==10)
assert(g:act("move",2,id(4,3)) and g.total==10)
for form=2,4 do blocked(Journey.new(17,g.total),form) end
local replay=Journey.new(29,53)
assert(replay.front==50 and replay.total==53)
assert(replay:act("move",1,id(4,52)) and replay.total==53)
local function solveBoss(game,keepHp)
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
        local bossThreats=game.boss and game.boss.cells or {}
        local bestScore,bestForm,bestDest=math.huge,nil,nil
        for pass=1,2 do
            for form=1,4 do
                if game.furthest<game.unlock[form] then continue end
                for dest,kind in Rules.moves(s,form) do
                    if kind=="attack" or Rules.at(s,dest)=="!" then continue end
                    if pass==1 and enemyThreats[dest] then continue end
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
            if bestForm then break end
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
        if keepHp then game.health=Journey.maxHealth end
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
        if keepHp then game.health=Journey.maxHealth end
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
local function chaosDangerSet(chaos)
    local set={}
    if not chaos then return set end
    if chaos.sniper and not chaos.sniper.fired then
        for _,cid in chaos.sniper.cells do set[cid]=true end
    end
    if chaos.drop and not chaos.drop.landed then
        set[chaos.drop.pos]=true
    end
    if chaos.cataclysm and not chaos.cataclysm.fired then
        for _,cid in chaos.cataclysm.cells do set[cid]=true end
    end
    return set
end
local function bfsFirstStep(game,isGoal,danger,eThreats)
    local savedPos=game.state.pos
    local queue={savedPos}
    local head=1
    local firstForm,firstDest,seen={},{},{[savedPos]=true}
    while head<=#queue and head<=120 do
        local u=queue[head]
        head+=1
        game.state.pos=u
        for f=1,4 do
            if game.furthest<game.unlock[f] then continue end
            for v,kind in Rules.moves(game.state,f) do
                if kind=="attack" or kind=="break" or Rules.isHazard(Rules.at(game.state,v)) then continue end
                if u==savedPos and (danger[v] or eThreats[v]) then continue end
                if not seen[v] then
                    seen[v]=true
                    firstForm[v]=if u==savedPos then f else firstForm[u]
                    firstDest[v]=if u==savedPos then v else firstDest[u]
                    if isGoal(v) then
                        game.state.pos=savedPos
                        return firstForm[v],firstDest[v]
                    end
                    table.insert(queue,v)
                end
            end
        end
    end
    game.state.pos=savedPos
    return nil,nil
end
local function walkTo(game,seed,finish,onStep,keepHp,initial)
    if keepHp==nil then keepHp=true end
    local gifts,bosses=0,0
    local bridgeVisited,lastLimit,prevPos={},nil,nil
    local startFront=game.front
    local iters,maxIters=0,math.max(100,finish-startFront)*6+500
    local prevFront,stallTurns=game.front,0
    while game.front<finish do
        iters+=1
        assert(iters<=maxIters,"walk loop exceeded max iterations at seed "..seed.." rank "..game.front)
        if game.front==prevFront then stallTurns+=1 else stallTurns=0 prevFront=game.front end
        if onStep then onStep(game) end
        local x,curY=Rules.xy(game.state.pos)
        local d=curY
        if game.state.limit~=lastLimit then
            table.clear(bridgeVisited)
            lastLimit=game.state.limit
        end
        if keepHp then game.health=Journey.maxHealth end
        if game.boss and game.boss.active and d>=game.boss.start then
            local res=solveBoss(game,keepHp)
            if res=="boss" then bosses+=1 end
            continue
        end
        if stallTurns>=8 then game.stamina=Journey.maxStamina end
        for i=#game.travellers,1,-1 do
            local npc=game.travellers[i]
            if npc.hostile and Encounters.near(game.state.pos,npc.pos) then
                if game.stamina>=Journey.attackCost then
                    assert(game:act("strike",npc.pos)=="strike")
                end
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
        local moveForm,moveDest=dest==x and 1 or 4,id(dest,d+1)
        local danger=if stallTurns>=8 then {} else chaosDangerSet(game.chaos)
        if stallTurns<8 and game.chaos and game.chaos.mimicCoins then
            for _,cid in game.chaos.mimicCoins do danger[cid]=true end
        end
        local eThreats=if stallTurns>=4 then {} else Encounters.threats(game.state,game.travellers)
        local curMoves=Rules.moves(game.state,moveForm)
        local onBridge=game.lock=="bridge" and curY>=game.state.limit-3
        local plannedRisky=stallTurns>=4 or onBridge or game.furthest<game.unlock[moveForm] or (not curMoves[moveDest]) or curMoves[moveDest]=="attack" or Rules.isHazard(Rules.at(game.state,moveDest)) or danger[moveDest] or eThreats[moveDest]
        if plannedRisky then
            if onBridge then
                local sx,sy=4,game.state.limit
                for fx=1,7 do
                    if Rules.at(game.state,id(fx,game.state.limit))=="K" then
                        sx,sy=fx,game.state.limit
                        break
                    end
                end
                local swId=id(sx,sy)
                local bf,bd=bfsFirstStep(game,function(v) return v==swId end,danger,eThreats)
                if not bf then
                    bf,bd=bfsFirstStep(game,function(v) return v==swId end,danger,{})
                end
                if not bf then
                    local bestScore=math.huge
                    for f=1,4 do
                        if game.furthest<game.unlock[f] then continue end
                        for cand,kind in Rules.moves(game.state,f) do
                            if kind=="attack" or Rules.isHazard(Rules.at(game.state,cand)) then continue end
                            local cx,cy=Rules.xy(cand)
                            local dx,dy=sx-cx,sy-cy
                            local isSwitch=cand==swId
                            local canHitK=(dx==0 and dy==1) or (dx*dx+dy*dy==5) or (math.abs(dx)==math.abs(dy) and math.abs(dx)<=3 and dx~=0)
                            local score=(danger[cand] and 1000 or 0)+(eThreats[cand] and 400 or 0)+(kind=="break" and 35 or 0)
                                +(isSwitch and -500 or (canHitK and -220 or 0))
                                +(bridgeVisited[cand] or 0)*80
                                +math.abs(dx)*8+math.abs(dy)*12
                            if score<bestScore then bestScore,bf,bd=score,f,cand end
                        end
                    end
                end
                if not bf then
                    for f=1,4 do
                        if game.furthest<game.unlock[f] then continue end
                        for cand,kind in Rules.moves(game.state,f) do
                            if kind~="attack" or game.stamina>=Journey.attackCost then bf,bd=f,cand break end
                        end
                        if bf then break end
                    end
                end
                if not bf then
                    game.stamina=Journey.maxStamina
                    for f=1,4 do
                        if game.furthest<game.unlock[f] then continue end
                        for cand in Rules.moves(game.state,f) do bf,bd=f,cand break end
                        if bf then break end
                    end
                end
                if bf and bd then
                    moveForm,moveDest=bf,bd
                    bridgeVisited[moveDest]=(bridgeVisited[moveDest] or 0)+1
                end
            else
                local bf,bd=bfsFirstStep(game,function(v)
                    local _,vy=Rules.xy(v)
                    -- After a detour, avoid cycling back to the same blocked square.
                    local goal=stallTurns>=4 and game.front+1 or curY
                    return vy>goal and not danger[v] and not eThreats[v]
                end,danger,eThreats)
                if not bf then
                    local bestScore=math.huge
                    for f=1,4 do
                        if game.furthest<game.unlock[f] then continue end
                        for cand,kind in Rules.moves(game.state,f) do
                            local cx,cy=Rules.xy(cand)
                            local canAtk=stallTurns>=8 and kind=="attack" and cy>curY and game.stamina>=Journey.attackCost
                            if (kind=="attack" and not canAtk) or Rules.isHazard(Rules.at(game.state,cand)) then continue end
                            local penalty=(danger[cand] and 1000 or 0)+(eThreats[cand] and 400 or 0)+(cand==prevPos and 45 or 0)
                                +(kind=="break" and 35 or 0)+((game.biome.id=="molten" and cy<curY) and 150 or 0)
                                +(canAtk and 15 or 0)
                            local score=penalty+(math.abs(cy-(d+1))*25)+math.abs(cx-lane)*6+(cy<curY and 80 or 0)
                            if score<bestScore then bestScore,bf,bd=score,f,cand end
                        end
                    end
                end
                if not bf then
                    for f=1,4 do
                        if game.furthest<game.unlock[f] then continue end
                        for cand,kind in Rules.moves(game.state,f) do
                            if kind~="attack" or game.stamina>=Journey.attackCost then bf,bd=f,cand break end
                        end
                        if bf then break end
                    end
                end
                if not bf then
                    game.stamina=Journey.maxStamina
                    for f=1,4 do
                        if game.furthest<game.unlock[f] then continue end
                        for cand in Rules.moves(game.state,f) do bf,bd=f,cand break end
                        if bf then break end
                    end
                end
                if bf and bd then moveForm,moveDest=bf,bd end
            end
        end
        prevPos=game.state.pos
        local result=game:act("move",moveForm,moveDest)
        local _,ny=Rules.xy(moveDest)
        local destRank=ny-1
        assert(result and result~="death",seed.." rank "..d.." "..game.state.switches.." "..game.state.limit.." "..game.state.pos.." "..moveDest.." "..table.concat(game.state.rows,":"))
        if initial then assert(game.total>=math.max(initial,destRank) and #game.state.rows<=27) end
        if result=="offer" then
            assert(destRank%50==0 and not game:act("reset") and not game:act("choose",999))
            assert(game:act("choose",7)=="chosen")
            gifts+=1
        elseif result=="boss" then bosses+=1
        elseif destRank==7777 then assert(result=="heaven" and game.done) end
    end
    return gifts,bosses
end
local function walk(seed,initial,finish)
    local game=Journey.new(seed,initial)
    local gifts,bosses=walkTo(game,seed,finish,nil,true,initial)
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
    local function stepSafe(game,seed)
        local x,curY=Rules.xy(game.state.pos)
        local d=curY
        local lane=4
        if d>game.unlock[4] and ((d%25<14 and d%25>1) or (d%25>16 and d%25<24)) then
            lane+=((seed+math.floor(d/5))%2==0 and 1 or -1)
            if d%5==0 then lane=4 end
        end
        local dest=math.clamp(lane,x-1,x+1)
        return assert(game:act("move",dest==x and 1 or 4,id(dest,d+1)))
    end
    assert(stepSafe(g,17)~="death")
    assert(findHostile(g,foeOrigin).cooldown==1 and not threatenedBy(g,findHostile(g,foeOrigin).pos))
    assert(stepSafe(g,17)~="death")
    local recovered=findHostile(g,foeOrigin)
    assert(recovered and recovered.cooldown==0 and threatenedBy(g,recovered.pos))

    -- Crossing checkpoint 25 restores +1 HP (never above maxHealth).
    walkTo(g,17,24,nil,true)
    g.health=Journey.maxHealth-1
    walkTo(g,17,25,nil,false)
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
    walkTo(g,17,100,function(game)
        for _,npc in game.travellers do
            local seg=math.floor(npc.origin/25)
            seenBySeg[seg]=seenBySeg[seg] or {}
            seenBySeg[seg][npc.origin]=true
        end
    end,true)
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
        walkTo(g,seed,38,nil,true)
        g.pendingSniper,g.pendingDrop,g.pendingCataclysm=nil,nil,nil
        for _,npc in g.travellers do g.state.enemies[npc.pos]=nil end
        g.travellers={}
        g.health=Journey.maxHealth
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
    Rules.set(lg.state,id(darkFile,ld+2),".")
    Rules.set(lg.state,id(lightFile,ld+2),".")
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

-- Relic spacing, late checkpoints, protection from repeats and charge reserve.
do
    for seed=1,32 do
        for _,start in {0,25,750,775,1525} do
            local plan=Relics.schedule(seed,start,7777,Rules.biomeRowSafe)
            local bag=Relics.new()
            local count,prev=0,start
            for d=start+1,start+120 do
                local item=Relics.drop(plan,d,bag)
                if item then
                    count+=1
                    assert(not Rules.biomeRowSafe(d))
                    assert(count==1 or d-prev>=6)
                    prev=d
                    if count<=6 then
                        assert(not bag.owned[item])
                        if count==1 then assert(item=="spring") else Relics.take(bag,item) end
                    elseif count==7 then
                        assert(item=="spring")
                        Relics.take(bag,item)
                    else
                        bag.charges=3
                        assert(not Relics.drop(plan,d,bag))
                        bag.charges=2
                        assert(Relics.drop(plan,d,bag)==item)
                    end
                end
            end
            assert(count==8)
        end
    end
    local game=Journey.new(17,0)
    local milestones={}
    walkTo(game,17,120,function(g)
        while #milestones<g.progress.level-1 do table.insert(milestones,g.furthest) end
    end,true)
    assert(#milestones==5 and milestones[1]==6 and milestones[2]>=15 and milestones[3]<38)
    assert(milestones[4]>50 and milestones[5]>=90)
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

-- Biome obstacles & structures: breakable D, timed hazards P/p, energy pads J/j, biome safety.
do
    -- D (destructible barricade) blocks floor & rays, is smashable by all 4 pieces, clears to ".".
    local bar=Rules.new({".......","...D...","..D.D..","...#...",".......",".......","......."},{},0,7)
    assert(not Rules.floor(4,2,bar) and Rules.breakable(4,2,bar))
    bar.pos=id(4,1)
    assert(Rules.moves(bar,1)[id(4,2)]=="break")
    assert(Rules.moves(bar,3)[id(4,2)]=="break" and not Rules.moves(bar,3)[id(4,3)])
    assert(Rules.moves(bar,4)[id(4,2)]==nil and Rules.moves(bar,4)[id(3,2)]=="glide")
    bar.pos=id(2,2)
    assert(Rules.moves(bar,4)[id(3,3)]=="break" and not Rules.moves(bar,4)[id(4,4)])
    bar.pos=id(2,1)
    assert(Rules.moves(bar,2)[id(3,3)]=="break")
    -- Threat ray stops at D.
    local foe={pos=id(4,5),kind=3,hostile=true,cooldown=0}
    bar.enemies[foe.pos]=true
    local th=Encounters.threats(bar,{foe})
    assert(not th[id(4,2)] and not th[id(4,1)])
    -- Smashing D turns it to ".".
    bar.enemies[foe.pos]=nil
    bar.pos=id(4,1)
    assert(Rules.move(bar,1,id(4,2))=="break" and Rules.at(bar,id(4,2))=="." and Rules.floor(4,2,bar))

    -- Smashing D via Journey costs 0 stamina and persists across moves.
    local jg=Journey.new(17,0)
    jg.stamina=10
    Rules.set(jg.state,id(4,2),"D")
    assert(jg:act("move",1,id(4,2))=="break")
    assert(jg.stamina==10+Journey.staminaRegen and Rules.at(jg.state,id(4,2))==".")

    -- J/j relay pad restores +15 stamina (capped), becomes "j", and stays solid in molten biome.
    local sampleByBiome={}
    for seed=1,40 do
        for seg=1,12 do
            local b=Rules.biome(seg*25,seed)
            if not sampleByBiome[b.id] then sampleByBiome[b.id]={seed,seg*25} end
        end
    end
    local ms,md=sampleByBiome.molten[1],sampleByBiome.molten[2]
    local mg=Journey.new(ms,md)
    mg.stamina=50
    Rules.set(mg.state,id(4,md+2),"J")
    assert(mg:act("move",1,id(4,md+2))=="boost")
    assert(mg.stamina==50+Journey.staminaRegen+15 and Rules.at(mg.state,id(4,md+2))=="j")
    assert(mg:act("move",1,id(4,md+3)))
    assert(Rules.at(mg.state,id(4,md+2))=="j") -- did NOT collapse into "_" in molten

    -- Timed hazard P/p: P kills or consumes shield, p is safe floor, toggles on wallPhase.
    local ps,pd=sampleByBiome.shifting[1],sampleByBiome.shifting[2]
    local pg=Journey.new(ps,pd)
    -- Find any structure row containing P or p in the shifting segment.
    local timedPos,timedRow
    for r=pd+6,pd+21 do
        local line=pg.state.rows[r+1-pg.state.offset]
        if line then
            local px=line:find("[Pp]")
            if px then timedPos=id(px,r+1) timedRow=r break end
        end
    end
    assert(timedPos and timedRow,"Expected timed hazard P/p in shifting structure")
    local ch0=Rules.at(pg.state,timedPos)
    assert(pg:act("move",1,id(4,pd+2)))
    local ch1=Rules.at(pg.state,timedPos)
    assert(ch0~=ch1 and (ch0=="P" or ch0=="p") and (ch1=="P" or ch1=="p"))
    -- Direct lethality check for armed P and safety for retracted p.
    local hg=Journey.new(ps,pd)
    Rules.set(hg.state,id(4,pd+2),"P")
    hg.perks.shield=1
    assert(hg:act("move",1,id(4,pd+2))=="saved" and hg.perks.shield==nil)
    local hg2=Journey.new(ps,pd)
    Rules.set(hg2.state,id(4,pd+2),"P")
    assert(hg2:act("move",1,id(4,pd+2))=="death" and hg2.done)
    local hg3=Journey.new(ps,pd)
    Rules.set(hg3.state,id(4,pd+2),"p")
    assert(hg3:act("move",1,id(4,pd+2))=="step" and not hg3.done)

    -- Invariant check: default NEVER spawns P/p; lightOnly NEVER places D/P/p/J/$/F/! on dark squares.
    local ds,dd=sampleByBiome.default[1],sampleByBiome.default[2]
    local dg=Journey.new(ds,dd)
    local defSawStruct=false
    for r=dd+1,dd+15 do
        local line=dg.state.rows[r+1-dg.state.offset]
        if line then
            assert(not line:find("[Pp]"),"default biome must not spawn timed hazard P/p at "..r)
            if line:find("[DJ]") then defSawStruct=true end
        end
    end
    assert(defSawStruct,"expected default structure obstacle (D or J)")

    local ls,ld=sampleByBiome.lightOnly[1],sampleByBiome.lightOnly[2]
    local lg=Journey.new(ls,ld)
    for r=ld+1,ld+15 do
        if not Rules.biomeRowSafe(r) then
            local line=lg.state.rows[r+1-lg.state.offset]
            if line then
                for x=1,7 do
                    if Rules.isDark(r*7+x) then
                        local ch=line:sub(x,x)
                        assert(ch=="." or ch=="#" or ch=="_","Forbidden dark-tile object "..ch.." at "..x..","..r)
                    end
                end
            end
        end
    end
end

-- Hardcore Living World: Chaos Director (sniper, sky-drop, mimics, hunting, betrayal, press, cataclysm).
do
    local sampleByBiome={}
    for seed=1,40 do
        for seg=1,12 do
            local b=Rules.biome(seg*25,seed)
            if not sampleByBiome[b.id] then sampleByBiome[b.id]={seed,seg*25} end
        end
    end

    -- 1. Sniper rail strike telegraphs on steps%7==0 (d>=10) and smashes D barricades on fire.
    local ss,sd=sampleByBiome.default[1],sampleByBiome.default[2]
    local snGame=Journey.new(ss,sd)
    snGame.steps=6
    snGame.furthest=sd+12
    Rules.set(snGame.state,id(4,sd+2),".")
    assert(snGame:act("move",1,id(4,sd+2)))
    assert(snGame.steps==7 and snGame.chaos and snGame.chaos.sniper and not snGame.chaos.sniper.fired)
    local lineCells=snGame.chaos.sniper.cells
    local breakCell=lineCells[1]
    Rules.set(snGame.state,breakCell,"D")
    local hpBefore=snGame.health
    -- Step sideways/forward away from line (or verify hit if landing on line).
    local safeTarget
    for f=1,4 do
        if snGame.furthest<snGame.unlock[f] then continue end
        for cand,kind in Rules.moves(snGame.state,f) do
            if kind~="attack" and kind~="break" and not Rules.isHazard(Rules.at(snGame.state,cand)) and not table.find(lineCells,cand) then
                safeTarget={f,cand}
                break
            end
        end
        if safeTarget then break end
    end
    assert(safeTarget)
    snGame:act("move",safeTarget[1],safeTarget[2])
    assert(snGame.chaos.sniper and snGame.chaos.sniper.fired and not snGame.chaos.sniper.hit)
    assert(snGame.health==hpBefore)
    if Rules.xy(breakCell) then
        local bx,by=Rules.xy(breakCell)
        if by>snGame.state.offset and by<=snGame.state.limit then
            assert(Rules.at(snGame.state,breakCell)~="D")
        end
    end

    -- 2. Knight sky-drop telegraphs on steps%9==0 and spawns a persistent negative-origin hostile Knight.
    local kd=Journey.new(ss,sd)
    kd.steps=8
    kd.furthest=sd+12
    for r=sd+2,sd+4 do Rules.set(kd.state,id(4,r),".") end
    assert(kd:act("move",1,id(4,sd+2)))
    assert(kd.steps==9 and kd.chaos and kd.chaos.drop and not kd.chaos.drop.landed)
    local dropPos=kd.chaos.drop.pos
    local dodgeMove
    for f=1,4 do
        if kd.furthest<kd.unlock[f] then continue end
        for cand,kind in Rules.moves(kd.state,f) do
            if kind~="attack" and kind~="break" and cand~=dropPos and not Rules.isHazard(Rules.at(kd.state,cand)) then
                dodgeMove={f,cand}
                break
            end
        end
        if dodgeMove then break end
    end
    assert(dodgeMove)
    local beforeAmbush=kd.ambushSeq
    kd:act("move",dodgeMove[1],dodgeMove[2])
    assert(kd.chaos.drop and kd.chaos.drop.landed)
    assert(kd.ambushSeq<beforeAmbush)
    local foundKnight=false
    for _,npc in kd.travellers do
        if npc.origin<0 and npc.kind==2 and npc.hostile then foundKnight=true break end
    end
    assert(foundKnight,"Expected sky-dropped hostile Knight in travellers")

    -- 3. Mimic coin & mimic crate spawn hostile ambushes; mimic coin damages player (or consumes shield).
    local foundCoin
    for seed=1,20 do
        for r=10,24 do
            for x=1,7 do
                if (seed+r*31+x*17)%5==0 and x~=4 then
                    foundCoin={seed,r,x}
                    break
                end
            end
            if foundCoin then break end
        end
        if foundCoin then break end
    end
    assert(foundCoin)
    local mcGame=Journey.new(foundCoin[1],0)
    local mr,mx=foundCoin[2],foundCoin[3]
    mcGame.furthest=12
    mcGame.state.pos=id(mx,mr)
    Rules.set(mcGame.state,id(mx,mr+1),"$")
    mcGame.perks.shield=1
    assert(mcGame:act("move",1,id(mx,mr+1))=="blocked")
    assert(mcGame.perks.shield==nil and mcGame.coins==0)
    assert(mcGame.chaos and mcGame.chaos.mimic and mcGame.chaos.mimic.source=="coin")

    -- Crate mimic on (seed+dest)%4==0 with d>=6.
    local crateGame=Journey.new(17,0)
    crateGame.furthest=12
    crateGame.state.pos=id(4,10)
    local crateDest=id(4,11)
    while (17+crateDest)%4~=0 do crateDest+=1 end
    local cx,cy=Rules.xy(crateDest)
    crateGame.state.pos=id(cx,cy-1)
    Rules.set(crateGame.state,crateDest,"D")
    local seq0=crateGame.ambushSeq
    assert(crateGame:act("move",1,crateDest)=="break")
    assert(crateGame.chaos and crateGame.chaos.mimic and crateGame.chaos.mimic.source=="crate")
    assert(crateGame.ambushSeq<seq0)

    -- 4. Active enemy pursuit & peaceful betrayal.
    local hunt=Journey.new(17,0)
    hunt.travellers={{origin=-99,pos=id(2,7),kind=3,hostile=true,cooldown=0}}
    hunt.state.enemies[id(2,7)]=true
    Rules.set(hunt.state,id(3,6),".")
    Rules.set(hunt.state,id(4,2),".")
    hunt.state.pos=id(4,1)
    -- Put player within 6 rows of hunter.
    hunt.state.pos=id(4,2)
    hunt.front=2
    Rules.set(hunt.state,id(4,3),".")
    hunt:act("move",1,id(4,3))
    local hunter
    for _,n in hunt.travellers do if n.origin==-99 then hunter=n break end end
    assert(hunter and hunter.pos~=id(2,7),"Expected hostile hunter to step closer toward player")

    -- Peaceful NPC betrayal when player walks past an origin>=15 peaceful NPC with (seed+origin)%2==1.
    local betSeed=1
    local betOrigin=30
    local bet=Journey.new(betSeed,25)
    bet.front=betOrigin
    bet.best=betOrigin
    bet.state.pos=id(4,betOrigin+1)
    bet.travellers={{origin=betOrigin,pos=id(3,betOrigin+1),kind=1,hostile=false,cooldown=0,wasNear=true}}
    bet.state.enemies[id(3,betOrigin+1)]=true
    Rules.set(bet.state,id(4,betOrigin+2),".")
    assert(bet:act("move",1,id(4,betOrigin+2)))
    assert(bet.chaos and bet.chaos.betrayal,"Expected peaceful betrayal alert")
    local traitor
    for _,n in bet.travellers do if n.origin==betOrigin then traitor=n break end end
    assert(traitor and traitor.hostile and traitor.cooldown==1)

    -- 5. Rear Press Wave wakes after 3 stalled turns, advances, hits, and backs off.
    local pr=Journey.new(17,25)
    pr.furthest=40
    pr.perks.brakes=true
    -- Move back and forth on guaranteed-open checkpoint row 25 (y=26) without raising front.
    assert(pr:act("move",3,id(3,26))) -- stall 1
    assert(not pr.chaos.press)
    assert(pr:act("move",3,id(4,26))) -- stall 2
    assert(not pr.chaos.press)
    assert(pr:act("move",3,id(3,26))) -- stall 3 -> wakes press!
    assert(pr.chaos.press and pr.chaos.press.active)
    local pRow1=pr.chaos.press.row
    assert(pr:act("move",3,id(4,26))) -- stall 4 -> press advances!
    assert(pr.chaos.press.row>pRow1)
    pr.perks.shield=1
    assert(pr:act("move",3,id(3,26))) -- press reaches player!
    if pr.chaos.press.hit then
        assert(pr.perks.shield==nil)
    else
        assert(pr:act("move",3,id(4,26)))
        assert(pr.chaos.press.hit and pr.perks.shield==nil)
    end

    -- 6. Biome cataclysm triggers on steps%11==0 in non-default biomes (molten turns "." into "_").
    local ms,md=sampleByBiome.molten[1],sampleByBiome.molten[2]
    local catG=Journey.new(ms,md)
    catG.steps=10
    catG.furthest=md+12
    for r=md+2,md+4 do
        for fx=1,7 do Rules.set(catG.state,id(fx,r),".") end
    end
    assert(catG:act("move",1,id(4,md+2)))
    assert(catG.chaos and catG.chaos.cataclysm and catG.chaos.cataclysm.biome=="molten" and not catG.chaos.cataclysm.fired)
    local catCells=catG.chaos.cataclysm.cells
    local safeCat
    for f=1,4 do
        if catG.furthest<catG.unlock[f] then continue end
        for cand,kind in Rules.moves(catG.state,f) do
            if kind~="attack" and kind~="break" and not table.find(catCells,cand) then
                safeCat={f,cand}
                break
            end
        end
        if safeCat then break end
    end
    assert(safeCat)
    catG:act("move",safeCat[1],safeCat[2])
    assert(catG.chaos.cataclysm and catG.chaos.cataclysm.fired)
    local meltedAny=false
    for _,cid in catCells do
        local cx,cy=Rules.xy(cid)
        if cy>catG.state.offset and cy<=catG.state.limit and Rules.at(catG.state,cid)=="_" then
            meltedAny=true
        end
    end
    assert(meltedAny,"Expected molten cataclysm to collapse at least one tile into '_'")
end
-- Progression: draft legality, banking, controls, combat and relic combinations.
do
    local P=Progression
    for seed=1,48 do
        local game=Journey.new(seed,0)
        local p=game.progress
        assert(not game:act("talent","armor") and not game:act("reroll"))
        P.award(game,20000)
        assert(p.level==13 and p.points==12 and p.xp==0)
        for pick=1,12 do
            if pick==1 or pick==12 then
                local old=table.concat(p.choices)
                assert(game:act("reroll") and table.concat(p.choices)~=old)
            end
            assert(#p.choices==3)
            for i,key in p.choices do
                assert(P.byId[key] and not p.owned[key] and table.find(p.choices,key)==i)
            end
            local key=p.choices[(seed+pick)%3+1]
            assert(not game:act("talent",{}) and not game:act("talent","fake"))
            assert(game:act("talent",key)=="learned" and p.owned[key])
            assert(not game:act("talent",key) and p.points==12-pick)
        end
        assert(#p.choices==0 and p.rerolls==0 and not game:act("reroll"))
    end
    local game,npc=approach(1)
    local p=game.progress
    assert(game:act("talk",npc.pos) and p.points==0)
    P.award(game,4)
    assert(p.points==1)
    local xp=p.xp
    assert(game:act("reset") and game:act("move",1,id(4,2)) and p.xp==xp)
    game.offer={4,7}
    assert(not game:act("talent",p.choices[1]) and game:act("choose",7))
    assert(game:act("talent",p.choices[1]) and game:act("reset") and next(p.owned))
    assert(not next(Journey.new(1,game.total).progress.owned))
    local function learn(g,keys)
        for _,key in keys do
            g.progress.points=1
            g.progress.choices={key}
            assert(g:act("talent",key))
        end
    end
    local fight,target=approach(2)
    learn(fight,{"edge","drain","trophy","pact","fury","scar"})
    assert(fight.health==2 and fight.bag.charges==3)
    fight.bag.active.badge=true
    fight.health=1
    fight.stamina=28
    assert(P.cost(fight)==28 and P.regen(fight)==4)
    assert(fight:act("strike",target.pos) and fight.stamina==18 and fight.coins==9)
    assert(fight.perks.shield==1)
    P.attack(fight,0)
    P.attack(fight,0)
    assert(fight.health==2 and P.cost(fight)==55)
    local guard,dest=toFirstThreat(17)
    learn(guard,{"riposte","armor","medic"})
    assert(guard.perks.shield==2)
    guard.perks.shield=nil
    assert(guard:act("move",1,dest)=="hit" and P.cost(guard)==0)
    assert(guard:act("reset") and P.cost(guard)==65)
    assert(P.revive(guard) and guard.health==1 and not P.revive(guard))
    local road=Journey.new(17,0)
    learn(road,{"jump","stride","camp","overload","relay","scrap"})
    assert(Rules.range(road.state)==4)
    road.bag.active.key=true
    road.health=1
    road.stamina=0
    P.switch(road)
    assert(road.health==2 and road.stamina==25 and road.perks.shield==1)
    road.bag.active={spring=true,coil=true}
    for d=1,3 do assert(road:act("move",1,id(4,d+1))) end
    road.stamina=0
    local jumped=false
    for cell,kind in Rules.moves(road.state,2) do
        local _,y=Rules.xy(cell)
        if y>4 and kind=="jump" and Rules.at(road.state,cell)=="." then
            assert(road:act("move",2,cell))
            assert(road.stamina==4*(y-4)+11 and P.cost(road)==0)
            jumped=true
            break
        end
    end
    assert(jumped)
    road.bag.active.coil=nil
    assert(P.cost(road)==65)
    road.bag.active.coil=true
    P.attack(road,P.cost(road))
    assert(P.cost(road)==65)
    P.milestone(road)
    local prev=road.progress.xp
    P.milestone(road)
    assert(road.progress.delivered and road.progress.xp==prev)
end
return table.concat(Rules.rows)
