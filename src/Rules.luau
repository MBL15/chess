local Rules = {}
Rules.slideRange = 3
Rules.biomes = {
    {id="default", name="Мастерская", rule="Обычные правила"},
    {id="shifting", name="Редуктор", rule="Стены сдвигаются после каждого хода"},
    {id="lightOnly", name="Стекольня", rule="На тёмные клетки нельзя наступать"},
    {id="molten", name="Литейная", rule="Пол проваливается после каждого шага"},
    {id="overdrive", name="Караул", rule="Ладья и Слон бьют на 5 клеток, Пешка ходит на 2"},
}
function Rules.biome(d, seed)
    local seg = math.floor(math.max(0, d) / 25)
    local s = (seed or 0) % 2147483647
    local h = (s + seg * 7919 + 104729) % 2147483647
    h = (h * 48271) % 2147483647
    h = (h * 48271 + seg * 3571) % 2147483647
    local roll = h % 100
    if roll < 50 then return Rules.biomes[1] end
    if seg == 0 then return Rules.biomes[2] end
    if roll < 64 then return Rules.biomes[2]
    elseif roll < 76 then return Rules.biomes[3]
    elseif roll < 88 then return Rules.biomes[4]
    else return Rules.biomes[5] end
end
function Rules.biomeRowSafe(d)
    if d <= 0 or d == 7777 or d % 25 == 0 or d % 25 == 15 or d % 25 == 16 then return true end
    if d >= 38 and d <= 41 then return true end
    local b = math.floor((d + 3) / 777) * 777
    if b > 0 and b < 7777 and d >= b - 3 and d <= b then return true end
    return false
end
function Rules.isHazard(c)
    return c == "!" or c == "P"
end
function Rules.isDark(id)
    return id % 2 == 0
end
function Rules.breakable(x, y, state)
    if x < 1 or x > 7 then return false end
    if state and state.limit and (y > state.limit or y <= state.offset) then return false end
    if state and state.bossPos and Rules.id(x, y) == state.bossPos then return false end
    local row = (state and state.rows or Rules.rows)[y - (state and state.offset or 0)]
    if not row or x > #row then return false end
    return row:sub(x, x) == "D"
end
function Rules.forbiddenDark(x, y, state)
    if not state or not state.biomeActive then return false end
    if x < 1 or x > 7 or Rules.biome(y - 1, state.seed).id ~= "lightOnly" or Rules.biomeRowSafe(y - 1) then return false end
    if state.limit and (y > state.limit or y <= state.offset) then return false end
    local row = state.rows[y - state.offset]
    if not row or x > #row then return false end
    local c = row:sub(x, x)
    if c == "_" or c == "#" or c == "D" or c == "B" or c == "K" or c == "=" or c == "G" then return false end
    return Rules.isDark(Rules.id(x, y))
end
Rules.rows = {
    "..#....",
    "...S..!",
    "..E..#.",
    ".#_._..",
    ".___..E",
    "...#...",
    "...G...",
}

function Rules.id(x, y)
    return (y - 1) * 7 + x
end

function Rules.xy(id)
    return (id - 1) % 7 + 1, math.ceil(id / 7)
end

function Rules.new(rows,perks,offset,limit)
    local state = { offset=offset or 0, limit=limit, enemies = {}, steps = 0, rows=table.clone(rows or Rules.rows), perks=perks or {}, switches=0 }
    for y, row in state.rows do
        for x = 1, #row do
            local c = row:sub(x,x)
            local id = Rules.id(x,y+state.offset)
            if c == "S" then state.pos = id
            elseif c == "G" then state.goal = id
            elseif c == "!" then state.trap = id
            elseif c == "K" then state.switches+=1
            elseif c == "E" then state.enemies[id] = true end
        end
    end
    return state
end

function Rules.floor(x,y,state)
    if state and state.limit and (y>state.limit or y<=state.offset) then return false end
    if state and state.bossPos and x>=1 and x<=7 and Rules.id(x,y)==state.bossPos then return false end
    local row = (state and state.rows or Rules.rows)[y-(state and state.offset or 0)]
    if not row or x < 1 or x > #row then return false end
    local c = row:sub(x,x)
    if c == "_" or c == "#" or c == "D" or c == "B" or (c == "G" and state and state.switches > 0) then return false end
    if Rules.forbiddenDark(x, y, state) then return false end
    return true
