return function(Rules,Encounters)
    local Journey={target=7777,maxHealth=3}
    -- Ranks are relative to the start of this run, even on a saved route.
    local function unlockRanks(start)
        local boss=(math.floor(start/777)+1)*777-1
        return {start,start+3,math.min(start+6,boss),start+10}
    end
    Journey.upgrades={
        {"brakes","Тормоза","Ладья останавливается на любой клетке пути."},
        {"coffee","Кофеин","Пешка перепрыгивает один провал."},
        {"repair","Заклёпки","Треснувшие плиты больше не рушатся."},
        {"shield","Предохранитель","Поглотит один удар или спасёт от ловушки."},
        {"profit","Двойная чеканка","Монеты на доске приносят вдвое больше."},
        {"bounty","Премия","За каждого сбитого охранника +3 монеты."},
        {"cash","Кошель","Взять 5 монет у механика."},
    }

    -- Absolute distance d is zero-based. Rules uses one-based ranks.
    local function gate(d)
        if (d+1)%777==0 then return "boss" end
        if d%25==15 and d%777<770 and d%777>5 then return "bridge" end
    end

    local function row(seed,d,unlock)
        if d==Journey.target then return "GGGGGGG" end
        if gate(d)=="boss" then return "K.....K" end
        if gate(d) then return "...K..." end
        if d>0 and gate(d-1) then return "BBBBBBB" end
        if d%25==0 or d%777<=3 then return "......." end
        local r=(seed+d*7919)%2147483647
        local function pick(n)
            r=r*48271%2147483647
            return r%n+1
        end
        local cells=table.create(7,".")
        local theme=(seed+math.floor(d/25))%4
        local bag=({"__#F..$!.","###...$F_","FF_!.$..#","...$#_!.."})[theme+1]
        for x=1,7 do
            local k=pick(#bag)
            cells[x]=bag:sub(k,k)
        end
        -- A pawn/bishop path changes file at most once per rank.
        local lane=4
        if d>unlock[4] and ((d%25<14 and d%25>1) or (d%25>16 and d%25<24)) then
            lane+=((seed+math.floor(d/5))%2==0 and 1 or -1)
            if d%5==0 then lane=4 end
        end
        cells[lane]="."
        return Encounters.reserve(seed,d,table.concat(cells))
    end

    function Journey.new(seed,total)
        local self={total=total or 0,steps=0,coins=0,perks={},changes={},loot={},met={},travellers={}}
        self.health=Journey.maxHealth
        -- After the ending, allow a fresh practice run without replaying the finale.
        self.best=self.total==Journey.target and 0 or self.total
        self.practice=self.total==Journey.target
        self.furthest=self.best-self.best%25
        self.unlock=unlockRanks(self.furthest)
        local function rebuild(x,d,advance)
            local offset=math.max(0,self.front-10)
            local last=math.min(Journey.target,self.front+16)
            local rows={}
            local limit=math.min(last,(math.floor(self.front/50)+1)*50,
                (math.floor(self.front/777)+1)*777)
            self.lock=nil
            for i=offset,last do
                local line=self.changes[i] or row(seed,i,self.unlock)
                if i<self.front then line=line:gsub("K",".") end
                if line:find("$",1,true) then
                    for file=1,7 do
                        if self.loot[i*7+file] and line:sub(file,file)=="$" then
                            line=line:sub(1,file-1).."."..line:sub(file+1)
                        end
                    end
                end
                if line=="BBBBBBB" then
                    line=if i<=self.front or not rows[#rows] or not rows[#rows]:find("K") then "=======" else line
                end
                if i>=self.front and i<=limit and line:find("K") then
                    limit=i
                    self.lock=gate(i)
                end
                rows[#rows+1]=line
            end
            self.state=Rules.new(rows,self.perks,offset,limit+1)
            self.state.pos=Rules.id(x,d+1)
            Encounters.populate(self,seed,advance)
            self.title=({"Литейная","Редуктор","Стекольня","Караул"})[(seed+math.floor(self.front/25))%4+1]
        end
        local function reset()
            local checkpoint=self.best-self.best%25
            self.changes={}
            self.travellers={}
            self.front=checkpoint
            rebuild(4,checkpoint)
            return "reset"
        end
        function self:act(action,form,dest)
            if self.done then return end
            if self.offer then
                if action~="choose" or not table.find(self.offer,form) then return end
                local perk=Journey.upgrades[form][1]
                if perk=="cash" then self.coins+=5
                elseif perk=="shield" then self.perks.shield=(self.perks.shield or 0)+1
                else self.perks[perk]=true end
                self.offer=nil
                return "chosen"
            end
            if action=="reset" then return reset() end
            if action=="talk" or action=="strike" then
                return Encounters.resolve(self,form,action=="talk")
            end
            if action~="move" or type(form)~="number" or type(dest)~="number" then return end
            if not self.unlock[form] or self.furthest<self.unlock[form] then return end
            local s=self.state
            local attacker=Encounters.threats(s,self.travellers)[dest]
            local from=s.pos
            local _,prev=Rules.xy(from)
            local kind,tile=Rules.move(s,form,dest)
            if not kind then return end
            local x,y=Rules.xy(dest)
            local d=y-1
            self.changes[prev-1]=s.rows[prev-s.offset]
            self.changes[d]=s.rows[y-s.offset]
            self.steps+=1
            local advanced=d>self.best
            local checkpoint=math.floor(d/25)>math.floor(self.best/25)
            local oldFront=self.front
            self.front=math.max(self.front,d)
            self.furthest=math.max(self.furthest,d)
            for i=oldFront-10,self.front-11 do self.changes[i]=nil end
            self.best=math.max(self.best,d)
            self.total=math.max(self.total,d)
            local event="step"
            if tile=="!" then
                if not self.perks.shield then self.done=true event="death"
                else
                    self.perks.shield-=1
                    if self.perks.shield==0 then self.perks.shield=nil end
                    event="saved"
                end
            elseif tile=="K" then event="switch"
            elseif kind=="attack" then
                Encounters.resolve(self,dest,false,from)
                event="coin"
            elseif tile=="$" and not self.loot[dest] then
                self.loot[dest]=true
                self.coins+=if self.perks.profit then 2 else 1
                event="coin"
            end
            self.attacker=attacker
            if attacker and not self.done then
                for _,npc in self.travellers do
                    -- populate consumes the first tick on this turn.
                    if npc.pos==attacker then npc.cooldown=3 break end
                end
                if self.perks.shield then
                    self.perks.shield-=1
                    if self.perks.shield==0 then self.perks.shield=nil end
                    event="blocked"
                else
                    self.health-=1
                    if self.health==0 then self.done=true event="death" else event="hit" end
                end
            end
            if checkpoint and not self.done then
                self.health=math.min(Journey.maxHealth,self.health+1)
            end
            rebuild(x,d,true)
            if self.done then return event end
            if advanced and d==Journey.target then
                self.done=true
                return self.practice and "win" or "heaven"
            elseif advanced and d%777==0 then
                self.coins+=10
                return "boss"
            elseif advanced and d%50==0 then
                self.offer={4,7}
                if d%100==0 then
                    local pool={}
                    for i,item in Journey.upgrades do
                        if i~=4 and i~=7 and not self.perks[item[1]] then table.insert(pool,i) end
                    end
                    if #pool>0 then table.insert(self.offer,1,pool[seed%#pool+1]) end
                end
                return "offer"
            end
            return event
        end
        reset()
        return self
    end
    return Journey
end
