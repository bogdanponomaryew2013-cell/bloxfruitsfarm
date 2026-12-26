-- ============================================================
-- BLOX FRUITS AUTO PROGRESSION (based on Kaitun Hub open-source)
-- Auto Farm + Anti-Lag + Auto Buy + Anti-Cheat Hook + Anti-AFK
-- ============================================================

getgenv().Configs = {
    Team = "Pirates",
    FixLag = true,
    FPS = 60,
    WhiteScreen = false,
    AutoFarm = true,
    AutoHaki = true,
    AutoStats = true,
    AutoBuy = true,
    AutoSea = true,
}
local Config = getgenv().Configs

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local VirtualInputManager = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local CommF_ = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
local CommE = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommE")

local LogCache = {}
local function LogChange(key, message)
    if LogCache[key] ~= message then
        LogCache[key] = message
        print(message)
    end
end

print("waiting for game...")
repeat task.wait() until game:IsLoaded() and LocalPlayer
print("game loaded")

-- ================== UI ==================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AutoFarmUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", ScreenGui)
frame.Size = UDim2.new(0, 520, 0, 110)
frame.Position = UDim2.new(0.5, -260, 0, 60)
frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
frame.BackgroundTransparency = 0.05
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local gradient = Instance.new("UIGradient", frame)
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(172, 224, 112)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(80, 199, 164)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(72, 133, 245))
})
gradient.Rotation = 0

local edge = Instance.new("UIStroke", frame)
edge.Color = Color3.fromRGB(196, 196, 196)
edge.Thickness = 3
edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local layout = Instance.new("UIListLayout", frame)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -20, 0, 32)
title.BackgroundTransparency = 1
title.Text = "autofarm | initializing"
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.LayoutOrder = 1

local timeLabel = Instance.new("TextLabel", frame)
timeLabel.Size = UDim2.new(1, -20, 0, 24)
timeLabel.BackgroundTransparency = 1
timeLabel.Text = "00:00:00"
timeLabel.Font = Enum.Font.GothamSemibold
timeLabel.TextSize = 16
timeLabel.TextColor3 = Color3.fromRGB(226, 246, 255)
timeLabel.LayoutOrder = 3

local function SetStatus(text)
    local status = string.lower(tostring(text))
    if title.Text ~= status then
        title.Text = status
    end
end

task.spawn(function()
    while task.wait(1) do
        local t = os.date("*t")
        timeLabel.Text = string.format("%02d:%02d:%02d  |  %s, %s %d, %d",
            t.hour, t.min, t.sec, os.date("%A"), os.date("%B"), t.day, t.year)
    end
end)

-- ================== АНТИЧИТ ХУК ==================
pcall(function()
    if getrawmetatable and setreadonly and newcclosure then
        local grm = getrawmetatable(game)
        setreadonly(grm, false)
        local old = grm.__namecall
        grm.__namecall = newcclosure(function(self, ...)
            local args = {...}
            local name = tostring(args[1])
            for _, remote in ipairs({"TeleportDetect", "CHECKER_1", "CHECKER", "GUI_CHECK", "OneMoreTime",
                "checkingSPEED", "BANREMOTE", "PERMAIDBAN", "KICKREMOTE", "BR_KICKPC", "BR_KICKMOBILE"}) do
                if name == remote then
                    return
                end
            end
            return old(self, ...)
        end)
    end
end)
print("anti anticheat initialized")

-- ================== АНТИЛАГ ==================
if Config.FixLag then
    pcall(function()
        for _, v in pairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") then v.Enabled = false end
        end
        local function optimize(obj)
            if obj:IsA("BasePart") then
                obj.Material = Enum.Material.Plastic
                obj.Reflectance = 0
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                obj:Destroy()
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
                obj.Enabled = false
            elseif obj:IsA("Explosion") then
                obj.BlastPressure = 0
                obj.BlastRadius = 0
            end
        end
        for _, v in pairs(game:GetDescendants()) do
            optimize(v)
        end
        game.DescendantAdded:Connect(optimize)
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 0
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        if workspace:FindFirstChild("Map") then
            for _, v in workspace.Map:GetDescendants() do
                if v:IsA("BasePart") and v.Transparency ~= 1 then
                    v.Transparency = 1
                end
            end
        end
    end)
    print("lag fix applied")
end

