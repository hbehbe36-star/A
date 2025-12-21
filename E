local Fluent = loadstring(game:HttpGet("https://github.com/ActualMasterOogway/Fluent-Renewed/releases/latest/download/Fluent.luau"))()

local HttpService = game:GetService("HttpService")
local player = game.Players.LocalPlayer

local saveFile = "NuluxSettings.json"

local defaultSettings = {
    reachOn = false, xenoReachOn = false, visOn = false,
    reachX = 30, reachY = 30, reachZ = 30,
    offsetX = 0, offsetY = 0, offsetZ = 0,
    predOn = false, lineThick = 1.5, advPred = false,
    infStamOn = false, alwaysSprintOn = false, antiRagdollOn = false,
    autoCatchOn = false, autoGKReactOn = false, noGKCooldownOn = false,
    diveDist = 120,
    powershotOn = false, infShotChargeOn = false,
    autoTopBinsOn = false, bringBallOn = false, autoGoalFixed = false,
    theme = {Accent = {170,0,255}, Background = {25,0,50}, Text = {240,240,255}}
}

local settings = defaultSettings

pcall(function()
    if isfile and isfile(saveFile) then
        settings = HttpService:JSONDecode(readfile(saveFile))
    end
end)

local function saveSettings()
    pcall(function()
        if writefile then writefile(saveFile, HttpService:JSONEncode(settings)) end
    end)
end

local isXeno = identifyexecutor and identifyexecutor():find("Xeno") or false

local Window = Fluent:CreateWindow({
    Title = "Nulux Hub 2025 Ultra",
    SubTitle = "RF24/RFL Dominance",
    TabWidth = 200,
    Size = UDim2.fromOffset(640, 520),
    Theme = "Dark",
    Acrylic = true,
    MinimizeKey = Enum.KeyCode.RightControl
})

local function applyTheme()
    Fluent:SetTheme({
        Accent = Color3.fromRGB(unpack(settings.theme.Accent)),
        Background = Color3.fromRGB(unpack(settings.theme.Background)),
        Text = Color3.fromRGB(unpack(settings.theme.Text))
    })
end
applyTheme()

