-- Check for table that is shared between executions.
if not shared then
	return warn("No shared, no script.")
end

-- Remove the previous run before starting a new one.
if shared.HewanAuto and shared.HewanAuto.detach then
	shared.HewanAuto.detach()
end

local HewanAuto = { alive = true, connections = {}, catch = false, claim = false, sell = false }
shared.HewanAuto = HewanAuto

-- Constants.
local RARITIES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
local SIZES = { "Tiny", "Small", "Medium", "Big", "Large", "Huge", "Giant", "Massive", "Titan", "Colossal", "Behemoth", "Godly" }
local SELL_SIZE_LIMIT = 5
local SELL_RARITY_LIMIT = 5
local SELL_INTERVAL = 15
local CLAIM_INTERVAL = 120
local BAG_MAX = 60
local MAX_FAILS = 5

-- The game allows one shot per 2.5 seconds, the delay only grows when refused.
local SHOT_COOLDOWN = 2.55
local SHOT_COOLDOWN_MAX = 3.2

-- Valley shape and zone requirements, taken from the game's Config module.
local HALF_WIDTH = 60
local FLOOR_Y = -24
local START_Z = -6
local ZONE_LENGTH = 160
local FULL_RANGE = 8e12
local ZONE_REQUIREMENTS = { 0, 1e3, 1e4, 7.5e4, 5e5, 4e6, 3e7, 2.5e8, 2e9, 1.6e10, 1.3e11, 1e12 }

-- Blox Pass goals, a mission can only be claimed once its goal is met.
local PASS_MAX = 30
local PASS_STEP = 10
local PASS_MISSIONS = {
	D = { { "login", 1 }, { "secs", 600 }, { "shots", 10 } },
	W = { { "days", 5 }, { "secs", 10800 }, { "shots", 200 } },
}
local DAILY_ZONE = 25200

local RARITY_COLORS = {
	Common = Color3.fromRGB(205, 214, 224),
	Uncommon = Color3.fromRGB(120, 230, 95),
	Rare = Color3.fromRGB(80, 170, 255),
	Epic = Color3.fromRGB(190, 95, 255),
	Legendary = Color3.fromRGB(255, 196, 45),
	Mythic = Color3.fromRGB(255, 70, 105),
	Secret = Color3.fromRGB(226, 222, 242),
}

local THEME = {
	window = Color3.fromRGB(24, 26, 31),
	panel = Color3.fromRGB(38, 42, 50),
	accent = Color3.fromRGB(46, 160, 110),
	warning = Color3.fromRGB(200, 120, 40),
	text = Color3.fromRGB(236, 238, 242),
	muted = Color3.fromRGB(158, 165, 178),
}

