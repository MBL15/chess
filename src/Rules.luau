local Rules = {}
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

function Rules.new()
    local state = { enemies = {}, steps = 0 }
    for y, row in Rules.rows do
        for x = 1, #row do
            local c = row:sub(x,x)
            local id = Rules.id(x,y)
            if c == "S" then state.pos = id
            elseif c == "G" then state.goal = id
            elseif c == "!" then state.trap = id
            elseif c == "E" then state.enemies[id] = true end
        end
    end
    return state
end

function Rules.floor(x,y)
    local row = Rules.rows[y]
    if not row or x < 1 or x > #row then return false end
    local c = row:sub(x,x)
    return c ~= "_" and c ~= "#"
end

function Rules.moves(state, form)
    local x,y = Rules.xy(state.pos)
    local targets = {}
    local function free(a,b)
        return Rules.floor(a,b) and not state.enemies[Rules.id(a,b)]
    end
    if form == 1 then
        if free(x,y+1) then targets[Rules.id(x,y+1)] = "step" end
        for _,dx in {-1,1} do
            local id = Rules.id(x+dx,y+1)
            if Rules.floor(x+dx,y+1) and state.enemies[id] then targets[id] = "attack" end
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
            while free(a+dir[1],b+dir[2]) do
                a,b = a+dir[1],b+dir[2]
                if form == 4 then targets[Rules.id(a,b)] = "glide" end
            end
            if form == 3 and (a ~= x or b ~= y) then targets[Rules.id(a,b)] = "roll" end
        end
    end
    return targets
end

function Rules.move(state, form, dest)
    local kind = Rules.moves(state, form)[dest]
    if kind then
        state.enemies[dest] = nil
        state.pos = dest
        state.steps += 1
    end
    return kind
end

return Rules
