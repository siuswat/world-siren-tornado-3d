--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SirenConfig = require(ReplicatedStorage:WaitForChild("SirenConfig"))

local effectsFolder = Workspace:FindFirstChild("ClientSirenEffects")
if not effectsFolder then
	local f = Instance.new("Folder")
	f.Name = "ClientSirenEffects"
	f.Parent = Workspace
end

local headOffsets: { [BasePart]: CFrame } = {}
local basePivots: { [string]: CFrame } = {}
local yawAngles: { [string]: number } = {}
local rotorRpm: { [string]: number } = {}
local waveTimers: { [string]: number } = {}
local activeSoundFlags: { [string]: boolean } = {}
local dyingPlaying: { [string]: boolean } = {}

local function spawnSoundWave(origin: Vector3, color: Color3)
	local ring = Instance.new("Part")
	ring.Name = "SirenWaveRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.45, 7, 7)
	ring.CFrame = CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90))
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Transparency = 0.38
	ring.Parent = effectsFolder

	local tween = TweenService:Create(
		ring,
		TweenInfo.new(1.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{
			Size = Vector3.new(0.45, 58, 58),
			Transparency = 1,
		}
	)
	tween.Completed:Connect(function()
		ring:Destroy()
	end)
	tween:Play()
end

local function computeModulatedPitch(country: any, tower: any, mode: string, t: number): (number, number)
	local mod = country.modulation
	local cycle = math.max(0.5, mod.cycleSec)
	local phase = (t % cycle) / cycle
	local minP = if tower then tower.minPitch else mod.minPitch
	local maxP = if tower then tower.maxPitch else mod.maxPitch
	local baseP = if tower then tower.basePitch else mod.basePitch
	local pitch = baseP
	local vol = 0.85

	if mode == "All Clear" or mode == "Entwarnung" or mode == "Test" or mode == "Chime Test" then
		pitch = baseP * 0.92
		vol = 0.65
		return pitch, vol
	elseif mode == "Hi-Lo" or mode == "Pulse Alert" or mode == "Feueralarm" then
		local step = math.floor((t * 1.9) % 2)
		pitch = if step == 0 then maxP else minP
		return pitch, 0.9
	end

	local pattern = if tower then tower.pattern else mod.pattern
	if pattern == "steady_rotary" then
		if mode == "Wail" then
			local wave = 0.5 - 0.5 * math.cos(phase * math.pi * 2)
			pitch = minP + (maxP - minP) * wave
		else
			local rotSpd = if tower then tower.rotarySpeed else mod.rotarySpeed
			pitch = baseP + math.sin(t * rotSpd * 2.2) * 0.05
			vol = 0.62 + 0.38 * (0.5 + 0.5 * math.sin(t * rotSpd))
		end
	elseif pattern == "air_raid_wail" then
		local wave = 0.5 - 0.5 * math.cos(phase * math.pi * 2)
		pitch = minP + (maxP - minP) * wave
	elseif pattern == "j_alert" then
		if phase < 0.72 then
			local rise = phase / 0.72
			pitch = minP + (maxP - minP) * (rise ^ 1.3)
		else
			pitch = maxP
			vol = 0.35
		end
	elseif pattern == "e57_wave" then
		local wave = 0.5 - 0.5 * math.cos(phase * math.pi * 2)
		pitch = minP + (maxP - minP) * wave
	elseif pattern == "saip_cycles" then
		if phase < 0.35 then
			pitch = minP + (maxP - minP) * (phase / 0.35)
		elseif phase < 0.65 then
			pitch = maxP
		else
			pitch = maxP - (maxP - minP) * ((phase - 0.65) / 0.35)
		end
	elseif pattern == "red_alert" then
		local tri = if phase < 0.5 then phase * 2 else (1 - phase) * 2
		pitch = minP + (maxP - minP) * tri
	end

	return pitch, vol
end

RunService.RenderStepped:Connect(function(dt: number)
	local sirensFolder = Workspace:FindFirstChild("Sirens")
	if not sirensFolder then
		return
	end

	local now = os.clock()

	for _, model in ipairs(sirensFolder:GetChildren()) do
		if not model:IsA("Model") then
			continue
		end
		local sirenId = model:GetAttribute("SirenId")
		local countryId = model:GetAttribute("CountryId")
		local idxAttr = model:GetAttribute("Index")
		if typeof(sirenId) ~= "string" or typeof(countryId) ~= "string" then
			continue
		end
		local country = SirenConfig.COUNTRIES[countryId]
		if not country then
			continue
		end
		local tower = if typeof(idxAttr) == "number" and country.towers then country.towers[idxAttr] else nil

		local isActive = model:GetAttribute("Active") == true
		local isDestroyed = model:GetAttribute("Destroyed") == true
		local mode = model:GetAttribute("Mode")
		local modeStr = if typeof(mode) == "string" then mode else country.defaultMode
		local health = model:GetAttribute("Health")
		local maxHealth = model:GetAttribute("MaxHealth")
		local healthRatio = if typeof(health) == "number" and typeof(maxHealth) == "number" and maxHealth > 0
			then math.clamp(health / maxHealth, 0, 1)
			else 1

		-- Physical rotor spin-up / coast-down inertia
		local spinUpSec = if typeof(model:GetAttribute("SpinUpSec")) == "number" then model:GetAttribute("SpinUpSec") :: number else 1.5
		local coastDownSec = if typeof(model:GetAttribute("CoastDownSec")) == "number" then model:GetAttribute("CoastDownSec") :: number else 4.0
		local rotates = model:GetAttribute("Rotates") == true
		local rotarySpeed = if typeof(model:GetAttribute("RotarySpeed")) == "number" then model:GetAttribute("RotarySpeed") :: number else 0

		local rpm = rotorRpm[sirenId] or 0
		if isDestroyed then
			rpm = 0
		elseif isActive then
			rpm = math.min(1, rpm + dt / math.max(0.05, spinUpSec))
		else
			rpm = math.max(0, rpm - dt / math.max(0.05, coastDownSec))
		end
		rotorRpm[sirenId] = rpm

		local headPivot = model:FindFirstChild("HeadPivot")
		local headFolder = model:FindFirstChild("HeadParts")
		if headPivot and headPivot:IsA("BasePart") and headFolder and not isDestroyed then
			if not basePivots[sirenId] then
				basePivots[sirenId] = headPivot.CFrame
			end
			for _, part in ipairs(headFolder:GetChildren()) do
				if part:IsA("BasePart") and part.Anchored and not headOffsets[part] then
					headOffsets[part] = basePivots[sirenId]:ToObjectSpace(part.CFrame)
				end
			end

			local yaw = yawAngles[sirenId] or 0
			if rotates and rpm > 0.02 then
				yaw += rotarySpeed * math.max(0.3, rpm) * dt
				yawAngles[sirenId] = yaw
			end
			local damageTilt = (1 - healthRatio) * 0.24
			local rotatedPivot = basePivots[sirenId] * CFrame.Angles(damageTilt, yaw, damageTilt * 0.6)
			for _, part in ipairs(headFolder:GetChildren()) do
				if part:IsA("BasePart") and part.Anchored and headOffsets[part] then
					part.CFrame = rotatedPivot * headOffsets[part]
					if part.Name == "BeamCone" then
						part.Transparency = if rpm > 0.1 then (0.94 - rpm * 0.18) else 1
					end
				end
			end
		else
			basePivots[sirenId] = nil
		end

		-- Beacon pulse & expanding visual sound waves
		local beacon = model:FindFirstChild("Beacon")
		if beacon and beacon:IsA("BasePart") then
			local light = beacon:FindFirstChild("BeaconLight")
			if (isActive or rpm > 0.2) and not isDestroyed then
				local flash = 0.5 + 0.5 * math.sin(now * 8.5)
				if light and light:IsA("PointLight") then
					light.Brightness = (1.2 + flash * 3.4) * rpm
				end
				local nextWave = waveTimers[sirenId] or 0
				if now >= nextWave then
					waveTimers[sirenId] = now + 0.75
					spawnSoundWave(beacon.Position, country.accentColor)
				end
			end
		end

		-- Audio playback & spin-up / coast-down modulation
		local soundEmitter = model:FindFirstChild("SoundEmitter")
		local sound = if soundEmitter then soundEmitter:FindFirstChild("SirenAudio") else nil
		if sound and sound:IsA("Sound") then
			if isDestroyed then
				if activeSoundFlags[sirenId] and not dyingPlaying[sirenId] then
					activeSoundFlags[sirenId] = false
					dyingPlaying[sirenId] = true
					local fadeTween = TweenService:Create(
						sound,
						TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ PlaybackSpeed = 0.2, Volume = 0 }
					)
					fadeTween.Completed:Connect(function()
						sound:Stop()
						dyingPlaying[sirenId] = false
					end)
					fadeTween:Play()
				end
			elseif isActive or rpm > 0.02 then
				dyingPlaying[sirenId] = false
				activeSoundFlags[sirenId] = true
				if not sound.IsPlaying then
					sound:Play()
				end
				local pitch, vol = computeModulatedPitch(country, tower, modeStr, now)
				local damageSag = 0.44 + 0.56 * healthRatio
				local rpmPitch = 0.25 + 0.75 * rpm
				sound.PlaybackSpeed = math.clamp(pitch * damageSag * rpmPitch, 0.22, 2.2)
				sound.Volume = vol * math.clamp(rpm, 0.05, 1)
			else
				if activeSoundFlags[sirenId] then
					activeSoundFlags[sirenId] = false
					sound:Stop()
				end
			end
		end
	end
end)

Workspace.ChildRemoved:Connect(function(child: Instance)
	if child.Name == "Sirens" then
		table.clear(headOffsets)
		table.clear(basePivots)
		table.clear(yawAngles)
		table.clear(rotorRpm)
		table.clear(waveTimers)
		table.clear(activeSoundFlags)
		table.clear(dyingPlaying)
	end
end)
