--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local SirenConfig = require(ReplicatedStorage:WaitForChild("SirenConfig"))

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local sirenCommandRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.SirenCommand) :: RemoteEvent
local sirenStateSyncRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.SirenStateSync) :: RemoteEvent
local alertBroadcastRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.AlertBroadcast) :: RemoteEvent
local teleportRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.TeleportCountry) :: RemoteEvent

local serverEvents = ServerStorage:WaitForChild("ServerEvents")
local onWorldRebuilt = serverEvents:WaitForChild("OnWorldRebuilt") :: BindableEvent
local sirenDamageRequest = serverEvents:WaitForChild("SirenDamageRequest") :: BindableEvent

while not workspace:GetAttribute("WorldReady") do
	task.wait(0.05)
end

type SirenState = {
	sirenId: string,
	countryId: string,
	index: number,
	active: boolean,
	destroyed: boolean,
	mode: string,
	health: number,
	maxHealth: number,
}

local sirenStates: { [string]: SirenState } = {}
local victoryAnnounced = false

local function getSirensFolder(): Folder?
	local folder = Workspace:FindFirstChild("Sirens")
	if folder and folder:IsA("Folder") then
		return folder
	end
	return nil
end

local function updateSirenModelVisuals(model: Model, state: SirenState)
	model:SetAttribute("Active", state.active)
	model:SetAttribute("Destroyed", state.destroyed)
	model:SetAttribute("Mode", state.mode)
	model:SetAttribute("Health", state.health)

	local controlBox = model:FindFirstChild("ControlBox")
	if controlBox then
		local prompt = controlBox:FindFirstChild("SirenTogglePrompt")
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt.Enabled = not state.destroyed
			prompt.ActionText = if state.active then "Silence Siren" else "Activate Siren"
		end
	end

	local pole = model:FindFirstChild("Pole")
	if pole then
		local att = pole:FindFirstChild("SparkAttachment")
		if att then
			local sparks = att:FindFirstChild("Sparks")
			if sparks and sparks:IsA("ParticleEmitter") then
				sparks.Enabled = (not state.destroyed) and (state.health < state.maxHealth * 0.75)
			end
		end
	end

	local beacon = model:FindFirstChild("Beacon")
	if beacon and beacon:IsA("BasePart") then
		local country = SirenConfig.COUNTRIES[state.countryId]
		local light = beacon:FindFirstChild("BeaconLight")
		if state.destroyed then
			beacon.Color = Color3.fromRGB(40, 42, 46)
			if light and light:IsA("PointLight") then
				light.Enabled = false
			end
		elseif state.active then
			beacon.Color = country.accentColor
			if light and light:IsA("PointLight") then
				light.Enabled = true
				light.Brightness = 3
			end
		else
			beacon.Color = Color3.fromRGB(65, 65, 72)
			if light and light:IsA("PointLight") then
				light.Enabled = false
			end
		end
	end

	local headPivot = model:FindFirstChild("HeadPivot")
	if headPivot then
		local bb = headPivot:FindFirstChild("StatusBillboard")
		if bb and bb:IsA("BillboardGui") then
			if state.destroyed then
				bb.Enabled = false
			else
				bb.Enabled = true
				local container = bb:FindFirstChild("Container")
				if container then
					local statusLabel = container:FindFirstChild("StatusLabel")
					if statusLabel and statusLabel:IsA("TextLabel") then
						if state.active then
							statusLabel.Text = "SOUNDING: " .. string.upper(state.mode)
							statusLabel.TextColor3 = Color3.fromRGB(255, 195, 68)
						else
							statusLabel.Text = "STANDBY (" .. state.mode .. ")"
							statusLabel.TextColor3 = Color3.fromRGB(165, 175, 190)
						end
					end
					local hpBg = container:FindFirstChild("HealthBarBg")
					if hpBg then
						local hpFill = hpBg:FindFirstChild("HealthBarFill")
						if hpFill and hpFill:IsA("Frame") then
							local ratio = math.clamp(state.health / state.maxHealth, 0, 1)
							hpFill.Size = UDim2.fromScale(ratio, 1)
							if ratio > 0.6 then
								hpFill.BackgroundColor3 = Color3.fromRGB(64, 200, 120)
							elseif ratio > 0.3 then
								hpFill.BackgroundColor3 = Color3.fromRGB(240, 180, 50)
							else
								hpFill.BackgroundColor3 = Color3.fromRGB(235, 70, 64)
							end
						end
					end
				end
			end
		end
	end
end

local function broadcastAllStates(targetPlayer: Player?)
	if targetPlayer then
		sirenStateSyncRemote:FireClient(targetPlayer, sirenStates)
	else
		sirenStateSyncRemote:FireAllClients(sirenStates)
	end
end