-- Name, rarity, income, scale, speed, float.
local ANIMALS = {
	SakuraPeacock = { "Sakura Peacock", "Secret", 1e11, 0.966, 1.1, 0 },
	GroveBear = { "Grove Bear", "Secret", 1.2e11, 1.344, 0.95, 0 },
	MagmaPangolin = { "Magma Pangolin", "Secret", 1.5e11, 1.281, 1.05, 0 },
	MoonlightMoth = { "Moonlight Moth", "Secret", 1.8e11, 1.029, 1.15, 3 },
	CoralManta = { "Coral Manta", "Secret", 2.2e11, 1.05, 1.2, 2 },
	BloodMegalodon = { "Blood Megalodon", "Secret", 3e11, 1.05, 1.25, 3 },
	RedKraken = { "KRAKEN MERAH", "Secret", 5e12, 0.9184, 0.94, 2.5 },
	ElMaja = { "El Maja", "Secret", 1e12, 1.05, 1.15, 2.5 },
	HellImp = { "Kuda Arwah", "Common", 2.2e11, 1.05, 1.3, 0 },
	EmberBat = { "Kalajengking Magma", "Uncommon", 5.2e11, 1.05, 1.4, 0 },
	FlameSkull = { "Minos Abyss", "Epic", 2.2e12, 1.05, 1.2, 0 },
	DoomKnight = { "Cerberus Bara", "Legendary", 7e12, 1.05, 1, 0 },
	DemonLord = { "Naga Obsidian", "Mythic", 1.8e13, 1.05, 1.1, 0 },
	SangPengintai = { "Sang Pengintai", "Common", 2.2e11, 1.05, 1.05, 0 },
	MeteorBeetle = { "Meteor Beetle", "Common", 1.8e10, 1.3125, 1.1, 0 },
	StarAxolotl = { "Star Axolotl", "Uncommon", 4.4e10, 1.47, 1.2, 0 },
	NebulaPanther = { "Nebula Panther", "Epic", 1.8e11, 1.4175, 1.5, 0 },
	CometBull = { "Comet Bull", "Legendary", 6e11, 1.575, 1.2, 0 },
	MoonOwl = { "Moon Owl", "Mythic", 1.5e12, 1.1025, 1.2, 4 },
	Pocong = { "Pocong", "Common", 1500000000, 0.9975, 1.2, 0 },
	Genderuwo = { "Genderuwo", "Uncommon", 3600000000, 1.1025, 0.9, 0 },
	PumpkinDemon = { "Pumpkin Demon", "Rare", 7500000000, 1.1025, 1.3, 0 },
	SkeletonKnight = { "Skeleton Knight", "Epic", 1.5e10, 1.1025, 1.1, 0 },
	GrimReaper = { "Grim Reaper", "Legendary", 5e10, 1.26, 1.1, 2.5 },
	CaveVampire = { "Cave Vampire", "Common", 120000000, 0.9975, 1.3, 3 },
	SteelRhino = { "Steel Rhino", "Uncommon", 300000000, 1.155, 1.2, 0 },
	CrystalKong = { "Crystal Kong", "Rare", 600000000, 1.05, 0.9, 0 },
	DemonMantis = { "Demon Mantis", "Epic", 1200000000, 1.05, 1.3, 0 },
	CrystalRex = { "Crystal Rex", "Legendary", 4000000000, 1.2075, 1.1, 0 },
	SkyDeer = { "Sky Deer", "Common", 10000000, 0.945, 1.5, 0 },
	HolyElephant = { "Holy Elephant", "Uncommon", 25000000, 1.05, 0.8, 0 },
	HolyLion = { "Holy Lion", "Rare", 50000000, 1.1025, 1.3, 0 },
	Garuda = { "Garuda", "Epic", 100000000, 0.9975, 1.3, 3 },
	WarAngel = { "War Angel", "Legendary", 300000000, 1.1025, 1.1, 3 },
	GarudaBadai = { "Garuda Badai", "Mythic", 750000000, 1.05, 1.2, 0 },
	LavaLizard = { "Lava Lizard", "Common", 800000, 1.045, 1.2, 0 },
	EmberSpider = { "Ember Spider", "Uncommon", 2000000, 1.155, 1.3, 0 },
	MoltenGolem = { "Molten Golem", "Rare", 4000000, 1.265, 0.7, 0 },
	InfernoDemon = { "Inferno Demon", "Epic", 8000000, 1.21, 1.1, 3 },
	HellCerberus = { "Cerberus", "Legendary", 25000000, 1.65, 1.5, 0 },
	NagaMerah = { "Naga Merah", "Mythic", 60000000, 1.05, 1, 0 },
	KingCrab = { "King Crab", "Common", 100000, 0.864, 1.1, 0 },
	Angler = { "Demon Angler", "Uncommon", 250000, 0.96, 1, 2.5 },
	Megalodon = { "Megalodon", "Rare", 500000, 1.26, 1.5, 3 },
	Kraken = { "Kraken", "Epic", 900000, 1.26, 0.8, 2.5 },
	Leviathan = { "Leviathan", "Legendary", 2500000, 1.4375, 1.1, 1.5 },
	NagaPasang = { "Naga Pasang", "Mythic", 6000000, 1.05, 1.2, 1.5 },
	Chick = { "Chicken", "Common", 1, 2.338, 1.1, 0 },
	Bunny = { "Bunny", "Common", 3, 2.282, 1.4, 0 },
	Sheep = { "Fluffy Sheep", "Uncommon", 6, 3.268, 0.9, 0 },
	Cow = { "Dairy Cow", "Rare", 12, 3.426, 0.8, 0 },
	Deer = { "Antler Deer", "Epic", 30, 2.584, 1.3, 0 },
	Horse = { "Wild Horse", "Legendary", 75, 2.882, 1.6, 0 },
	Fox = { "Fox", "Rare", 8, 1.5225, 1.5, 0 },
	DesertFox = { "Fennec Fox", "Common", 15, 1.3255, 1.6, 0 },
	Camel = { "Desert Camel", "Uncommon", 40, 1.7677, 0.9, 0 },
	Hyena = { "Spotted Hyena", "Rare", 90, 1.8007, 1.3, 0 },
	SandSnake = { "Sand Viper", "Epic", 200, 1.7523, 0.9, 0 },
	DesertScorpion = { "Desert Scorpion", "Legendary", 450, 1.6995, 1.1, 0 },
	Zebra = { "Zebra", "Common", 12, 1.6675, 1.4, 0 },
	Giraffe = { "Giraffe", "Uncommon", 35, 1.8125, 0.9, 0 },
	Lion = { "Lion", "Rare", 90, 1.8125, 1.3, 0 },
	Rhino = { "Rhino", "Epic", 300, 2.1025, 1, 0 },
	Penguin = { "Frost Penguin", "Common", 120, 1.6284, 1, 0 },
	SnowFox = { "Arctic Fox", "Uncommon", 350, 1.8929, 1.6, 0 },
	Owl = { "Snow Owl", "Rare", 700, 1.6997, 0.9, 0 },
	Wolf = { "Frost Wolf", "Epic", 1400, 2.07, 1.5, 0 },
	PolarBear = { "Glacier Bear", "Legendary", 3000, 2.0838, 0.9, 0 },
	Mammoth = { "Frost Mammoth", "Legendary", 3000, 2.465, 0.7, 0 },
	Pegasus = { "Azure Pegasus", "Common", 1500, 1.474, 1.5, 0 },
	StormGriffin = { "Storm Griffin", "Uncommon", 3500, 1.3343, 1.2, 0 },
	BluePhoenix = { "Azure Phoenix", "Rare", 6000, 1.3024, 1.2, 3 },
	RoyalMino = { "Royal Minotaur", "Epic", 10000, 1.7875, 0.8, 0 },
	FrostHydra = { "Frost Hydra", "Legendary", 18000, 1.562, 0.8, 0 },
	AzureDragon = { "Azure Dragon", "Mythic", 35000, 1.408, 1, 0 },
	Frog = { "Venom Toad", "Common", 1200, 1.8125, 1.3, 0 },
	Croc = { "Bog Croc King", "Uncommon", 3500, 2.03, 0.9, 0 },
	ShroomOx = { "Spore Ox", "Epic", 9000, 2.175, 0.8, 0 },
	Hydra = { "Swamp Hydra", "Legendary", 30000, 2.465, 0.6, 0 },
	Kirin = { "Coral Kirin", "Common", 12000, 1.5818, 1.3, 0 },
	Fenrir = { "Tidal Fenrir", "Uncommon", 28000, 1.617, 1.4, 0 },
	Basilisk = { "Reef Basilisk", "Rare", 50000, 1.562, 1.1, 0 },
	DragonTurtle = { "Dragon Turtle", "Epic", 90000, 1.6357, 0.8, 0 },
	Qilin = { "Ocean Qilin", "Legendary", 200000, 1.661, 1.2, 0 },
	GuritaPeti = { "Gurita Peti", "Mythic", 500000, 1.05, 0.9, 0 },
	Crab = { "Abyss Crab", "Common", 12000, 1.9575, 1.2, 0 },
	Turtle = { "Dread Turtle", "Rare", 35000, 2.1025, 0.8, 0 },
	Shark = { "Ghost Shark", "Epic", 90000, 2.175, 1.4, 0 },
	Whale = { "Dread Whale", "Legendary", 300000, 2.61, 0.6, 3 },
	EmberBoar = { "Hell Boar", "Uncommon", 120000, 2.03, 1.3, 0 },
	LavaRam = { "Lava Ram", "Rare", 350000, 2.175, 1.2, 0 },
	Golem = { "Magma Golem", "Epic", 900000, 2.3925, 0.6, 0 },
	FireDragon = { "Inferno Dragon", "Mythic", 3000000, 2.6825, 0.8, 5 },
	Scorpion = { "Scorpion King", "Rare", 1200000, 2.1025, 1.2, 0 },
	PrismWolf = { "Prism Werewolf", "Epic", 3500000, 2.2475, 1.3, 0 },
	GemStag = { "Crystal Stag", "Legendary", 9000000, 2.3925, 1.1, 0 },
	GemDragon = { "Crystal Dragon", "Mythic", 30000000, 2.755, 0.8, 5 },
	StarJelly = { "Eye of the Void", "Rare", 12000000, 2.1025, 0.8, 5 },
	VoidPanther = { "Void Panther", "Epic", 35000000, 2.2475, 1.6, 0 },
	Serpent = { "Void Serpent", "Legendary", 90000000, 2.61, 0.8, 0 },
	Phoenix = { "Galaxy Phoenix", "Mythic", 300000000, 2.61, 0.9, 7 },
	BoneHound = { "Bone Hound", "Rare", 120000000, 2.175, 1.5, 0 },
	PumpkinSpider = { "Pumpkin Spider", "Epic", 350000000, 2.32, 1.3, 0 },
	VampireBat = { "Vampire Bat", "Legendary", 900000000, 2.465, 1.1, 6 },
	Nightmare = { "Nightmare Steed", "Mythic", 3000000000, 2.6825, 1.4, 0 },
	MutantRat = { "Mutant Rat", "Epic", 1200000000, 2.175, 1.5, 0 },
	PlagueVulture = { "Plague Vulture", "Legendary", 3500000000, 2.3925, 1, 6 },
	AcidMantis = { "Acid Mantis", "Mythic", 9000000000, 2.5375, 1.1, 0 },
	ToxicRex = { "Toxic Rex", "Secret", 3e10, 2.9, 0.9, 0 },
	HellGoat = { "Hell Goat", "Epic", 1.2e10, 2.32, 1.2, 0 },
	Gargoyle = { "Blood Gargoyle", "Legendary", 3.5e10, 2.465, 0.9, 5 },
	Cerberus = { "Cerberus", "Mythic", 9e10, 2.755, 1.2, 0 },
	DemonDragon = { "Demon Dragon", "Secret", 3e11, 2.9725, 0.8, 6 },
	ObsidianLion = { "Obsidian Lion King", "Legendary", 1.2e11, 2.5375, 1.2, 0 },
	ThunderGriffin = { "Thunder Griffin", "Mythic", 3.5e11, 2.6825, 1, 6 },
	TitanKong = { "Titan Kong", "Secret", 9e11, 2.9725, 0.7, 0 },
	OmegaDragon = { "Omega Dragon", "Secret", 3e12, 3.19, 0.8, 7 },
	SnowGriffin = { "Candy Griffin", "Exclusive", 25000, 2.32, 1, 0 },
}

