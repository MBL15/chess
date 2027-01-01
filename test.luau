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
            local open = clear(a,b)
            local line = open and distance > 0 and distance <= 3
            for step = 1,distance-1 do
                if not clear(x+sx*step,y+sy*step) then line = false end
            end
            local pawn = dy == 1 and ((dx == 0 and open) or (math.abs(dx) == 1 and s.enemies[dest] == true))
            assert((sets[1][dest] ~= nil) == pawn)
            assert((sets[2][dest] ~= nil) == (open and dx^2+dy^2 == 5))
            assert((sets[3][dest] ~= nil) == (line and dx*dy == 0 and (distance==3 or not clear(a+sx,b+sy))))
            assert((sets[4][dest] ~= nil) == (line and math.abs(dx) == math.abs(dy)))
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
local function walk(seed,initial,finish)
    local game=Journey.new(seed,initial)
    local gifts,bosses=0,0
    for d=game.front+1,finish do
        for i=#game.travellers,1,-1 do
            local npc=game.travellers[i]
            if npc.hostile and Encounters.near(game.state.pos,npc.pos) then
                assert(game:act("strike",npc.pos)=="strike")
            end
        end
        local x=Rules.xy(game.state.pos)
        local lane=4
        if d>game.unlock[4] and ((d%25<14 and d%25>1) or (d%25>16 and d%25<24)) then
            lane+=((seed+math.floor(d/5))%2==0 and 1 or -1)
            if d%5==0 then lane=4 end
        end
        local dest=math.clamp(lane,x-1,x+1)
        local result=game:act("move",dest==x and 1 or 4,id(dest,d+1))
        assert(result and result~="death",seed.." rank "..d.." "..game.state.switches.." "..game.state.limit.." "..game.state.pos.." "..dest.." "..table.concat(game.state.rows,":"))
        assert(game.total==math.max(initial,d) and #game.state.rows<=27)
        if (d+1)%777==0 then
            assert(game.lock=="boss" and not game:act("move",2,id(dest+1,d+3)))
            if dest>4 then assert(game:act("move",3,id(dest-3,d+1))=="step") end
            assert(game:act("move",3,id(1,d+1))=="switch")
            assert(not game:act("move",3,id(7,d+1)))
            assert(game:act("move",3,id(4,d+1))=="step")
            assert(game:act("move",3,id(7,d+1))=="switch")
            assert(game:act("move",3,id(4,d+1))=="step")
        end
        if result=="offer" then
            assert(d%50==0 and not game:act("reset") and not game:act("choose",999))
            assert(game:act("choose",7)=="chosen")
            gifts+=1
        elseif result=="boss" then bosses+=1
        elseif d==7777 then assert(result=="heaven" and game.done) end
    end
    if initial==0 and finish==7777 then assert(gifts==155 and bosses==10) end
end
walk(17,0,7777)
walk(3,7776,7777)
for i=1,10 do
    walk(i,i*777-1,i*777+5)
end
for seed=1,16 do walk(seed,0,120) end
assert(Journey.new(17,7777).practice)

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

return table.concat(Rules.rows)
