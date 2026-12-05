-- ═══════════════════════════════════════════════════════════
--  COSMIC INCREMENTAL | Script Original para Delta Executor
--  Auto Supernova (Polvo Estelar) | Auto Upgrade MAESTRO
--  Colonia Minera | Xeno | Civilización | Antimateria | Observatorio
--  + Escáner de Remotes integrado
-- ═══════════════════════════════════════════════════════════

-- ⚠️ CONFIGURACIÓN: deja en "AUTO" para detección automática,
-- o escribe el nombre exacto del remote si ya lo conoces
local Config = {
    CollectRemote   = "AUTO",   -- ej: "CollectOrbs"
    SupernovaRemote = "AUTO",   -- ej: "Supernova", "Prestige"
    -- El Auto Upgrade Maestro no necesita config: detecta TODAS las ramas solo
}

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser       = game:GetService("VirtualUser")
local player            = Players.LocalPlayer

-- Anti-AFK
player.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    task.wait(1)
    VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)

-- ═══════════ BASES DE DATOS DE PALABRAS CLAVE ═══════════
local KW = {
    collect   = {"collect","claim","gather","orb","coin","star","drop","stardust","polvo"},
    supernova = {"supernova","nova","prestige","ascend","rebirth","reset","bigbang","bang"},
    mine      = {"mine","mining","swing","drill","colonia","colony","extract"},
    xeno      = {"xeno","alien","ufo","extraterrestrial"},
    civ       = {"civil","city","population","pobla","culture"},
    antimatter= {"antimatter","antimateria","anti"},
    observatory={"observ","telescop","lens","lente"},
    genericUp = {"upgrade","buy","mejora","improve","shop","store","research","invest"},
    evolve    = {"evolve","evolution","evolucion","mutate","mutation","dna","transform"},
}

-- ═══════════ REMOTE SCANNER ═══════════
local allRemotes = {}
local function scanRemotes()
    print("\n========== REMOTE SCANNER ==========")
    allRemotes = {}
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            table.insert(allRemotes, obj)
            print("  - " .. obj:GetFullName() .. " (" .. obj.ClassName .. ")")
        end
    end
    print("Remotes totales: " .. #allRemotes)
    print("====================================\n")
end

-- ═══════════ RESOLVER / CLASIFICAR REMOTES ═══════════
local function matchAny(name, list)
    for _, kw in ipairs(list) do if name:find(kw) then return true end end
    return false
end

local remotes = { Collect=nil, Supernova=nil, Evolve=nil }
local upgradeRemotes = {} -- TODAS las ramas detectadas (con etiqueta)

local function classify()
    remotes.Collect, remotes.Supernova, remotes.Evolve = nil, nil, nil
    upgradeRemotes = {}
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            local n = obj.Name:lower()
            local tag = nil
            if matchAny(n, KW.mine)       then tag = "⛏️ Colonia Minera"
            elseif matchAny(n, KW.xeno)   then tag = "👽 Xeno"
            elseif matchAny(n, KW.civ)    then tag = "🏙️ Civilización"
            elseif matchAny(n, KW.antimatter) then tag = "☢️ Antimateria"
            elseif matchAny(n, KW.observatory) then tag = "🔭 Observatorio"
            elseif matchAny(n, KW.genericUp)  then tag = "⬆️ Upgrade"
            end
            if tag then
                table.insert(upgradeRemotes, {remote=obj, tag=tag})
            end
            if not remotes.Collect and matchAny(n, KW.collect) then
                remotes.Collect = obj
            end
            if not remotes.Supernova and matchAny(n, KW.supernova) then
                remotes.Supernova = obj
            end
            if not remotes.Evolve and matchAny(n, KW.evolve) then
                remotes.Evolve = obj
            end
        end
    end
end

local function resolveFromConfig(setting, keywords)
    if setting ~= "AUTO" then
        return ReplicatedStorage:FindFirstChild(setting, true)
    end
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction"))
           and matchAny(obj.Name:lower(), keywords) then
            return obj
        end
    end
    return nil
end

task.wait(1)
remotes.Collect   = resolveFromConfig(Config.CollectRemote, KW.collect)
remotes.Supernova = resolveFromConfig(Config.SupernovaRemote, KW.supernova)
classify()
scanRemotes()

local function fire(remote, ...)
    if not remote then return end
    pcall(function()
        if remote:IsA("RemoteFunction") then remote:InvokeServer(...)
        else remote:FireServer(...) end
    end)
end

-- El upgrade maestro prueba varios formatos comunes de argumento
local function fireUpgrade(entry)
    local r = entry.remote
    fire(r)                 -- sin args
    fire(r, "all")          -- comprar todo
    fire(r, 1)              -- comprar 1
    fire(r, true)           -- toggle/max
end

-- ═══════════ ESTADO ═══════════
local toggles = { Collect=false, Supernova=false, Evolve=false, UpgradeAll=false }

-- ═══════════ GUI ═══════════
local gui = Instance.new("ScreenGui")
gui.Name = "CosmicIncremental"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 250, 0, 368)
main.Position = UDim2.new(0.5, -125, 0.25, 0)
main.BackgroundColor3 = Color3.fromRGB(15, 10, 35)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 36)
title.BackgroundColor3 = Color3.fromRGB(90, 40, 180)
title.Text = "🌌 Cosmic Incremental PRO"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = main
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 10)

