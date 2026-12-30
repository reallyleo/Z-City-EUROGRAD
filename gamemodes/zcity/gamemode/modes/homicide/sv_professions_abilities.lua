local MODE = MODE
MODE.SendFootStepEvery = 3
-- MODE.SendFootStepEvery = 1

util.AddNetworkString("HMCD_Professions_Abilities_AddFootstep")
util.AddNetworkString("HMCD_Professions_Abilities_DisplayOrganismInfo")
util.AddNetworkString("HMCD_LocksmithDoorAction")

function MODE.DisplayOrganismInfo(organism, ply)
	local text_info = ""
	text_info = text_info .. " Saturation" .. organism.o2 .. "\n"
	
	net.Start("HMCD_Professions_Abilities_DisplayOrganismInfo")
		net.WriteString(text_info)
	net.Send(ply)
end

--\\
hook.Add("HG_PlayerFootstep_Notify", "HMCD_Professions_Abilities", function(ply, pos, foot, snd, volume, filter)
	if(hg.HasTraitorSkill(ply, "lightsteps"))then return end

	ply.ProfessionAbility_FootstepsAmt = ply.ProfessionAbility_FootstepsAmt or 0
	ply.ProfessionAbility_FootstepsAmt = ply.ProfessionAbility_FootstepsAmt + 1
	
	if(ply.ProfessionAbility_FootstepsAmt >= MODE.SendFootStepEvery)then
		ply.ProfessionAbility_FootstepsAmt = 0
		
		net.Start("HMCD_Professions_Abilities_AddFootstep")
			net.WriteVector(pos)
			net.WriteFloat(ply:EyeAngles().y)
			net.WriteBool(foot == 0)
			
			local character_color = ply:GetNWVector("PlayerColor")
			
			if(!IsColor(character_color))then
				character_color = Color(character_color[1] * 255, character_color[2] * 255, character_color[3] * 255)
			end
			
			net.WriteColor(character_color, false)
			
			local recepients = {}
			
			for _, recepient_ply in player.Iterator() do
				if((recepient_ply.Profession == "huntsman" or hg.HasTraitorSkill(recepient_ply, "tracker")) and recepient_ply != ply)then
					recepients[#recepients+1] = recepient_ply
				end
			end
		net.Send(recepients)
	end
end)

hook.Add("PlayerPostThink", "HMCD_Professions_Abilities", function(ply)
	if(MODE.RoleChooseRoundTypes[MODE.Type])then
		if(ply:Alive())then
			if(ply.Profession == "doctor")then
				if(ply:KeyDown(IN_SPEED))then
					if(ply:KeyPressed(IN_USE))then
						local aim_ent, other_ply = MODE.GetPlayerTraceToOther(ply)
						
						if(IsValid(aim_ent))then
							if(other_ply)then
								MODE.DisplayOrganismInfo(other_ply.organism, ply)
							end
						end
					end
				end
			end
			
			if(ply.Profession == "huntsman")then
				
			end
		end
	end
end)

concommand.Add("hg_create_pipebomb", function(ply)
	if ply:Alive() and not ply.organism.otrub and (ply.Profession == "engineer" or hg.HasTraitorSkill(ply, "bombmaker")) then
		local have_ammo
		local have_nails

		for id, amt in pairs(ply:GetAmmo()) do
			local name = game.GetAmmoName(id)

			if name == "Nails" and amt >= 3 then
				have_nails = true
				continue
			end

			local tbl = hg.ammotypeshuy[name]
			if tbl and tbl.BulletSettings and tbl.BulletSettings.Mass * amt > 50 then
				have_ammo = {name, amt}
			end
		end

		local have_pipe = ply:HasWeapon("weapon_leadpipe")
		if have_ammo and have_pipe and have_nails then
			ply:SetAmmo(ply:GetAmmoCount("Nails") - 3, "Nails")
			ply:SetAmmo(math.Round((hg.ammotypeshuy[have_ammo[1]].BulletSettings.Mass * have_ammo[2] - 50) / hg.ammotypeshuy[have_ammo[1]].BulletSettings.Mass), have_ammo[1])
			ply:StripWeapon("weapon_leadpipe")

			ply:Give("weapon_hg_pipebomb_tpik")--crafted!
		end
    end
end)

concommand.Add("hg_create_molotov", function(ply)
	if ply:Alive() and not ply.organism.otrub and (ply.Profession == "engineer" or hg.HasTraitorSkill(ply, "bombmaker")) then
		local have_barrel_nearby
		local have_bandage = ply:HasWeapon("weapon_bandage_sh") or ply:HasWeapon("weapon_bigbandage_sh")
		local have_bottle = ply:HasWeapon("weapon_hg_bottle")

		for i, ent in ipairs(ents.FindInSphere(ply:GetPos(), 64)) do
			if hg.gas_models[ent:GetModel()] and !ent:GetNWBool("EmptyBarrel", false) then
				have_barrel_nearby = true
				break
			end
		end

		if have_barrel_nearby and have_bandage and have_bottle then
			if ply:HasWeapon("weapon_bandage_sh") then
				ply:StripWeapon("weapon_bandage_sh")
			else
				ply:StripWeapon("weapon_bigbandage_sh")
			end
			
			ply:StripWeapon("weapon_hg_bottle")

			ply:Give("weapon_hg_molotov_tpik")
		end
    end
end)
--//

local function isHmcdRound()
	if not zb then return false end
	return zb.CROUND_MAIN == "hmcd" or zb.CROUND == "hmcd"
end

hook.Add("Org Think", "HMCD_Chemworker_CyanideTell", function(owner, org, timeValue)
	if not isHmcdRound() then return end
	if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() then return end
	if owner.Profession ~= "chemworker" then return end
	if not org or not org.poison3 then return end

	if (org.poison3 + 4) < CurTime() then
		local tells = {
			"That smell... bitter almonds. That's not good..",
			"Air's contaminated.. I can smell it...",
			"Something chemical in the air..."
		}
		org.owner:Notify(tells[math.random(#tells)], true, "cyanide", 3)
	end
end)

local function patchParamedicDoubleUse()
	local function wrapHeal(stored)
		if not stored or stored.HMCD_Paramedic_HealPatched then return end
		if type(stored.Heal) ~= "function" then return end

		local oldHeal = stored.Heal

		stored.Heal = function(self, ent, mode, ...)
			local owner = self.GetOwner and self:GetOwner()
			if IsValid(owner) and owner.Profession == "paramedic" and isHmcdRound() and mode and self.modeValues and self.modeValuesdef then
				local def = self.modeValuesdef[mode]
				if istable(def) and def[2] == true then
					local wep = self
					local oldValue = wep.modeValues[mode]
					if isnumber(oldValue) then
						wep.modeValues[mode] = oldValue * 2
						local ret = oldHeal(wep, ent, mode, ...)
						if IsValid(wep) and wep.modeValues then
							wep.modeValues[mode] = (wep.modeValues[mode] or 0) / 2
						end
						return ret
					end
				end
			end

			return oldHeal(self, ent, mode, ...)
		end

		stored.HMCD_Paramedic_HealPatched = true
	end

	for _, w in ipairs(weapons.GetList()) do
		local class = w.ClassName or w
		if isstring(class) then
			wrapHeal(weapons.GetStored(class))
		end
	end
end

hook.Add("InitPostEntity", "HMCD_ParamedicDoubleUse", function()
	patchParamedicDoubleUse()
end)

timer.Simple(0, function()
	patchParamedicDoubleUse()
end)

local function isDoor(ent)
	if not IsValid(ent) then return false end
	if hgIsDoor and hgIsDoor(ent) then return true end
	return string.find(string.lower(ent:GetClass() or ""), "door", 1, true) ~= nil
end

local function setDoorLocked(ent, locked)
	if not IsValid(ent) then return end
	ent:SetNWBool("HMCD_LocksmithLocked", locked == true)
	if locked then
		ent:Fire("close")
		ent:Fire("lock")
		ent:EmitSound("doors/default_locked.wav", 70, 100, 1, CHAN_AUTO)
	else
		ent:Fire("unlock")
		ent:EmitSound("doors/latchunlocked1.wav", 70, 100, 1, CHAN_AUTO)
	end
end

local function getLocksmithDoor(ply)
	if not IsValid(ply) then return end
	local tr = ply:GetEyeTrace()
	local ent = tr and tr.Entity
	if not IsValid(ent) then return end
	if ply:EyePos():DistToSqr(tr.HitPos) > (120 * 120) then return end
	if not isDoor(ent) then return end
	return ent
end

net.Receive("HMCD_LocksmithDoorAction", function(len, ply)
	local locked = net.ReadBool()
	if not isHmcdRound() then return end
	if not IsValid(ply) or not ply:Alive() then return end
	if ply.organism and ply.organism.otrub then return end
	if ply.Profession ~= "locksmith" then return end
	if (ply.HMCD_LocksmithNextUse or 0) > CurTime() then return end
	ply.HMCD_LocksmithNextUse = CurTime() + 1

	local ent = getLocksmithDoor(ply)
	if not IsValid(ent) then return end
	setDoorLocked(ent, locked)
end)

local function applyProfessionLoadout(ply)
	if not isHmcdRound() then return end
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
	if not ply.Profession or ply.Profession == "" then return end
	if ply.HMCD_ProfessionLoadoutGiven then return end

	local function wepExists(class)
		return weapons.GetStored(class) ~= nil
	end

	local function giveIfOk(class)
		if not class then return end
		if not wepExists(class) then return end
		if ply:HasWeapon(class) then return end
		local wep = ply:Give(class)

		-- big tools like the shovel get dropped when you switch, so he would lose it right when he spawns
		if IsValid(wep) then
			wep.NoHolster = false
		end
	end
	
	local function enableFlashlightInv()
		local inv = ply:GetNetVar("Inventory", {})
		inv["Weapons"] = inv["Weapons"] or {}
		inv["Weapons"]["hg_flashlight"] = true
		ply:SetNetVar("Inventory", inv)
	end
	
	local function giveWeaponWithAmmo(class, mult)
		if not class then return end
		if not wepExists(class) then return end
		if ply:HasWeapon(class) then return end
		local wep = ply:Give(class)
		if IsValid(wep) and wep.GetMaxClip1 and mult and mult > 0 then
			ply:GiveAmmo(wep:GetMaxClip1() * mult, wep:GetPrimaryAmmoType(), true)
		end
		return wep
	end

    if ply.Profession == "doctor" then
            ply.HMCD_ProfessionLoadoutGiven = true

            giveIfOk("weapon_thaumaturgic_arm")
            giveIfOk("weapon_scalpel")

            giveIfOk("weapon_bandage_sh")
            giveIfOk("weapon_bloodbag")
            giveIfOk("weapon_tourniquet")
            giveIfOk("weapon_bigbandage_sh")
            giveIfOk("weapon_medkit_sh")
            giveIfOk("weapon_needle")

            giveIfOk("weapon_painkillers")
            giveIfOk("weapon_naloxone")
            giveIfOk("weapon_adrenaline")
            giveIfOk("weapon_mannitol")
            giveIfOk("weapon_betablock")
	elseif ply.Profession == "paramedic" then
		ply.HMCD_ProfessionLoadoutGiven = true

            giveIfOk("weapon_scalpel")
            giveIfOk("weapon_bandage_sh")
            giveIfOk("weapon_tourniquet")
            giveIfOk("weapon_painkillers")
            giveIfOk("weapon_medkit_sh")
            giveIfOk("weapon_needle")
	elseif ply.Profession == "security" then
		ply.HMCD_ProfessionLoadoutGiven = true
		enableFlashlightInv()

            giveWeaponWithAmmo("weapon_taser", 2)
            giveIfOk("weapon_handcuffs")
            giveIfOk("weapon_handcuffs_key")
	elseif ply.Profession == "armedsecurity" then
		ply.HMCD_ProfessionLoadoutGiven = true
		enableFlashlightInv()

            giveIfOk("weapon_handcuffs")
            giveIfOk("weapon_handcuffs_key")
            giveWeaponWithAmmo("weapon_taser", 1)
            -- it was a full auto mp5 before, that was better than what the gunman gets
            giveIfOk("weapon_glock17")
            giveIfOk("weapon_bandage_sh")
            giveIfOk("weapon_tourniquet")
	elseif ply.Profession == "courier" then
		ply.HMCD_ProfessionLoadoutGiven = true
            giveIfOk("weapon_walkie_talkie")
            enableFlashlightInv()
	elseif ply.Profession == "huntsman" then
		ply.HMCD_ProfessionLoadoutGiven = true
            -- bayonet is from the meleecity pack, buck is there if you dont have it
            giveIfOk(wepExists("weapon_bayonet") and "weapon_bayonet" or "weapon_buck200knife")
            giveIfOk("weapon_walkie_talkie")
            enableFlashlightInv()
	elseif ply.Profession == "locksmith" then
		ply.HMCD_ProfessionLoadoutGiven = true
            giveIfOk("weapon_handcuffs_key")
            enableFlashlightInv()
            giveIfOk("weapon_walkie_talkie")
	elseif ply.Profession == "chemworker" then
		ply.HMCD_ProfessionLoadoutGiven = true
            hg.AddArmor(ply, "ent_armor_mask2")
            enableFlashlightInv()
            giveIfOk("weapon_walkie_talkie")
            giveIfOk("weapon_naloxone")
	elseif ply.Profession == "engineer" then
		ply.HMCD_ProfessionLoadoutGiven = true
            giveIfOk("weapon_hammer")
            local gaveHammer = ply:HasWeapon("weapon_hammer")
		if gaveHammer then
                    ply:GiveAmmo(12, "Nails", true)
		end
            giveIfOk("weapon_ducttape")
            giveIfOk("weapon_walkie_talkie")
	elseif ply.Profession == "cook" then
		ply.HMCD_ProfessionLoadoutGiven = true

            local options = {}
            if wepExists("weapon_hg_cleaver") then options[#options + 1] = "weapon_hg_cleaver" end
            if wepExists("weapon_kitchenknife") then options[#options + 1] = "weapon_kitchenknife" end
            if wepExists("weapon_pan") then options[#options + 1] = "weapon_pan" end
            if #options > 0 then
                    giveIfOk(options[math.random(#options)])
            end
            giveIfOk("weapon_bandage_sh")
            giveIfOk("weapon_painkillers")
            giveIfOk("weapon_bigconsumable")

            -- the food is random and it could be a drink, so change it to something he can cook
            -- has to wait a bit or else the client doesnt get the new model
            timer.Simple(1, function()
                    local food = IsValid(ply) and ply:GetWeapon("weapon_bigconsumable")
                    if not IsValid(food) then return end

                    local burger = "models/jordfood/canned_burger.mdl"
                    food:SetModel(burger)
                    food:SetCurModel(burger)
                    food.WorldModel = burger
            end)
	elseif ply.Profession == "builder" then
		ply.HMCD_ProfessionLoadoutGiven = true
            giveIfOk("weapon_hammer")
            giveIfOk("weapon_ducttape")
            enableFlashlightInv()
            giveIfOk("weapon_walkie_talkie")
	elseif ply.Profession == "firefighter" then
		ply.HMCD_ProfessionLoadoutGiven = true
            giveIfOk(wepExists("weapon_hg_fireaxe") and "weapon_hg_fireaxe" or "weapon_hg_axe")
            giveIfOk("weapon_hg_extinguisher")
            enableFlashlightInv()
	elseif ply.Profession == "vet" then
		ply.HMCD_ProfessionLoadoutGiven = true
            giveIfOk("weapon_tranquilizer")
            giveIfOk("weapon_bandage_sh")
            giveIfOk("weapon_tourniquet")

            -- only 1 dart so he has to be sure who the traitor is
            local tranq = ply:GetWeapon("weapon_tranquilizer")
            if IsValid(tranq) then
                    tranq:SetClip1(1)
            end
	elseif ply.Profession == "gravedigger" then
		ply.HMCD_ProfessionLoadoutGiven = true
            giveIfOk("weapon_hg_shovel")
            enableFlashlightInv()
	end

	-- before this it changed stamina.max but the game changes it back right away so it did nothing, range is the real one
	if ply.Profession == "courier" and ply.organism and ply.organism.stamina then
		local stamina = ply.organism.stamina

		stamina.range = math.max(stamina.range, 270)
		stamina[1] = stamina.range
		stamina.regen = 1.25
	end
end

hook.Add("PlayerSpawn", "HMCD_Professions_Loadouts", function(ply)
	if not isHmcdRound() then return end
	timer.Simple(0, function()
		if IsValid(ply) then
			applyProfessionLoadout(ply)
		end
	end)
end)

hook.Add("PlayerDeath", "HMCD_Professions_Loadouts", function(ply)
	if IsValid(ply) then
		ply.HMCD_ProfessionLoadoutGiven = nil
	end
end)

-- RoundStateChange never gets called anywhere, so people who survived didnt get their job items next round
hook.Add("ZB_PreRoundStart", "HMCD_Professions_Loadouts", function()
	for _, ply in player.Iterator() do
		ply.HMCD_ProfessionLoadoutGiven = nil
	end
end)

util.AddNetworkString("HMCD_CookFood")
util.AddNetworkString("HMCD_ExamineBody")

local function canUseJob(ply, job)
	if not isHmcdRound() or ply.Profession ~= job then return false end
	if not ply:Alive() or not ply.organism or ply.organism.otrub then return false end
	if (ply.HMCD_JobNextUse or 0) > CurTime() then return false end

	ply.HMCD_JobNextUse = CurTime() + 1

	return true
end

-- it picks a random one every time so it doesnt say the same thing over and over
local cook_lines = {
	"Now that's a proper meal.",
	"Smells good already.",
	"Much better than eating it cold.",
	"Cooked just right.",
	"Still got it.",
}

local body_lines = {
	fresh = {
		"Still warm. Died just now.",
		"Blood's still wet. This just happened.",
		"Not even cold yet. Only seconds ago.",
		"This just happened. Someone could still be close.",
	},
	minute = {
		"Died about a minute ago.",
		"Starting to cool down. About a minute.",
		"Hasn't been here long. A minute or so.",
		"I'd say a minute ago, give or take.",
	},
	-- %d is the minutes
	minutes = {
		"Died about %d minutes ago.",
		"Getting cold. About %d minutes, I'd say.",
		"Been lying here for around %d minutes.",
		"Going stiff. Dead for about %d minutes.",
	},
	alive = {
		"This one isn't dead.",
		"No grave for this one yet, still alive.",
		"Not dead. Not yet, at least.",
		"This one's still alive.",
	},
	unknown = {
		"Hard to tell when they died.",
		"No idea how long this one's been here.",
		"Can't say when this happened.",
	},
}

-- cooked food gives stamina when you eat it, the eating part is in weapon_bigconsumable and weapon_smallconsumable
net.Receive("HMCD_CookFood", function(len, ply)
	if hg.NetSpam(ply, "HMCD_CookFood", 2, 5) then return end
	if not canUseJob(ply, "cook") then return end

	local food = ply:GetActiveWeapon()
	if not MODE.CanCookFood(food) then return end

	food:SetNWBool("Cooked", true)
	ply:EmitSound("ambient/fire/mtov_flame2.wav", 55, 120, 0.5)
	ply:Notify(cook_lines[math.random(#cook_lines)], 1, "cook", 0)
	hg.achievements.AddPlayerAchievement(ply, "cook", 1)
end)

-- the gravedigger can tell how long the body has been dead for
hook.Add("PostPlayerDeath", "HMCD_BodyDeathTime", function(ply)
	local body = ply.RagdollDeath

	if IsValid(body) then
		body.HMCD_DeathTime = CurTime()
	end
end)

net.Receive("HMCD_ExamineBody", function(len, ply)
	if not canUseJob(ply, "gravedigger") then return end

	local body = MODE.GetBodyInFront(ply)
	if not body then return end

	local lines = body_lines.alive
	local minutes = 0

	if body.HMCD_DeathTime then
		local time = CurTime() - body.HMCD_DeathTime
		minutes = math.Round(time / 60)

		if time < 30 then
			lines = body_lines.fresh
		elseif minutes <= 1 then
			lines = body_lines.minute
		else
			lines = body_lines.minutes
		end
	elseif not IsValid(hg.RagdollOwner(body)) then
		lines = body_lines.unknown
	end

	ply:Notify(string.format(lines[math.random(#lines)], minutes), 1, "examine_body", 0)

	-- the same body only counts once
	body.ExaminedBy = body.ExaminedBy or {}

	if lines ~= body_lines.alive and not body.ExaminedBy[ply] then
		body.ExaminedBy[ply] = true
		hg.achievements.AddPlayerAchievement(ply, "gravedigger", 1)
	end
end)
