return function(Rules,Encounters,Relics,Progression)
    local Journey={target=7777,maxHealth=Progression.maxHealth,maxStamina=Progression.maxStamina,attackCost=Progression.attackCost,staminaRegen=Progression.staminaRegen,bossRange=4}
    -- Short Watchman before row 50 (2 switches); full Watchman every 777 rows (3 switches).
    local function bossSpec(d)
        if d>=38 and d<=41 then return {start=39,gate=40,bridge=41,total=2} end
        local b=math.floor((d+3)/777)*777
        if b>0 and b<Journey.target and d>=b-3 and d<=b then
            return {start=b-2,gate=b-1,bridge=b,total=3}
        end
    end
    local function nextBossGate(start)
        if start<=40 then return 40 end
        return (math.floor(start/777)+1)*777-1
    end
    -- Ranks are relative to the start of this run, even on a saved route.
    -- If a checkpoint sits right before a Watchman arena, unlock all 4 forms immediately.
    local function unlockRanks(start,seed)
        local nextGate=nextBossGate(start)
        local ranks
        if nextGate-start<=10 then ranks={start,start,start,start}
        else
            local cap=math.max(start,nextGate-1)
            ranks={start,math.min(start+3,cap),math.min(start+8,cap),math.min(start+10,cap)}
        end
        if Rules.biome(start,seed).id=="lightOnly" then ranks[4]=start end
        return ranks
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
        if d==40 or ((d+1)%777==0 and d+1<Journey.target) then return "boss" end
        if d%25==15 and d~=40 and d%777<770 and d%777>5 then return "bridge" end
    end

    local function safeLane(seed,d,unlock)
        if Rules.biome(d,seed).id=="lightOnly" and not Rules.biomeRowSafe(d) then
            return if d%2==1 then 4 else (((seed+math.floor(d/2))%2==0) and 3 or 5)
        end
        local lane=4
        if d>unlock[4] and ((d%25<14 and d%25>1) or (d%25>16 and d%25<24)) then
            lane+=((seed+math.floor(d/5))%2==0 and 1 or -1)
            if d%5==0 then lane=4 end
        end
        return lane
    end

    -- Multi-row architectural structures per biome (D=breakable, P=timed hazard, J=relay pad).
    local structures={
        default={
            {"##...##","#D.$.D#","#..J..#","##...##"},
            {"#..#..#",".F.$.F.","#..#..#","D.....D"},
            {"..D.D..",".D$#$D.","#..J..#",".D...D."},
        },
        shifting={
            {"#.#.#..","P..J..P","..#.#.#","D.$#$.D"},
            {"##...##",".#D$D#.","P.....P","#..#..#"},
            {"P.#.#.P","D..$..D","P.#J#.P","..#.#.."},
        },
        lightOnly={
            {"#.D.D.#",".$...$.","#.P.P.#","..D$D.."},
            {"#..#..#",".P.J.P.","D.$#$.D","#.....#"},
            {"_#...#_",".D.$.D.","_P...P_","#..J..#"},
        },
        molten={
            {"__...__","_F$J$F_","__.P.__","_D...D_"},
            {"P.#.#.P",".D.$.D.","#..J..#","P.___.P"},
            {"$._._.$","F_..._F","D_.P._D","._..._."},
        },
        overdrive={
            {"##...##",".D.$.D.","#P...P#",".$.J.$."},
            {"#D...D#","..P.P..","D..$..D","#..J..#"},
            {"P#...#P",".$.D.$.","P#...#P","..J.$.."},
        },
    }
    local function structureRow(seed,d,bId)
        if Rules.biomeRowSafe(d) or bossSpec(d) or gate(d) or (d>0 and gate(d-1)) or d>=Journey.target then return end
        local list=structures[bId]
        if not list then return end
        local seg=math.floor(d/25)
        local n=d%25
        local window,idx
        if n>=6 and n<=9 then window,idx=1,n-5
        elseif n>=18 and n<=21 then window,idx=2,n-17
        else return end
        local pick=((seed+seg*13+window*7)%#list)+1
        local line=list[pick][idx]
        if not line then return end
        if (seed+seg+window)%2==1 then line=string.reverse(line) end
        return line
    end

    local function row(seed,d,unlock)
        if d==Journey.target then return "GGGGGGG" end
        local b=bossSpec(d)
        if b then
            if d==b.bridge then return "BBBBBBB" end
            if d==b.start-1 then return "......." end
            if d==b.start then return "K_..._." end
            if d==b.gate then return b.total==2 and ".#...#K" or "K....#K" end
        end
        if gate(d) then return "...K..." end
        if d>0 and gate(d-1) then return "BBBBBBB" end
        if d%25==0 or d%777<=3 then return "......." end
        local r=(seed+d*7919)%2147483647
        local function pick(n)
            r=r*48271%2147483647
            return r%n+1
        end
        local cells=table.create(7,".")
        local bId=Rules.biome(d,seed).id
        local template=structureRow(seed,d,bId)
        if template then
            for x=1,7 do cells[x]=template:sub(x,x) end
        else
            local bag=if bId=="shifting" then "......##D$F_P"
                elseif bId=="lightOnly" then ".......$#D_!P"
                elseif bId=="molten" then "......FF_!D$P#"
                elseif bId=="overdrive" then "......__#D$!P"
                else "......__#FD$!"
            for x=1,7 do
                local k=pick(#bag)
                cells[x]=bag:sub(k,k)
            end
        end
        if bId=="lightOnly" and not Rules.biomeRowSafe(d) then
            for x=1,7 do
                local ch=cells[x]
                if Rules.isDark(d*7+x) and (ch=="D" or ch=="P" or ch=="J" or ch=="$" or ch=="F" or ch=="!") then
                    cells[x]="."
                end
            end
        end
        -- A pawn/bishop path changes file at most once per rank.
        cells[safeLane(seed,d,unlock)]="."
        return Encounters.reserve(seed,d,table.concat(cells))
    end

    function Journey.new(seed,total)
        local self={progress=Progression.new(),scrapped={},total=total or 0,steps=0,coins=0,perks={},changes={},loot={},met={},travellers={}}
        self.bag=Relics.new()
        self.collected={}
        self.health=Journey.maxHealth
        self.stamina=Journey.maxStamina
        self.bossTurn=0
        self.bossPos=nil
        self.boss=nil
        self.seed=seed
        self.wallPhase=0
        self.ambushSeq=0
        self.stall=0
        self.pressRow=nil
        self.pendingSniper=nil
        self.pendingDrop=nil
        self.pendingCataclysm=nil
        self.betrayal=nil
        self.chaos=nil
        self.biome=Rules.biome(0,seed)
        -- After the ending, allow a fresh practice run without replaying the finale.
        self.best=self.total==Journey.target and 0 or self.total
        self.practice=self.total==Journey.target
        self.furthest=self.best-self.best%25
        local start=self.furthest
        local relicPlan=Relics.schedule(seed,start,Journey.target,Rules.biomeRowSafe)
        self.unlock=unlockRanks(self.furthest,seed)
        local activeSpec,switchesLeft
        local function countSwitches(spec)
            local left=0
            for j=spec.start,spec.gate do
                local ln=self.changes[j] or row(seed,j,self.unlock)
                for _ in ln:gmatch("K") do left+=1 end
            end
            return left
        end
        local function bossRookCells(state,pos,spec)
            local cells={}
            if not pos or not spec then return cells end
            local bx,by=Rules.xy(pos)
            local y1=math.max(state.offset+1,spec.start-2)
            local y2=math.min(state.limit,spec.gate+1)
            for _,dir in {{1,0},{-1,0},{0,1},{0,-1}} do
                for step=1,Journey.bossRange do
                    local fx,fy=bx+dir[1]*step,by+dir[2]*step
                    if fy<y1 or fy>y2 or not Rules.floor(fx,fy,state) then break end
                    local cid=Rules.id(fx,fy)
                    if not Rules.isHazard(Rules.at(state,cid)) then cells[cid]=true end
                end
            end
            return cells
        end
        local function moveWatchman(state,pos,playerPos,spec,turn)
            local bx,by=Rules.xy(pos)
            local px,py=Rules.xy(playerPos)
            local saved=state.bossPos
            state.bossPos=nil
            local candidates={{bx,by,pos}}
            for _,dir in {{1,0},{-1,0},{0,1},{0,-1}} do
                for step=1,3 do
                    local nx,ny=bx+dir[1]*step,by+dir[2]*step
                    if ny<spec.start or ny>spec.gate+1 or not Rules.floor(nx,ny,state) then break end
                    local nid=Rules.id(nx,ny)
                    if nid==playerPos then break end
                    if Rules.at(state,nid)~="K" then
                        table.insert(candidates,{nx,ny,nid})
                    end
                end
            end
            local bestScore,bestPos=math.huge,pos
            for _,c in candidates do
                local nx,ny,nid=c[1],c[2],c[3]
                local aligned=false
                local dx,dy=px-nx,py-ny
                if (dx==0 and dy~=0 and math.abs(dy)<=Journey.bossRange)
                    or (dy==0 and dx~=0 and math.abs(dx)<=Journey.bossRange) then
                    local sx,sy=math.sign(dx),math.sign(dy)
                    local steps=math.max(math.abs(dx),math.abs(dy))
                    aligned=true
                    for s=1,steps-1 do
                        if not Rules.floor(nx+sx*s,ny+sy*s,state) then aligned=false break end
                    end
                end
                local score=(aligned and -100 or 0)
                    +math.abs(math.abs(dx)+math.abs(dy)-2)*8
                    +(nid==pos and 35 or 0)
                    +((nx*7+ny*3+turn)%5)
                if score<bestScore then bestScore,bestPos=score,nid end
            end
            state.bossPos=saved
            return bestPos
        end
        local function saveCell(r,file,ch)
            local base=self.changes[r] or row(seed,r,self.unlock)
            self.changes[r]=base:sub(1,file-1)..ch..base:sub(file+1)
        end
        local function shiftWalls(line,i,px,pd)
            if self.wallPhase%2==0 or Rules.biome(i,seed).id~="shifting" or Rules.biomeRowSafe(i) then
                return line
            end
            local dir=i%2==0 and 1 or -1
            local keep=safeLane(seed,i,self.unlock)
            local encFile=Encounters.lane(seed,i)
            local chars={}
            for col=1,7 do chars[col]=line:sub(col,col) end
            local out=table.clone(chars)
            local fromIdx=dir==1 and 6 or 2
            local toIdx=dir==1 and 1 or 7
            for col=fromIdx,toIdx,-dir do
                local nx=col+dir
                if chars[col]=="#" and out[nx]=="." and nx~=keep and nx~=encFile and not (i==pd and nx==px) then
                    out[nx]="#"
                    out[col]="."
                end
            end
            return table.concat(out)
        end
        local function isMimicCoin(rank,file)
            if rank<10 or Rules.biomeRowSafe(rank) or bossSpec(rank) then return false end
            if file==safeLane(seed,rank,self.unlock) then return false end
            return (seed+rank*31+file*17)%5==0
        end
        local function hasSafeEscape(state,blockedSet,unlock,furthest)
            for f=1,4 do
                if not unlock[f] or furthest<unlock[f] then continue end
                for dest,kind in Rules.moves(state,f) do
                    if kind~="attack" and kind~="break" and not Rules.isHazard(Rules.at(state,dest)) and not blockedSet[dest] then
                        return true
                    end
                end
            end
            return false
        end
        local function findAdjacentOpen(state,centerPos,avoidPos)
            local cx,cy=Rules.xy(centerPos)
            for radius=1,2 do
                for dy=-radius,radius do
                    for dx=-radius,radius do
                        if math.max(math.abs(dx),math.abs(dy))~=radius then continue end
                        local nx,ny=cx+dx,cy+dy
                        if nx<1 or nx>7 or ny<=state.offset or ny>(state.limit or state.offset+#state.rows) then continue end
                        local nid=Rules.id(nx,ny)
                        if nid==avoidPos or nid==state.pos or nid==state.bossPos then continue end
                        if not state.enemies[nid] and Rules.floor(nx,ny,state) and Rules.at(state,nid)=="." then
                            return nid
                        end
                    end
                end
            end
        end
        local function activeAmbushCount()
            local count=0
            for _,npc in self.travellers do
                if npc.origin<0 then count+=1 end
            end
            return count
        end
        local function takeHit()
            if self.perks.shield then
                self.perks.shield-=1
                if self.perks.shield==0 then self.perks.shield=nil end
                return "blocked"
            else
                self.health-=1
                if self.health<=0 and Progression.revive(self) then return "saved" end
                if self.progress.owned.riposte then self.progress.counter=true end
                if self.health<=0 then
                    self.health=0
                    self.done=true
                    return "death"
                end
                return "hit"
            end
        end
        local mimicCoins={}
        local function refreshDrops()
            local offset=self.state.offset
            local last=offset+#self.state.rows-1
            self.drops={}
            for rank=offset,last do
                local relic=Relics.drop(relicPlan,rank,self.bag)
                if relic and rank<Journey.target and not bossSpec(rank) and not self.collected[rank] then
                    local col=safeLane(seed,rank,self.unlock)
                    local pos=Rules.id(col,rank+1)
                    if Rules.at(self.state,pos)=="." and not self.state.enemies[pos] and not Rules.forbiddenDark(col,rank+1,self.state) then
                        table.insert(self.drops,{pos=pos,id=relic})
                    end
                end
            end
        end
        local function rebuild(x,d,advance)
            local offset=math.max(0,self.front-10)
            local last=math.min(Journey.target,self.front+16)
            local rows={}
            mimicCoins={}
            local limit=math.min(last,(math.floor(self.front/50)+1)*50,
                (math.floor(self.front/777)+1)*777)
            self.lock=nil
            activeSpec,switchesLeft=nil,0
            for i=offset,last do
                local line=self.changes[i] or row(seed,i,self.unlock)
                local spec=bossSpec(i)
                local inOpenBoss=spec and i>=spec.start and i<=spec.gate and self.front<spec.bridge
                if i<self.front and not inOpenBoss then line=line:gsub("K",".") end
                if line:find("$",1,true) then
                    for file=1,7 do
                        if self.loot[i*7+file] and line:sub(file,file)=="$" then
                            line=line:sub(1,file-1).."."..line:sub(file+1)
                        elseif line:sub(file,file)=="$" and isMimicCoin(i,file) then
                            table.insert(mimicCoins,i*7+file)
                        end
                    end
                end
                if line=="BBBBBBB" then
                    if spec and i==spec.bridge then
                        if i<=self.front or countSwitches(spec)==0 then line="=======" end
                    else
                        line=if i<=self.front or not rows[#rows] or not rows[#rows]:find("K") then "=======" else line
                    end
                end
                if spec and i==spec.gate and spec.gate<=limit and self.front<spec.bridge then
                    local left=countSwitches(spec)
                    if left>0 then
                        limit=spec.gate
                        self.lock="boss"
                        activeSpec=spec
                        switchesLeft=left
                    end
                elseif not spec and i>=self.front and i<=limit and line:find("K") then
                    limit=i
                    self.lock=gate(i)
                end
                local resolved=shiftWalls(line,i,x,d)
                if resolved:find("P",1,true) and (self.wallPhase+i)%2==1 then
                    resolved=resolved:gsub("P","p")
                end
                rows[#rows+1]=resolved
            end
            self.state=Rules.new(rows,self.perks,offset,limit+1)
            self.state.biomeActive=true
            self.state.seed=seed
            self.state.pos=Rules.id(x,d+1)
            Encounters.populate(self,seed,advance)
            refreshDrops()
            self.biome=Rules.biome(d,seed)
            self.title=self.biome.name
        end
        local function reset()
            self.progress.free,self.progress.counter=nil,nil
            local checkpoint=self.best-self.best%25
            self.changes={}
            self.travellers={}
            self.front=checkpoint
            self.wallPhase=0
            self.stall=0
            self.pressRow=nil
            self.pendingSniper=nil
            self.pendingDrop=nil
            self.pendingCataclysm=nil
            self.betrayal=nil
            self.bossTurn=0
            self.bossPos=nil
            self.boss=nil
            rebuild(4,checkpoint)
            self.chaos={mimicCoins=mimicCoins}
            if activeSpec and checkpoint>=activeSpec.start-3 and switchesLeft>0 then
                self.bossTurn=1
                local spawnPos=Rules.id(4,activeSpec.gate+1)
                if spawnPos==self.state.pos then spawnPos=Rules.id(3,activeSpec.gate+1) end
                self.bossPos=spawnPos
                self.state.bossPos=spawnPos
                self.boss={active=true,gate=activeSpec.gate,start=activeSpec.start,bridge=activeSpec.bridge,
                    left=switchesLeft,total=activeSpec.total,pos=spawnPos,from=spawnPos,
                    cells=bossRookCells(self.state,spawnPos,activeSpec),shutdown=false}
            end
            return "reset"
        end
        function self:act(action,form,dest)
            if self.done then return end
            self.pickup=nil
            self.betrayal=nil
            if self.offer then
                if action~="choose" or not table.find(self.offer,form) then return end
                local perk=Journey.upgrades[form][1]
                if perk=="cash" then self.coins+=5
                elseif perk=="shield" then self.perks.shield=(self.perks.shield or 0)+1
                else self.perks[perk]=true end
                self.offer=nil
                return "chosen"
            end
            local active=self.bag.active
            if action=="talent" or action=="reroll" then
                local result=Progression.choose(self,action,form)
                if result=="learned" then refreshDrops() end
                return result
            end
            local cost=Progression.cost(self)
            if action=="equip" then return Relics.toggle(self.bag,form) end
            if action=="charge" then
                if self.bag.charges<=0 or self.stamina>=Journey.maxStamina then return end
                self.bag.charges-=1
                self.stamina=math.min(Journey.maxStamina,self.stamina+Relics.charge)
                refreshDrops()
                return "charged"
            end
            if action=="reset" then return reset() end
            if action=="talk" or action=="strike" then
                if action=="strike" and self.stamina<cost then return end
                local outcome=Encounters.resolve(self,form,action=="talk")
                if outcome and action=="strike" then
                    Progression.attack(self,cost)
                    Relics.afterAttack(self)
                end
                if outcome and action=="talk" then Progression.award(self,4) end
                return outcome
            end
            if action~="move" or type(form)~="number" or type(dest)~="number" then return end
            if not self.unlock[form] or self.furthest<self.unlock[form] then return end
            local s=self.state
            local attacker=Encounters.threats(s,self.travellers)[dest]
            local prevBossPos=self.bossPos
            local prevBossActive=self.boss and self.boss.active
            local prevBossLeft=self.boss and self.boss.left or 0
            local prevBossTotal=self.boss and self.boss.total or 0
            local prevSpec=prevBossActive and bossSpec(self.boss.gate) or nil
            local prevCells=(prevBossActive and prevBossPos and prevSpec) and bossRookCells(s,prevBossPos,prevSpec) or nil
            local preview=Rules.moves(s,form)[dest]
            if not preview then return end
            if preview=="attack" and self.stamina<cost then return end
            local from=s.pos
            local prevX,prev=Rules.xy(from)
            local prevTile=Rules.at(s,from)
            local destTile=Rules.at(s,dest)
            local kind,tile=Rules.move(s,form,dest)
            if not kind then return end
            local x,y=Rules.xy(dest)
            local d=y-1
            local newPrevTile=Rules.at(s,from)
            local newDestTile=Rules.at(s,dest)
            if newPrevTile~=prevTile then saveCell(prev-1,prevX,newPrevTile) end
            if newDestTile~=destTile then saveCell(d,x,newDestTile) end
            self.steps+=1
            if form==2 then self.progress.jumped=true end
            self.progress.free,self.progress.counter=nil,nil
            self.wallPhase+=1
            local advanced=d>self.best
            local checkpoint=math.floor(d/25)>math.floor(self.best/25)
            local oldFront=self.front
            local oldFurthest=self.furthest
            self.front=math.max(self.front,d)
            self.furthest=math.max(self.furthest,d)
            Progression.award(self,2*(self.furthest-oldFurthest))
            if kind~="attack" and self.furthest>oldFurthest then
                Progression.advance(self,self.furthest-oldFurthest,form==2)
            end
            for i=oldFront-10,self.front-11 do self.changes[i]=nil end
            self.best=math.max(self.best,d)
            self.total=math.max(self.total,d)
            local event="step"
            local pendingMimicSpawn
            if Rules.isHazard(tile) then
                if not self.perks.shield then
                    if Progression.revive(self) then event="saved" else self.done=true event="death" end
                else
                    self.perks.shield-=1
                    if self.perks.shield==0 then self.perks.shield=nil end
                    event="saved"
                end
            elseif kind=="break" then
                event="break"
                if not self.scrapped[dest] then
                    self.scrapped[dest]=true
                    if self.progress.owned.scrap then self.bag.charges+=1 end
                    Progression.award(self,2)
                end
                if d>=6 and not bossSpec(d) and (seed+dest)%4==0 then
                    pendingMimicSpawn={from=dest,kind=((seed+dest)%2)+1,source="crate",hit=false}
                end
            elseif tile=="J" then
                self.stamina=math.min(Journey.maxStamina,self.stamina+15)
                event="boost"
            elseif tile=="K" then
                event="switch"
                if not self.loot[dest] then Progression.switch(self) end
                if active.key and not self.loot[dest] then
                    self.stamina=math.min(Journey.maxStamina,self.stamina+15)
                end
                self.loot[dest]=true
            elseif kind=="attack" then
                Progression.attack(self,cost)
                Encounters.resolve(self,dest,false,true)
                Relics.afterAttack(self)
                event="coin"
            elseif tile=="$" and not self.loot[dest] then
                self.loot[dest]=true
                if isMimicCoin(d,x) then
                    event=takeHit()
                    pendingMimicSpawn={from=dest,kind=1,source="coin",hit=true}
                else
                    self.coins+=(if self.perks.profit then 2 else 1)+(active.die and 1 or 0)
                    event="coin"
                end
            end
            self.attacker=attacker
            local tookHit=event=="death" or event=="hit" or event=="blocked" or event=="saved"
            if attacker and not self.done then
                for _,npc in self.travellers do
                    -- populate consumes the first tick on this turn.
                    if npc.pos==attacker then npc.cooldown=3 break end
                end
                event=takeHit()
                tookHit=true
            end
            if checkpoint and not self.done then
                self.health=math.min(Journey.maxHealth,self.health+(active.heart and 2 or 1)+(self.progress.owned.medic and 1 or 0))
                if self.progress.owned.camp then self.stamina=Journey.maxStamina end
            end
            local flippedLast=prevBossActive and tile=="K" and prevBossLeft<=1
            local bossHit=(not flippedLast) and prevCells~=nil and prevCells[dest]~=nil and not Rules.isHazard(tile) and not attacker and not self.done
            local strike=bossHit and {from=prevBossPos,to=dest} or nil
            if bossHit then
                event=takeHit()
                tookHit=true
            end
            -- Resolve active Chaos Director telegraphs (sniper, sky-drop, biome cataclysm).
            local firedSniper,firedDrop,firedCataclysm,pendingDropSpawn
            if self.pendingSniper then
                local sn=self.pendingSniper
                sn.fired=true
                for _,cid in sn.cells do
                    local sx,sy=Rules.xy(cid)
                    if sy>self.state.offset and sy<=self.state.limit and Rules.at(self.state,cid)=="D" then
                        saveCell(sy-1,sx,".")
                    end
                end
                if not self.done and not tookHit and table.find(sn.cells,dest) then
                    event=takeHit()
                    tookHit=true
                    sn.hit=true
                end
                firedSniper=sn
                self.pendingSniper=nil
            end
            if self.pendingDrop then
                local dr=self.pendingDrop
                dr.landed=true
                if not self.done and dest==dr.pos then
                    if not tookHit then
                        event=takeHit()
                        tookHit=true
                        dr.hit=true
                    end
                    pendingDropSpawn={at=dr.pos,bounce=true}
                else
                    pendingDropSpawn={at=dr.pos,bounce=false}
                end
                firedDrop=dr
                self.pendingDrop=nil
            end
            if self.pendingCataclysm then
                local cat=self.pendingCataclysm
                cat.fired=true
                if cat.biome=="molten" then
                    for _,cid in cat.cells do
                        local cx,cy=Rules.xy(cid)
                        if cy>self.state.offset and cy<=self.state.limit and Rules.at(self.state,cid)=="." then
                            if cid==dest or cx~=safeLane(seed,cy-1,self.unlock) then
                                saveCell(cy-1,cx,"_")
                            end
                        end
                    end
                elseif cat.biome=="shifting" then
                    self.wallPhase+=1
                end
                if not self.done and not tookHit and table.find(cat.cells,dest) then
                    event=takeHit()
                    tookHit=true
                    cat.hit=true
                end
                firedCataclysm=cat
                self.pendingCataclysm=nil
            end
            -- Rear Press Wave wakes up after 3 turns without advancing front.
            local pressHit=false
            if prevBossActive or d==0 then
                self.stall=0
                self.pressRow=nil
            elseif self.front>oldFront then
                self.stall=0
                if self.pressRow and self.front-self.pressRow>=5 then
                    self.pressRow=nil
                end
            else
                self.stall+=1
                if self.stall==3 then
                    self.pressRow=math.max(0,d-2)
                elseif self.stall>3 then
                    self.pressRow=(self.pressRow or math.max(0,d-2))+1
                end
                if self.pressRow and self.pressRow>=d and not self.done then
                    if not tookHit then
                        event=takeHit()
                        tookHit=true
                        pressHit=true
                    end
                    self.pressRow=math.max(0,d-2)
                    self.stall=2
                end
            end
            if not self.done then
                for _,drop in self.drops do
                    if drop.pos==dest then
                        self.collected[d]=true
                        Progression.award(self,2)
                        self.pickup=Relics.take(self.bag,drop.id)
                        break
                    end
                end
            end
            rebuild(x,d,true)
            local chaosMimic
            if pendingMimicSpawn and not self.done then
                local sp
                if activeAmbushCount()<3 then
                    sp=findAdjacentOpen(self.state,pendingMimicSpawn.from,dest)
                    if sp then Encounters.spawnAmbush(self,sp,pendingMimicSpawn.kind) end
                end
                chaosMimic={pos=sp or pendingMimicSpawn.from,from=pendingMimicSpawn.from,
                    kind=pendingMimicSpawn.kind,source=pendingMimicSpawn.source,hit=pendingMimicSpawn.hit}
            end
            if pendingDropSpawn and not self.done then
                local dp=pendingDropSpawn.at
                local dx,dy=Rules.xy(dp)
                local target=if pendingDropSpawn.bounce or dp==self.state.pos or self.state.enemies[dp] or not Rules.floor(dx,dy,self.state) or Rules.at(self.state,dp)~="." then
                    findAdjacentOpen(self.state,dp,self.state.pos) else dp
                if target then Encounters.spawnAmbush(self,target,2) end
            end
            -- Schedule next telegraphed chaos event (always verified dodgeable).
            local inBoss=activeSpec~=nil and d>=activeSpec.start-3 and switchesLeft>0
            if not self.done and not inBoss and d>=10 and not Rules.biomeRowSafe(d) and not self.pendingSniper and not self.pendingDrop and not self.pendingCataclysm then
                if self.steps%7==0 then
                    local mode=(math.floor(self.steps/7)%2==0) and "row" or "diag"
                    local targetY=d+2
                    if targetY<=self.state.limit and not Rules.biomeRowSafe(targetY-1) then
                        local cells,cellSet={},{}
                        if mode=="row" then
                            for fx=1,7 do
                                local cid=Rules.id(fx,targetY)
                                table.insert(cells,cid)
                                cellSet[cid]=true
                            end
                        else
                            local stepX=(x<=4) and 1 or -1
                            for offset=-3,3 do
                                local fx,fy=x+stepX*offset,targetY+offset
                                if fx>=1 and fx<=7 and fy>self.state.offset and fy<=self.state.limit and not Rules.biomeRowSafe(fy-1) then
                                    local cid=Rules.id(fx,fy)
                                    table.insert(cells,cid)
                                    cellSet[cid]=true
                                end
                            end
                        end
                        if #cells>=2 and hasSafeEscape(self.state,cellSet,self.unlock,self.furthest) then
                            self.pendingSniper={mode=mode,kind=mode=="row" and 3 or 4,cells=cells,fired=false,hit=false}
                        end
                    end
                elseif self.steps%9==0 and activeAmbushCount()<2 and self.biome.id~="lightOnly" then
                    local candidates={{x,d+2},{x-1,d+2},{x+1,d+2},{x,d+3}}
                    for _,c in candidates do
                        local fx,fy=c[1],c[2]
                        if fx>=1 and fx<=7 and fy>self.state.offset and fy<=self.state.limit and not Rules.biomeRowSafe(fy-1) then
                            local cid=Rules.id(fx,fy)
                            if not self.state.enemies[cid] and Rules.floor(fx,fy,self.state) and Rules.at(self.state,cid)=="." then
                                if hasSafeEscape(self.state,{[cid]=true},self.unlock,self.furthest) then
                                    self.pendingDrop={pos=cid,landed=false,hit=false}
                                    break
                                end
                            end
                        end
                    end
                elseif self.steps%11==0 and self.biome.id~="default" then
                    local bId=self.biome.id
                    local name,raw
                    if bId=="molten" then
                        name="Выброс лавы"
                        raw={{x,d+2},{x-1,d+2},{x+1,d+2},{x,d+1}}
                    elseif bId=="overdrive" then
                        name="Прожектор Караула"
                        local sx=x>=7 and -1 or 1
                        raw={{x,d+2},{x+sx,d+2},{x,d+3},{x+sx,d+3}}
                    elseif bId=="lightOnly" then
                        name="Резонанс стекла"
                        raw={{x,d+2},{x-1,d+1},{x+1,d+1},{x-1,d+3}}
                    else
                        name="Сбой редуктора"
                        raw={{x-1,d+2},{x,d+2},{x+1,d+2},{x,d+1}}
                    end
                    local cells,cellSet={},{}
                    for _,c in raw do
                        local fx,fy=c[1],c[2]
                        if fx>=1 and fx<=7 and fy>self.state.offset and fy<=self.state.limit and not Rules.biomeRowSafe(fy-1) and not Rules.forbiddenDark(fx,fy,self.state) then
                            local cid=Rules.id(fx,fy)
                            table.insert(cells,cid)
                            cellSet[cid]=true
                        end
                    end
                    if #cells>=2 and hasSafeEscape(self.state,cellSet,self.unlock,self.furthest) then
                        self.pendingCataclysm={biome=bId,name=name,cells=cells,fired=false,hit=false}
                    end
                end
            end
            self.chaos={
                sniper=firedSniper or self.pendingSniper,
                drop=firedDrop or self.pendingDrop,
                cataclysm=firedCataclysm or self.pendingCataclysm,
                mimic=chaosMimic,
                betrayal=self.betrayal,
                press=self.pressRow and {active=true,row=self.pressRow,stall=self.stall,hit=pressHit} or nil,
                mimicCoins=mimicCoins,
            }
            if activeSpec and d>=activeSpec.start-3 and switchesLeft>0 and not self.done then
                self.bossTurn+=1
                local fromPos,newPos
                if not prevBossPos then
                    newPos=Rules.id(4,activeSpec.gate+1)
                    if newPos==self.state.pos then newPos=Rules.id(3,activeSpec.gate+1) end
                    fromPos=newPos
                else
                    fromPos=prevBossPos
                    newPos=moveWatchman(self.state,prevBossPos,self.state.pos,activeSpec,self.bossTurn)
                end
                self.bossPos=newPos
                self.state.bossPos=newPos
                self.boss={active=true,gate=activeSpec.gate,start=activeSpec.start,bridge=activeSpec.bridge,
                    left=switchesLeft,total=activeSpec.total,pos=newPos,from=fromPos,
                    cells=bossRookCells(self.state,newPos,activeSpec),
                    strike=strike,hit=bossHit,shutdown=false}
            else
                self.bossPos=nil
                self.state.bossPos=nil
                self.bossTurn=0
                local shutdown=prevBossActive and switchesLeft==0
                self.boss=if strike or shutdown then
                    {active=false,gate=prevSpec and prevSpec.gate or (activeSpec and activeSpec.gate),
                        bridge=prevSpec and prevSpec.bridge or (activeSpec and activeSpec.bridge),
                        left=0,total=prevBossTotal,pos=nil,from=prevBossPos,strike=strike,hit=bossHit,shutdown=shutdown}
                else nil
            end
            if self.done then return event end
            if advanced and d==Journey.target then
                self.done=true
                return self.practice and "win" or "heaven"
            elseif advanced and (d==41 or (d%777==0 and d<Journey.target)) then
                Progression.milestone(self)
                Progression.award(self,25)
                self.coins+=10
                return "boss"
            elseif advanced and d%50==0 then
                Progression.milestone(self)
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
