local MODE = MODE

function MODE.GiveGunmanKit(ply, mode)
	local kit = MODE.GetGunmanKit(ply:GetInfo(MODE.GunmanConVars[mode]), mode)
	local inv = ply:GetNetVar("Inventory", {})
	inv["Weapons"] = inv["Weapons"] or {}

	-- sling goes first or else he drops the long gun when he switches
	if(kit.Sling)then
		inv["Weapons"]["hg_sling"] = true
	end

	ply:SetNetVar("Inventory", inv)
	ply.organism.recoilmul = 1

	local guns = MODE.GetGunmanGuns(kit, mode)
	local gun = #guns > 0 and ply:Give(guns[math.random(#guns)])

	if(IsValid(gun))then
		if(kit.Clips)then
			ply:GiveAmmo(gun:GetMaxClip1() * kit.Clips, gun:GetPrimaryAmmoType(), true)
		end

		if(gun:GetClass() == "weapon_kar98")then
			hg.AddAttachmentForce(ply, gun, "optic12")
		end
	end

	for _, class in ipairs(kit.Items or {}) do
		local wep = ply:Give(class)

		-- taser only has 1 shot so give him 2 more
		if(IsValid(wep) and class == "weapon_taser")then
			ply:GiveAmmo(wep:GetMaxClip1() * 2, wep:GetPrimaryAmmoType(), true)
		end
	end
end
