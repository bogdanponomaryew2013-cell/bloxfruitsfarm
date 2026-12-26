-- ============================================================
-- BLOX FRUITS AUTO FARM v4
-- Физический полёт (без откатов), без мигания Haki, безопасный антилаг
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
    AutoHaki = true,
    AutoStats = true,
    AutoBuy = true,
    AntiLag = true,

    FlySpeed = 55,           -- стадов/сек (не поднимай выше ~80, иначе откат)
    HoverHeight = 5,         -- высота над мобом
    SearchRange = 450,       -- радиус поиска мобов
    AttackRange = 18,
    AttackDelay = 0.35,

    HakiCooldown = 25,
    StatsCooldown = 5,
    QuestCooldown = 20,
    BuyCooldown = 15,
    Tick = 0.08,
}

local running = true
local lastAttack = 0
local lastHaki = 0
local lastStats = 0
local lastQuest = 0
local lastBuy = 0
local hakiDoneForChar = false
local statusText = "init"

-- ================== СТАТУС-БАР ==================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AF_Status"
screenGui.ResetOnSpawn = false
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 420, 0, 28)
label.Position = UDim2.new(0.5, -210, 0, 8)
label.BackgroundTransparency = 0.35
label.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
label.TextColor3 = Color3.fromRGB(0, 255, 150)
label.Font = Enum.Font.Code
label.TextSize = 14
label.Text = "[AF v4] Запуск..."
label.Parent = screenGui

-- ================== УТИЛИТЫ ==================
local function getData()
    return LocalPlayer:FindFirstChild("Data")
end

local function getLevel()
    local d = getData()
    local lv = d and d:FindFirstChild("Level")
    return lv and lv.Value or 1
end

local function getBeli()
    local d = getData()
    local b = d and d:FindFirstChild("Beli")
    return b and b.Value or 0
end

local function getChar()
    return LocalPlayer.Character
end

local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function setStatus(txt)
    statusText = txt
    if label then
        label.Text = "[AF v4] " .. txt
    end
end

-- ================== БЕЗОПАСНЫЙ АНТИЛАГ ==================
local function applyAntiLag()
    if not CONFIG.AntiLag then return end
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 350
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("BlurEffect")
            or e:IsA("BloomEffect")
            or e:IsA("SunRaysEffect")
            or e:IsA("DepthOfFieldEffect") then
                e.Enabled = false
            end
        end
    end)
end

-- ================== ФИЗИЧЕСКИЙ ПОЛЁТ (БЕЗ ОТКАТОВ) ==================
local function stopFly()
    local hrp = getHRP()
    local hum = getHum()
    if hrp then
        local bv = hrp:FindFirstChild("AF_BodyVelocity")
        if bv then bv:Destroy() end
    end
    if hum then
        hum.PlatformStand = false
        hum.AutoRotate = true
    end
end

local function flyStep(targetPos)
    local hrp = getHRP()
    local hum = getHum()
    if not hrp or not hum or hum.Health <= 0 then return end

    local diff = targetPos - hrp.Position
    local dist = diff.Magnitude
    if dist <= 3 then
        stopFly()
        return
    end

    hum.PlatformStand = true
    hum.AutoRotate = false

    -- поворот только по горизонтали
    local flatTarget = Vector3.new(targetPos.X, hrp.Position.Y, targetPos.Z)
    if (flatTarget - hrp.Position).Magnitude > 0.5 then
        hrp.CFrame = CFrame.lookAt(hrp.Position, flatTarget)
    end

    local bv = hrp:FindFirstChild("AF_BodyVelocity")
    if not bv then
        bv = Instance.new("BodyVelocity")
        bv.Name = "AF_BodyVelocity"
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Parent = hrp
    end

    local speed = math.min(CONFIG.FlySpeed, math.max(12, dist * 2))
    bv.Velocity = diff.Unit * speed
end

-- ================== HAKI ==================
local function tryHaki()
    if not CONFIG.AutoHaki then return end
    local char = getChar()
    if not char then return end

    -- при новом персонаже сбрасываем флаг
    if not hakiDoneForChar then
        hakiDoneForChar = true
        lastHaki = 0
    end

    local now = os.clock()
    if now - lastHaki < CONFIG.HakiCooldown then return end

    local hasBuso = char:FindFirstChild("HasBuso")
        or char:FindFirstChild("Buso")
        or char:GetAttribute("HasBuso")

    if not hasBuso then
        pcall(function()
            CommF_:InvokeServer("Buso")
        end)
        lastHaki = now
    else
        lastHaki = now
    end
end

-- ================== СТАТЫ ==================
local function tryStats()
    if not CONFIG.AutoStats then return end
    local now = os.clock()
    if now - lastStats < CONFIG.StatsCooldown then return end
    lastStats = now

    local d = getData()
    if not d then return end
    local pts = d:FindFirstChild("Points")
    if pts and pts.Value > 0 then
        pcall(function()
            CommF_:InvokeServer("AddPoint", "Melee", pts.Value)
        end)
    end
end

-- ================== АТАКА ==================
local function tryAttack()
    local now = os.clock()
    if now - lastAttack < CONFIG.AttackDelay then return end
    lastAttack = now

    local char = getChar()
    if not char then return end

    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end

