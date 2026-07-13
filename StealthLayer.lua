local Players = game:GetService("Players")
local HumanoidRootPart = nil -- Sera défini plus bas

-- Fonction pour ajouter un délai aléatoire (Jitter)
function StealthLayer.JitterWait(seconds)
    local jitter = Config.JitterDelay or 0.1
    task.wait(jitter + math.random(0, seconds))
end

-- Fonction pour mouvement fluide (Lerp) au lieu de saut instantané
local function SmoothMoveTo(targetPos, speed)
    if not HumanoidRootPart then return end
    
    local currentCFrame = HumanoidRootPart.CFrame
    local targetCFrame = CFrame.new(targetPos) + CFrame.fromAxisAngle(Vector3.new(0, 1, 0), math.rad(90))
    
    -- Lerp pour une transition naturelle
    for i = 1, 20 do 
        currentCFrame = currentCFrame:Lerp(targetCFrame, speed * (i/20))
        HumanoidRootPart.CFrame = currentCFrame
        task.wait(0.05)
    end
    
    -- Finir la transition
    HumanoidRootPart.CFrame = targetCFrame
end

return {
    JitterWait = StealthLayer.JitterWait,
    SmoothMoveTo = SmoothMoveTo,
}
