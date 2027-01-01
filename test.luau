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
            local line = open and distance > 0
            for step = 1,distance-1 do
                if not clear(x+sx*step,y+sy*step) then line = false end
            end
            local pawn = dy == 1 and ((dx == 0 and open) or (math.abs(dx) == 1 and s.enemies[dest] == true))
            assert((sets[1][dest] ~= nil) == pawn)
            assert((sets[2][dest] ~= nil) == (open and dx^2+dy^2 == 5))
            assert((sets[3][dest] ~= nil) == (line and dx*dy == 0 and not clear(a+sx,b+sy)))
            assert((sets[4][dest] ~= nil) == (line and math.abs(dx) == math.abs(dy)))
        end
    end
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
return table.concat(Rules.rows)
