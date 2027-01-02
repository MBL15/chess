-- Local Studio animation fixture. Never included in the playable build.
local shared=game:GetService("ReplicatedStorage")
local run=game:GetService("RunService")
local skins=require(shared:WaitForChild("Session")).skins
local Motion=require(shared:WaitForChild("SkinMotion"))
local piece=require(shared:WaitForChild("Pieces"))
local V,F,rgb=Vector3.new,CFrame.new,Color3.fromRGB
workspace:WaitForChild("Board"):Destroy()
local cam=workspace.CurrentCamera
cam.CameraType=Enum.CameraType.Scriptable
cam.FieldOfView=35
cam.Focus=F(0,2,0)
local function fit()
    local size=cam.ViewportSize
    local distance=math.max(49,65*size.Y/math.max(1,size.X)+6)
    cam.CFrame=CFrame.lookAt(V(0,2,0)+V(0,21,41).Unit*distance,V(0,2,0))
end
cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
fit()
local light=game:GetService("Lighting")
light.ClockTime=0
light.Ambient=rgb(185,175,158)
light.OutdoorAmbient=rgb(201,193,184)
light.ExposureCompensation=.45
local gui=Instance.new("ScreenGui",game.Players.LocalPlayer:WaitForChild("PlayerGui"))
local function label(x,y,w,txt)
    local l=Instance.new("TextLabel",gui)
    l.AnchorPoint=Vector2.new(.5,.5)
    l.Position=UDim2.fromScale(x,y)
    l.Size=UDim2.fromScale(w,.067)
    l.Text,l.TextColor3,l.TextScaled,l.Font=txt,rgb(255,222,171),true,Enum.Font.SourceSansBold
    l.BackgroundColor3=rgb(33,25,21)
    l.BorderSizePixel=0
    return l
end
local heading=label(.5,.12,.65,"")
local function floor(p,size,color)
    local part=Instance.new("Part")
    part.Anchored=true
    part.Size,part.Position,part.Color=size,p,color
    part.Material=Enum.Material.Wood
    part.Parent=workspace
end
floor(V(0,-1,0),V(240,1,240),rgb(42,27,19))
local pieces={}
for i,skin in skins do
    local x=(i-2.5)*9
    for j=-1,1 do
        floor(V(x,-.3,j*6),V(8.8,.6,5.94),j==0 and rgb(177,134,85) or rgb(42,77,59))
    end
    label((i-.5)/4,.81,.21,skin.name)
end
local function play(duration,fn)
    local start=os.clock()
    local t
    repeat
        run.RenderStepped:Wait()
        t=math.min(1,(os.clock()-start)/duration)
        fn(t)
    until t==1
end
local cycle=0
while true do
    for form,name in {"Пешка","Конь","Ладья","Слон"} do
        heading.Text=name.."   /   Взятие"
        for i,skin in skins do
            if pieces[i] then pieces[i]:Destroy() end
            local x=(i-2.5)*9
            local a,b=V(x,0,-6),V(x,0,0)
            pieces[i]=piece(form,false,nil,nil,skin)
            pieces[i]:PivotTo(F(a))
            assert(Motion.move(skin.style,form,false,a,b,1)==F(b))
            assert(Motion.settle(skin.style,b,1)==F(b))
            assert(Motion.strike(skin.style,a,b-a,1)==F(a))
        end
        task.wait(.38)
        local sample,hit=0,false
        play(.86,function(t)
            local n=math.floor(t*9)
            for i,skin in skins do
                local x=(i-2.5)*9
                local b=V(x,0,0)
                local pose=Motion.move(skin.style,form,false,V(x,0,-6),b,t)
                pieces[i]:PivotTo(pose)
                if n>sample and t<.94 then Motion.trail(skin.style,pose.Position,n) end
                if not hit and t>=.84 then Motion.impact(skin.style,b) end
            end
            sample,hit=n,t>=.84
        end)
        play(.14,function(t)
            for i,skin in skins do pieces[i]:PivotTo(Motion.settle(skin.style,V((i-2.5)*9,0,0),t)) end
        end)
        task.wait(.55)
        heading.Text=name.."   /   Удар"
        hit=false
        play(.86,function(t)
            for i,skin in skins do
                local a=V((i-2.5)*9,0,0)
                local delta=V(0,0,6)
                pieces[i]:PivotTo(Motion.strike(skin.style,a,delta,t))
                if not hit and t>=.5 then Motion.impact(skin.style,a+delta) end
            end
            hit=t>=.5
        end)
        task.wait(.55)
        assert(not workspace:FindFirstChild("SkinFX"),"Unreleased effect")
    end
    cycle+=1
    heading.Text="Проверено 16 моделей   /   Цикл "..cycle
    print(heading.Text)
    task.wait(1.5)
end
