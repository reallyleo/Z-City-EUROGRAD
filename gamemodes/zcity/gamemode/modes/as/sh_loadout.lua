local MODE = MODE

-- same system like the traitors loadout, look at homicide/sh_loadout.lua for what the fields do
-- Attachments picks the first one that fits, on the big gun first and then the pistol
-- Ammo is extra mags for your main gun
MODE.LoadoutPoints = 25
MODE.LoadoutEmpty = "" -- no items means random
MODE.LoadoutConVars = {
	["as"] = "as_shooter_loadout",
}

MODE.LoadoutCategories = {"Primary", "Sidearm", "Attachments", "Explosives", "Gear"}

MODE.LoadoutItems = {
	{ID = "colt9", Name = "Colt 9mm", Cost = 8, Category = "Primary", Class = "weapon_colt9mm", Clips = 3, Slot = "primary"},
	{ID = "mossberg", Name = "Mossberg 590A1", Cost = 9, Category = "Primary", Class = "weapon_m590a1", Clips = 3, Slot = "primary"},
	{ID = "mini14", Name = "Mini-14", Cost = 9, Category = "Primary", Class = "weapon_mini14", Clips = 2, Slot = "primary"},
	{ID = "mp7", Name = "MP-7", Cost = 10, Category = "Primary", Class = "weapon_mp7", Clips = 3, Slot = "primary"},
	{ID = "m16", Name = "M16A2", Cost = 11, Category = "Primary", Class = "weapon_m16a2", Clips = 2, Slot = "primary"},
	{ID = "xm1014", Name = "XM-1014", Cost = 11, Category = "Primary", Class = "weapon_xm1014", Clips = 3, Slot = "primary"},
	{ID = "draco", Name = "Micro Draco", Cost = 11, Category = "Primary", Class = "weapon_draco", Clips = 2, Slot = "primary"},
	{ID = "ar15", Name = "AR-15", Cost = 12, Category = "Primary", Class = "weapon_ar15", Clips = 2, Slot = "primary"},
	{ID = "saiga", Name = "Saiga-12", Cost = 12, Category = "Primary", Class = "weapon_saiga12", Clips = 3, Slot = "primary"},
	{ID = "ac556", Name = "Ruger AC-556", Cost = 14, Category = "Primary", Class = "weapon_ac556", Clips = 2, Slot = "primary"},
	{ID = "akm", Name = "AKM", Cost = 16, Category = "Primary", Class = "weapon_akm", Clips = 2, Slot = "primary"},
	-- from the wfa pack
	{ID = "vityaz", Name = "Vityaz", Cost = 10, Category = "Primary", Class = "weapon_vityaz", Clips = 3, Slot = "primary"},
	{ID = "ump", Name = "HK UMP45", Cost = 10, Category = "Primary", Class = "weapon_devochkaump", Clips = 3, Slot = "primary"},

	{ID = "glock26", Name = "Glock 26", Cost = 3, Category = "Sidearm", Class = "weapon_glock26", Clips = 3, Slot = "sidearm"},
	{ID = "pl15", Name = "PL-15", Cost = 4, Category = "Sidearm", Class = "weapon_pl15", Clips = 2, Slot = "sidearm"},
	{ID = "m9", Name = "Beretta M9", Cost = 4, Category = "Sidearm", Class = "weapon_m9beretta", Clips = 2, Slot = "sidearm"},
	{ID = "m45", Name = "Colt M45A1", Cost = 4, Category = "Sidearm", Class = "weapon_m45", Clips = 3, Slot = "sidearm"},
	{ID = "tec9", Name = "TEC-9", Cost = 5, Category = "Sidearm", Class = "weapon_tec9", Clips = 2, Slot = "sidearm"},
	{ID = "deagle", Name = "Desert Eagle", Cost = 6, Category = "Sidearm", Class = "weapon_deagle", Clips = 2, Slot = "sidearm"},

	{ID = "reddot", Name = "Red dot", Cost = 2, Category = "Attachments", Attachments = {"holo2", "holo6", "holo16"}, Slot = "sight", Icon = "vgui/icons/sights_kobra"},
	{ID = "holo", Name = "Holographic", Cost = 2, Category = "Attachments", Attachments = {"holo1", "holo14"}, Slot = "sight", Icon = "vgui/icons/sights_eotech"},
	{ID = "scope", Name = "Scope", Cost = 3, Category = "Attachments", Attachments = {"optic8", "optic4"}, Slot = "sight", Icon = "entities/eft_attachments/scopes/hamr.png"},
	{ID = "suppressor", Name = "Suppressor", Cost = 4, Category = "Attachments", Attachments = {"supressor2", "supressor1", "supressor5", "supressor4", "supressor7", "supressor6"}, Icon = "vgui/icons/silencer_assaultrifle"},
	{ID = "laser", Name = "Laser", Cost = 1, Category = "Attachments", Attachments = {"laser4", "laser2"}, Icon = "entities/eft_attachments/tactical/k2iks.png"},
	{ID = "grip", Name = "Grip", Cost = 1, Category = "Attachments", Attachments = {"grip1", "grip3"}, Icon = "entities/eft_attachments/foregrips/rk2.png"},

	{ID = "smoke", Name = "Smoke bomb", Cost = 2, Category = "Explosives", Class = "weapon_hg_smokenade_tpik"},
	{ID = "flashbang", Name = "Flashbang", Cost = 2, Category = "Explosives", Class = "weapon_hg_flashbang_tpik"},
	{ID = "breach", Name = "Breach charge", Cost = 3, Category = "Explosives", Class = "weapon_breachcharge"},
	{ID = "molotov", Name = "Molotov", Cost = 4, Category = "Explosives", Class = "weapon_hg_molotov_tpik"},
	{ID = "pipebomb", Name = "Pipe bomb", Cost = 5, Category = "Explosives", Class = "weapon_hg_pipebomb_tpik"},
	{ID = "rgd", Name = "RGD-5", Cost = 5, Category = "Explosives", Class = "weapon_hg_rgd_tpik"},
	-- it costs alot so you cant take it with a rifle, uses whatever belt addon you have
	{ID = "belt", Name = "Explosive belt", Cost = 17, Category = "Explosives", Class = "weapon_bombvest", Armor = "zcity_explosive_belt", Icon = "entities/ent_armor_zcity_explosive_belt.png"},

	{ID = "ammo", Name = "Extra ammo", Cost = 3, Category = "Gear", Ammo = 3, Icon = "vgui/hud/bullets/high_caliber.png"},
	{ID = "medkit", Name = "Medkit", Cost = 3, Category = "Gear", Class = "weapon_medkit_sh"},
	{ID = "epipen", Name = "Epinephrine", Cost = 2, Category = "Gear", Class = "weapon_adrenaline"},
	{ID = "painkillers", Name = "Painkillers", Cost = 1, Category = "Gear", Class = "weapon_painkillers"},
	{ID = "tourniquet", Name = "Tourniquet", Cost = 1, Category = "Gear", Class = "weapon_tourniquet"},
	{ID = "wedge", Name = "Door wedge", Cost = 1, Category = "Gear", Class = "weapon_hg_jam"},
}

-- random is first so its what you get if you never picked anything
MODE.LoadoutRoles = {
	{Name = "Random", Items = {}},
	{Name = "Rifleman", Icon = "ar15", Items = {"ar15", "m9", "reddot", "ammo", "medkit"}},
	{Name = "Breacher", Icon = "m16", Items = {"m16", "pl15", "breach", "ammo", "flashbang"}},
	{Name = "Shotgunner", Icon = "xm1014", Items = {"xm1014", "m45", "medkit", "ammo", "molotov"}},
	{Name = "Runner", Icon = "mp7", Items = {"mp7", "holo", "ammo", "medkit", "epipen", "smoke", "painkillers", "tourniquet"}},
	{Name = "Bomber", Icon = "belt", Items = {"glock26", "pipebomb", "belt"}},
}

zb.SetupLoadout(MODE)