local function bindAllSirens()
	table.clear(sirenStates)
	victoryAnnounced = false

	local folder = getSirensFolder()
	if not folder then
		return
	end

	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("Model") then
			local sirenId = child:GetAttribute("SirenId")
			local countryId = child:GetAttribute("CountryId")
			local idx = child:GetAttribute("Index")
			local mode = child:GetAttribute("Mode")
			if typeof(sirenId) == "string" and typeof(countryId) == "string" and typeof(idx) == "number" then
				local state: SirenState = {
					sirenId = sirenId,
					countryId = countryId,
					index = idx,
					active = false,
					destroyed = false,
					mode = if typeof(mode) == "string" then mode else SirenConfig.COUNTRIES[countryId].defaultMode,
					health = SirenConfig.SIREN_MAX_HEALTH,
					maxHealth = SirenConfig.SIREN_MAX_HEALTH,
				}
				sirenStates[sirenId] = state
				updateSirenModelVisuals(child, state)

				local controlBox = child:FindFirstChild("ControlBox")
				if controlBox then
					local prompt = controlBox:FindFirstChild("SirenTogglePrompt")
					if prompt and prompt:IsA("ProximityPrompt") then
						prompt.Triggered:Connect(function(player: Player)
							local st = sirenStates[sirenId]
							if not st or st.destroyed then
								return
							end
							st.active = not st.active
							updateSirenModelVisuals(child, st)
							broadcastAllStates(nil)
							local country = SirenConfig.COUNTRIES[st.countryId]
							alertBroadcastRemote:FireAllClients({
								title = string.upper(country.code) .. " SIREN #" .. tostring(st.index),
								message = player.DisplayName
									.. (if st.active then " activated " else " silenced ")
									.. country.name
									.. " (" .. st.mode .. ")",
								color = country.accentColor,
							})
						end)
					end
				end
			end
		end
	end

	broadcastAllStates(nil)
end

-- Bind Central Dispatch Desk prompt
local staticWorld = Workspace:FindFirstChild("StaticWorld")
if staticWorld then
	local desk = staticWorld:FindFirstChild("DispatchDesk")
	if desk then
		local openPrompt = desk:FindFirstChild("OpenDispatchPrompt")
		if openPrompt and openPrompt:IsA("ProximityPrompt") then
			openPrompt.Triggered:Connect(function(player: Player)
				alertBroadcastRemote:FireClient(player, {
					openDispatch = true,
				})
			end)
		end
	end
end

bindAllSirens()

onWorldRebuilt.Event:Connect(function()
	bindAllSirens()
end)

Players.PlayerAdded:Connect(function(player: Player)
	task.defer(function()
		broadcastAllStates(player)
	end)
end)

