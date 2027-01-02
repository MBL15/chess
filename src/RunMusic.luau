local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

-- Set this to the approved audio asset ID for the published experience.
local assetId = nil
local volume = 0.65

return function()
    local sound = Instance.new("Sound")
    sound.Name = "Dusk II"
    sound.Looped = true
    sound.Volume = 0
    if assetId then
        sound.SoundId = "rbxassetid://" .. assetId
    elseif RunService:IsStudio() then
        sound.SoundId = "rbxasset://sounds/PawnOdyssey-Dusk-II.ogg"
    end
    sound.Parent = game:GetService("SoundService")

    local active = false
    local function fade(target, seconds)
        local tween = TweenService:Create(sound, TweenInfo.new(seconds), {Volume = target})
        tween.Completed:Once(function(state)
            if state == Enum.PlaybackState.Completed and not active then
                sound:Stop()
            end
        end)
        tween:Play()
    end

    local function start()
        if active or sound.SoundId == "" then return end
        active = true
        sound.TimePosition = 0
        sound:Play()
        fade(volume, 0.6)
    end

    local function stop()
        if not active then return end
        active = false
        fade(0, 0.45)
    end

    return {start = start, stop = stop}
end