-- ================== ПОИСК ВРАГОВ ==================
local function getEnemyLevel(enemy)
    local lv = enemy:FindFirstChild("Level")
    if lv and lv:IsA("ValueBase") then return lv.Value end
    local attr = enemy:GetAttribute("Level")
    if typeof(attr) == "number" then return attr end
    return nil
end

local function findSuitableEnemy()
    local hrp = getHRP()
    if not hrp then return nil, math.huge end

    local myLv = getLevel()
    local best, bestDist = nil, math.huge

    for _, enemy in ipairs(Enemies:GetChildren()) do
        local ehrp = enemy:FindFirstChild("HumanoidRootPart")
        local ehum = enemy:FindFirstChildOfClass("Humanoid")
        if ehrp and ehum and ehum.Health > 0 then
            local elv = getEnemyLevel(enemy)
            local ok = true

            -- фильтр по уровню
            if elv and elv > myLv + 15 then ok = false end
            -- фильтр боссов / слишком жирных
            if ehum.MaxHealth > 1200 and myLv < 110 then ok = false end

            if ok then
                local dist = (ehrp.Position - hrp.Position).Magnitude
                if dist <= CONFIG.SearchRange and dist < bestDist then
                    best, bestDist = enemy, dist
                end
            end
        end
    end
    return best, bestDist
end

-- ================== КВЕСТЫ (First Sea, исправленные имена) ==================
local QUESTS = {
    {lo = 1,  hi = 9,  name = "BanditQuest1",  idx = 1},
    {lo = 10, hi = 14, name = "JungleQuest",   idx = 1},
    {lo = 15, hi = 29, name = "JungleQuest",   idx = 2},
    {lo = 30, hi = 39, name = "MarineQuest",   idx = 1},
    {lo = 40, hi = 44, name = "DesertQuest",   idx = 1},
    {lo = 45, hi = 59, name = "DesertQuest",   idx = 2},
    {lo = 60, hi = 74, name = "SkyQuest",      idx = 1},
    {lo = 75, hi = 89, name = "SkyQuest",      idx = 2},
    {lo = 90, hi = 99, name = "FountainQuest", idx = 1},
}

local function getQuestForLevel(lv)
    for _, q in ipairs(QUESTS) do
        if lv >= q.lo and lv <= q.hi then
            return q
        end
    end
    return nil
end

-- ================== ПОКУПКИ ==================
local STYLES = {
    {buy = "BuyBlackLeg",      cost = 150000},
    {buy = "BuyFishmanKarate", cost = 750000},
    {buy = "BuyElectro",       cost = 500000},
    {buy = "BuySuperhuman",    cost = 3000000},
}

local function tryBuy()
    if not CONFIG.AutoBuy then return end
    local now = os.clock()
    if now - lastBuy < CONFIG.BuyCooldown then return end
    lastBuy = now

    local beli = getBeli()
    for _, s in ipairs(STYLES) do
        if beli >= s.cost then
            pcall(function() CommF_:InvokeServer(s.buy) end)
        end
    end

    if beli >= 1000000 then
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
        local hum = getHum()
        local hrp = getHRP()

        if not hum or hum.Health <= 0 or not hrp then
            setStatus("ожидание персонажа...")
            task.wait(0.5)
            hakiDoneForChar = false
        else
            -- 1. Квест по уровню (с кулдауном)
            local lv = getLevel()
            local q = getQuestForLevel(lv)
            if q and os.clock() - lastQuest > CONFIG.QuestCooldown then
                lastQuest = os.clock()
                pcall(function()
                    CommF_:InvokeServer("StartQuest", q.name, q.idx)
                end)
            end

            -- 2. Поиск подходящего моба
            local enemy, dist = findSuitableEnemy()

            if enemy then
                local ehrp = enemy:FindFirstChild("HumanoidRootPart")
                local ehum = enemy:FindFirstChildOfClass("Humanoid")
                if ehrp and ehum then
                    local hoverPos = ehrp.Position + Vector3.new(0, CONFIG.HoverHeight, 0)
                    local curDist = (ehrp.Position - hrp.Position).Magnitude

                    if curDist > CONFIG.AttackRange then
                        flyStep(hoverPos)
                        setStatus(string.format("Lv %d | лечу к %s (%.0f)", lv, enemy.Name, curDist))
                    else
                        stopFly()
                        -- лёгкое удержание над мобом без Anchored
                        local cur = hrp.CFrame
                        local want = CFrame.new(hoverPos, ehrp.Position)
                        hrp.CFrame = cur:Lerp(want, 0.35)
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        tryAttack()
                        setStatus(string.format("Lv %d | бью %s (%.1f)", lv, enemy.Name, curDist))
                    end
                end
            else
                stopFly()
                setStatus(string.format("Lv %d | подходящих мобов рядом нет", lv))
            end

            tryHaki()
            tryStats()
            tryBuy()
        end

        task.wait(CONFIG.Tick)
    end
end

-- ================== АНТИ-АФК ==================
LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end)

LocalPlayer.CharacterAdded:Connect(function()
    hakiDoneForChar = false
end)

applyAntiLag()
task.spawn(mainLoop)
print("[AutoFarm v4] Запущен. Скорость полёта: " .. CONFIG.FlySpeed)