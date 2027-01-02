-- Visual treatment shared by the plaza and board.
local Art = {}
local rgb,V = Color3.fromRGB,Vector3.new
Art.ink = rgb(24,21,18)
Art.bone = rgb(255,230,182)
Art.brass = rgb(209,152,91)
Art.signal = rgb(205,55,35)
-- View from the near corner. The route runs from lower left to upper right.
local pitch = math.rad(38)
Art.cameraOffset = V(1,0,1).Unit*math.cos(pitch)+V(0,math.sin(pitch),0)

function Art.scenery()
    local lighting=game:GetService("Lighting")
    lighting.ClockTime=0
    lighting.Brightness=.57
    lighting.ExposureCompensation=-.22
    lighting.Ambient=rgb(112,104,96)
    lighting.OutdoorAmbient=rgb(134,126,114)
    lighting.GlobalShadows=true
    lighting.FogColor=rgb(24,22,18)
    lighting.FogStart=120
    lighting.FogEnd=215
    local grade=Instance.new("ColorCorrectionEffect")
    grade.Contrast=.09
    grade.Saturation=-.12
    grade.TintColor=rgb(255,246,233)
    grade.Parent=lighting
    local bloom=Instance.new("BloomEffect")
    bloom.Intensity,bloom.Threshold,bloom.Size=.09,1.35,10
    bloom.Parent=lighting
    require(script.Parent:WaitForChild("Workshop"))()
    for _,p in workspace:WaitForChild("Board"):GetChildren() do
        if tonumber(p.Name) then p.Material=Enum.Material.Wood
        elseif p.Name=="Trim" then p.Material=Enum.Material.Metal
        else p.Material=Enum.Material.CorrodedMetal end
    end
end
return Art