sirenCommandRemote.OnServerEvent:Connect(function(player: Player, action: any, payload: any)
	if typeof(action) ~= "string" then
		return
	end
	local folder = getSirensFolder()
	if not folder then
		return
	end

	if action == "toggle_country" and typeof(payload) == "string" then
		local country = SirenConfig.COUNTRIES[payload]
		if not country then
			return
		end
		local anyIntact = false
		local anyActive = false
		for _, st in pairs(sirenStates) do
			if st.countryId == payload and not st.destroyed then
				anyIntact = true
				if st.active then
					anyActive = true
				end
			end
		end
		if not anyIntact then
			return
		end
		local targetActive = not anyActive
		for sirenId, st in pairs(sirenStates) do
			if st.countryId == payload and not st.destroyed then
				st.active = targetActive
				local model = folder:FindFirstChild(sirenId)
				if model and model:IsA("Model") then
					updateSirenModelVisuals(model, st)
				end
			end
		end
		broadcastAllStates(nil)
		alertBroadcastRemote:FireAllClients({
			title = string.upper(country.name) .. (if targetActive then " ALERT" else " STAND DOWN"),
			message = player.DisplayName
				.. (if targetActive then " activated " else " silenced ")
				.. country.name
				.. " sirens (" .. country.sirenModel .. ")",
			color = country.accentColor,
		})
	elseif action == "set_mode" and typeof(payload) == "table" then
		local countryId = payload.countryId
		local requestedMode = payload.mode
		if typeof(countryId) ~= "string" then
			return
		end
		local country = SirenConfig.COUNTRIES[countryId]
		if not country then
			return
		end
		local nextMode = country.defaultMode
		if typeof(requestedMode) == "string" and table.find(country.modes, requestedMode) then
			nextMode = requestedMode
		else
			-- Cycle to next mode
			local currentMode = country.defaultMode
			for _, st in pairs(sirenStates) do
				if st.countryId == countryId then
					currentMode = st.mode
					break
				end
			end
			local idx = table.find(country.modes, currentMode) or 1
			local nextIdx = (idx % #country.modes) + 1
			nextMode = country.modes[nextIdx]
		end
		for sirenId, st in pairs(sirenStates) do
			if st.countryId == countryId then
				st.mode = nextMode
				local model = folder:FindFirstChild(sirenId)
				if model and model:IsA("Model") then
					updateSirenModelVisuals(model, st)
				end
			end
		end
		broadcastAllStates(nil)
	elseif action == "toggle_siren" and typeof(payload) == "string" then
		local st = sirenStates[payload]
		if not st or st.destroyed then
			return
		end
		st.active = not st.active
		local model = folder:FindFirstChild(payload)
		if model and model:IsA("Model") then
			updateSirenModelVisuals(model, st)
		end
		broadcastAllStates(nil)
	elseif action == "activate_all" then
		local count = 0
		for sirenId, st in pairs(sirenStates) do
			if not st.destroyed then
				st.active = true
				count += 1
				local model = folder:FindFirstChild(sirenId)
				if model and model:IsA("Model") then
					updateSirenModelVisuals(model, st)
				end
			end
		end
		if count > 0 then
			broadcastAllStates(nil)
			alertBroadcastRemote:FireAllClients({
				title = "GLOBAL EMERGENCY",
				message = player.DisplayName .. " activated all " .. tostring(count) .. " intact world sirens!",
				color = Color3.fromRGB(240, 82, 72),
			})
		end
	elseif action == "silence_all" then
		for sirenId, st in pairs(sirenStates) do
			st.active = false
			local model = folder:FindFirstChild(sirenId)
			if model and model:IsA("Model") then
				updateSirenModelVisuals(model, st)
			end
		end
		broadcastAllStates(nil)
		alertBroadcastRemote:FireAllClients({
			title = "ALL CLEAR",
			message = player.DisplayName .. " silenced all sirens.",
			color = Color3.fromRGB(80, 196, 130),
		})
	end
end)

teleportRemote.OnServerEvent:Connect(function(player: Player, targetPayload: any)
	if typeof(targetPayload) ~= "string" then
		return
	end
	local targetPos = Vector3.new(0, 6, 16)
	if targetPayload ~= "PLAZA" then
		local countryId, spotIdxStr = string.match(targetPayload, "^([A-Z]+):(%d+)$")
		local resolvedId = if countryId then countryId else targetPayload
		local spotIdx = if spotIdxStr then tonumber(spotIdxStr) else 1
		local country = SirenConfig.COUNTRIES[resolvedId]
		if not country then
			return
		end
		local spot = if country.spots and spotIdx then country.spots[spotIdx] else nil
		if spot then
			targetPos = spot.center + Vector3.new(0, 6, 0)
		else
			targetPos = country.zoneCenter + Vector3.new(0, 6, 0)
		end
	end
	local char = player.Character
	if not char then
		return
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		hrp.CFrame = CFrame.new(targetPos)
	end
end)

sirenDamageRequest.Event:Connect(function(sirenId: string, damage: number, attackerPlayer: Player?)
	local st = sirenStates[sirenId]
	if not st or st.destroyed then
		return
	end
	local folder = getSirensFolder()
	if not folder then
		return
	end
	local model = folder:FindFirstChild(sirenId)
	if not model or not model:IsA("Model") then
		return
	end

	st.health = math.max(0, st.health - damage)
	if st.health <= 0 then
		st.destroyed = true
		st.active = false
		updateSirenModelVisuals(model, st)
		broadcastAllStates(nil)

		local country = SirenConfig.COUNTRIES[st.countryId]
		local modelNameAttr = model:GetAttribute("ModelName")
		local modelLabel = if typeof(modelNameAttr) == "string" then modelNameAttr else country.sirenModel
		local byName = if attackerPlayer then attackerPlayer.DisplayName else "A tornado"
		alertBroadcastRemote:FireAllClients({
			title = "SIREN DESTROYED",
			message = byName .. " tore down " .. country.name .. " #" .. tostring(st.index) .. " (" .. modelLabel .. ")!",
			color = Color3.fromRGB(255, 118, 56),
		})

		-- Check if all sirens are destroyed
		local intactCount = 0
		for _, entry in pairs(sirenStates) do
			if not entry.destroyed then
				intactCount += 1
			end
		end
		if intactCount == 0 and not victoryAnnounced then
			victoryAnnounced = true
			alertBroadcastRemote:FireAllClients({
				title = "GLOBAL SILENCE ACHIEVED",
				message = "All "
					.. tostring(SirenConfig.getTotalSirenCount())
					.. " world sirens have been obliterated! Click Rebuild World to play again.",
				color = Color3.fromRGB(250, 204, 64),
				victory = true,
			})
		end
	else
		updateSirenModelVisuals(model, st)
	end
end)
