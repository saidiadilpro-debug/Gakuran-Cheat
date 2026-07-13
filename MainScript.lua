local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(script.Parent.Config) -- Importe la config
local StealthLayer = require(script.Parent.StealthLayer) -- Importe la furtivité

-- Variables globales
local Player = Players.LocalPlayer
local Character = nil
local HumanoidRootPart = nil
local Camera = workspace.CurrentCamera
local ESPLabels = {}

-- ==========================================
-- 1. INITIALISATION DU PERSONNAGE
-- ==========================================
local function OnCharacterAdded()
    if Character then return end
    
    Character = Player.Character or Player.CharacterAdded:WaitForChild("Character")
    HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
    
    if not HumanoidRootPart then
        print("[Stealth] HumanoidRootPart introuvable !")
        return
    end
    
    -- Attendre que le personnage soit stable avant d'activer les features
    task.delay(1, function()
        InitializeFeatures()
    end)
end

-- ==========================================
-- 2. ESP (Entity Player System - Optimisé)
-- ==========================================
local function CreateESPLabel(character)
    local label = Instance.new("TextLabel")
    label.Name = "ESP_" .. character.Name
    label.Parent = workspace
    label.Size = UDim2.fromScale(0.1, 0.5) -- Taille relative
    label.Position = character:FindFirstChild("Head").Position + Vector3.new(0, -4, 0)
    label.AnchorPoint = Vector3.new(0, 0, 0)
    label.BackgroundTransparency = 0.9
    label.TextColor3 = Config.ESPColor
    label.Font = Enum.Font.GothamBold
    label.Text = character.Name
    label.Size = UDim2.fromScale(1, 0.5) -- Ajuster selon tes besoins
    
    table.insert(ESPLabels, label)
end

local function UpdateESP()
    if not Config.ESPEnabled then return end
    
    local currentPos = Camera.CFrame.Position + Vector3.new(0, -2, 0) -- Position relative à la caméra
    
    for _, child in ipairs(workspace:GetChildren()) do
        if child:IsA("Model") and child:FindFirstChild("HumanoidRootPart") then
            local Humanoid = child:FindFirstChild("Humanoid")
            if Humanoid and Humanoid.Parent ~= Character then
                CreateESPLabel(Humanoid.Parent)
            end
        end
    end
    
    -- Mise à jour continue (ajuste la position des labels)
    task.delay(Config.ESPUpdateRate, UpdateESP)
end

-- ==========================================
-- 3. AUTO PARRY & DODGE (Combat Stealthy)
-- ==========================================
local function OnAttackEvent(Attacker, Target)
    if not Config.AutoParryEnabled then return end
    
    local Distance = Attacker:FindFirstChild("HumanoidRootPart").Position - Character.HumanoidRootPart.Position
    local DistMag = math.abs(Distance.Magnitude)
    
    -- Vérification de la distance (ajuste selon le jeu Gakuran)
    if DistMag < 15 then 
        print("[AutoParry] Détection d'attaque !")
        
        StealthLayer.JitterWait(Config.ParryCooldown) -- Délai aléatoire
        
        local ParryPart = Character:FindFirstChild("Sword") or Character:FindFirstChild("Weapon")
        if ParryPart then
            -- Simulation de parry (Animation ou événement serveur)
            print("[AutoParry] Animation de parry lancée !")
            
            -- Cooldown simple avec jitter
            StealthLayer.JitterWait(Config.ParryCooldown - 0.1)
        end
    end
end

local function OnHitEvent(Attacker, Target)
    if not Config.AutoDodgeEnabled then return end
    
    local Distance = Attacker:FindFirstChild("HumanoidRootPart").Position - Character.HumanoidRootPart.Position
    local DistMag = math.abs(Distance.Magnitude)
    
    -- Si on est proche et qu'on subit un hit, on bouge (dodge)
    if DistMag < 15 then 
        print("[AutoDodge] Détection d'impact !")
        
        StealthLayer.JitterWait(0.1) -- Petit délai avant le dodge
        
        local Direction = Attacker:FindFirstChild("HumanoidRootPart").Position - Character.HumanoidRootPart.Position
        Direction = Direction.Unit * 5 -- Vitesse de dodge
        
        HumanoidRootPart.Velocity = Direction + Vector3.new(0, 10, 0) -- Petit saut pour éviter
    end
