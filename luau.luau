local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer

local hrp = nil

local function waitForHRP()
    while not lp.Character or not lp.Character:FindFirstChild("HumanoidRootPart") do
        task.wait(0.5)
    end
    return lp.Character.HumanoidRootPart
end

hrp = waitForHRP()

local isDungeon = workspace:GetAttribute("IsDungeonInstance") or false

if not isDungeon then
    return
end

local targetIndex = 1
local lastSwap = tick()
local isTransitioning = false

local function getEnemies(hrp)
    local valid = {}
    local folder = workspace:FindFirstChild("Enemies")
    if not folder then return valid end
    for _, e in ipairs(folder:GetChildren()) do
        if not string.find(e.Name:lower(), "blank") then
            local ehrp = e:FindFirstChild("HumanoidRootPart")
            local hum = e:FindFirstChild("Humanoid")
            if ehrp and hum and hum.Health > 0 then
                if (ehrp.Position - hrp.Position).Magnitude <= 800 then
                    table.insert(valid, e)
                end
            end
        end
    end
    return valid
end

local function getFruit()
    local bp = lp.Backpack
    for _, v in ipairs(bp:GetChildren()) do
        if v:GetAttribute("WeaponType") == "Demon Fruit" then return v end
    end
    for _, v in ipairs(lp.Character:GetChildren()) do
        if v:GetAttribute("WeaponType") == "Demon Fruit" then return v end
    end
    return nil
end

local function getExit(hrp)
    local closest, dist = nil, math.huge
    for _, obj in ipairs(workspace.Map:GetDescendants()) do
        if obj.Name == "ExitTeleporter" or obj.Name == "Exit" or string.find(obj.Name:lower(), "exit") then
            local root = obj:FindFirstChild("Root") or obj:FindFirstChild("Pad") or obj
            if root and root:IsA("BasePart") then
                local d = (root.Position - hrp.Position).Magnitude
                if d < dist and d < 1200 then
                    dist = d
                    closest = root
                end
            end
        end
    end
    return closest
end

task.spawn(function()
    while true do
        if lp:GetAttribute("KenActive") == false then
            pcall(function()
                ReplicatedStorage.Remotes.CommE:FireServer("Ken", true)
            end)
        end
        task.wait(1)
    end
end)

task.spawn(function()
    while true do
        local char = lp.Character
        if char and not char:FindFirstChild("HasBuso") then
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
            end)
        end
        task.wait(1)
    end
end)

task.spawn(function()
    while true do
        pcall(function()
            local fruit = getFruit()
            if fruit then
                local rem = fruit:FindFirstChild("LeftClickRemote")
                if rem then
                    rem:FireServer(Vector3.new(0, -1, 0), 1, true)
                end
            end
        end)
        task.wait(0.01)
    end
end)

spawn(function()
    while true do
        task.wait()
        hrp = waitForHRP()
        if isTransitioning then task.wait(0.01) continue end

        local enemies = getEnemies(hrp)

        if #enemies == 0 then
            isTransitioning = true
            local exit = getExit(hrp)
            if exit then
                firetouchinterest(exit, hrp, 0)
                task.wait(0.08)
                firetouchinterest(exit, hrp, 1)
            end
            task.wait(0.01)
            isTransitioning = false
        else
            if tick() - lastSwap >= 0.2 then
                targetIndex = (targetIndex % #enemies) + 1
                lastSwap = tick()
            end

            local tar = enemies[targetIndex]
            if tar and tar:FindFirstChild("HumanoidRootPart") then
                hrp.CFrame = CFrame.new(tar.HumanoidRootPart.Position + Vector3.new(0, 15, 0))
            end
        end
    end
end)
