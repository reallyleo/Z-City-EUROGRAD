local MODE = MODE

--\\Traitors Loadout
MODE.LoadoutPoints = 30
MODE.LoadoutConVars = {
	["standard"] = "hmcd_loadout_std",
	["soe"] = "hmcd_loadout_soe",
}

MODE.LoadoutCategories = {"Weapons", "Explosives", "Poisons", "Tools", "Skills"}

-- Slot is so you cant take 2 of the same thing ("gun" is because of the inventory, look at weaponInvCategory)
-- Clips is extra mags
-- Inventory is for inventory stuff thats not a weapon
-- Armor stays hidden until the traitor puts it on in the radial menu
-- Holster lets you put it away, without it you just drop it when you switch
-- stuff from other addons only shows if you have the addon
MODE.LoadoutItems = {
	{ID = "makarov", Name = "Makarov", Cost = 6, Category = "Weapons", Class = "weapon_makarov", Clips = 1, Slot = "pistol"},
	{ID = "p22", Name = "Silenced P22", Cost = 6, Category = "Weapons", Class = "weapon_p22", Clips = 1, Attachment = "supressor4", Slot = "gun"},
	{ID = "taser", Name = "Taser", Cost = 5, Category = "Weapons", Class = "weapon_taser", Clips = 2, Slot = "gun"},
	{ID = "tranq", Name = "Tranquilizer", Cost = 5, Category = "Weapons", Class = "weapon_tranquilizer", Slot = "gun"},
	{ID = "tomahawk", Name = "Tomahawk", Cost = 3, Category = "Weapons", Class = "weapon_tomahawk", Holster = true},
	{ID = "buck", Name = "Buck 120", Cost = 2, Category = "Weapons", Class = "weapon_buck200knife"},
	{ID = "sog", Name = "SOG knife", Cost = 2, Category = "Weapons", Class = "weapon_sogknife"},
	{ID = "shuriken", Name = "Shuriken", Cost = 1, Category = "Weapons", Class = "weapon_hg_shuriken"},
	{ID = "knuckles", Name = "Brass knuckles", Cost = 2, Category = "Weapons", Inventory = "hg_brassknuckles", Icon = "vgui/inventory/weapon_brassknuckles"},
	-- these are from the meleecity pack
	{ID = "fiberwire", Name = "Fiber wire", Cost = 7, Category = "Weapons", Class = "weapon_hg_fiberwire"},
	{ID = "razor", Name = "Razor", Cost = 2, Category = "Weapons", Class = "weapon_hg_razor"},
	-- from the wfa pack
	{ID = "pb", Name = "Silenced Makarov", Cost = 8, Category = "Weapons", Class = "weapon_makarovpistolpb", Clips = 1, Slot = "pistol"},
	{ID = "ppk", Name = "Walther PPK", Cost = 5, Category = "Weapons", Class = "weapon_ppk", Clips = 1, Slot = "pistol"},
	{ID = "microuzi", Name = "Micro Uzi", Cost = 12, Category = "Weapons", Class = "weapon_microuzi", Clips = 1, Slot = "pistol"},

	{ID = "ied", Name = "IED", Cost = 5, Category = "Explosives", Class = "weapon_traitor_ied"},
	{ID = "slam", Name = "SLAM", Cost = 5, Category = "Explosives", Class = "weapon_hg_slam"},
	{ID = "rgd", Name = "RGD-5", Cost = 4, Category = "Explosives", Class = "weapon_hg_rgd_tpik"},
	{ID = "pipebomb", Name = "Pipe bomb", Cost = 4, Category = "Explosives", Class = "weapon_hg_pipebomb_tpik"},
	{ID = "molotov", Name = "Molotov", Cost = 4, Category = "Explosives", Class = "weapon_hg_molotov_tpik"},
	{ID = "smoke", Name = "Smoke bomb", Cost = 2, Category = "Explosives", Class = "weapon_hg_smokenade_tpik"},
	{ID = "flashbang", Name = "Flashbang", Cost = 2, Category = "Explosives", Class = "weapon_hg_flashbang_tpik"},
	-- from the explosive belt addon
	{ID = "belt", Name = "Explosive belt", Cost = 12, Category = "Explosives", Armor = "zcity_explosive_belt", Icon = "entities/ent_armor_zcity_explosive_belt.png"},

	{ID = "vx", Name = "VX vial", Cost = 4, Category = "Poisons", Class = "weapon_traitor_poison2"},
	{ID = "cyanide", Name = "Cyanide gas", Cost = 4, Category = "Poisons", Class = "weapon_traitor_poison3"},
	{ID = "ttx", Name = "Tetrodotoxin", Cost = 3, Category = "Poisons", Class = "weapon_traitor_poison1"},
	{ID = "curare", Name = "Curare vial", Cost = 3, Category = "Poisons", Class = "weapon_traitor_poison4"},
	{ID = "capsule", Name = "Cyanide pill", Cost = 2, Category = "Poisons", Class = "weapon_traitor_poison_consumable"},
	{ID = "fentanyl", Name = "Fentanyl", Cost = 3, Category = "Poisons", Class = "weapon_fentanyl"},
	-- from enhanced medicine, pnb makes you lose alot of blood
	{ID = "pnb", Name = "PNB injector", Cost = 5, Category = "Poisons", Class = "weapon_pnb_injector"},

	{ID = "suit", Name = "Suit", Cost = 3, Category = "Tools", Class = "weapon_traitor_suit"},
	{ID = "epipen", Name = "Epinephrine", Cost = 2, Category = "Tools", Class = "weapon_adrenaline"},
	{ID = "cuffs", Name = "Handcuffs", Cost = 2, Category = "Tools", Class = "weapon_handcuffs"},
	{ID = "wedge", Name = "Door wedge", Cost = 1, Category = "Tools", Class = "weapon_hg_jam"},
	-- from enhanced medicine aswell
	{ID = "sj1", Name = "SJ1 stimulant", Cost = 3, Category = "Tools", Class = "weapon_sj1"},
	{ID = "zagustin", Name = "Zagustin", Cost = 3, Category = "Tools", Class = "weapon_zagus"},

	{ID = "neckbreak", Name = "Neck break", Hint = "Snap necks from behind", Cost = 8, Category = "Skills"},
	{ID = "disguise", Name = "Disguise", Hint = "Swap looks with a body", Cost = 8, Category = "Skills"},
	{ID = "disarm", Name = "Quick disarm", Hint = "Grab their weapon", Cost = 8, Category = "Skills"},
	{ID = "marksman", Name = "Marksman", Hint = "Less recoil", Cost = 5, Category = "Skills"},
	{ID = "tracker", Name = "Tracker", Hint = "See footprints", Cost = 5, Category = "Skills"},
	{ID = "athlete", Name = "Athlete", Hint = "More stamina", Cost = 4, Category = "Skills"},
	{ID = "chemresist", Name = "Chem resistance", Hint = "Resist cyanide", Cost = 4, Category = "Skills"},
	{ID = "lightsteps", Name = "Light steps", Hint = "Quiet, no footprints", Cost = 4, Category = "Skills"},
	{ID = "thickblood", Name = "Thick blood", Hint = "Bleed slower", Cost = 4, Category = "Skills"},
	{ID = "bombmaker", Name = "Bomb maker", Hint = "Craft bombs from scrap", Cost = 3, Category = "Skills"},
}

