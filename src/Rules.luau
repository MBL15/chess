local Rules = {}
Rules.slideRange = 3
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
    local row = (state and state.rows or Rules.rows)[y-(state and state.offset or 0)]
    if not row or x < 1 or x > #row then return false end
    local c = row:sub(x,x)
    return c ~= "_" and c ~= "#" and c~="B" and not (c=="G" and state and state.switches>0)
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

function Rules.moves(state, form)
    local x,y = Rules.xy(state.pos)
    local targets = {}
    local function free(a,b)
        return Rules.floor(a,b,state) and not state.enemies[Rules.id(a,b)]
    end
    if form == 1 then
        if free(x,y+1) then targets[Rules.id(x,y+1)] = "step" end
        if state.perks.coffee and free(x,y+2) and Rules.at(state,Rules.id(x,y+1))=="_" then
            targets[Rules.id(x,y+2)]="leap"
        end
        for _,dx in {-1,1} do
            local id = Rules.id(x+dx,y+1)
            if Rules.floor(x+dx,y+1,state) and state.enemies[id] then targets[id] = "attack" end
        end
    elseif form == 2 then
        for dx = -2,2 do
            for dy = -2,2 do
                if math.abs(dx*dy) == 2 and free(x+dx,y+dy) then
                    targets[Rules.id(x+dx,y+dy)] = "jump"
                end
            end
        end
    elseif form == 3 or form == 4 then
        local dirs = if form == 3 then {{1,0},{-1,0},{0,1},{0,-1}}
            else {{1,1},{1,-1},{-1,1},{-1,-1}}
        for _,dir in dirs do
            local a,b = x,y
            for step=1,Rules.slideRange do
                if not free(a+dir[1],b+dir[2]) then break end
                a,b = a+dir[1],b+dir[2]
                if form == 4 then targets[Rules.id(a,b)] = "glide"
                elseif state.perks.brakes then targets[Rules.id(a,b)]="roll" end
            end
            if form == 3 and (a ~= x or b ~= y) then targets[Rules.id(a,b)] = "roll" end
        end
    end
    return targets
end

function Rules.move(state, form, dest)
    local kind = Rules.moves(state, form)[dest]
    if kind then
        local tile=Rules.at(state,dest)
        if Rules.at(state,state.pos)=="F" and not state.perks.repair then Rules.set(state,state.pos,"_") end
        if tile=="K" then
            state.switches-=1
            if not state.limit and state.switches==0 then
                for y,row in state.rows do state.rows[y]=row:gsub("B","=") end
            end
        end
        if tile=="K" or tile=="E" or tile=="$" then Rules.set(state,dest,".") end
        state.enemies[dest] = nil
        state.pos = dest
        state.steps += 1
        return kind,tile
    end
    return nil
end

return Rules