-- Services.
local playersService = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local userInputService = game:GetService("UserInputService")
local coreGui = game:GetService("CoreGui")

-- State.
local localPlayer = playersService.LocalPlayer
local targets = { Legendary = true, Mythic = true, Secret = true }
local sellLimit = 3
local sellConfirmAt = 0
local tracked = {}
local skipped = {}
local logLines = {}
local profile = nil
local pending = { offline = true, mail = true }
local caught, sold, failStreak = 0, 0, 0
local shotDelay = SHOT_COOLDOWN
local ui = {}

---@param signal RBXScriptSignal
---@param callback function
local function connect(signal, callback)
	table.insert(HewanAuto.connections, signal:Connect(callback))
end

---@param text string
local function setStatus(text)
	if ui.status then
		ui.status.Text = text
	end
end

---@param text string
local function addLog(text)
	table.insert(logLines, 1, os.date("%H:%M ") .. text)
	logLines[31] = nil
	if ui.log then
		ui.log.Text = table.concat(logLines, "\n")
	end
end

---Send one action the same way the game's own buttons do.
---@return boolean, any
local function act(...)
	return pcall(function(...)
		return replicatedStorage.Remotes.Action:InvokeServer(...)
	end, ...)
end

-- ===== Motion, same formula as the game so far animals work too =====

