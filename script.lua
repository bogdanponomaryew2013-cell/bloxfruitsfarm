-- ============================================================
-- BLOX FRUITS AUTO FARM v2 (исправленная версия)
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local CommF_ = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
local Enemies = workspace:WaitForChild("Enemies")

local CONFIG = {
    AutoFarm = true,
    AntiLag = true,
    AutoBuyStyles = true,
    AutoBuySwords = true,
    AutoHaki = true,
    AutoStats = true,
    AttackRange = 80,
    FlySpeed = 120,          -- сниженная скорость
    HoverHeight = 6,         -- высота над врагом
    AttackDelay = 0.35,
    HakiCooldown = 5,
    StatsCooldown = 3,
    QuestCooldown = 12,
    Tick = 0.1,
}

local running = true
local lastAttack = 0
local lastHaki = 0
local lastStats = 0
local lastQuest = 0

-- ================== УТИЛИТЫ ==================
local function getData()
    return LocalPlayer:FindFirstChild("Data")
end

local function getLevel()
    local d = getData()
    return d and d:FindFirstChild("Level") and d.Level.Value or 1
end

local function getBeli()
    local d = getData()
    return d and d:FindFirstChild("Beli") and d.Beli.Value or 0
end

local function getCharacter()
    return LocalPlayer.Character
end

local function getRoot()
    local c = getCharacter()
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- ================== БЕЗОПАСНЫЙ АНТИЛАГ ==================
local function optimizeWorld()
    if not CONFIG.AntiLag then return end
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 300
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("BlurEffect") or e:IsA("BloomEffect") or e:IsA("SunRaysEffect") or e:IsA("DepthOfFieldEffect") then
                e.Enabled = false
            end
        end
    end)
    print("[AntiLag] Освещение оптимизировано (без удаления карты).")
end

-- ================== ПЕРЕМЕЩЕНИЕ ==================
local function moveToPosition(targetPos)
    local root = getRoot()
    if not root then return end

    local dist = (root.Position - targetPos).Magnitude
    if dist < 4 then return end

    root.Anchored = true
    root.Velocity = Vector3.zero

    if dist > 600 then
        root.CFrame = CFrame.new(targetPos)
        return
    end

    local steps = math.clamp(math.floor(dist / 35), 1, 20)
    for i = 1, steps do
        if not running then break end
        local alpha = i / steps
        root.CFrame = root.CFrame:Lerp(CFrame.new(targetPos), alpha)
        task.wait(CONFIG.FlySpeed / 1000)
    end
    root.CFrame = CFrame.new(targetPos)
end

local function hoverAbove(enemy)
    local root = getRoot()
    if not root or not enemy then return end
    local ehrp = enemy:FindFirstChild("HumanoidRootPart")
    if not ehrp then return end

    local pos = ehrp.Position + Vector3.new(0, CONFIG.HoverHeight, 0)
    root.Anchored = true
    root.Velocity = Vector3.zero
    root.CFrame = CFrame.new(pos, ehrp.Position)
end

-- ================== ХАКИ / СТАТЫ / АТАКА ==================
local function enableHaki()
    if not CONFIG.AutoHaki then return end
    local now = tick()
    if now - lastHaki < CONFIG.HakiCooldown then return end
    local char = getCharacter()
    if not char then return end

    if not char:FindFirstChild("Buso") then
        pcall(function() CommF_:InvokeServer("Buso") end)
    end
    if not char:FindFirstChild("Ken") then
        pcall(function() CommF_:InvokeServer("Ken") end)
    end
    lastHaki = now
end

local function addStats()
    if not CONFIG.AutoStats then return end
    local now = tick()
    if now - lastStats < CONFIG.StatsCooldown then return end
    local d = getData()
    if not d then return end
    local pts = d:FindFirstChild("Points")
    if pts and pts.Value > 0 then
        pcall(function()
            CommF_:InvokeServer("AddPoint", "Melee", pts.Value)
        end)
    end
    lastStats = now
end

local function attack()
    local now = tick()
    if now - lastAttack < CONFIG.AttackDelay then return end
    lastAttack = now

    local char = getCharacter()
    if not char then return end

    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    else
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0, 0))
        end)
    end
end

-- ================== ПОИСК ВРАГОВ ==================
local function enemyLevel(enemy)
    local lv = enemy:FindFirstChild("Level")
    if lv and lv:IsA("ValueBase") then return lv.Value end
    local hum = enemy:FindFirstChildOfClass("Humanoid")
    if hum and hum:FindFirstChild("Level") then return hum.Level.Value end
    return nil
