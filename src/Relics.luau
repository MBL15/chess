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
function Relics.drop(seed,d,start)
    if d<=start then return end
    local offset=({[2]=0,[9]=1,[22]=2})[d%25]
    if not offset then return end
    local n=math.floor((d-start)/25)*3+offset
    local index=if n%6==0 then 1 else 2+(seed+n-1)%5
    return Relics.list[index].id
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
    if active.coil then game.stamina+=12 end
    if active.badge then game.coins+=2 end
end
return Relics