---@param motion table
---@param x number
---@return number
local function getDepth(motion, x)
	if x <= -38 then
		return motion.D0
	elseif x >= 38 then
		return motion.D1
	end

	local from, to, t = motion.D0, motion.CD, (x + 38) / 38
	if x >= 0 then
		from, to, t = motion.CD, motion.D1, x / 38
	end
	return from + (to - from) * (t * t * t * (t * (t * 6 - 15) + 10))
end

---@param instance Instance
---@param animal table
---@return table
local function buildMotion(instance, animal)
	local models = replicatedStorage:FindFirstChild("PetModels")
	local model = models and models:FindFirstChild(instance:GetAttribute("A"))
	local height = (model and model:GetAttribute("Height") or 6) * animal[4]
	local reach = (model and model:GetAttribute("Reach") or 4) * animal[4]
	local edge = HALF_WIDTH + 2 + reach * 0.85
	local seed = instance:GetAttribute("Seed")

	local motion = {
		seed = seed,
		height = height,
		float = animal[6],
		T0 = instance:GetAttribute("T0"),
		Dir = instance:GetAttribute("Dir"),
		D0 = instance:GetAttribute("D0"),
		CD = instance:GetAttribute("CD"),
		D1 = instance:GetAttribute("D1"),
		edge = edge,
		step = 2 * edge / 48,
		lengths = { 0 },
	}

	local hash = math.sin(seed * 12.9898 + 78.233) * 43758.5453
	hash = hash - math.floor(hash)
	motion.speed = math.clamp((9 + 0.25 * height) * animal[5] ^ 0.5, 11, 18.5) * (0.94 + hash * 0.12)

	local lastX, lastDepth = -edge, motion.D0
	for index = 1, 48 do
		local x = -edge + index * motion.step
		local depth = getDepth(motion, x)
		motion.lengths[index + 1] = motion.lengths[index] + math.sqrt((x - lastX) ^ 2 + (depth - lastDepth) ^ 2)
		lastX, lastDepth = x, depth
	end

	-- Some event animals fall from the sky first and stand still.
	local drop = instance:GetAttribute("Drop")
	motion.go = drop and drop + 2.6 or nil
	motion.endsAt = motion.T0 + motion.lengths[49] / motion.speed
	return motion
end

