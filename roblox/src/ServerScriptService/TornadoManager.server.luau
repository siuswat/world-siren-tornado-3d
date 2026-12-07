--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local SirenConfig = require(ReplicatedStorage:WaitForChild("SirenConfig"))

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local toggleTornadoRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.ToggleTornado) :: RemoteEvent
local tornadoSurgeRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.TornadoSurge) :: RemoteEvent
local tornadoStateSyncRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.TornadoStateSync) :: RemoteEvent

local serverEvents = ServerStorage:WaitForChild("ServerEvents")
local sirenDamageRequest = serverEvents:WaitForChild("SirenDamageRequest") :: BindableEvent

while not workspace:GetAttribute("WorldReady") do
	task.wait(0.05)
end

type DebrisItem = {
	part: BasePart,
	angle: number,
	radius: number,
	height: number,
	spinSpeed: number,
	lifeRemaining: number,
}

type TornadoSession = {
	player: Player,
	active: boolean,
	surging: boolean,
	score: number,
	sirensDestroyed: number,
	efIndex: number,
	rating: string,
	model: Model?,
	rings: { Part },
	wallCloud: Part?,
	lightningLight: PointLight?,
	windSound: Sound?,
	savedTransparency: { [Instance]: number },
	capturedDebris: { DebrisItem },
	spinPhase: number,
}

local sessions: { [Player]: TornadoSession } = {}

local function getTornadoesFolder(): Folder
	local existing = Workspace:FindFirstChild("Tornadoes")
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "Tornadoes"
	folder.Parent = Workspace
	return folder
end

local function updateLeaderstats(session: TornadoSession)
	local ls = session.player:FindFirstChild("leaderstats")
	if not ls then
		return
	end
	local sirensVal = ls:FindFirstChild("Sirens")
	if sirensVal and sirensVal:IsA("IntValue") then
		sirensVal.Value = session.sirensDestroyed
	end
	local efVal = ls:FindFirstChild("EF")
	if efVal and efVal:IsA("StringValue") then
		efVal.Value = if session.active then session.rating else "OP"
	end
	local scoreVal = ls:FindFirstChild("Score")
	if scoreVal and scoreVal:IsA("IntValue") then
		scoreVal.Value = session.score
	end
end

local function syncSessionToClient(session: TornadoSession)
	tornadoStateSyncRemote:FireClient(session.player, {
		active = session.active,
		surging = session.surging,
		score = session.score,
		sirensDestroyed = session.sirensDestroyed,
		efIndex = session.efIndex,
		rating = session.rating,
	})
end

local function setCharacterHidden(session: TornadoSession, hidden: boolean)
	local char = session.player.Character
	if not char then
		return
	end
	if hidden then
		table.clear(session.savedTransparency)
		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("BasePart") or desc:IsA("Decal") then
				session.savedTransparency[desc] = desc.Transparency
				desc.Transparency = 1
			end
		end
	else
		for inst, oldTrans in pairs(session.savedTransparency) do
			if inst.Parent and (inst:IsA("BasePart") or inst:IsA("Decal")) then
				inst.Transparency = oldTrans
			end
		end
		table.clear(session.savedTransparency)
	end
end

local function buildTornadoVisual(session: TornadoSession): Model
	local model = Instance.new("Model")
	model.Name = "Tornado_" .. tostring(session.player.UserId)
	local rings: { Part } = {}

	local ringCount = 9
	for i = 1, ringCount do
		local ring = Instance.new("Part")
		ring.Name = "VortexRing_" .. tostring(i)
		ring.Shape = Enum.PartType.Cylinder
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.CastShadow = false
		ring.Material = Enum.Material.SmoothPlastic
		ring.Color = SirenConfig.EF_TIERS[session.efIndex].color
		ring.Transparency = 0.22 + (i / ringCount) * 0.25
		ring.Parent = model
		table.insert(rings, ring)
	end

	local wallCloud = Instance.new("Part")
	wallCloud.Name = "WallCloud"
	wallCloud.Shape = Enum.PartType.Cylinder
	wallCloud.Anchored = true
	wallCloud.CanCollide = false
	wallCloud.CanQuery = false
	wallCloud.CanTouch = false
	wallCloud.CastShadow = false
	wallCloud.Material = Enum.Material.SmoothPlastic
	wallCloud.Color = Color3.fromRGB(44, 50, 62)
	wallCloud.Transparency = 0.28
	wallCloud.Parent = model

	local baseEmitterPart = Instance.new("Part")
	baseEmitterPart.Name = "DustCore"
	baseEmitterPart.Size = Vector3.new(2, 2, 2)
	baseEmitterPart.Anchored = true
	baseEmitterPart.CanCollide = false
	baseEmitterPart.CanQuery = false
	baseEmitterPart.CanTouch = false
	baseEmitterPart.Transparency = 1
	baseEmitterPart.Parent = model

	local dust = Instance.new("ParticleEmitter")
	dust.Name = "GroundDust"
	dust.Color = ColorSequence.new(Color3.fromRGB(130, 122, 110), Color3.fromRGB(85, 88, 96))
	dust.Size = NumberSequence.new(4, 10)
	dust.Transparency = NumberSequence.new(0.25, 1)
	dust.Lifetime = NumberRange.new(0.6, 1.3)
	dust.Rate = 55
	dust.Speed = NumberRange.new(12, 28)
	dust.SpreadAngle = Vector2.new(85, 85)
	dust.Parent = baseEmitterPart

	local lightning = Instance.new("PointLight")
	lightning.Name = "StormLightning"
	lightning.Color = Color3.fromRGB(205, 225, 255)
	lightning.Range = 95
	lightning.Brightness = 0
	lightning.Enabled = false
	lightning.Parent = wallCloud

	local wind = Instance.new("Sound")
	wind.Name = "TornadoRoar"
	wind.SoundId = "rbxassetid://9114221580"
	wind.Looped = true
	wind.Volume = 0.45
	wind.PlaybackSpeed = 0.42
	wind.RollOffMode = Enum.RollOffMode.InverseTapered
	wind.RollOffMinDistance = 30
	wind.RollOffMaxDistance = 260
	wind.Parent = baseEmitterPart
	wind:Play()

	session.model = model
	session.rings = rings
	session.wallCloud = wallCloud
	session.lightningLight = lightning
	session.windSound = wind
	model.Parent = getTornadoesFolder()
	return model
