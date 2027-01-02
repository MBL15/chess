local players=game:GetService("Players")
players.CharacterAutoLoads=false
local shared=game:GetService("ReplicatedStorage")
local Rules=require(shared.Rules)
local Journey=require(shared.Journey)(Rules,require(shared.Encounters)(Rules),require(shared.Relics),require(shared.Progression))
local store
if not game:GetService("RunService"):IsStudio() then
    store=game:GetService("DataStoreService"):GetDataStore("OdysseySteps_v1")
end
local users={}
local function load(player)
    if users[player] then return end
    local data={total=0,saved=0,nextAction=0}
    users[player]=data
    if store then
        local ok,value=pcall(function() return store:GetAsync(tostring(player.UserId)) end)
        if ok then
            data.total=tonumber(value) or 0
            data.saved=data.total
        else
            data.offline=true
            warn("Step storage unavailable",value)
        end
    end
    data.ready=true
end
local function save(player,data)
    if not store or not data or data.offline or data.total<=data.saved then return end
    local total=data.total
    for attempt=1,3 do
        local ok=pcall(function()
            store:UpdateAsync(tostring(player.UserId),function(old)
                return math.max(tonumber(old) or 0,total)
            end)
        end)
        if ok then data.saved=math.max(total,data.saved) return end
        task.wait(attempt)
    end
    warn("Failed to save steps",player.UserId)
end
players.PlayerAdded:Connect(load)
for _,player in players:GetPlayers() do task.spawn(load,player) end
players.PlayerRemoving:Connect(function(player)
    save(player,users[player])
    users[player]=nil
end)
game:BindToClose(function()
    for player,data in users do save(player,data) end
end)
task.spawn(function()
    while task.wait(45) do
        for player,data in users do task.spawn(save,player,data) end
    end
end)

local rpc=Instance.new("RemoteFunction")
rpc.Name="Expedition"
rpc.OnServerInvoke=function(player,action,a,b)
    if not users[player] then load(player) end
    local data=users[player]
    if not data then return end
    while not data.ready do task.wait() end
    if action=="status" then return {total=data.total,offline=data.offline} end
    if os.clock()<data.nextAction then return end
    local result
    if action=="start" then
        data.game=Journey.new(math.random(1,1000000000),data.total)
        result="start"
    elseif data.game then
        result=data.game:act(action,a,b)
    end
    if not result then return end
    data.nextAction=os.clock()+(action=="move" and .18 or .03)
    local g=data.game
    data.total=g.total
    if g.done then task.spawn(save,player,data) end
    return {progress=g.progress,bag=g.bag,drops=g.drops,pickup=g.pickup,result=result,rows=g.state.rows,pos=g.state.pos,steps=g.steps,perks=g.perks,
        total=g.total,coins=g.coins,offset=g.state.offset,limit=g.state.limit,
        unlock=g.unlock,furthest=g.furthest,travellers=g.travellers,
        health=g.health,stamina=g.stamina,boss=g.boss,chaos=g.chaos,attacker=action=="move" and g.attacker or nil,
        lock=g.lock,title=g.title,biome=g.biome,seed=g.seed,offer=g.offer,front=g.front,best=g.best,practice=g.practice}
end
rpc.Parent=shared
