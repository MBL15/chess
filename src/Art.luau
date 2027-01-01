-- Visual treatment shared by the plaza and board.
local Art = {}
local rgb,V,CF,R = Color3.fromRGB,Vector3.new,CFrame.new,CFrame.Angles
Art.ink = rgb(24,21,18)
Art.bone = rgb(255,230,182)
Art.brass = rgb(209,152,91)
Art.signal = rgb(236,53,22)
-- View from the near corner. The route runs from lower left to upper right.
local pitch = math.rad(32)
Art.cameraOffset = V(1,0,1).Unit*math.cos(pitch)+V(0,math.sin(pitch),0)

local function box(parent,x,y,w,h,c)
    local p=Instance.new("Frame")
    p.AnchorPoint=Vector2.new(.5,.5)
    p.Position=UDim2.fromScale(x,y)
    p.Size=UDim2.fromScale(w,h)
    p.BorderSizePixel=0
    p.BackgroundColor3=c
    p.Parent=parent
    return p
end
-- Build a small monochrome film tile once. Some clients cannot allocate
-- editable images, so the lens and game must work independently of it.
local function grain(overlay)
    local side=128
    local image=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(side,side)})
    if not image then return end
    local rng=Random.new(118)
    local pixels=buffer.create(side*side*4)
    for i=0,side*side-1 do
        local value=rng:NextInteger(0,255)
        local alpha=if math.floor(i/side)%2==0 then 61 else 38
        buffer.writeu32(pixels,i*4,alpha*16777216+value*65793)
    end
    image:WritePixelsBuffer(Vector2.zero,image.Size,pixels)
    local layer=Instance.new("ImageLabel")
    layer.Name="Emulsion"
    layer.BackgroundTransparency=1
    layer.ImageContent=Content.fromObject(image)
    layer.ImageTransparency=.68
    layer.ResampleMode=Enum.ResamplerMode.Pixelated
    layer.ScaleType=Enum.ScaleType.Tile
    layer.TileSize=UDim2.fromOffset(256,256)
    layer.Size=UDim2.fromScale(1,1)
    layer.Parent=overlay
end

function Art.scenery(gui)
    local lighting=game:GetService("Lighting")
    lighting.ClockTime=0
    lighting.Brightness=0
    lighting.Ambient=rgb(52,48,42)
    lighting.OutdoorAmbient=rgb(68,71,64)
    lighting.GlobalShadows=true
    lighting.FogColor=rgb(24,22,18)
    lighting.FogStart=120
    lighting.FogEnd=215
    local grade=Instance.new("ColorCorrectionEffect")
    grade.Contrast=.15
    grade.Saturation=-.29
    grade.TintColor=rgb(255,235,216)
    grade.Parent=lighting
    local bloom=Instance.new("BloomEffect")
    bloom.Intensity,bloom.Threshold,bloom.Size=.38,1.15,21
    bloom.Parent=lighting
    local overlay=Instance.new("ScreenGui")
    overlay.Name="Lens"
    overlay.IgnoreGuiInset=true
    overlay.DisplayOrder=-1
    overlay.ResetOnSpawn=false
    overlay.Parent=gui.Parent
    for _,angle in {0,90} do
        local shade=box(overlay,.5,.5,1,1,rgb(5,3,2))
        local g=Instance.new("UIGradient")
        g.Rotation=angle
        g.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,.27),NumberSequenceKeypoint.new(.12,.79),
            NumberSequenceKeypoint.new(.34,1),NumberSequenceKeypoint.new(.66,1),
            NumberSequenceKeypoint.new(.88,.79),NumberSequenceKeypoint.new(1,.27)})
        g.Parent=shade
    end
    task.defer(function()
        local ok,reason=pcall(grain,overlay)
        if not ok then warn("Film texture unavailable",reason) end
    end)
    require(script.Parent:WaitForChild("Workshop"))()
    for _,p in workspace:WaitForChild("Board"):GetChildren() do
        if tonumber(p.Name) then p.Material=Enum.Material.Wood
        elseif p.Name=="Trim" then p.Material=Enum.Material.Metal
        else p.Material=Enum.Material.CorrodedMetal end
    end
end
return Art
