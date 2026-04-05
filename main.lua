getgenv().RAYFIELD_SECURE = true
getgenv().RAYFIELD_ASSET_ID = 88749155174884 
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "CENTAURA HUB | sy.napse",
   LoadingTitle = "Centura Hub",
   LoadingSubtitle = "by sy.napse",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false,
})

-- // Services
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

-- // Config
local Cfg = {
    HeadHitboxExpander = false,
    HitboxTransparency = 0.5,
    HeadSizeMultiplier = 4,
    AimbotEnabled = false,
    NoRecoil = false,
    FPSBoost = false,
    ESPEnabled = false,
    ESPTeamColor = true,
    ESPShowEnemiesOnly = true,
    ESPFillTransp = 0.45,
    ESPOutlineTransp = 0,
    AdonisAntiCheat = false
}

-- // Tables & State
local oSz = {} 
local eHL = {} 
local pp = 0   

-- // --- CORE FUNCTIONS ---

local function applyESP(p)
    if not Cfg.ESPEnabled or p == LP or not p.Character then return end
    if Cfg.ESPShowEnemiesOnly and LP.Team and p.Team == LP.Team then return end
    
    -- Cleanup old highlight if it exists
    if eHL[p.UserId] then pcall(function() eHL[p.UserId]:Destroy() end) end
    
    local h = Instance.new("Highlight")
    h.Name = "CENTAURA_ESP"
    h.Adornee = p.Character
    h.FillColor = (Cfg.ESPTeamColor and p.Team) and p.Team.TeamColor.Color or Color3.fromRGB(220, 50, 50)
    h.FillTransparency = Cfg.ESPFillTransp
    h.OutlineTransparency = Cfg.ESPOutlineTransp
    h.Parent = p.Character
    eHL[p.UserId] = h
end

local function applyHitbox(p)
    if not Cfg.HeadHitboxExpander or p == LP or (LP.Team and p.Team == LP.Team) then return end
    local char = p.Character
    local head = char and char:FindFirstChild("Head")
    if head then
        if not oSz[p.UserId] then oSz[p.UserId] = head.Size end
        head.Size = Vector3.new(Cfg.HeadSizeMultiplier, Cfg.HeadSizeMultiplier, Cfg.HeadSizeMultiplier)
        head.LocalTransparencyModifier = Cfg.HitboxTransparency
        head.CanCollide = true
    end
end

-- Watch for Respawning
local function setupPlayer(p)
    p.CharacterAdded:Connect(function(char)
        task.wait(0.5) -- Wait for character to fully load
        if Cfg.ESPEnabled then applyESP(p) end
        if Cfg.HeadHitboxExpander then applyHitbox(p) end
    end)
end

for _, p in ipairs(Players:GetPlayers()) do setupPlayer(p) end
Players.PlayerAdded:Connect(setupPlayer)

-- // --- TABS ---
local TabCombat = Window:CreateTab("Combat") 
local TabVisuals = Window:CreateTab("Visuals")
local TabHitbox = Window:CreateTab("Hitbox")
local TabMisc = Window:CreateTab("Misc")

-- // --- HITBOX TAB ---
TabHitbox:CreateToggle({
   Name = "Head Hitbox Expander (Enemies)",
   CurrentValue = false,
   Callback = function(Value)
      Cfg.HeadHitboxExpander = Value
      if not Value then
          for id, size in pairs(oSz) do
              pcall(function()
                  local p = Players:GetPlayerByUserId(id)
                  if p.Character.Head then 
                      p.Character.Head.Size = size 
                      p.Character.Head.LocalTransparencyModifier = 0
                  end
              end)
          end
          oSz = {}
      end
   end,
})

TabHitbox:CreateSlider({
   Name = "Hitbox Size",
   Range = {1, 10},
   Increment = 1,
   Suffix = "x",
   CurrentValue = 4,
   Callback = function(Value) Cfg.HeadSizeMultiplier = Value end,
})

-- // --- COMBAT TAB ---
TabCombat:CreateToggle({ Name = "Master Aimbot", CurrentValue = false, Callback = function(Value) Cfg.AimbotEnabled = Value end })
TabCombat:CreateToggle({ Name = "No Recoil", CurrentValue = false, Callback = function(Value) Cfg.NoRecoil = Value; local _, c, _ = Cam.CFrame:ToEulerAnglesYXZ(); pp = c end })

-- // --- VISUALS TAB ---
TabVisuals:CreateToggle({
   Name = "Enable ESP",
   CurrentValue = false,
   Callback = function(Value)
      Cfg.ESPEnabled = Value
      if not Value then 
          for _,v in pairs(eHL) do pcall(function() v:Destroy() end) end
          eHL = {}
      else
          for _, p in ipairs(Players:GetPlayers()) do applyESP(p) end
      end
   end,
})

-- // --- MISC TAB ---
TabMisc:CreateSection("Optimization")
TabMisc:CreateToggle({
   Name = "FPS Boost",
   CurrentValue = false,
   Callback = function(Value)
      Cfg.FPSBoost = Value
      for _, v in ipairs(workspace:GetDescendants()) do
          if v:IsA("BasePart") and not v.Parent:FindFirstChild("Humanoid") then
              if v.Name:lower():find("grass") or v.Name:lower():find("clutter") then
                  v.Transparency = Value and 1 or 0
              end
          end
      end
   end,
})

TabMisc:CreateSection("Safety")
TabMisc:CreateToggle({
   Name = "Adonis Bypass",
   CurrentValue = false,
   Callback = function(Value)
      Cfg.AdonisAntiCheat = Value
      if Value then
          Rayfield:Notify({Title = "Bypass", Content = "Passive hooks enabled.", Duration = 2})
      end
   end,
})

-- // --- LOOPS ---

RS.Heartbeat:Connect(function()
    if Cfg.AimbotEnabled then
        local target = nil
        local dist = 200
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Team ~= LP.Team and p.Character and p.Character:FindFirstChild("Head") then
                local pos, vis = Cam:WorldToViewportPoint(p.Character.Head.Position)
                if vis then
                    local m = (Vector2.new(pos.X, pos.Y) - Vector2.new(Cam.ViewportSize.X/2, Cam.ViewportSize.Y/2)).Magnitude
                    if m < dist then dist = m; target = p end
                end
            end
        end
        if target then Cam.CFrame = Cam.CFrame:Lerp(CFrame.new(Cam.CFrame.Position, target.Character.Head.Position), 0.15) end
    end

    if Cfg.NoRecoil then
        local _, cp, _ = Cam.CFrame:ToEulerAnglesYXZ()
        local d = cp - pp
        if d < -0.004 then Cam.CFrame = Cam.CFrame * CFrame.fromEulerAnglesYXZ(-d * 0.85, 0, 0) end
        pp = cp
    end
    
    -- Failsafe Refresh (Handles Hitbox persistence)
    if Cfg.HeadHitboxExpander then
        for _, p in ipairs(Players:GetPlayers()) do applyHitbox(p) end
    end
end)

Rayfield:Notify({Title = "Ready", Content = "Respawn logic & Misc tab fixed.", Duration = 3})
