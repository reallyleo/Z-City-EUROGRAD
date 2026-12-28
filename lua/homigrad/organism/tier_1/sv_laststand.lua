-- last stand like in casualties unknown
-- when you are out and almost dead you get one roll per life. if you are lucky you wake up again
util.AddNetworkString("hg_laststand")

local hg_laststand_chance = CreateConVar("hg_laststand_chance", "10", FCVAR_ARCHIVE + FCVAR_NOTIFY, "Chance in percent to survive your death once per life, 0 turns it off", 0, 100)

local BRAIN_ROLL = 0.595 -- 15% brain left
local BRAIN_DEAD = 0.7 -- same as in sv_lungs
local OUT_TIME = 8 -- how long the black screen is, same as in cl_laststand
local ADRENALINE_TIME = 60

local phrases = {
	"What happened...?",
	"I'm... alive?",
	"How am I still here...?",
}

local arteries = {"arteria", "rarmartery", "larmartery", "rlegartery", "llegartery", "spineartery"}

local function Revive(ply, org)
	org.brain = math.Rand(0.1, 0.25) * BRAIN_DEAD
	org.skull = math.min(org.skull, 0.55) -- from 0.6 a broken skull keeps killing the brain

	-- a bad heart or throat would just kill you again after a few seconds
	org.heart = math.min(org.heart, 0.05)
	org.heartstop = false
	org.heartstoptime = nil
	org.pulse = 70
	org.heartbeat = 120

	org.trachea = math.min(org.trachea, 0.3)
	org.lungsL[1] = math.min(org.lungsL[1], 0.5)
	org.lungsR[1] = math.min(org.lungsR[1], 0.5)
	org.lungsL[2] = 0
	org.lungsR[2] = 0
	org.pneumothorax = org.pneumothorax * 0.5
	org.lungsfunction = true
	org.vomitInThroat = nil
	org.CO = 0
	org.o2[1] = org.o2.range

	org.blood = math.max(org.blood, 3750)
	org.internalBleed = org.internalBleed * 0.05
	org.hemotransfusionshock = 0
	for _, wound in pairs(org.wounds) do
		wound[1] = wound[1] * 0.05
	end
	org.arterialwounds = {}
	for _, name in ipairs(arteries) do
		org[name] = 0
	end
	ply:SetNetVar("wounds", org.wounds)
	ply:SetNetVar("arterialwounds", org.arterialwounds)

	org.pain, org.avgpain, org.painadd = 0, 0, 0
	org.hurt, org.hurtadd = 0, 0
	org.analgesia, org.analgesiaAdd, org.painkiller, org.tranquilizer = 0, 0, 0, 0
	org.immobilization = 0
	org.temperature = 36.7
	org.stamina[1] = org.stamina.max

	ply.fullsend = true
end

hook.Add("Org Clear", "hg_laststand", function(org)
	org.laststand_rolled = nil
	org.laststand = nil
	org.laststand_adrenaline = nil
end)

hook.Add("Org Think", "hg_laststand", function(owner, org)
	if not owner:IsPlayer() or not owner:Alive() or not org.alive then return end

	if org.laststand then
		if org.laststand > CurTime() then
			org.shock = 30 -- stay out until the screen is done
		else
			org.laststand = nil
			org.laststand_adrenaline = CurTime() + ADRENALINE_TIME
			org.shock = 0
			org.consciousness = 1

			timer.Simple(2.2, function()
				if not IsValid(owner) or not owner:Alive() then return end
				owner:Notify(phrases[math.random(#phrases)], 1, "laststand", 0)
			end)
		end
		return
	end

	if org.laststand_adrenaline then
		if org.laststand_adrenaline > CurTime() then
			org.adrenaline = math.max(org.adrenaline, 1.5)
			org.heartbeat = math.min(org.heartbeat, 220) -- the heart stops at 300
		else
			org.laststand_adrenaline = nil
		end
	end

	-- giving up goes straight to 0.7, so it never gets a roll
	if org.laststand_rolled or not org.otrub or org.brain < BRAIN_ROLL or org.brain >= BRAIN_DEAD then return end
	if org.headamputated or owner.PlayerClassName == "headcrabzombie" then return end

	org.laststand_rolled = true
	if math.Rand(0, 100) >= hg_laststand_chance:GetFloat() then return end

	org.laststand = CurTime() + OUT_TIME
	org.shock = 30
	Revive(owner, org)

	net.Start("hg_laststand")
	net.Send(owner)
end)