end

-- ==========================================
-- 4. TP TO (Téléportation Fluide)
-- ==========================================
local function OnTPKey()
    if not HumanoidRootPart or not Character then return end
    
    print("[TP To] Cherche un joueur cible...")
    
    -- Sélectionner le premier joueur trouvé (ou via UI)
    for _, p in ipairs(Players:GetChildren()) do
        if p ~= Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local TargetPos = p.Character.HumanoidRootPart.Position
            
            StealthLayer.SmoothMoveTo(TargetPos, Config.TPLerpSpeed) -- Mouvement fluide pour éviter le "Teleport" flag
            
            print("[TP To] Téléporté vers " .. p.Name)
        end
    end
end

-- ==========================================
-- 5. SV (Super Vision / Speed)
-- ==========================================
local function ApplySpeed()
    if Config.SpeedBoostEnabled then
        Humanoid.WalkSpeed = 20 
        Humanoid.JumpPower = 150
    end
end

task.delay(1, ApplySpeed)

-- ==========================================
-- 6. INITIALISATION & EVENTS (Adapte selon Gakuran)
-- ==========================================
local function InitializeFeatures()
    -- Initialisation ESP
    for _, child in ipairs(workspace:GetChildren()) do
        if child:IsA("Model") and child:FindFirstChild("HumanoidRootPart") then
            local Humanoid = child:FindFirstChild("Humanoid")
            if Humanoid and Humanoid.Parent ~= Character then
                CreateESPLabel(Humanoid.Parent)
            end
        end
    end
    
    -- Loop pour garder les labels à jour (position + rotation)
    task.spawn(function()
        while true do
            for _, label in ipairs(ESPLabels) do
                if label and label.Parent then
                    local Target = label.Name:match("ESP_(.+)")
                    if Target then
                        local TargetChar = workspace:FindFirstChild(Target)
                        if TargetChar and TargetChar:FindFirstChild("HumanoidRootPart") then
                            -- Mise à jour position simple (ajuster selon le jeu Gakuran)
                            label.Position = TargetChar.HumanoidRootPart.Position + Vector3.new(0, -5, 0)
                        else
                            label:Destroy()
                        end
                    end
                end
            end
            task.wait(Config.ESPUpdateRate)
        end
    end)

    -- Connexion aux RemoteEvents du jeu Gakuran (à vérifier dans DevTools)
    local AttackEvent = ReplicatedStorage:FindFirstChild("OnAttack") or game.ReplicatedStorage:FindFirstChild("OnAttack")
    if AttackEvent then
        AttackEvent.OnServerEvent:Connect(function(Attacker, Target)
            OnAttackEvent(Attacker, Target)
        end)
    end
    
    local HitEvent = ReplicatedStorage:FindFirstChild("OnHit") or game.ReplicatedStorage:FindFirstChild("OnHit")
    if HitEvent then
        HitEvent.OnServerEvent:Connect(function(Attacker, Target)
            OnHitEvent(Attacker, Target)
        end)
    end
    
    print("[Stealth] Script Gakuran chargé avec succès !")
end

-- Attendre que le personnage soit prêt
CharacterAdded:Wait()
OnCharacterAdded()

-- Nettoyage au départ du jeu
PlayerRemoving:Connect(function(p)
    if p == Player then
        for _, label in ipairs(ESPLabels) do
            if label and label.Parent then label:Destroy() end
        end
        ESPLabels = {}
        Character = nil
    end
end)

-- Écouteur de la touche F (ou autre selon ton jeu Gakuran)
local Keybind = InputBegan:Connect(function(key, processed)
    if key == Config.TPToKey and not processed then
        OnTPKey()
    end
end)