---@param motion table
---@param now number
---@return Vector3, number
local function getPosition(motion, now)
	if motion.go and now < motion.go then
		now = motion.go
	end

	local lengths = motion.lengths
	local travelled = math.clamp((now - motion.T0) * motion.speed, 0, lengths[49])
	local low, high = 1, 49
	while high - low > 1 do
		local middle = math.floor((low + high) / 2)
		if lengths[middle] <= travelled then
			low = middle
		else
			high = middle
		end
	end

	local part = (travelled - lengths[low]) / (lengths[high] - lengths[low])
	local x = -motion.edge + (low - 1 + part) * motion.step
	local depth = getDepth(motion, x)
	local lift = motion.float > 0 and motion.float + math.sin(now * 1.6 + motion.seed) * 1.2 or 0
	return Vector3.new(motion.Dir * x, FLOOR_Y + lift, START_Z - depth), depth
end

---How deep into the valley the player's Range can hit.
---@return number
local function getReachDistance()
	local range = localPlayer:GetAttribute("Range") or 0

	for zone = #ZONE_REQUIREMENTS, 1, -1 do
		local required = ZONE_REQUIREMENTS[zone]
		if required <= range then
			local nextRequired = ZONE_REQUIREMENTS[zone + 1] or FULL_RANGE
			local progress = math.clamp((range - required) / (nextRequired - required), 0, 1)
			return (zone - 1) * ZONE_LENGTH + ZONE_LENGTH * (progress * 0.45 + 0.55)
		end
	end

	return ZONE_LENGTH * 0.5
end

-- ===== Profile =====

---The game only sends the profile on change, so read the current one once.
local function findProfile()
	if not getgc then
		return
	end

	local best = nil
	for _, value in ipairs(getgc(true)) do
		if type(value) == "table" then
			local now = rawget(value, "Now")
			if
				type(now) == "number"
				and type(rawget(value, "Pets")) == "table"
				and type(rawget(value, "Settings")) == "table"
				and rawget(value, "Gun")
				and (not best or now > best.Now)
			then
				best = value
			end
		end
	end
	profile = profile or best
end

---@return table
local function getBag()
	local bag = {}
	for _, pet in pairs(profile and profile.Pets or {}) do
		if type(pet) == "table" and not pet.p then
			table.insert(bag, pet)
		end
	end
	return bag
end

---@param pet table
---@return string
local function describePet(pet)
	local animal = ANIMALS[pet.a]
	local mutation = pet.m and pet.m ~= "None" and pet.m .. " " or ""
	return string.format("%s%s (%s, %s)", mutation, animal and animal[1] or tostring(pet.a), tostring(pet.s), animal and animal[2] or "?")
end

-- ===== Catching =====

---@param instance Instance
local function addAnimal(instance)
	local animal = ANIMALS[instance:GetAttribute("A")]
	if not animal then
		return
	end

	local success, motion = pcall(buildMotion, instance, animal)
	if success then
		tracked[instance.Name] = {
			id = instance.Name,
			name = animal[1],
			rarity = animal[2],
			order = table.find(RARITIES, animal[2]) or 0,
			income = animal[3],
			motion = motion,
		}
	end
end

---The game only lets you shoot from this strip in front of the valley.
---@return boolean
local function isOnShootLine()
	local character = localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end

	local position = root.Position
	return math.abs(position.X) <= 60 and position.Z >= -3 and position.Z <= 16.4 and position.Y > -2 and position.Y < 12
end

---Best animal that the game itself would accept as a hit right now.
---@return table?
local function pickTarget()
	local now = workspace:GetServerTimeNow()
	local reach = getReachDistance() + 6
	local best = nil

	for id, entry in pairs(tracked) do
		local motion = entry.motion
		local active = now > motion.T0 and now < motion.endsAt and not (motion.go and now < motion.go)

		if targets[entry.rarity] and active and (skipped[id] or 0) < os.clock() then
			local position, depth = getPosition(motion, now)
			if depth <= reach and math.abs(position.X) < HALF_WIDTH - 1 then
				if
					not best
					or entry.order > best.order
					or (entry.order == best.order and entry.income > best.income)
				then
					best = entry
				end
			end
		end
	end

	return best
end

local updateButtons

---@return number
local function catchStep()
	if not isOnShootLine() then
		setStatus("Berdiri di garis tembak dulu")
		return 1
	end
	if #getBag() >= BAG_MAX then
		setStatus("Tas penuh, jual atau pasang pet dulu")
		return 2
	end

	local target = pickTarget()
	if not target then
		setStatus("Menunggu hewan target...")
		return 0.1
	end

	setStatus("Menembak " .. target.name)
	skipped[target.id] = os.clock() + 4
	local startedAt = os.clock()
	local success, result = act("Shoot", target.id)
	if not HewanAuto.alive then
		return 0
	end

	if success and type(result) == "table" and result.Pet then
		caught = caught + 1
		failStreak = 0
		addLog("Dapat " .. describePet(result.Pet))
	else
		failStreak = failStreak + 1
		shotDelay = math.min(shotDelay + 0.1, SHOT_COOLDOWN_MAX)
		local reason = success and type(result) == "table" and result.Fail or "tidak ada jawaban server"
		addLog("Gagal " .. target.name .. ": " .. tostring(reason))

		-- Repeated refusals mean something is wrong, do not keep sending.
		if failStreak >= MAX_FAILS then
			HewanAuto.catch = false
			failStreak = 0
			updateButtons()
			setStatus("Auto tangkap berhenti, gagal " .. MAX_FAILS .. "x")
		end
	end

	-- Count from the moment of the shot, so ping does not slow it down.
	return math.max(0.05, shotDelay - (os.clock() - startedAt))
