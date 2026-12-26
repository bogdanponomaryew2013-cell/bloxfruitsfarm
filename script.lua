-- ============================================================
-- BLOX FRUITS: AUTO PROGRESSION + ANTI-LAG + AUTO BUY
-- Версия: 1.0
-- Основано на анализе open-source: Sankeurr, FA HUB, BF-LiteHub, GHX-HUB, LSN-Hub
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

-- Ожидаем ключевые объекты
local CommF_ = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
local Enemies = workspace:WaitForChild("Enemies")

-- ================== КОНФИГ ==================
local CONFIG = {
    AutoFarm = true,           -- автофарм уровней
    AntiLag = true,            -- чистка карты от лагов
    AutoBuyStyles = true,      -- автопокупка боевых стилей
    AutoBuySwords = true,      -- автопокупка мечей
    AutoHaki = true,           -- авто Buso/Ken
    AutoStats = true,          -- авто распределение статов в Melee
    AttackRange = 60,          -- радиус поиска врагов
    TeleportSpeed = 400,       -- скорость телепортации (изучи)
    Tick = 0.1,                -- задержка основного цикла
    HoverHeight = 15,          -- высота зависания над врагом
}

-- ================== ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ==================
local function getLevel()
    local data = LocalPlayer:FindFirstChild("Data")
    return data and data.Level.Value or 1
end

local function getBeli()
    local data = LocalPlayer:FindFirstChild("Data")
    return data and data.Beli.Value or 0
end

local function getFragments()
    local data = LocalPlayer:FindFirstChild("Data")
    return data and data.Fragments.Value or 0
end

local function getCharacter()
    return LocalPlayer.Character
end

-- ================== АНТИЛАГ ==================
local function optimizeWorld()
    if not CONFIG.AntiLag then return end

    -- 1. Отключаем постобработку
    pcall(function()
        Lighting.BlurEffect.Enabled = false
        Lighting.BloomEffect.Enabled = false
        Lighting.SunRaysEffect.Enabled = false
        Lighting.DepthOfFieldEffect.Enabled = false
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 400
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
    end)

    -- 2. Удаляем визуальный мусор (частицы, трейлы, декали, свет)
    for _, obj in ipairs(workspace:GetDescendants()) do
        pcall(function()
            if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
            or obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("Light")
            or obj:IsA("Atmosphere") or obj:IsA("Clouds") then
                obj:Destroy()
            end
        end)
    end

    -- 3. Отключаем тени и меняем материал частей
    for _, part in ipairs(workspace:GetDescendants()) do
        pcall(function()
            if part:IsA("BasePart") then
                part.CastShadow = false
                part.Material = Enum.Material.SmoothPlastic
                part.Reflectance = 0
            end
        end)
    end

    print("[AntiLag] Карта оптимизирована.")
end

-- ================== ТЕЛЕПОРТАЦИЯ ==================
local function teleportTo(pos, speed)
    local char = getCharacter()
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local root = char.HumanoidRootPart
    local dist = (root.Position - pos).Magnitude
    if dist < 5 then return end
    local tween = TweenService:Create(
        root,
        TweenInfo.new(dist / (speed or CONFIG.TeleportSpeed), Enum.EasingStyle.Linear),
        {CFrame = CFrame.new(pos)}
    )
    tween:Play()
    tween.Completed:Wait()
end

-- ================== АТАКА ==================
local function attack()
    local char = getCharacter()
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        tool:Activate()
    else
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end
end

-- ================== ХАКИ И СТАТЫ ==================
local function enableHaki()
    if not CONFIG.AutoHaki then return end
    pcall(function()
        CommF_:InvokeServer("Buso")
        CommF_:InvokeServer("Ken")
    end)
end

local function addStats()
    if not CONFIG.AutoStats then return end
    local data = LocalPlayer:FindFirstChild("Data")
    if not data then return end
    local points = data.Points.Value
    if points > 0 then
        pcall(function()
            CommF_:InvokeServer("AddPoint", "Melee", points)
        end)
    end
end

-- ================== ПОИСК ВРАГОВ ==================
local function findNearestEnemy()
    local char = getCharacter()
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local root = char.HumanoidRootPart
    local nearest, minDist = nil, CONFIG.AttackRange
    for _, enemy in ipairs(Enemies:GetChildren()) do
        local hrp = enemy:FindFirstChild("HumanoidRootPart")
        local hum = enemy:FindFirstChildOfClass("Humanoid")
        if hrp and hum and hum.Health > 0 then
            local dist = (hrp.Position - root.Position).Magnitude
            if dist < minDist then
                nearest, minDist = enemy, dist
            end
        end
    end
    return nearest
end

