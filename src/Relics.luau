local Relics={slots=2,charge=25}
Relics.list={
    {id="spring",name="Пружина",text="+1 сила за новый ряд без взятия."},
    {id="die",name="Штамп",text="+1 монета за каждую монету на доске."},
    {id="coil",name="Катушка",text="Возвращает 12 сил после атаки или взятия."},
    {id="heart",name="Сердце",text="+1 жизнь на новом рубеже в 25 рядов. Максимум 3."},
    {id="badge",name="Орден",text="+2 монеты за побеждённую чёрную фигуру."},
    {id="key",name="Ключ",text="+15 сил при первом включении каждого рычага."},
}
function Relics.new()
    return {owned={},active={},charges=0}
end
-- One shuffled set per run. Keep the introductory spring and avoid arena rows.
Relics.reserve=3
function Relics.schedule(seed,start,target,reserved)
    local order=table.clone(Relics.list)
    local function random(n)
        seed=(seed*48271+1)%2147483647
        return seed%n
    end
    for i=#order,3,-1 do
        local j=2+random(i-1)
        order[i],order[j]=order[j],order[i]
    end
    local plan={order=order,slots={},revealed={}}
    local previous=start-6
    local function place(rank,index)
        rank=math.max(rank,previous+6)
        while rank<target and reserved(rank) do rank+=1 end
        if rank<target then plan.slots[rank]=index end
        previous=rank
    end
    for i,offset in {2,13,21,32,46,60} do place(start+offset,i) end
    for base=start+75,target-1,25 do
        place(base+6+random(7),#order+1+random(#order))
    end
    return plan
end
function Relics.drop(plan,rank,bag)
    local slot=plan.slots[rank]
    if not slot then return end
    local order=plan.order
    local id=plan.revealed[rank]
    if not id then
        id=order[(slot-1)%#order+1].id
        if slot>#order then
            -- Late finds favour missing items. Never change a visible model.
            for i=0,#order-1 do
                local candidate=order[(slot+i-1)%#order+1].id
                if not bag.owned[candidate] then id=candidate break end
            end
        end
        plan.revealed[rank]=id
    end
    if bag.owned[id] and bag.charges>=Relics.reserve then return end
    return id
end
function Relics.take(bag,id)
    if bag.owned[id] then
        bag.charges+=1
        return "charge"
    end
    bag.owned[id]=true
    return id
end
function Relics.toggle(bag,id)
    if type(id)~="string" or not bag.owned[id] then return end
    if bag.active[id] then
        bag.active[id]=nil
        return "removed"
    end
    local count=0
    for _ in bag.active do count+=1 end
    if count>=Relics.slots then return end
    bag.active[id]=true
    return "equipped"
end
function Relics.afterAttack(game)
    local active=game.bag.active
    if active.coil then game.stamina=math.min(100,game.stamina+12) end
    if active.badge then game.coins+=2 end
end
return Relics