if Config.WhiteScreen then
    pcall(function()
        RunService:Set3dRenderingEnabled(false)
    end)
    print("white screen applied")
end

if Config.FPS and setfpscap then
    pcall(setfpscap, Config.FPS)
    print("fps cap set to " .. tostring(Config.FPS))
end

-- ================== КОМАНДА / ПЕРСОНАЖ ==================
if not LocalPlayer.Team then
    repeat task.wait()
        pcall(function() CommF_:InvokeServer("SetTeam", Config.Team) end)
    until LocalPlayer.Team
end

repeat task.wait(0.1)
until LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
LocalPlayer.CharacterAdded:Connect(function(v)
    Character = v
    task.wait(0.5)
end)

pcall(function()
    require(ReplicatedStorage.Util.CameraShaker):Stop()
end)

-- fixvelo + no collide (как в Kaitun)
task.spawn(function()
    while true do
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp and not hrp:FindFirstChild("fixvelo") then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "fixvelo"
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(0, 0, 0)
            bv.P = 1000
            bv.Parent = hrp
        end
        task.wait(0.5)
    end
end)

RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    if char then
        for _, child in char:GetDescendants() do
            if child:IsA("BasePart") and child.CanCollide then
                child.CanCollide = false
            end
        end
    end
end)

-- ================== МИР / МОРЯ ==================
local World = {}
local function getSea()
    local ok, realm = pcall(function()
        return require(ReplicatedStorage.Util.Realm).getCurrentSeaAsync()
    end)
    if ok and realm then return realm end
    return nil
end
World.Sea1 = function() return getSea() == "Sea1" end
World.Sea2 = function() return getSea() == "Sea2" end
World.Sea3 = function() return getSea() == "Sea3" end

-- ================== TWEEN / ПЕРЕМЕЩЕНИЕ ==================
local tw, conn
local LastTravel = 0

local function StopTween()
    if tw then
        pcall(function() tw:Cancel() end)
        tw = nil
    end
    if conn then
        conn:Disconnect()
        conn = nil
    end
end