local Tabs = {
    Main = Window:AddTab({ Title = "Main", Icon = "zap" }),
    XenoReach = Window:AddTab({ Title = "Xeno Reach", Icon = "target" }),
    Visuals = Window:AddTab({ Title = "Visuals", Icon = "eye" }),
    LocalPlayer = Window:AddTab({ Title = "Local Player", Icon = "user" }),
    GK = Window:AddTab({ Title = "GK Configs", Icon = "shield" }),
    Ball = Window:AddTab({ Title = "Ball Mods", Icon = "orbit" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
}

local reachOn, xenoReachOn, visOn = settings.reachOn, settings.xenoReachOn, settings.visOn
local reachX, reachY, reachZ = settings.reachX, settings.reachY, settings.reachZ
local offsetX, offsetY, offsetZ = settings.offsetX, settings.offsetY, settings.offsetZ
local predOn, lineThick, advPred = settings.predOn, settings.lineThick, settings.advPred
local infStamOn = settings.infStamOn
local autoCatchOn, autoGKReactOn, noGKCooldownOn = settings.autoCatchOn, settings.autoGKReactOn, settings.noGKCooldownOn
local antiRagdollOn = settings.antiRagdollOn
local powershotOn, infShotChargeOn = settings.powershotOn, settings.infShotChargeOn
local autoTopBinsOn, bringBallOn, autoGoalFixed = settings.autoTopBinsOn, settings.bringBallOn, settings.autoGoalFixed
local alwaysSprintOn = settings.alwaysSprintOn
local diveDist = settings.diveDist
local lastKick, kickPlaying = 0, false

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local char = player.Character or player.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")
local hrp = char:WaitForChild("HumanoidRootPart")

player.CharacterAdded:Connect(function(c) char = c hum = c:WaitForChild("Humanoid") hrp = c:WaitForChild("HumanoidRootPart") end)

hum.AnimationPlayed:Connect(function(anim)
    if anim.Animation.AnimationId:find("kick") or anim.Animation.AnimationId:find("shot") then
        kickPlaying = true anim.Stopped:Connect(function() kickPlaying = false end)
    end
end)

local function getBalls()
    local balls = {}
    pcall(function()
        for _, b in CollectionService:GetTagged("Ball") do if b:IsA("BasePart") then table.insert(balls, b) end end
    end)
    return balls
end

local Teams = {
    Home = { C1 = Vector3.new(-13.42, 10.2, 352.34), C2 = Vector3.new(12.96, 10.2, 351.50) },
    Away = { C1 = Vector3.new(13.21, 10.2, -351.72), C2 = Vector3.new(-13.74, 10.2, -351.07) }
}

local function getOppositeGoal()
    if hrp.Position.Z > 0 then
        return Teams.Away
    else
        return Teams.Home
    end
end

if not isXeno then
    pcall(function()
        for _,v in pairs(getgc(true))do if type(v)=="table"and rawget(v,"gkCheck")then local c=debug.getconstants(v.react)for i,val in pairs(c)do if val=="ignoreReactDecline"or val=="specialTool"then debug.setconstant(v.react,i,"ball")elseif val=="overlapCheck"then rawset(v,"check",function()return true end)debug.setconstant(v.react,i,"check")end end end end
        for _,v in pairs(getgc(true)) do if type(v) == "function" and getfenv(v).script and getfenv(v).script.Name:find("Root") then local c = debug.getconstants(v) for i, val in pairs(c) do if val == "NetworkOwner" or val == "getNetworkOwner" then debug.setconstant(v, i, function() return player end) end end end end
    end)
end

local hitbox = Instance.new("Part", Workspace)
hitbox.Name = "NuluxReachBox" hitbox.Anchored = true hitbox.CanCollide = false hitbox.Transparency = 1 hitbox.Material = Enum.Material.ForceField

local box = Instance.new("SelectionBox", hitbox)
box.Adornee = hitbox box.LineThickness = 0.05 box.Color3 = Color3.fromRGB(0, 255, 255) box.Transparency = 0.5

local grad = Instance.new("UIGradient", box)
grad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Color3.fromRGB(0,255,255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(100,255,255))}
grad.Rotation = 45

local stroke = Instance.new("UIStroke", box)
stroke.Color = Color3.fromRGB(0,255,255) stroke.Thickness = 3 stroke.Transparency = 0.2

local particles = Instance.new("ParticleEmitter", hitbox)
particles.Texture = "rbxassetid://243660364" particles.Lifetime = NumberRange.new(0.4) particles.Rate = 40 particles.Speed = NumberRange.new(2) particles.Color = ColorSequence.new(Color3.fromRGB(0,255,255)) particles.Transparency = NumberSequence.new(0.4,1) particles.LightEmission = 1

local predLine

local dot = Drawing.new("Circle") dot.Visible = false dot.Thickness = 4 dot.Color = Color3.fromRGB(255,0,0) dot.Filled = true dot.Radius = 12
local timeLabel = Drawing.new("Text") timeLabel.Visible = false timeLabel.Size = 24 timeLabel.Color = Color3.fromRGB(255,50,50) timeLabel.Center = true timeLabel.Outline = true

local params = OverlapParams.new() params.FilterType = Enum.RaycastFilterType.Blacklist params.FilterDescendantsInstances = {hitbox}

Tabs.Main:AddToggle("Reach", {Title = "Standard Reach", Default = reachOn, Callback = function(v) reachOn = v settings.reachOn = v saveSettings() end})
Tabs.XenoReach:AddToggle("XenoReach", {Title = "Xeno Reach (Simple)", Default = xenoReachOn, Callback = function(v) xenoReachOn = v settings.xenoReachOn = v saveSettings() end})
Tabs.Main:AddToggle("Vis", {Title = "Advanced Visualizer", Default = visOn, Callback = function(v) visOn = v settings.visOn = v saveSettings() end})
Tabs.Main:AddSlider("ReachX", {Title = "Reach X", Min = 1, Max = 150, Default = reachX, Callback = function(v) reachX = v settings.reachX = v saveSettings() end})
Tabs.Main:AddSlider("ReachY", {Title = "Reach Y", Min = 1, Max = 150, Default = reachY, Callback = function(v) reachY = v settings.reachY = v saveSettings() end})
Tabs.Main:AddSlider("ReachZ", {Title = "Reach Z", Min = 1, Max = 150, Default = reachZ, Callback = function(v) reachZ = v settings.reachZ = v saveSettings() end})
Tabs.Main:AddSlider("OffsetX", {Title = "Offset X", Min = -50, Max = 50, Default = offsetX, Callback = function(v) offsetX = v settings.offsetX = v saveSettings() end})
Tabs.Main:AddSlider("OffsetY", {Title = "Offset Y", Min = -50, Max = 50, Default = offsetY, Callback = function(v) offsetY = v settings.offsetY = v saveSettings() end})
Tabs.Main:AddSlider("OffsetZ", {Title = "Offset Z", Min = -50, Max = 50, Default = offsetZ, Callback = function(v) offsetZ = v settings.offsetZ = v saveSettings() end})

Tabs.Visuals:AddToggle("Pred", {Title = "Ball Predictor", Default = predOn, Callback = function(v) predOn = v settings.predOn = v saveSettings() end})
Tabs.Visuals:AddSlider("Thick", {Title = "Line Thickness", Min = 0.2, Max = 10, Default = lineThick, Callback = function(v) lineThick = v settings.lineThick = v saveSettings() end})
Tabs.Visuals:AddToggle("AdvPred", {Title = "Advanced Predictor (Dot + Timer)", Default = advPred, Callback = function(v) advPred = v settings.advPred = v saveSettings() end})

Tabs.LocalPlayer:AddToggle("InfStam", {Title = "Infinite Stamina", Default = infStamOn, Callback = function(v) infStamOn = v settings.infStamOn = v saveSettings() end})
Tabs.LocalPlayer:AddToggle("AlwaysSprint", {Title = "Always Sprint", Default = alwaysSprintOn, Callback = function(v) alwaysSprintOn = v settings.alwaysSprintOn = v saveSettings() end})
Tabs.LocalPlayer:AddToggle("AntiRagdoll", {Title = "Anti-Ragdoll", Default = antiRagdollOn, Callback = function(v) antiRagdollOn = v settings.antiRagdollOn = v saveSettings() end})

Tabs.GK:AddToggle("AutoCatch", {Title = "Auto Catch V2", Default = autoCatchOn, Callback = function(v) autoCatchOn = v settings.autoCatchOn = v saveSettings() end})
Tabs.GK:AddToggle("AutoReact", {Title = "Auto GK React", Default = autoGKReactOn, Callback = function(v) autoGKReactOn = v settings.autoGKReactOn = v saveSettings() end})
Tabs.GK:AddToggle("NoCooldown", {Title = "No GK Cooldown", Default = noGKCooldownOn, Callback = function(v) noGKCooldownOn = v settings.noGKCooldownOn = v saveSettings() end})
Tabs.GK:AddSlider("DiveDist", {Title = "Dive Distance", Min = 60, Max = 250, Default = diveDist, Callback = function(v) diveDist = v settings.diveDist = v saveSettings() end})

Tabs.Ball:AddToggle("Powershot", {Title = "Powershot", Default = powershotOn, Callback = function(v) powershotOn = v settings.powershotOn = v saveSettings() end})
Tabs.Ball:AddToggle("InfCharge", {Title = "Infinite Shot Charge", Default = infShotChargeOn, Callback = function(v) infShotChargeOn = v settings.infShotChargeOn = v saveSettings() end})
Tabs.Ball:AddToggle("AutoTopBins", {Title = "Auto Top Bins w/Curve", Default = autoTopBinsOn, Callback = function(v) autoTopBinsOn = v settings.autoTopBinsOn = v saveSettings() end})
Tabs.Ball:AddToggle("BringBall", {Title = "Bring Ball Magnet", Default = bringBallOn, Callback = function(v) bringBallOn = v settings.bringBallOn = v saveSettings() end})
Tabs.Ball:AddToggle("AutoGoal", {Title = "Fixed Auto Goal", Default = autoGoalFixed, Callback = function(v) autoGoalFixed = v settings.autoGoalFixed = v saveSettings() end})

RunService.Heartbeat:Connect(function()
    local balls = getBalls()
    if #balls == 0 or not hrp then return end

    local effectiveReach = reachOn or xenoReachOn
    local showVis = visOn or effectiveReach

    if showVis then
        hitbox.CFrame = hrp.CFrame * CFrame.new(offsetX, offsetY, offsetZ)
        hitbox.Size = Vector3.new(reachX, reachY, reachZ)
        box.Transparency = math.sin(tick()*4)*0.3 + 0.4
        stroke.Transparency = 0.1
        particles.Enabled = true
    else
        box.Transparency = 1
        stroke.Transparency = 1
        particles.Enabled = false
    end

    if effectiveReach then
        local parts = Workspace:GetPartBoundsInBox(hitbox.CFrame, hitbox.Size, params)
        for _, part in parts do
            for _, ball in balls do
                if part == ball then
                    local limbs = {"LeftFoot", "RightFoot", "Left Leg", "Right Leg", "LeftHand", "RightHand"}
                    for _, limbName in limbs do
                        local limb = char:FindFirstChild(limbName)
                        if limb then
                            for i = 1, 8 do
                                firetouchinterest(limb, ball, 0)
                                firetouchinterest(limb, ball, 1)
                            end
                        end
                    end
                end
            end
        end
    end

    if predOn then
        local ball = balls[1]
        if ball and ball.AssemblyLinearVelocity.Magnitude > 5 then
            predLine = Workspace:FindFirstChild("NuluxPred") or Instance.new("Part", Workspace)
            predLine.Name = "NuluxPred" predLine.Anchored = true predLine.CanCollide = false predLine.Material = Enum.Material.Neon predLine.Color = Color3.fromRGB(0,255,255)
            local dir = ball.AssemblyLinearVelocity.Unit * 150
            predLine.Size = Vector3.new(lineThick, lineThick, dir.Magnitude)
            predLine.CFrame = CFrame.new(ball.Position, ball.Position + dir) * CFrame.new(0, 0, -dir.Magnitude / 2)
            if advPred then
                local future = ball.Position + ball.AssemblyLinearVelocity * 0.4
                local pos, on = Camera:WorldToViewportPoint(future)
                if on then dot.Position = Vector2.new(pos.X, pos.Y) dot.Visible = true timeLabel.Position = Vector2.new(pos.X, pos.Y + 25) timeLabel.Text = string.format("%.2fs", (hrp.Position - future).Magnitude / ball.AssemblyLinearVelocity.Magnitude) timeLabel.Visible = true else dot.Visible = false timeLabel.Visible = false end
            end
        elseif predLine then predLine:Destroy() end
    elseif predLine then predLine:Destroy() dot.Visible = false timeLabel.Visible = false end

    if infStamOn then
        spawn(function()
            while infStamOn do
                pcall(function()
                    local ps = player:FindFirstChild("PlayerScripts")
                    if ps then
                        local controllers = ps:FindFirstChild("controllers")
                        if controllers then
                            local movement = controllers:FindFirstChild("movementController")
                            if movement then
                                local stamina = movement:FindFirstChild("stamina")
                                if stamina then stamina.Value = 100 end
                            end
                        end
                    end
                end)
                task.wait(0.2)
            end
        end)
    end

    if alwaysSprintOn then hum.WalkSpeed = 30 end

    if powershotOn and kickPlaying then local ball = balls[1] if ball then ball.AssemblyLinearVelocity = ball.AssemblyLinearVelocity * 1.8 end end

    if autoTopBinsOn and kickPlaying and tick() - lastKick > 1 then
        lastKick = tick()
        local goal = getOppositeGoal()
        local target = math.random() < 0.5 and goal.C1 or goal.C2
        local ball = balls[1]
        if ball then
            local dir = (target - ball.Position).Unit
            local curvePower = math.random(30, 60)
            local sideCurve = math.random() < 0.5 and 1 or -1
            ball.AssemblyLinearVelocity = dir * 180 + Vector3.new(sideCurve * curvePower, math.random(15,35), 0)
            ball.AssemblyAngularVelocity = Vector3.new(math.random(-80,80), math.random(-150,150), math.random(-80,80))
        end
    end

    if bringBallOn then local ball = balls[1] if ball then ball.AssemblyLinearVelocity = ball.AssemblyLinearVelocity + (hrp.Position - ball.Position).Unit * 80 end end

    if autoGKReactOn then hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + hrp.CFrame.LookVector * diveDist end

    if antiRagdollOn then hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false) end

    if autoCatchOn then local ball = balls[1] if ball and (ball.Position - hrp.Position).Magnitude < 12 then ball.AssemblyLinearVelocity = (hrp.Position - ball.Position).Unit * 120 end end
end)

print("Nulux Hub 2025 Ultra - Full Script All Features | Auto Top Bins w/Curve Power | Visualizer Advanced | Locked In")