end

local function deactivateTornado(session: TornadoSession)
	session.active = false
	session.surging = false
	if session.model then
		session.model:Destroy()
		session.model = nil
	end
	table.clear(session.rings)
	session.wallCloud = nil
	session.lightningLight = nil
	session.windSound = nil
	table.clear(session.capturedDebris)
	setCharacterHidden(session, false)

	local char = session.player.Character
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = 16
		end
	end
	updateLeaderstats(session)
	syncSessionToClient(session)
end

local function activateTornado(session: TornadoSession)
	local char = session.player.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 then
		return
	end

	session.active = true
	local tierIdx, tier = SirenConfig.getTierForScore(session.score)
	session.efIndex = tierIdx
	session.rating = tier.rating

	setCharacterHidden(session, true)
	buildTornadoVisual(session)
	hum.WalkSpeed = tier.walkSpeed
	updateLeaderstats(session)
	syncSessionToClient(session)
end

local function setupCharacterHooks(session: TornadoSession, char: Model)
	local hum = char:WaitForChild("Humanoid", 5) :: Humanoid?
	if hum then
		hum.Died:Connect(function()
			if session.active then
				deactivateTornado(session)
			end
		end)
	end
end

Players.PlayerAdded:Connect(function(player: Player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = player

	local sirensVal = Instance.new("IntValue")
	sirensVal.Name = "Sirens"
	sirensVal.Value = 0
	sirensVal.Parent = ls

	local efVal = Instance.new("StringValue")
	efVal.Name = "EF"
	efVal.Value = "OP"
	efVal.Parent = ls

	local scoreVal = Instance.new("IntValue")
	scoreVal.Name = "Score"
	scoreVal.Value = 0
	scoreVal.Parent = ls

	local session: TornadoSession = {
		player = player,
		active = false,
		surging = false,
		score = 0,
		sirensDestroyed = 0,
		efIndex = 1,
		rating = "EF1",
		model = nil,
		rings = {},
		wallCloud = nil,
		lightningLight = nil,
		windSound = nil,
		savedTransparency = {},
		capturedDebris = {},
		spinPhase = 0,
	}
	sessions[player] = session

	if player.Character then
		setupCharacterHooks(session, player.Character)
	end
	player.CharacterAdded:Connect(function(char)
		if session.active then
			deactivateTornado(session)
		end
		setupCharacterHooks(session, char)
	end)
	player.CharacterRemoving:Connect(function()
		if session.active then
			deactivateTornado(session)
		end
	end)

	task.defer(function()
		syncSessionToClient(session)
	end)
end)

Players.PlayerRemoving:Connect(function(player: Player)
	local session = sessions[player]
	if session then
		deactivateTornado(session)
		sessions[player] = nil
	end
end)

toggleTornadoRemote.OnServerEvent:Connect(function(player: Player)
	local session = sessions[player]
	if not session then
		return
	end
	if session.active then
		deactivateTornado(session)
	else
		activateTornado(session)
	end
end)

tornadoSurgeRemote.OnServerEvent:Connect(function(player: Player, isSurging: any)
	local session = sessions[player]
	if not session or not session.active then
		return
	end
	session.surging = (isSurging == true)
	syncSessionToClient(session)
end)

local function addDebrisPart(session: TornadoSession, part: BasePart, funnelRadius: number)
	part.Anchored = false
	part.CanCollide = false
	table.insert(session.capturedDebris, {
		part = part,
		angle = math.random() * math.pi * 2,
		radius = math.max(5, funnelRadius * (0.65 + math.random() * 0.55)),
		height = 3 + math.random() * 10,
		spinSpeed = 4.5 + math.random() * 4.0,
		lifeRemaining = 3.2 + math.random() * 1.4,
	})
end

local function awardScore(session: TornadoSession, amount: number, sirenKill: boolean)
	session.score += amount
	if sirenKill then
		session.sirensDestroyed += 1
	end
	local newIdx, newTier = SirenConfig.getTierForScore(session.score)
	local leveledUp = newIdx ~= session.efIndex
	session.efIndex = newIdx
	session.rating = newTier.rating
	updateLeaderstats(session)
	if leveledUp or sirenKill then
		syncSessionToClient(session)
	end
end

RunService.Heartbeat:Connect(function(dt: number)
	local sirensFolder = Workspace:FindFirstChild("Sirens")
	local destFolder = Workspace:FindFirstChild("Destructibles")

	for _, session in pairs(sessions) do
		if not session.active or not session.model then
			continue
		end
		local char = session.player.Character
		if not char then
			continue
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hrp:IsA("BasePart") or not hum or hum.Health <= 0 then
			continue
		end

		local tier = SirenConfig.EF_TIERS[session.efIndex]
		local surgeMult = if session.surging then 1.4 else 1.0
		hum.WalkSpeed = tier.walkSpeed * (if session.surging then 1.32 else 1.0)

		session.spinPhase += dt * (4.5 * surgeMult)
		local basePos = Vector3.new(hrp.Position.X, 0, hrp.Position.Z)
		local vel = hrp.AssemblyLinearVelocity
		local leanX = math.clamp(-vel.X * 0.14, -12, 12)
		local leanZ = math.clamp(-vel.Z * 0.14, -12, 12)

		local ringCount = #session.rings
		local stepH = tier.funnelHeight / math.max(1, ringCount)
		for i, ring in ipairs(session.rings) do
			local frac = (i - 1) / math.max(1, ringCount - 1)
			local width = tier.funnelRadius * (0.55 + frac * 1.95) * (if session.surging then 1.12 else 1.0)
			local wobbleX = math.sin(session.spinPhase * 1.4 + i * 0.7) * (1.2 + frac * 3.0)
			local wobbleZ = math.cos(session.spinPhase * 1.2 + i * 0.8) * (1.2 + frac * 3.0)
			local y = stepH * (i - 0.5)
			local pos = basePos + Vector3.new(leanX * frac + wobbleX, y, leanZ * frac + wobbleZ)

			ring.Size = Vector3.new(stepH * 1.15, width, width)
			ring.Color = tier.color
			ring.CFrame = CFrame.new(pos)
				* CFrame.Angles(0, session.spinPhase * (1.6 - frac * 0.6), math.rad(90))
		end

		if session.wallCloud then
			local cloudW = tier.funnelRadius * 4.4
			session.wallCloud.Size = Vector3.new(12, cloudW, cloudW)
			session.wallCloud.CFrame = CFrame.new(basePos + Vector3.new(leanX, tier.funnelHeight + 4, leanZ))
				* CFrame.Angles(0, session.spinPhase * 0.35, math.rad(90))
		end

		local dustCore = session.model:FindFirstChild("DustCore")
		if dustCore and dustCore:IsA("BasePart") then
			dustCore.Position = basePos + Vector3.new(0, 2, 0)
		end

		if session.windSound then
			session.windSound.Volume = math.clamp(0.35 + session.efIndex * 0.12 + (if session.surging then 0.2 else 0), 0.35, 1.0)
			session.windSound.PlaybackSpeed = 0.38 + session.efIndex * 0.05 + (if session.surging then 0.12 else 0)
		end

		if session.lightningLight then
			if tier.lightningChance > 0 and math.random() < tier.lightningChance * dt * 5 then
				session.lightningLight.Enabled = true
				session.lightningLight.Brightness = 6
			else
				session.lightningLight.Brightness = math.max(0, session.lightningLight.Brightness - dt * 28)
				if session.lightningLight.Brightness <= 0.1 then
					session.lightningLight.Enabled = false
				end
			end
		end

		-- Damage nearby sirens & launch detached siren parts when destroyed
		if sirensFolder then
			local dmgRadius = tier.damageRadius * (if session.surging then 1.2 else 1.0)
			local dmgAmount = tier.damagePerSecond * surgeMult * dt

			for _, sirenModel in ipairs(sirensFolder:GetChildren()) do
				if not sirenModel:IsA("Model") then
					continue
				end
				local basePad = sirenModel:FindFirstChild("BasePad")
				if not basePad or not basePad:IsA("BasePart") then
					continue
				end
				local flatDist = (Vector3.new(basePad.Position.X, 0, basePad.Position.Z) - basePos).Magnitude
				if flatDist <= dmgRadius then
					local destroyed = sirenModel:GetAttribute("Destroyed") == true
					if not destroyed then
						local sirenId = sirenModel:GetAttribute("SirenId")
						if typeof(sirenId) == "string" then
							sirenDamageRequest:Fire(sirenId, dmgAmount, session.player)
						end
					elseif sirenModel:GetAttribute("DebrisLaunched") ~= true then
						sirenModel:SetAttribute("DebrisLaunched", true)
						awardScore(session, SirenConfig.SIREN_POINTS, true)

						local pole = sirenModel:FindFirstChild("Pole")
						if pole and pole:IsA("BasePart") then
							addDebrisPart(session, pole, tier.funnelRadius)
						end
						local beacon = sirenModel:FindFirstChild("Beacon")
						if beacon and beacon:IsA("BasePart") then
							addDebrisPart(session, beacon, tier.funnelRadius)
						end
						local headParts = sirenModel:FindFirstChild("HeadParts")
						if headParts then
							for _, hp in ipairs(headParts:GetChildren()) do
								if hp:IsA("BasePart") then
									addDebrisPart(session, hp, tier.funnelRadius)
								end
							end
						end
					end
				end
			end
		end

		-- Pull destructible landmarks & trees into the vortex
		if destFolder then
			local sucRadius = tier.suctionRadius * (if session.surging then 1.18 else 1.0)
			for _, prop in ipairs(destFolder:GetChildren()) do
				if prop:GetAttribute("Destructible") == true and prop:GetAttribute("Captured") ~= true then
					if prop:IsA("Model") then
						local primary = prop.PrimaryPart
						local pivotPos = if primary then primary.Position else prop:GetPivot().Position
						local flatDist = (Vector3.new(pivotPos.X, 0, pivotPos.Z) - basePos).Magnitude
						if flatDist <= sucRadius then
							prop:SetAttribute("Captured", true)
							local pts = prop:GetAttribute("Points")
							awardScore(session, if typeof(pts) == "number" then pts else SirenConfig.PROP_POINTS, false)
							local orbited = 0
							for _, desc in ipairs(prop:GetDescendants()) do
								if desc:IsA("BasePart") then
									if orbited < 8 and #session.capturedDebris < 64 then
										orbited += 1
										addDebrisPart(session, desc, tier.funnelRadius)
									else
										desc.Anchored = false
										desc.CanCollide = false
										desc.AssemblyLinearVelocity = Vector3.new(
											(math.random() - 0.5) * 75,
											38 + math.random() * 48,
											(math.random() - 0.5) * 75
										)
										desc.AssemblyAngularVelocity = Vector3.new(4, 6, 3)
										task.delay(2.5, function()
											if desc.Parent then
												desc:Destroy()
											end
										end)
									end
								end
							end
						end
					elseif prop:IsA("BasePart") then
						local flatDist = (Vector3.new(prop.Position.X, 0, prop.Position.Z) - basePos).Magnitude
						if flatDist <= sucRadius then
							prop:SetAttribute("Captured", true)
							local pts = prop:GetAttribute("Points")
							awardScore(session, if typeof(pts) == "number" then pts else SirenConfig.PROP_POINTS, false)
							addDebrisPart(session, prop, tier.funnelRadius)
						end
					end
				end
			end
		end

		-- Update orbiting debris
		for i = #session.capturedDebris, 1, -1 do
			local item = session.capturedDebris[i]
			if not item.part.Parent then
				table.remove(session.capturedDebris, i)
				continue
			end
			item.lifeRemaining -= dt
			if item.lifeRemaining <= 0 then
				-- Fling outward and restore collision briefly before cleanup
				local flingDir = Vector3.new(math.cos(item.angle), 0.75, math.sin(item.angle)).Unit
				item.part.AssemblyLinearVelocity = flingDir * (65 + session.efIndex * 18)
				item.part.CanCollide = true
				table.remove(session.capturedDebris, i)
			else
				item.angle += item.spinSpeed * dt * surgeMult
				item.height = math.min(tier.funnelHeight * 0.85, item.height + dt * 11)
				local targetPos = basePos + Vector3.new(math.cos(item.angle) * item.radius, item.height, math.sin(item.angle) * item.radius)
				local toTarget = targetPos - item.part.Position
				item.part.AssemblyLinearVelocity = toTarget * 9
				item.part.AssemblyAngularVelocity = Vector3.new(4, 7, 3)
			end
		end
	end
end)
