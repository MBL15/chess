local Session = {}
Session.__index = Session
Session.skins = {
    {name="Фарфор", style="classic", price=0, color=0xfff4ce},
    {name="Мята", style="garden", price=10, color=0x95bda5},
    {name="Коралл", style="diver", price=20, color=0xce9277},
    {name="Сирень", style="astral", price=30, color=0xb3a5bd},
}

function Session.new()
    return setmetatable({coins=10, owned={true}, skin=1, wins=0, deaths=0, quest="new"},Session)
end

function Session:equip(i)
    local skin = self.skins[i]
    if self.running or not skin then return false end
    if not self.owned[i] then
        if self.coins < skin.price then return false end
        self.coins -= skin.price
        self.owned[i] = true
    end
    self.skin = i
    return true
end

function Session:talk()
    if self.running then return end
    if self.quest == "new" then self.quest = "active"
    elseif self.quest == "ready" then
        self.coins += 15
        self.quest = "done"
    end
end

function Session:start()
    self.running = true
    self.jumped = false
end

function Session:milestone(steps)
    self.wins+=1
    self.best=math.min(self.best or steps,steps)
    if self.jumped and self.quest=="active" then self.quest="ready" end
end

function Session:finish(result,steps)
    if not self.running then return end
    self.running = false
    if result == "win" then
        self:milestone(steps)
        self.coins += 10
        if self.jumped and self.quest == "active" then self.quest = "ready" end
        return "Финиш за "..steps.." х.   •   +10 монет"
    elseif result == "heaven" then
        return "7777 шагов пройдено. Ты достиг Рая!"
    elseif result == "death" then
        self.deaths += 1
        return "Забег окончен. Ходов — "..steps
    end
    return "Забег прерван"
end

return Session
