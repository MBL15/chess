-- Run-scoped progression. The server owns the draft and all combat triggers.
local P={maxHealth=3,maxStamina=100,attackCost=65,staminaRegen=2}
-- First mastery before the short Watchman, then space out the last four picks.
P.costs={14,30,34,94,118,265,550,1070,1900,2950,3950,4500}
P.branches={
    {id="blade",name="Палач",master="Жатва",effect="Каждая третья победа после освоения лечит 1 сердце.",
        {"drain","Вампиризм","После взятия или удара верни 18 сил."},
        {"edge","Заточка","Все атаки стоят на 10 сил меньше."},
        {"trophy","Трофей","За победу получи ещё 2 монеты. С Орденом — ещё 4 вместо 2."}},
    {id="road",name="Странник",master="Дальний ход",effect="Ладья и слон ходят на одну клетку дальше.",
        {"stride","Второе дыхание","+1 сила за новый ряд без атаки."},
        {"jump","Аллюр","Прыжок коня на новый ряд без взятия возвращает 6 сил."},
        {"camp","Привал","На новом рубеже в 25 рядов пополни силы до максимума."}},
    {id="guard",name="Страж",master="Последний рубеж",effect="Один раз переживи смертельный удар или ловушку с 1 сердцем.",
        {"armor","Броня","Сразу получи два щита."},
        {"riposte","Контрудар","Потеряв сердце от удара, атакуй бесплатно до следующего хода."},
        {"medic","Перевязка","При выборе и на каждом новом рубеже в 25 рядов вылечи 1 сердце."}},
    {id="blood",name="Еретик",master="Красная печать",effect="Победа с 1 сердцем даёт щит, если щитов нет.",
        {"fury","Ярость","С 1 сердцем атаки стоят вдвое дешевле."},
        {"pact","Кровавый долг","Потеряй 1 сердце (останется хотя бы 1). Получи 3 заряда сумки."},
        {"scar","Шрам","За каждое недостающее сердце получай +1 силу за новый ряд без атаки."}},
    {id="gear",name="Механик",master="Автоматика",effect="Каждый новый рычаг даёт 1 щит.",
        {"scrap","Разборка","За первый слом каждой преграды получи заряд сумки."},
        {"relay","Реле","Новый рычаг даёт 25 сил. С Ключом он также лечит 1 сердце."},
        {"overload","Перегрузка","После прыжка конём на новый ряд без взятия +5 сил. С Пружиной и Катушкой следующая атака до конца хода бесплатна."}},
}
P.byId={}
for _,b in P.branches do
    for _,t in b do
        if type(t)=="table" then P.byId[t[1]]={name=t[2],text=t[3],branch=b} end
    end
end
function P.new()
    return {level=1,xp=0,points=0,rerolls=2,roll=0,owned={},ranks={},choices={},kills=0}
end
local function draft(g,replace)
    local p=g.progress
    local old=p.choices
    p.choices={}
    if p.points==0 then return end
    p.roll+=1
    local seed=(g.seed+p.roll*7919)%2147483647
    local function random(n)
        seed=(seed*48271+1)%2147483647
        return seed%n+1
    end
    local pool={}
    for _,b in P.branches do
        for i=1,3 do
            local id=b[i][1]
            if not p.owned[id] and not (replace and table.find(old,id)) then table.insert(pool,id) end
        end
    end
    -- At the last level only four skills remain. Keep earlier cards if necessary.
    for _,id in old do
        if #pool>=3 then break end
        if not p.owned[id] and not table.find(pool,id) then table.insert(pool,id) end
    end
    local seen={}
    for i=1,3 do
        local options,best={},-1
        for j,id in pool do
            local branch=P.byId[id].branch.id
            local score=if seen[branch] then 0 elseif i==1 and branch==p.focus and not replace then 2 else 1
            if score>best then best=score options={} end
            if score==best then table.insert(options,j) end
        end
        local id=table.remove(pool,options[random(#options)])
        seen[P.byId[id].branch.id]=true
        table.insert(p.choices,id)
    end
end
function P.award(g,amount)
    local p=g.progress
    if not P.costs[p.level] then return end
    p.xp+=amount
    while P.costs[p.level] and p.xp>=P.costs[p.level] do
        p.xp-=P.costs[p.level]
        p.level+=1
        p.points+=1
    end
    if not P.costs[p.level] then p.xp=0 end
    if p.points>0 and #p.choices==0 then draft(g) end
end
function P.choose(g,action,id)
    local p=g.progress
    if p.points<=0 then return end
    if action=="reroll" and p.rerolls>0 then
        p.rerolls-=1
        draft(g,true)
        return "rerolled"
    end
    if action~="talent" or type(id)~="string" or not table.find(p.choices,id) then return end
    local branch=P.byId[id].branch.id
    p.owned[id]=true
    p.focus=branch
    p.ranks[branch]=(p.ranks[branch] or 0)+1
    p.points-=1
    if id=="armor" then g.perks.shield=(g.perks.shield or 0)+2
    elseif id=="medic" then g.health=math.min(P.maxHealth,g.health+1)
    elseif id=="pact" then g.health=math.max(1,g.health-1) g.bag.charges+=3 end
    if p.ranks.road==3 then g.perks.longSlide=true end
    draft(g)
    return "learned"
end
function P.combo(g)
    return g.progress.owned.overload and g.bag.active.spring and g.bag.active.coil
end
function P.cost(g)
    local p=g.progress
    if p.counter or (p.free and P.combo(g)) then return 0 end
    local n=P.attackCost-(p.owned.edge and 10 or 0)
    return if p.owned.fury and g.health==1 then math.ceil(n/2) else n
end
function P.regen(g)
    local t=g.progress.owned
    return P.staminaRegen+(g.bag.active.spring and 1 or 0)+(t.stride and 1 or 0)+(t.scar and P.maxHealth-g.health or 0)
end
function P.bonusCoins(g)
    return g.progress.owned.trophy and (g.bag.active.badge and 4 or 2) or 0
end
function P.attack(g,cost)
    local p=g.progress
    g.stamina=math.min(P.maxStamina,g.stamina-cost+(p.owned.drain and 18 or 0))
    g.coins+=P.bonusCoins(g)
    p.counter,p.free=nil,nil
    if p.ranks.blood==3 and g.health==1 and not g.perks.shield then g.perks.shield=1 end
    if p.ranks.blade==3 then
        p.kills+=1
        if p.kills%3==0 then g.health=math.min(P.maxHealth,g.health+1) end
    end
    P.award(g,5)
end
function P.advance(g,rows,knight)
    local p=g.progress
    local bonus=0
    if knight then
        bonus=(p.owned.jump and 6 or 0)+(p.owned.overload and 5 or 0)
        if P.combo(g) then p.free=true end
    end
    g.stamina=math.min(P.maxStamina,g.stamina+rows*P.regen(g)+bonus)
end
function P.revive(g)
    local p=g.progress
    if p.ranks.guard==3 and not p.revived then
        p.revived=true
        g.health=1
        return true
    end
    return false
end
function P.milestone(g)
    local p=g.progress
    if p.jumped and not p.delivered then
        p.delivered=true
        P.award(g,12)
    end
end
function P.switch(g)
    local p=g.progress
    if p.owned.relay then
        g.stamina=math.min(P.maxStamina,g.stamina+25)
        if g.bag.active.key then g.health=math.min(P.maxHealth,g.health+1) end
    end
    if p.ranks.gear==3 then g.perks.shield=(g.perks.shield or 0)+1 end
    P.award(g,4)
end
return P