local function RunTween(v, high)
    while not Character or not Character.PrimaryPart or not Character:FindFirstChild("Humanoid") do
        task.wait()
    end
    local rootPart = Character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    if typeof(v) == "CFrame" then v = v.Position end
    Character.Humanoid.Sit = false
    local targetCFrame = typeof(v) == "Vector3" and CFrame.new(v) or v
    local pos = targetCFrame.Position + Vector3.new(0, high or 0, 0)
    local rot = rootPart.CFrame - rootPart.Position
    local finalCFrame = CFrame.new(pos) * rot
    local distance = (rootPart.Position - finalCFrame.Position).Magnitude
    local speed
    if distance < 250 then
        speed = 285
    elseif distance < 500 then
        speed = 260
    elseif distance < 1000 then
        speed = 240
    else
        speed = 200
    end
    local travelTime = distance / speed
    tw = TweenService:Create(rootPart, TweenInfo.new(travelTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { CFrame = finalCFrame })
    tw:Play()
    return tw
end

local function SmartTween(t)
    if World.Sea3() then
        -- упрощённо: для 3 моря можно добавить entrances, но для старта оставим прямой твин
    elseif World.Sea2() then
    elseif World.Sea1() then
    end
    return
end

local function Tween(v, speed, high)
    while not Character or not Character.PrimaryPart or not Character:FindFirstChild("Humanoid") do
        task.wait()
    end
    SmartTween(v)
    return RunTween(v, high)
end

local function WaitForAliveCharacter()
    while true do
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if character and humanoid and humanoid.Health > 0 and root then
            return character, humanoid, root
        end
        task.wait(0.1)
    end
end

local function TweenWithRespawnRetry(target, speed, high)
    while true do
        local startCharacter, humanoid, root = WaitForAliveCharacter()
        local died = false
        local activeTween = nil
        local diedConnection = humanoid.Died:Connect(function()
            died = true
            if activeTween then pcall(function() activeTween:Cancel() end) end
        end)
        local ok, tweenOrError = pcall(function()
            return Tween(target, speed, high)
        end)
        if ok and tweenOrError then
            activeTween = tweenOrError
            local finished = false
            local completedConnection = activeTween.Completed:Connect(function()
                finished = true
            end)
            while not finished do task.wait(0.05) end
            completedConnection:Disconnect()
            diedConnection:Disconnect()
            local currentCharacter = LocalPlayer.Character
            local stillSame = currentCharacter == startCharacter and humanoid.Parent ~= nil and humanoid.Health > 0 and not died
            if not stillSame then
                task.wait(0.1)
            else
                return true
            end
        else
            diedConnection:Disconnect()
            task.wait(0.1)
        end
    end
end

-- ================== ЭКИПИРОВКА / УТИЛИТЫ ==================
local function EquipTool(v)
    if Character and LocalPlayer.Backpack:FindFirstChild(v) then
        Character.Humanoid:EquipTool(LocalPlayer.Backpack:FindFirstChild(v))
    end
end

local function EquipWeapon(type)
    if not type then type = "Melee" end
    for _, v in LocalPlayer.Backpack:GetChildren() do
        if v.ToolTip == type then
            if not Character:FindFirstChild("HasBuso") then
                pcall(function() CommF_:InvokeServer("Buso") end)
            end
            Character.Humanoid:EquipTool(v)
            return
        end
    end
end

local function HasItem(name)
    if not Character then return end
    return Character:FindFirstChild(name) or LocalPlayer.Backpack:FindFirstChild(name)
end

local function CheckMonster(name)
    local inEnemies = workspace:FindFirstChild("Enemies") and workspace.Enemies:FindFirstChild(name)
    local inRep = ReplicatedStorage:FindFirstChild(name)
    return inEnemies or inRep
end

-- ================== АТАКА / НАВЫКИ ==================
local r, id
for _, v in {ReplicatedStorage.Util, ReplicatedStorage.Common, ReplicatedStorage.Remotes, ReplicatedStorage.Assets, ReplicatedStorage.FX} do
    if v then
        for _, n in v:GetChildren() do
            if n:IsA("RemoteEvent") and n:GetAttribute("Id") then
                r, id = n, n:GetAttribute("Id")
            end
        end
        v.ChildAdded:Connect(function(n)
            if n:IsA("RemoteEvent") and n:GetAttribute("Id") then
                r, id = n, n:GetAttribute("Id")
            end
        end)
    end
end

local function Attack()
    local char = Character
    if not char then return end
    local parts = {}
    for _, v in workspace.Enemies:GetChildren() do
        local hrp = v:FindFirstChild("HumanoidRootPart")
        local hum = v:FindFirstChild("Humanoid")
        if v ~= char and hrp and hum and hum.Health > 0 and LocalPlayer:DistanceFromCharacter(hrp.Position) <= 35 then
            for _, _v in v:GetChildren() do
                if _v:IsA("BasePart") and LocalPlayer:DistanceFromCharacter(hrp.Position) <= 35 then
                    parts[#parts + 1] = { v, _v }
                end
            end
        end
    end
    if #parts == 0 then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if #parts > 0 and tool and (tool.ToolTip == "Melee" or tool.ToolTip == "Sword") then
        pcall(function()
            ReplicatedStorage.Modules.Net["RE/RegisterAttack"]:FireServer()
            local head = parts[1][1]:FindFirstChild("Head")
            ReplicatedStorage.Modules.Net["RE/RegisterHit"]:FireServer(head, parts, {}, tostring(LocalPlayer.UserId):sub(2, 4) .. tostring(coroutine.running()):sub(11, 15))
            if r and id then
                cloneref(r):FireServer(
                    string.gsub("RE/RegisterHit", ".", function(c)
                        return string.char(bit32.bxor(string.byte(c), math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1))
                    end),
                    bit32.bxor(id + 909090, ReplicatedStorage.Modules.Net.seed:InvokeServer() * 2),
                    head,
                    parts
                )
            end
        end)
    end
end

local function WaitUntilNoBusy()
    pcall(function()
        task.wait(0.1)
        if Character and Character:FindFirstChild("Busy") and Character.Busy.Value then
            repeat task.wait(0.1) until not Character.Busy.Value
        end
    end)
end

local function AutoSkill()
    for _, v in LocalPlayer.Backpack:GetChildren() do
        if v.ToolTip == "Melee" or v.ToolTip == "Sword" or v.ToolTip == "Blox Fruit" or v.ToolTip == "Gun" then
            Character.Humanoid:EquipTool(v)
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Z, false, game)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Z, false, game)
            WaitUntilNoBusy()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.X, false, game)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.X, false, game)
            WaitUntilNoBusy()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.C, false, game)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.C, false, game)
            break
        end
    end
