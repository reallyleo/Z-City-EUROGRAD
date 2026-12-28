local MODE = MODE

-- the gunman can pick what he wants to bring, this is just like the traitors loadout but more simple
MODE.GunmanConVars = {
	["standard"] = "hmcd_gunman_std",
	["soe"] = "hmcd_gunman_soe",
}

if(CLIENT)then
	-- if its empty then the server just gives you the default one
	for _, convar_name in pairs(MODE.GunmanConVars) do
		CreateClientConVar(convar_name, "", true, true, "Gunman kit, edit it in the pause menu")
	end
end

-- Guns is a random gun from the list, the ones you dont have installed get skipped
-- GunsSOE is for soe only since the traitors are stronger there
-- Clips is extra mags, Items is the other stuff he gets
MODE.GunmanKits = {
	{ID = "concealed", Name = "Concealed", Hint = "Pistol, extra magazine", Clips = 1,
		Guns = {"weapon_glock17", "weapon_px4beretta", "weapon_cz75", "weapon_hk_usp", "weapon_m1911", "weapon_colt9mm", "weapon_fn45", "weapon_p220", "weapon_p99", "weapon_vp9hk", "weapon_hkp7", "weapon_grach"}},
	{ID = "lawman", Name = "Lawman", Hint = ".357 revolver, handcuffs",
		Guns = {"weapon_revolver357"},
		Items = {"weapon_handcuffs", "weapon_handcuffs_key"}},
	{ID = "hunter", Name = "Hunter", Hint = "Long gun, can't be hidden", Sling = true,
		-- only 1 or 2 shots in standard so its not too strong
		Guns = {"weapon_doublebarrel", "weapon_izh18", "weapon_duplet"},
		GunsSOE = {"weapon_remington870", "weapon_m590a1", "weapon_kar98", "weapon_mini14", "weapon_ruger", "weapon_doublebarrel", "weapon_doublebarrel_short", "weapon_mini14ranchrifle", "weapon_moss500", "weapon_ithaca37", "weapon_maverickshot", "weapon_izh18"}},
	{ID = "peacekeeper", Name = "Peacekeeper", Hint = "Taser, handcuffs, rubber bullets", Clips = 1,
		Guns = {"weapon_mp-80"},
		Items = {"weapon_taser", "weapon_handcuffs", "weapon_handcuffs_key"}},
}

MODE.DefaultGunmanKit = {
	["standard"] = "concealed",
	["soe"] = "hunter",
}

function MODE.GetGunmanKit(id, mode)
	local default

	for _, kit in ipairs(MODE.GunmanKits) do
		if(kit.ID == id)then return kit end
		if(kit.ID == MODE.DefaultGunmanKit[mode])then default = kit end
	end

	return default
end

-- without this the gunman could spawn with no gun if the server doesnt have the wfa pack
function MODE.GetGunmanGuns(kit, mode)
	local guns = {}

	for _, class in ipairs(mode == "soe" and kit.GunsSOE or kit.Guns) do
		if(zb.WeaponExists(class))then
			guns[#guns + 1] = class
		end
	end

	return guns
end