end

local function findNearestEnemy()
    local root = getRoot()
    if not root then return nil end
    local playerLv = getLevel()
    local nearest, minDist = nil, CONFIG.AttackRange

    for _, enemy in ipairs(Enemies:GetChildren()) do
        local hrp = enemy:FindFirstChild("HumanoidRootPart")
        local hum = enemy:FindFirstChildOfClass("Humanoid")
        if hrp and hum and hum.Health > 0 then
            local elv = enemyLevel(enemy)
            local ok = true
            if elv and elv > playerLv + 15 then ok = false end
            if hum.MaxHealth > 1500 and playerLv < 100 then ok = false end
            if ok then
                local dist = (hrp.Position - root.Position).Magnitude
                if dist < minDist then
                    nearest, minDist = enemy, dist
                end
            end
        end
    end
    return nearest
end

-- ================== КВЕСТЫ (1-99 First Sea) ==================
local QUESTS = {
    {lo=1,  hi=9,  quest="Bandit",          idx=1},
    {lo=10, hi=19, quest="CrazyScientist",  idx=2},
    {lo=20, hi=29, quest="Gorilla",         idx=3},
    {lo=30, hi=39, quest="Pirate",          idx=4},
    {lo=40, hi=49, quest="Brute",           idx=5},
    {lo=50, hi=59, quest="DesertBandit",    idx=6},
    {lo=60, hi=69, quest="JunglePirate",    idx=7},
    {lo=70, hi=79, quest="MarineCaptain",   idx=8},
    {lo=80, hi=89, quest="SkyBandit",       idx=9},
    {lo=90, hi=99, quest="Prisoner",        idx=10},
}

local function getQuest(level)
    for _, q in ipairs(QUESTS) do
        if level >= q.lo and level <= q.hi then return q end
    end
    return nil
end

-- ================== ПОКУПКИ ==================
local STYLES = {
    {buy="BuyBlackLeg",      cost=150000},
    {buy="BuyFishmanKarate", cost=750000},
    {buy="BuyElectro",       cost=500000},
    {buy="BuySuperhuman",    cost=3000000},
}

local function autoBuy()
    if CONFIG.AutoBuyStyles then
        local beli = getBeli()
        for _, s in ipairs(STYLES) do
            if beli >= s.cost then
                pcall(function() CommF_:InvokeServer(s.buy) end)
            end
        end
        if beli >= 3000000 then
            pcall(function() CommF_:InvokeServer("BuyGodhuman") end)
        end
    end
    if CONFIG.AutoBuySwords and getBeli() >= 1000000 then
        pcall(function()
            CommF_:InvokeServer("LegendarySwordDealer", "1")
            CommF_:InvokeServer("LegendarySwordDealer", "2")
            CommF_:InvokeServer("LegendarySwordDealer", "3")
        end)
    end
end

-- ================== ОСНОВНОЙ ЦИКЛ ==================
local function mainLoop()
    while running do
        local level = getLevel()
        local quest = getQuest(level)

        -- берём квест удалённо, без полёта к NPC
        if quest and tick() - lastQuest > CONFIG.QuestCooldown then
            lastQuest = tick()
            pcall(function()
                CommF_:InvokeServer("StartQuest", quest.quest, quest.idx)
            end)
        end

        local enemy = findNearestEnemy()
        if enemy then
            hoverAbove(enemy)
            attack()
        else
            -- если врагов рядом нет, ищем по всей карте ближайшего подходящего
            local root = getRoot()
            if root then
                root.Anchored = false
                local best, bestDist = nil, math.huge
                for _, e in ipairs(Enemies:GetChildren()) do
                    local hrp = e:FindFirstChild("HumanoidRootPart")
                    local hum = e:FindFirstChildOfClass("Humanoid")
                    if hrp and hum and hum.Health > 0 then
                        local elv = enemyLevel(e)
                        if not elv or elv <= getLevel() + 15 then
                            local dist = (hrp.Position - root.Position).Magnitude
                            if dist < bestDist then
                                best, bestDist = e, dist
                            end
                        end
                    end
                end
                if best then
                    local hrp = best:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        moveToPosition(hrp.Position + Vector3.new(0, CONFIG.HoverHeight, 0))
                    end
                end
            end
        end

        enableHaki()
        addStats()
        autoBuy()
        task.wait(CONFIG.Tick)
    end
end

-- ================== АНТИ-АФК ==================
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new(0, 0))
end)

optimizeWorld()
task.spawn(mainLoop)
print("[AutoFarm v2] Запущен.")