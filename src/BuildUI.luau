local P=require(script.Parent:WaitForChild("Progression"))
local U,O,S=UDim2.new,UDim2.fromOffset,UDim2.fromScale
local rgb=Color3.fromRGB
local colors={blade=rgb(248,153,117),road=rgb(130,216,203),guard=rgb(166,201,235),blood=rgb(227,160,197),gear=rgb(235,192,109)}
local links={overload={"spring","coil"},relay={"key"},trophy={"badge"}}
local function linked(g,id)
    if not links[id] then return false end
    for _,key in links[id] do
        if not g.bag.active[key] then return false end
    end
    return true
end
return function(box,label,button,shade,plaque,ink,card,paper,gold,green,bold)
    return function(gui,g,request,finish)
        local dim=shade(gui,"TextButton",.21)
        dim.ZIndex=80
        local panel=box(dim,S(.5,.5),U(1,-18,1,-18),ink)
        panel.AnchorPoint=Vector2.new(.5,.5)
        Instance.new("UISizeConstraint",panel).MaxSize=O(650,520)
        plaque(panel,false)
        local sending=false
        local function close()
            if sending or not dim.Parent then return end
            dim:Destroy()
            finish()
        end
        local title=label(panel,O(16,8),U(1,-124,0,28),"",paper,20,bold,true)
        local meter=label(panel,O(16,36),U(1,-124,0,19),"",gold,13,bold,true)
        button(panel,U(1,-98,0,12),O(84,38),"Закрыть",close,card)
        local list=box(panel,O(11,63),U(1,-22,1,-126),nil,"ScrollingFrame")
        list.ScrollBarThickness=4
        list.ScrollBarImageColor3=gold
        list.CanvasSize=O(0,0)
        local footer=box(panel,U(0,12,1,-52),U(1,-24,0,40))
        local draft=g.progress.points>0
        local message
        local render
        local function send(action,id)
            if sending then return end
            sending=true
            local data=request(action,id)
            sending=false
            if data then
                g=data
                if id then
                    local t=P.byId[id]
                    message="Выбран талант «"..t.name.."»"
                    if g.progress.ranks[t.branch.id]==3 then message="Освоено • "..t.branch.master end
                else message="Новая тройка" end
                draft=g.progress.points>0
            else message="Повтори выбор" end
            render()
        end
        function render()
            list:ClearAllChildren()
            list.CanvasPosition=Vector2.zero
            footer:ClearAllChildren()
            local p=g.progress
            local need=P.costs[p.level]
            title.Text=message or (draft and "Выбери талант" or "Таланты забега")
            meter.Text="Ур. "..p.level.."   •   "..(need and p.xp.." / "..need.." опыта" or "Максимум").."   •   Очки "..p.points
            local y=0
            local function row(h,color)
                local f=box(list,O(1,y),U(1,-9,0,h),card)
                box(f,O(0,0),O(3,h),color)
                y+=h+6
                return f
            end
            local function line(text,color,h)
                label(row(h,color),O(11,3),U(1,-20,1,-6),text,color,14,bold,true).TextWrapped=true
            end
            local function skill(id,choose)
                local t=P.byId[id]
                local b=t.branch
                local rank=p.ranks[b.id] or 0
                local active=p.owned[id]
                local accent=colors[b.id]
                local f=row(choose and 107 or 75,active and green or accent)
                local name=(choose and b.name.."   "..rank.."/3    •    " or active and "✓  " or "○  ")..t.name
                if (active or choose) and linked(g,id) then name..="   + Связка" end
                label(f,O(12,5),U(1,choose and -113 or -21,0,23),name,active and green or accent,16,bold,true)
                label(f,O(12,30),U(1,-23,0,40),t.text,paper,14,nil,true).TextWrapped=true
                if choose then
                    button(f,U(1,-95,0,4),O(88,28),"Выбрать",function() send("talent",id) end,"emerald")
                    label(f,O(12,72),U(1,-23,0,30),"3/3   "..b.master.."  •  "..b.effect,gold,12,nil,true).TextWrapped=true
                end
            end
            if draft then
                for _,id in p.choices do skill(id,true) end
            else
                line("Атака  "..P.cost(g).." сил     •     Новый ряд без атаки  +"..P.regen(g).." сил",green,35)
                line("Опыт дают новые ряды, победы, разговоры, реликвии, рычаги и преграды. Таланты действуют до конца забега.",paper,52)
                if not p.delivered then
                    line("Поручение  •  +12 опыта\n"..(p.jumped and "Дойди до Механика или победи Смотрителя." or "Прыгни конём и дойди до Механика или победи Смотрителя."),gold,53)
                end
                for _,b in P.branches do
                    local rank=p.ranks[b.id] or 0
                    local note=if b.id=="guard" and p.revived then "  •  Потрачено" elseif b.id=="blade" and rank==3 then "  •  "..(p.kills%3).."/3" else ""
                    line(b.name.."   "..rank.."/3    •    "..b.master..note.."\n"..b.effect,rank==3 and green or colors[b.id],61)
                    for i=1,3 do skill(b[i][1],false) end
                end
            end
            list.CanvasSize=O(0,y)
            if p.points>0 then
                button(footer,O(0,0),U(.5,-4,1,0),draft and "Мой билд" or "Выбор таланта",function()
                    if not sending then draft=not draft message=nil render() end
                end,card)
                if draft and p.rerolls>0 then
                    button(footer,U(.5,4,0,0),U(.5,-4,1,0),"Обновить ×"..p.rerolls,function() send("reroll") end,"primary")
                else
                    button(footer,U(.5,4,0,0),U(.5,-4,1,0),"Отложить",close,card)
                end
            else
                button(footer,O(0,0),S(1,1),"Вернуться на доску",close,"emerald")
            end
        end
        render()
        return close
    end
end