end

local function BringMob(v, s)
    if not Character or not Character.PrimaryPart then return end
    local targets = {}
    for _, x in workspace.Enemies:GetChildren() do
        local h = x:FindFirstChildOfClass("Humanoid")
        if x.PrimaryPart and h and h.Health > 0 and (not v or x.Name == v) and LocalPlayer:DistanceFromCharacter(x.PrimaryPart.Position) <= 180 then
            targets[#targets + 1] = x
            if #targets == 3 then break end
        end
    end
    if #targets == 0 then return end
    local t = targets[1].PrimaryPart.CFrame
    for _, x in targets do
        pcall(function()
            if isnetworkowner and isnetworkowner(x.PrimaryPart) then
                x.PrimaryPart.CFrame = t
            end
        end)
    end
end

-- ================== КВЕСТЫ ==================
local QuestController = {
    CurrentQuest = "",
    CurrentQuestName = "",
    CachedQuestData = {},
    QuestConnection = nil,
}
pcall(function()
    QuestController.CachedQuestData = require(ReplicatedStorage.Quests)
end)

local function GetQuestData()
    return QuestController.CurrentQuest ~= ""
end

pcall(function()
    QuestController.QuestConnection = ReplicatedStorage.Remotes.QuestUpdate.OnClientEvent:Connect(function(a2, a3)
        if a2 and typeof(a2) == "table" then
            for i, _ in a2.Progress do
                QuestController.CurrentQuest = i
                break
            end
            QuestController.CurrentQuestName = a2.InternalQuestName or ""
        else
            QuestController.CurrentQuest = ""
            QuestController.CurrentQuestName = ""
        end
    end)
end)

local function GetQuestPosition()
    local nearestPos, shortestdist = nil, math.huge
    local ok, guide = pcall(function() return require(ReplicatedStorage.GuideModule) end)
    if not ok or not guide then return nil end
    local npcList = guide.Data and guide.Data.NPCList
    if not npcList then return nil end
    local q = GetQuest and GetQuest() or nil
    if not q or not q.NameQuest then return nil end
    for _, v in ipairs(npcList) do
        if typeof(v) == "table" and v.Position then
            for _, x in v do
                if x == q.NameQuest then
                    local distance = LocalPlayer:DistanceFromCharacter(v.Position)
                    if distance < shortestdist then
                        shortestdist = distance
                        nearestPos = v.Position
                    end
                end
            end
        end
    end
    return nearestPos
end

local function GetBestQuest()
    local bestLevelReq = -1
    local bestRnq, bestTaskName, bestRidq = nil, nil, nil
    for rnq, v in QuestController.CachedQuestData do
        if table.find({"BartiloQuest", "Trainees", "MarineQuest", "CitizenQuest"}, tostring(rnq)) then
            continue
        end
        for ridq, ct in v do
            if ct.LevelReq < 0 or LocalPlayer.Data.Level.Value < ct.LevelReq then continue end
            for O, taskValue in ct.Task do
                if taskValue > 1 and ct.LevelReq > bestLevelReq then
                    bestLevelReq = ct.LevelReq
                    bestRnq = rnq
                    bestTaskName = tostring(O)
                    bestRidq = ridq
                end
            end
        end
    end
    if not bestRnq then return end
    return bestLevelReq, bestRnq, bestTaskName, bestRidq
end

function GetQuest()
    local Level = LocalPlayer.Data.Level.Value
    local msn, nq, idq
    local min = 0
    if Level >= 275 and Level < 300 then
        nq, msn, idq = "ColosseumQuest", "Togga Warrior", 1
    elseif Level >= 1450 and World.Sea2() then
        nq, msn, idq = "ForgottenQuest", "Water Fighter", 2
    elseif Level >= 700 and World.Sea1() then
        nq, msn, idq = "FountainQuest", "Galley Captain", 2
    else
        min, nq, msn, idq = GetBestQuest()
    end
    local q = {}
    if Level >= 10 and not GetQuestData() then
        local lastQuest
        local ok, guide = pcall(function() return require(ReplicatedStorage.GuideModule) end)
        if ok and guide and guide.Data and guide.Data.QuestData and guide.Data.QuestData.Task then
            for i, _ in guide.Data.QuestData.Task do lastQuest = i break end
        end
        if lastQuest == msn then
            for rnq, v in QuestController.CachedQuestData do
                for _, N in v do
                    for x, _ in N.Task do
                        if tostring(x) == msn then
                            for iq, v2 in v do
                                for n, ct in v2.Task do
                                    if n ~= msn and ct > 1 then
                                        q.NameMonster = v2.LevelReq <= Level and tostring(n) or msn
                                        q.NameQuest = v2.LevelReq <= Level and rnq or nq
                                        q.ID = v2.LevelReq <= Level and iq or idq
                                        return q
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    q.NameMonster = msn
    q.NameQuest = nq
    q.ID = idq
    return q
end

local lastTakeQuest = 0
local function TakeQuest()
    if (tick() - lastTakeQuest) < 0.75 then return end
    local q = GetQuest()
    if q and q.NameQuest and q.ID and (not GetQuestData() or QuestController.CurrentQuestName ~= q.NameQuest) then
        local questPos = GetQuestPosition()
        if not questPos then
            task.wait(0.5)
            lastTakeQuest = tick()
            return
        end
        if questPos and TweenWithRespawnRetry(questPos, 350) then
            task.wait(0.25)
            if LocalPlayer:DistanceFromCharacter(questPos) <= 15 then
                SetStatus("quest | starting " .. string.lower(tostring(q.NameQuest)))
                pcall(function()
                    CommF_:InvokeServer("StartQuest", q.NameQuest, q.ID)
                end)
            end
        end
    end
    lastTakeQuest = tick()
end

-- ================== УРОВНЕВАЯ ЛОГИКА (Kaitun) ==================
local function CheckDataLevel()
    local lv = LocalPlayer.Data.Level.Value
    if lv < 10 then return 1
    elseif lv < 70 then return 2
    elseif lv < 120 then return 3
    else return 4 end
end

local function GetMonsterName()
    local _v = {}
    for _, v in workspace.Enemies:GetChildren() do
        if not table.find(_v, v.Name) and v:IsA("Model") and v.Name ~= "PirateBasic"
            and not v.Name:find("Brigade") and not v.Name:find("FishBoat")
            and v:FindFirstChildOfClass("Humanoid") and v.Humanoid.Health > 0
            and v:FindFirstChild("HumanoidRootPart") then
            table.insert(_v, v.Name)
        end
    end
    for _, v in _v do
        local name = v:gsub(" %pLv%. ?%d+%p", "")
        if QuestController.CurrentQuest == name then
            return name
        end
    end
    return false
end

local function KillMonster(_v)
    SetStatus("combat | target " .. string.lower(tostring(_v)))
    while not (Character and Character:FindFirstChildOfClass("Humanoid")) do task.wait() end
    if Character.Humanoid.Health > 0 then
        for _, v2 in {workspace.Enemies, ReplicatedStorage} do
            for _, v in v2:GetChildren() do
                if v.Name:find(_v) and v.PrimaryPart and v:FindFirstChildOfClass("Humanoid") then
                    repeat
                        task.wait()
                        if not v or not v.PrimaryPart or not v:FindFirstChildOfClass("Humanoid") or v.Humanoid.Health <= 0 then break end
                        Tween(v.PrimaryPart.Position + Vector3.new(0, 25, 7), 350)
                        if LocalPlayer:DistanceFromCharacter(v.PrimaryPart.CFrame.Position) <= 200 then
                            Tween(v.PrimaryPart.Position + Vector3.new(0, 25, 7), math.huge)
                            if LocalPlayer:DistanceFromCharacter(v.PrimaryPart.CFrame.Position) <= 50 then
                                EquipWeapon()
                                Attack()
                            end
                        end
                    until not v or not v.PrimaryPart or not v:FindFirstChildOfClass("Humanoid")
                        or v.Humanoid.Health <= 0 or Character.Humanoid.Health <= 0
                        or not Character:FindFirstChild("Humanoid")
                    break
                end
            end
        end
    end
end

local function FarmLevelLogic()
    local levelData = CheckDataLevel()
    if levelData == 2 then
        SetStatus("farm | targeting shanda | lv " .. tostring(LocalPlayer.Data.Level.Value))
        local foundMob = false
        for _, v in {workspace.Enemies, ReplicatedStorage} do
            for _, v2 in v:GetChildren() do
                if v2:IsA("Model") then
                    local hrp = v2:FindFirstChild("HumanoidRootPart") or v2.PrimaryPart
                    if v2.Name == "Shanda" and hrp and v2:FindFirstChildOfClass("Humanoid") and v2:FindFirstChildOfClass("Humanoid").Health > 0 then
                        foundMob = true
                        repeat
                            task.wait()
                            local t = Tween(hrp.Position + Vector3.new(0, 20, 5), 350)
                            if LocalPlayer:DistanceFromCharacter(hrp.Position) <= 160 then
                                if t then t:Cancel() end
                                Tween(hrp.Position + Vector3.new(0, 20, 5), math.huge)
                                if LocalPlayer:DistanceFromCharacter(hrp.Position) <= 40 then
                                    BringMob(v2.Name)
                                    EquipWeapon()
                                    Attack()
                                end
                            end
                        until not v2 or not v2:FindFirstChildOfClass("Humanoid") or v2.Humanoid.Health == 0
                        pcall(function() v2:Destroy() end)
                        if not CheckMonster("Shanda") then break end
                    end
                end
            end
            if foundMob then break end
        end
        if not foundMob then
            local folder = ReplicatedStorage:FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
            local n = folder and folder:FindFirstChild("Shanda")
            if n then
                Tween(n:GetPivot().Position + Vector3.new(0, 25, 0), 350).Completed:Wait()
            end
        end
    elseif levelData == 3 then
        SetStatus("farm | targeting god's guard | lv " .. tostring(LocalPlayer.Data.Level.Value))
        local foundMob = false
        for _, v in {workspace.Enemies, ReplicatedStorage} do
            for _, v2 in v:GetChildren() do
                if v2:IsA("Model") then
                    local hrp = v2:FindFirstChild("HumanoidRootPart") or v2.PrimaryPart
                    if v2.Name == "God's Guard" and hrp and v2:FindFirstChildOfClass("Humanoid") and v2:FindFirstChildOfClass("Humanoid").Health > 0 then
                        foundMob = true
                        repeat
                            task.wait()
                            local t = Tween(hrp.Position + Vector3.new(0, 25, 5), 350)
                            if LocalPlayer:DistanceFromCharacter(hrp.Position) <= 160 then
                                if t then t:Cancel() end
                                Tween(hrp.Position + Vector3.new(0, 25, 5), math.huge)
                                if LocalPlayer:DistanceFromCharacter(hrp.Position) <= 40 then
                                    BringMob(v2.Name)
                                    EquipWeapon()
                                    Attack()
                                end
                            end
                        until not v2 or not v2.Parent or not v2:FindFirstChildOfClass("Humanoid")
                            or v2:FindFirstChildOfClass("Humanoid").Health <= 0
                            or not v2.Name:find("God's Guard")
                        pcall(function() v2:Destroy() end)
                        if not CheckMonster("God's Guard") then break end
                    end
                end
            end
            if foundMob then break end
        end
        if not foundMob then
            local folder = ReplicatedStorage:FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
            local n = folder and folder:FindFirstChild("God's Guard")
            if n then
                Tween(n:GetPivot().Position + Vector3.new(0, 25, 0), 350).Completed:Wait()
            end
        end
    else
        if GetMonsterName() then
            SetStatus("farm | targeting quest mob | lv " .. tostring(LocalPlayer.Data.Level.Value))
            for _, v2 in {workspace.Enemies, ReplicatedStorage} do
                for _, v in v2:GetChildren() do
                    if v.Name == GetMonsterName() and v.PrimaryPart and v:FindFirstChildOfClass("Humanoid") and v:FindFirstChildOfClass("Humanoid").Health > 0 then
                        local startKillThisNPC = tick()
                        repeat
                            task.wait()
                            TakeQuest()
                            local t = Tween(v:GetPivot().Position + Vector3.new(0, 20, 5), 350)
                            if LocalPlayer:DistanceFromCharacter(v:GetPivot().Position) <= 160 then
                                if t then t:Cancel() end
                                Tween(v:GetPivot().Position + Vector3.new(0, 20, 5), math.huge)
                                if LocalPlayer:DistanceFromCharacter(v:GetPivot().Position) <= 40 then
                                    BringMob(v.Name)
                                    EquipWeapon()
                                    Attack()
                                end
                            end
                        until not v or not v.PrimaryPart or not v:FindFirstChildOfClass("Humanoid")
                            or v:FindFirstChildOfClass("Humanoid").Health <= 0
                            or v.Name ~= GetMonsterName()
                            or (tick() - startKillThisNPC) >= 90
                        pcall(function() v:Destroy() end)
                        if not CheckMonster(GetMonsterName()) then break end
                    end
                end
            end
        else
            SetStatus("farm | waiting for quest mob | lv " .. tostring(LocalPlayer.Data.Level.Value))
            TakeQuest()
            local folder = ReplicatedStorage:FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
            local spawns = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("EnemySpawns")
            for _, v in {folder, spawns} do
                if v then
                    for _, v2 in v:GetChildren() do
                        if not v2.Name:find("Boss") and QuestController.CurrentQuest == v2.Name then
                            repeat task.wait()
                                Tween(v2:GetPivot().Position + Vector3.new(0, 25, 0), 350)
                            until GetMonsterName()
                            break
                        end
                    end
                end
            end
            task.wait(0.25)
        end
    end
end

-- ================== АВТОПОКУПКА ==================
local function getBeli()
    return LocalPlayer.Data and LocalPlayer.Data.Beli and LocalPlayer.Data.Beli.Value or 0
end

local function tryHaki()
    if not Config.AutoHaki then return end
    if Character and not Character:FindFirstChild("HasBuso") then
        pcall(function() CommF_:InvokeServer("Buso") end)
    end
end

local function tryStats()
    if not Config.AutoStats then return end
    local pts = LocalPlayer.Data and LocalPlayer.Data.Points and LocalPlayer.Data.Points.Value or 0
    if pts > 0 then
        pcall(function() CommF_:InvokeServer("AddPoint", "Melee", pts) end)
    end
end

local lastBuy = 0
local STYLES = {
    {name = "Black Leg", buy = "BuyBlackLeg", pos = Vector3.new(-985, 14, 3988), cost = 1500000},
    {name = "Electro", buy = "BuyElectro", pos = Vector3.new(-5384, 14, -2149), cost = 500000},
    {name = "Fishman Karate", buy = "BuyFishmanKarate", pos = Vector3.new(61585, 19, 987), cost = 750000},
    {name = "Superhuman", buy = "BuySuperhuman", pos = Vector3.new(1379, 247, -5190), cost = 3000000},
}

local function tryBuyStyles()
    if not Config.AutoBuy then return end
    if tick() - lastBuy < 10 then return end
    lastBuy = tick()
    local beli = getBeli()
    for _, s in ipairs(STYLES) do
        if not HasItem(s.name) and beli >= s.cost then
            pcall(function()
                TweenWithRespawnRetry(s.pos, 300)
                task.wait(0.5)
                CommF_:InvokeServer(s.buy)
            end)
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

-- ================== АНТИ-АФК ==================
task.spawn(function()
    while true do
        pcall(function()
            if VirtualUser then
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end
        end)
        task.wait(25)
    end
end)
task.spawn(function()
    while true do
        pcall(function()
            local char = LocalPlayer.Character
            if char and char.PrimaryPart and char:FindFirstChildOfClass("Humanoid") and char.Humanoid.Health > 0 then
                CommE:FireServer("Dodge", nil, 30, true, workspace:GetServerTimeNow())
            end
        end)
        task.wait(2.5)
    end
end)

-- ================== ОСНОВНОЙ ЦИКЛ ==================
task.spawn(function()
    while true do
        task.wait(0.1)
        if not Config.AutoFarm then continue end
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChildOfClass("Humanoid") or char.Humanoid.Health <= 0 then
            task.wait(0.5)
            continue
        end
        Character = char
        local level = LocalPlayer.Data and LocalPlayer.Data.Level and LocalPlayer.Data.Level.Value or 1
        if Config.AutoSea and World.Sea1() and level >= 700 then
            pcall(function() CommF_:InvokeServer("TravelDressrosa") end)
        end
        pcall(FarmLevelLogic)
        tryHaki()
        tryStats()
        tryBuyStyles()
    end
end)

print("[AutoFarm] Запущен на базе Kaitun-логики. Удачи!")