end

function Rules.at(state,id)
    local x,y=Rules.xy(id)
    return state.rows[y-state.offset]:sub(x,x)
end

function Rules.set(state,id,c)
    local x,y=Rules.xy(id)
    local row=state.rows[y-state.offset]
    state.rows[y-state.offset]=row:sub(1,x-1)..c..row:sub(x+1)
end

function Rules.range(state)
    local _,y=Rules.xy(state.pos)
    local fast=state.biomeActive and Rules.biome(y-1,state.seed).id=="overdrive" and not Rules.biomeRowSafe(y-1)
    return (fast and 5 or Rules.slideRange)+(state.perks.longSlide and 1 or 0)
end

function Rules.moves(state, form)
    local x,y = Rules.xy(state.pos)
    local targets = {}
    local overdrive = state.biomeActive and Rules.biome(y - 1, state.seed).id == "overdrive" and not Rules.biomeRowSafe(y - 1)
    local function free(a,b)
        return Rules.floor(a,b,state) and not state.enemies[Rules.id(a,b)]
    end
    if form == 1 then
        if free(x,y+1) then targets[Rules.id(x,y+1)] = "step"
        elseif Rules.breakable(x,y+1,state) then targets[Rules.id(x,y+1)] = "break" end
        if overdrive and free(x,y+1) and free(x,y+2) then
            targets[Rules.id(x,y+2)] = "step"
        end
        if state.perks.coffee and free(x,y+2) and Rules.at(state,Rules.id(x,y+1))=="_" then
            targets[Rules.id(x,y+2)]="leap"
        end
        for _,dx in {-1,1} do
            local id = Rules.id(x+dx,y+1)
            if Rules.floor(x+dx,y+1,state) and state.enemies[id] then targets[id] = "attack"
            elseif Rules.breakable(x+dx,y+1,state) then targets[id] = "break" end
        end
    elseif form == 2 then
        for dx = -2,2 do
            for dy = -2,2 do
                local id = Rules.id(x+dx,y+dy)
                if math.abs(dx*dy) == 2 then
                    if Rules.floor(x+dx,y+dy,state) then
                        targets[id] = if state.enemies[id] then "attack" else "jump"
                    elseif Rules.breakable(x+dx,y+dy,state) then
                        targets[id] = "break"
                    end
                end
            end
        end
    elseif form == 3 or form == 4 then
        local dirs = if form == 3 then {{1,0},{-1,0},{0,1},{0,-1}}
            else {{1,1},{1,-1},{-1,1},{-1,-1}}
        local range = Rules.range(state)
        for _,dir in dirs do
            local a,b = x,y
            for step=1,range do
                local nx,ny = a+dir[1],b+dir[2]
                if not Rules.floor(nx,ny,state) then
                    if Rules.breakable(nx,ny,state) then targets[Rules.id(nx,ny)] = "break" end
                    break
                end
                local nid = Rules.id(nx,ny)
                if state.enemies[nid] then
                    targets[nid] = "attack"
                    break
                end
                a,b = nx,ny
                if form == 4 then targets[nid] = "glide"
                elseif state.perks.brakes then targets[nid] = "roll" end
            end
            if form == 3 and (a ~= x or b ~= y) then targets[Rules.id(a,b)] = "roll" end
        end
    end
    return targets
end

function Rules.move(state, form, dest)
    local kind = Rules.moves(state, form)[dest]
    if kind then
        local _,py = Rules.xy(state.pos)
        local curTile = Rules.at(state,state.pos)
        local molten = state.biomeActive and Rules.biome(py - 1, state.seed).id == "molten" and not Rules.biomeRowSafe(py - 1)
        local tile=Rules.at(state,dest)
        if (curTile=="F" and not state.perks.repair) or (molten and curTile==".") then Rules.set(state,state.pos,"_") end
        if tile=="K" then
            state.switches-=1
            if not state.limit and state.switches==0 then
                for y,row in state.rows do state.rows[y]=row:gsub("B","=") end
            end
        end
        if tile=="K" or tile=="E" or tile=="$" or tile=="D" then Rules.set(state,dest,".")
        elseif tile=="J" then Rules.set(state,dest,"j") end
        state.enemies[dest] = nil
        state.pos = dest
        state.steps += 1
        return kind,tile
    end
    return nil
end

return Rules
