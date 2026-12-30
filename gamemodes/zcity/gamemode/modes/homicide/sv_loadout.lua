local MODE = MODE

util.AddNetworkString("HMCD_TraitorSkills")
util.AddNetworkString("HMCD_TraitorArmor")

-- only send it to the traitor so nobody else knows
local function send_skills(ply)
	net.Start("HMCD_TraitorSkills")
		net.WriteString(ply.TraitorLoadoutName)
		net.WriteString(table.concat(table.GetKeys(ply.TraitorSkills), ","))
	net.Send(ply)
end

function MODE.GetPlayerLoadout(ply, mode)
	return MODE.ParseLoadout(ply:GetInfo(MODE.LoadoutConVars[mode])) or MODE.GetLoadoutRoleItems(MODE.LoadoutRoles[1], mode)
end

function MODE.GiveTraitorLoadout(ply, mode)
	local items = MODE.GetPlayerLoadout(ply, mode)
	local org = ply.organism

	ply.SubRole = "traitor_loadout"
	ply.TraitorSkills = {}
	ply.EmptyLoadout = #items == 0 -- for the achievement

	local inv = ply:GetNetVar("Inventory", {})
	inv["Weapons"] = inv["Weapons"] or {}
	inv["Weapons"]["hg_flashlight"] = true

	for _, id in ipairs(items) do
		local item = MODE.LoadoutItemsByID[id]

		if(item.Inventory)then
			inv["Weapons"][item.Inventory] = true
		elseif(item.Class)then
			local wep = ply:Give(item.Class)

			if(IsValid(wep))then
				if(item.Clips)then
					ply:GiveAmmo(wep:GetMaxClip1() * item.Clips, wep:GetPrimaryAmmoType(), true)
				end

				if(item.Holster)then
					wep.NoHolster = false
				end

				if(item.Attachment)then
					hg.AddAttachmentForce(ply, wep, item.Attachment)
				end
			end
		else
			ply.TraitorSkills[id] = true
		end
	end

	local skills = ply.TraitorSkills

	org.recoilmul = skills.marksman and (mode == "soe" and 0.4 or 0.8) or 1
	org.stamina.range = skills.athlete and 300 or 220 -- the game makes stamina.max from this one
	org.stamina[1] = org.stamina.range
	org.bleedingmul = skills.thickblood and 0.5 or 1

	if(skills.chemresist)then
		CleanChemicalsOfPlayer(ply)
	end

	ply:SetNetVar("Inventory", inv)

	ply.TraitorLoadoutName = MODE.GetLoadoutRoleName(items, mode) or "Custom"
	send_skills(ply)
end

net.Receive("HMCD_TraitorArmor", function(len, ply)
	if hg.NetSpam(ply, "HMCD_TraitorArmor", 2, 5) then return end
	local id = net.ReadString()
	local item = MODE.LoadoutItemsByID[id]

	if(!item or !item.Armor or !hg.HasTraitorSkill(ply, id))then return end
	if(!ply:Alive() or !ply.organism or ply.organism.otrub)then return end

	if(hg.AddArmor(ply, item.Armor))then
		ply.TraitorSkills[id] = nil
		send_skills(ply)
	end
end)

hook.Add("HG_PlayerFootstep", "HMCD_LightSteps", function(ply, pos, foot, snd, volume)
	if(!hg.HasTraitorSkill(ply, "lightsteps"))then return end

	if(!ply:IsWalking() and !ply:Crouching() and hg.GetCurrentCharacter(ply) == ply)then
		EmitSound(snd, pos, ply:EntIndex(), CHAN_AUTO, volume * 0.3, 60)
	end

	return true
end)

-- the fiber wire grabs people but they could still breathe so it never killed anyone, choking makes them stop breathing
hook.Add("Think", "HMCD_FiberWire", function()
	for _, ply in player.Iterator() do
		local body = ply.FakeRagdoll

		if(IsValid(body) and body.StrangleLocked and ply.organism)then
			ply.organism.choking = true
		end
	end
end)
