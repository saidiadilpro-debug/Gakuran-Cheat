local Config = {
    -- Stealth & Performance
    JitterDelay = 0.05 + math.random(0, 0.1), -- Délai aléatoire pour imiter un humain
    LerpSpeed = 0.2, -- Vitesse de transition (plus bas = plus fluide)
    
    -- Combat
    AutoParryEnabled = true,
    ParryCooldown = 0.6, 
    DodgeRange = 15, -- Distance max pour le dodge
    
    -- ESP
    ESPEnabled = true,
    ESPUpdateRate = 0.2, -- Met à jour moins souvent pour économiser la CPU
    ESPColor = Color3.fromRGB(255, 255, 255), -- Blanc pour être discret
    
    -- TP To
    TPToKey = "F",
    TPLerpSpeed = 0.1,
}

return Config