end

-- ===== Claiming =====

---@param experience number
---@return number
local function getPassLevel(experience)
	local level = 0
	while level < PASS_MAX and PASS_STEP * (level + 1) * (level + 2) / 2 <= experience do
		level = level + 1
	end
	return level
end

local function claimPass()
	local success, info = act("BloxPass", "Get")
	if not success or type(info) ~= "table" then
		return
	end

	local claimedMission = false
	for box, missions in pairs(PASS_MISSIONS) do
		local progress = info[box] or {}
		for index, mission in ipairs(missions) do
			local done = bit32.btest(progress.C or 0, bit32.lshift(1, index - 1))
			if not done and (progress[mission[1]] or 0) >= mission[2] then
				local claimed, result = act("BloxPass", "Mission", box, index)
				if claimed and result then
					claimedMission = true
					addLog("Klaim misi Blox Pass")
				end
				task.wait(1)
			end
		end
	end

	-- Mission XP can unlock new levels, so read the pass again.
	if claimedMission then
		success, info = act("BloxPass", "Get")
		if not success or type(info) ~= "table" then
			return
		end
	end

	for level = 1, getPassLevel(info.X or 0) do
		local bit = bit32.lshift(1, level - 1)
		local freeLeft = not bit32.btest(info.F or 0, bit)
		local premiumLeft = info.Pre and not bit32.btest(info.E or 0, bit)

		if freeLeft or premiumLeft then
			local claimed, rewards = act("BloxPass", "All")
			if claimed and type(rewards) == "table" and #rewards > 0 then
				addLog("Klaim " .. #rewards .. " hadiah Blox Pass")
			end
			return
		end
	end
end

local function claimStep()
	if pending.offline then
		pending.offline = false
		local success, result = act("ClaimOffline")
		if success and result then
			addLog("Klaim uang offline")
		end
		task.wait(1)
	end

	local daily = profile and profile.Daily
	if daily and daily.Day and math.floor((workspace:GetServerTimeNow() + DAILY_ZONE) / 86400) > daily.Day then
		local success, result = act("Daily")
		if success and result then
			addLog("Klaim hadiah harian")
		end
		task.wait(1)
	end

	if pending.mail then
		pending.mail = false
		local success, result = act("Mail", "ClaimAll")
		if success and type(result) == "table" and result.Ok then
			addLog("Klaim semua mail")
		end
		task.wait(1)
	end

	claimPass()
end

-- ===== Selling =====

---Only plain pets are sold, anything locked, mutated or big is kept.
local function sellStep()
	local ids = {}
	for _, pet in ipairs(getBag()) do
		local animal = ANIMALS[pet.a]
		local order = animal and table.find(RARITIES, animal[2])
		local size = table.find(SIZES, pet.s)

		if order and size and order <= sellLimit and size <= SELL_SIZE_LIMIT and pet.m == "None" and not pet.k then
			table.insert(ids, pet.id)
		end
	end
	if #ids == 0 then
		return
	end

	local success, result = act("Sell", ids)
	if success and result then
		sold = sold + #ids
		addLog("Jual " .. #ids .. " pet")
	end
end

-- ===== Interface =====

---@param className string
---@param properties table
---@param parent Instance?
---@return Instance
local function create(className, properties, parent)
	local instance = Instance.new(className)
	for property, value in pairs(properties) do
		instance[property] = value
	end
	instance.Parent = parent
	return instance
end

---@param parent Instance
---@param text string
---@param position UDim2
---@param size UDim2
---@param callback function
---@return Instance
local function createButton(parent, text, position, size, callback)
	local button = create("TextButton", {
		BackgroundColor3 = THEME.panel,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamMedium,
		Position = position,
		Size = size,
		Text = text,
		TextColor3 = THEME.text,
		TextSize = 12,
	}, parent)
	create("UICorner", { CornerRadius = UDim.new(0, 6) }, button)
	connect(button.Activated, callback)
	return button
end

---@param parent Instance
---@param text string
---@param position UDim2
---@param size UDim2
---@return Instance
local function createLabel(parent, text, position, size)
	return create("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Position = position,
		Size = size,
		Text = text,
		TextColor3 = THEME.text,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
end

updateButtons = function()
	ui.catch.BackgroundColor3 = HewanAuto.catch and THEME.accent or THEME.panel
	ui.claim.BackgroundColor3 = HewanAuto.claim and THEME.accent or THEME.panel

	local confirming = os.clock() < sellConfirmAt
	ui.sell.BackgroundColor3 = HewanAuto.sell and THEME.accent or confirming and THEME.warning or THEME.panel
	ui.sell.Text = confirming and not HewanAuto.sell and "Yakin? Ketuk lagi" or "Auto jual"
	ui.sellLimit.Text = "Jual sampai: " .. RARITIES[sellLimit]
	ui.sellLimit.TextColor3 = RARITY_COLORS[RARITIES[sellLimit]]

	for name, chip in pairs(ui.chips) do
		chip.BackgroundColor3 = targets[name] and THEME.panel or THEME.window
		chip.TextColor3 = targets[name] and RARITY_COLORS[name] or THEME.muted
		chip.Text = (targets[name] and "✓ " or "") .. name
	end
end

---Dragging works for both touch and mouse.
---@param handle Instance
---@param target Instance
local function makeDraggable(handle, target)
	local dragInput, dragStart, startPosition = nil, nil, nil

	connect(handle.InputBegan, function(input)
		local inputType = input.UserInputType
		if inputType == Enum.UserInputType.Touch or inputType == Enum.UserInputType.MouseButton1 then
			dragInput, dragStart, startPosition = input, input.Position, target.Position
		end
	end)
	connect(userInputService.InputChanged, function(input)
		if not dragInput then
			return
		end

		local isMouse = input.UserInputType == Enum.UserInputType.MouseMovement
			and dragInput.UserInputType == Enum.UserInputType.MouseButton1
		if input == dragInput or isMouse then
			local delta = input.Position - dragStart
			target.Position = startPosition + UDim2.new(0, delta.X, 0, delta.Y)
		end
	end)
	connect(userInputService.InputEnded, function(input)
		if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragInput = nil
		end
	end)
end

local function buildInterface()
	local success, parent = pcall(function()
		return gethui()
	end)

	ui.gui = create("ScreenGui", {
		Name = "HewanAuto",
		DisplayOrder = 999,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, success and parent or coreGui)

	ui.window = create("Frame", {
		Active = true,
		BackgroundColor3 = THEME.window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.new(0, 170, 0, 50),
		Size = UDim2.new(0, 300, 0, 316),
	}, ui.gui)
	create("UICorner", { CornerRadius = UDim.new(0, 10) }, ui.window)

	local header = create("Frame", {
		Active = true,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 36),
	}, ui.window)
	createLabel(header, "Tembak Hewan Auto", UDim2.new(0, 12, 0, 0), UDim2.new(1, -90, 1, 0)).TextSize = 14

	ui.opener = createButton(ui.gui, "Auto", UDim2.new(0, 12, 0.45, 0), UDim2.new(0, 56, 0, 36), function()
		ui.opener.Visible = false
		ui.window.Visible = true
	end)
	ui.opener.Visible = false

	createButton(header, "-", UDim2.new(1, -74, 0, 4), UDim2.new(0, 32, 0, 28), function()
		ui.window.Visible = false
		ui.opener.Visible = true
	end)
	createButton(header, "X", UDim2.new(1, -38, 0, 4), UDim2.new(0, 32, 0, 28), function()
		HewanAuto.detach()
	end)

	ui.catch = createButton(ui.window, "Auto tangkap", UDim2.new(0, 8, 0, 38), UDim2.new(0.5, -12, 0, 34), function()
		HewanAuto.catch = not HewanAuto.catch
		failStreak = 0
		setStatus(HewanAuto.catch and "Auto tangkap jalan" or "Auto tangkap mati")
		updateButtons()
	end)
	ui.claim = createButton(ui.window, "Auto klaim", UDim2.new(0.5, 4, 0, 38), UDim2.new(0.5, -12, 0, 34), function()
		HewanAuto.claim = not HewanAuto.claim
		updateButtons()
	end)

	-- One tap per rarity, several can be on together.
	ui.chips = {}
	for index, name in ipairs(RARITIES) do
		local column = (index - 1) % 4
		local line = math.floor((index - 1) / 4)
		local position = UDim2.new(column / 4, column == 0 and 8 or 5, 0, 78 + line * 32)
		ui.chips[name] = createButton(ui.window, name, position, UDim2.new(0.25, -10, 0, 28), function()
			targets[name] = not targets[name] or nil
			updateButtons()
		end)
		ui.chips[name].TextSize = 10
	end

	ui.sell = createButton(ui.window, "Auto jual", UDim2.new(0, 8, 0, 146), UDim2.new(0.5, -12, 0, 32), function()
		if HewanAuto.sell then
			HewanAuto.sell = false
			sellConfirmAt = 0
		elseif os.clock() < sellConfirmAt then
			HewanAuto.sell = true
			sellConfirmAt = 0
		else
			-- Sold pets cannot be returned, so ask for a second tap.
			sellConfirmAt = os.clock() + 4
			task.delay(4.1, function()
				if HewanAuto.alive then
					updateButtons()
				end
			end)
		end
		updateButtons()
	end)
	ui.sellLimit = createButton(ui.window, "", UDim2.new(0.5, 4, 0, 146), UDim2.new(0.5, -12, 0, 32), function()
		sellLimit = sellLimit % SELL_RARITY_LIMIT + 1

		-- A changed limit needs a fresh confirmation.
		HewanAuto.sell = false
		sellConfirmAt = 0
		updateButtons()
	end)
	createButton(ui.window, "Pasang pet terbaik", UDim2.new(0, 8, 0, 184), UDim2.new(1, -16, 0, 30), function()
		local placed, result = act("PlaceBest")
		addLog(placed and result and "Pet terbaik dipasang" or "Pasang pet terbaik gagal")
	end)

	ui.status = createLabel(ui.window, "Siap", UDim2.new(0, 10, 0, 218), UDim2.new(1, -20, 0, 18))
	ui.stats = createLabel(ui.window, "", UDim2.new(0, 10, 0, 235), UDim2.new(1, -20, 0, 16))
	ui.stats.TextColor3 = THEME.muted

	local logFrame = create("ScrollingFrame", {
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Position = UDim2.new(0, 10, 0, 254),
		ScrollBarThickness = 3,
		Size = UDim2.new(1, -16, 1, -260),
	}, ui.window)
	ui.log = createLabel(logFrame, "", UDim2.new(0, 0, 0, 0), UDim2.new(1, -6, 0, 0))
	ui.log.AutomaticSize = Enum.AutomaticSize.Y
	ui.log.TextSize = 11
	ui.log.TextYAlignment = Enum.TextYAlignment.Top

	makeDraggable(header, ui.window)
	makeDraggable(ui.opener, ui.opener)
	updateButtons()
end

---Stop every loop and remove the window.
function HewanAuto.detach()
	HewanAuto.alive = false
	HewanAuto.catch, HewanAuto.claim, HewanAuto.sell = false, false, false
	for _, connection in ipairs(HewanAuto.connections) do
		connection:Disconnect()
	end
	if ui.gui then
		ui.gui:Destroy()
	end
end

---Run a step while its toggle is on.
---@param key string
---@param interval number
---@param step function
local function startLoop(key, interval, step)
	task.spawn(function()
		while HewanAuto.alive do
			local delayTime = 0.5
			if HewanAuto[key] then
				local success, result = pcall(step)
				if not success then
					addLog("Error " .. key .. ": " .. tostring(result))
				end
				delayTime = success and tonumber(result) or interval
			end

			-- Wait in small parts so switching a toggle reacts quickly.
			local untilTime = os.clock() + delayTime
			local wasOn = HewanAuto[key]
			repeat
				task.wait(math.min(0.1, math.max(0, untilTime - os.clock())))
			until os.clock() >= untilTime or not HewanAuto.alive or (key ~= "catch" and HewanAuto[key] ~= wasOn)
		end
	end)
end

local function initializeAuto()
	local wildFolder = workspace:WaitForChild("Wild", 15)
	local remotes = replicatedStorage:WaitForChild("Remotes", 15)
	if not wildFolder or not remotes then
		error("Data game tidak ada, pastikan kamu di game Tembak Hewan.")
	end

	buildInterface()
	for _, instance in ipairs(wildFolder:GetChildren()) do
		addAnimal(instance)
	end
	connect(wildFolder.ChildAdded, addAnimal)
	connect(wildFolder.ChildRemoved, function(instance)
		tracked[instance.Name] = nil
		skipped[instance.Name] = nil
	end)

	-- Listen only, the game keeps handling its own events.
	connect(remotes:WaitForChild("Push").OnClientEvent, function(kind, value)
		if kind == "Profile" then
			profile = value
		elseif kind == "Offline" then
			pending.offline = true
		elseif kind == "Mail" then
			pending.mail = true
		end
	end)
	pcall(findProfile)
	if not profile then
		addLog("Data pet belum kebaca, tunggu update berikutnya")
	end

	startLoop("catch", 1, catchStep)
	startLoop("claim", CLAIM_INTERVAL, claimStep)
	startLoop("sell", SELL_INTERVAL, sellStep)

	while HewanAuto.alive do
		local bag = profile and #getBag() or "?"
		ui.stats.Text = string.format("Dapat %d | Terjual %d | Tas %s/%d | Jeda %.2f", caught, sold, tostring(bag), BAG_MAX, shotDelay)
		task.wait(0.5)
	end
end

---This is called when the script errors.
---@param message string
local function onAutoError(message)
	warn("[HewanAuto] Gagal: " .. tostring(message))
	warn(debug.traceback())
	HewanAuto.detach()
end

xpcall(initializeAuto, onAutoError)