-- ================== ТАБЛИЦА КВЕСТОВ (1-100) ==================
-- Данные для First Sea; для остальных уровней работает фарм ближайших врагов
local QUESTS = {
    {lo=1,  hi=9,  quest="MarineQuest", idx=1, npc={-2709,24,2104}, mob={-2709,24,2104}},
    {lo=10, hi=19, quest="MarineQuest", idx=2, npc={-2709,24,2104}, mob={-2709,24,2104}},
    {lo=20, hi=29, quest="MarineQuest", idx=3, npc={-2709,24,2104}, mob={-2709,24,2104}},
    {lo=30, hi=39, quest="MarineQuest", idx=4, npc={-2709,24,2104}, mob={-2709,24,2104}},
    {lo=40, hi=49, quest="MarineQuest", idx=5, npc={-2709,24,2104}, mob={-2709,24,2104}},
    {lo=50, hi=59, quest="MarineQuest", idx=6, npc={-2709,24,2104}, mob={-2709,24,2104}},
    {lo=60, hi=69, quest="MarineQuest", idx=7, npc={-2709,24,2104}, mob={-2709,24,2104}},
    {lo=70, hi=79, quest="MarineQuest", idx=8, npc={-2709,24,2104}, mob={-2709,24,2104}},
    {lo=80, hi=89, quest="MarineQuest", idx=9, npc={-2709,24,2104}, mob={-2709,24,2104}},
    {lo=90, hi=99, quest="MarineQuest", idx=10, npc={-2709,24,2104}, mob={-2709,24,2104}},
}

local function getQuestForLevel(level)
    for _, q in ipairs(QUESTS) do
        if level >= q.lo and level <= q.hi then
            return q
        end
    end
    return nil
end

-- ================== АВТОПОКУПКА СТИЛЕЙ ==================
local STYLES = {
    {name="Black Leg",      buy="BuyBlackLeg",      cost=150000,  masteryReq=300},
    {name="Fishman Karate", buy="BuyFishmanKarate", cost=750000,  masteryReq=300},
    {name="Electro",        buy="BuyElectro",       cost=500000,  masteryReq=300},
    {name="Superhuman",     buy="BuySuperhuman",    cost=3000000, masteryReq=300},
}

local function autoBuyStyles()
    if not CONFIG.AutoBuyStyles then return end
    local beli = getBeli()
    for _, style in ipairs(STYLES) do
        if beli >= style.cost then
            pcall(function()
                CommF_:InvokeServer(style.buy)
            end)
        end
    end
    if beli >= 3000000 then
        pcall(function()
            CommF_:InvokeServer("BuyGodhuman")
        end)
    end
end

-- ================== АВТОПОКУПКА МЕЧЕЙ ==================
local function autoBuySwords()
    if not CONFIG.AutoBuySwords then return end
    pcall(function()
        CommF_:InvokeServer("LegendarySwordDealer", "1")
        CommF_:InvokeServer("LegendarySwordDealer", "2")
        CommF_:InvokeServer("LegendarySwordDealer", "3")
    end)
    if getBeli() >= 1000000 then
        pcall(function()
            CommF_:InvokeServer("BuySword")
        end)
    end
end

-- ================== ОСНОВНОЙ ЦИКЛ ==================
local running = true

local function mainLoop()
    while running do
        local level = getLevel()
        local quest = getQuestForLevel(level)

        if quest then
            -- 1. Идём к NPC квеста
            teleportTo(Vector3.new(quest.npc[1], quest.npc[2], quest.npc[3]))
            task.wait(0.5)
            -- 2. Берём квест
            pcall(function()
                CommF_:InvokeServer("StartQuest", quest.quest, quest.idx)
            end)
            task.wait(0.5)

            -- 3. Телепортируемся к мобам и атакуем
            teleportTo(Vector3.new(quest.mob[1], quest.mob[2], quest.mob[3]))
            local timer = 0
            while running and timer < 10 do
                local enemy = findNearestEnemy()
                if enemy then
                    local hrp = enemy:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        -- Зависаем над врагом
                        teleportTo(hrp.Position + Vector3.new(0, CONFIG.HoverHeight, 0))
                    end
                    attack()
                end
                enableHaki()
                addStats()
                task.wait(CONFIG.Tick)
                timer = timer + CONFIG.Tick
            end
        else
            -- Если квеста нет — фармим ближайших врагов
            local enemy = findNearestEnemy()
            if enemy then
                local hrp = enemy:FindFirstChild("HumanoidRootPart")
                if hrp then
                    teleportTo(hrp.Position + Vector3.new(0, CONFIG.HoverHeight, 0))
                end
                attack()
            end
            enableHaki()
            addStats()
            task.wait(CONFIG.Tick)
        end

        autoBuyStyles()
        autoBuySwords()
    end
end

-- ================== АНТИ-АФК ==================
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new(0, 0))
end)

-- ================== ЗАПУСК ==================
optimizeWorld()
task.spawn(mainLoop)

print("[AutoFarm] Скрипт запущен. Удачи!")