-- the first role is the default one, Icon is the item that shows on the card
MODE.LoadoutRoles = {
	{Name = "Defoko", Icon = "makarov", Items = {"makarov", "buck", "rgd", "epipen", "shuriken", "smoke", "ied", "ttx", "suit", "wedge"}, ItemsSOE = {"p22", "sog", "rgd", "epipen", "smoke", "ied", "vx", "cyanide"}},
	{Name = "Infiltrator", Icon = "sog", Items = {"sog", "epipen", "smoke", "neckbreak", "disguise"}, ItemsSOE = {"taser", "sog", "epipen", "smoke", "neckbreak", "disguise"}},
	{Name = "Assassin", Icon = "disarm", Items = {"disarm", "marksman", "athlete", "sog", "epipen"}},
	{Name = "Chemist", Icon = "cyanide", Items = {"sog", "epipen", "ttx", "vx", "cyanide", "curare", "capsule", "chemresist"}},
	{Name = "Demolitionist", Icon = "ied", Items = {"ied", "slam", "pipebomb", "molotov", "smoke", "sog", "bombmaker"}},
	{Name = "Ghost", Icon = "suit", Items = {"neckbreak", "lightsteps", "sog", "smoke", "suit", "epipen", "wedge"}},
	{Name = "Kidnapper", Icon = "cuffs", Items = {"taser", "cuffs", "disarm", "suit", "wedge", "sog", "epipen"}},
	{Name = "Butcher", Icon = "tomahawk", Items = {"tomahawk", "buck", "shuriken", "disarm", "thickblood", "athlete", "epipen"}},
	{Name = "Stalker", Icon = "p22", Items = {"p22", "tracker", "lightsteps", "marksman", "sog", "smoke", "epipen"}},
}

-- the points and saving stuff is in libraries/sh_loadout.lua
zb.SetupLoadout(MODE)
--//