local function makeToggle(text, y, key)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 34)
    btn.Position = UDim2.new(0, 10, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(40, 30, 70)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Text = text .. ": OFF"
    btn.Parent = main
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(function()
        toggles[key] = not toggles[key]
        btn.Text = text .. (toggles[key] and ": ON" or ": OFF")
        btn.BackgroundColor3 = toggles[key] and Color3.fromRGB(60, 180, 80) or Color3.fromRGB(40, 30, 70)
    end)
end

makeToggle("⭐ Auto Collect", 46,  "Collect")
makeToggle("💥 Auto Supernova (Polvo)", 88, "Supernova")
makeToggle("🧬 Auto Evolución", 130, "Evolve")
makeToggle("🛠️ Auto Upgrade MAESTRO", 172, "UpgradeAll")

local scanBtn = Instance.new("TextButton")
scanBtn.Size = UDim2.new(1, -20, 0, 30)
scanBtn.Position = UDim2.new(0, 10, 0, 214)
scanBtn.BackgroundColor3 = Color3.fromRGB(200, 140, 30)
scanBtn.TextColor3 = Color3.new(1, 1, 1)
scanBtn.Font = Enum.Font.GothamBold
scanBtn.TextSize = 12
scanBtn.Text = "🔍 Escanear Remotes (consola)"
scanBtn.Parent = main
Instance.new("UICorner", scanBtn).CornerRadius = UDim.new(0, 8)
scanBtn.MouseButton1Click:Connect(scanRemotes)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 112)
status.Position = UDim2.new(0, 10, 0, 250)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(180, 180, 220)
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local function refreshStatus()
    local s = "💥 Supernova: " .. (remotes.Supernova and "✅ " .. remotes.Supernova.Name or "❌ no detectado") .. "\n"
    s = s .. "⭐ Collect: " .. (remotes.Collect and "✅ " .. remotes.Collect.Name or "❌ no detectado") .. "\n"
    s = s .. "🧬 Evolución: " .. (remotes.Evolve and "✅ " .. remotes.Evolve.Name or "❌ no detectado") .. "\n"
    s = s .. "🛠️ Ramas de upgrade detectadas (" .. #upgradeRemotes .. "):\n"
    for _, e in ipairs(upgradeRemotes) do
        s = s .. "   " .. e.tag .. " → " .. e.remote.Name .. "\n"
    end
    status.Text = s
end
refreshStatus()

-- ═══════════ LOOPS ═══════════
task.spawn(function() -- Auto Collect
    while true do
        if toggles.Collect then
            fire(remotes.Collect)
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                for _, v in ipairs(workspace:GetDescendants()) do
                    if v:IsA("BasePart") and toggles.Collect then
                        local n = v.Name:lower()
                        if matchAny(n, {"orb","coin","star","drop","dust","polvo"}) then
                            firetouchinterest(hrp, v, 0)
                            firetouchinterest(hrp, v, 1)
                        end
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

task.spawn(function() -- Auto Supernova: farmea polvo estelar y reinicia para multiplicar
    while true do
        if toggles.Supernova then
            fire(remotes.Supernova)
        end
        task.wait(2)
    end
end)

task.spawn(function() -- Auto Evolución
    while true do
        if toggles.Evolve then
            fire(remotes.Evolve)
        end
        task.wait(2)
    end
end)

task.spawn(function() -- Auto Upgrade MAESTRO: mejora TODAS las ramas
    while true do
        if toggles.UpgradeAll then
            for _, e in ipairs(upgradeRemotes) do
                if toggles.UpgradeAll then fireUpgrade(e) end
            end
        end
        task.wait(0.5)
    end
end)

print("🌌 Cosmic Incremental PRO cargado | GUI lista")
